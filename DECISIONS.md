# Task 3 — Transport governance RAP action (decisions)

## 9. Where is the four-eyes check — validation, precheck, or action handler? Why?

**Placement:** `validation ValidateFourEyes on action requestTransport` in the behavior definition, implemented in local class `lhc_configchange` (RAP validation handler), which **only delegates** to `ZCL_S4A_CONFIGCHANGE_VAL`. The action handler `requestTransport` contains **no** four-eyes `IF`.

**Justification (RAP execution model):** For an OData action, RAP runs **early validations** for the triggered operation before the **modify** phase mutates business data. Four-eyes is a **static, instance-level authorization-of-sorts** rule: it only needs the persisted instance (requesting vs. approver) and must **fail the operation with a business message** without side effects. That is exactly what **validations** are for. A **precheck** is aimed at UI/feature control (enable/disable buttons) and is not the right home for a hard gate that must also protect non-UI callers. Putting the rule in the **action handler** would mix orchestration (CTS + locking) with policy and makes it too easy to bypass when the handler evolves; keeping policy in validation keeps the failure on the **validation path** (HTTP **422** with `fail`/`reported` for OData V4 transactional behavior).

## 10. Idempotency under concurrent calls (two requests ~50 ms apart, same `change_id`)

**Mechanism:** `ZCL_S4A_TRANSPORT_LOCK=>LOCK_AND_READ` executes `SELECT … FROM z_s4a_config_root … FOR UPDATE` on the row for that `change_id`.

**Timeline:**

1. **Request A** enters the action, runs `FOR UPDATE`, reads `transport_no` empty, calls `CL_CTS_TRANSPORT_FACTORY=>CREATE_TRANSPORT_REQUEST` (via gateway class `ZCL_S4A_CL_CTS_API`), stages `transport_no` on the instance for save.
2. **Request B** (same `change_id`, overlapping) hits the same `SELECT … FOR UPDATE`. The database **blocks** B until A’s database transaction ends (RAP commit at end of request).
3. When A commits, the row now carries **non-initial** `transport_no`. B’s `FOR UPDATE` then returns that row; the action sees `transport_no` already set and **does not** call CTS again.
4. **Net effect:** exactly **one** transport number for the `change_id`.

The unique key on `z_s4a_config_root-client + change_id` is a second line of defense against duplicate roots; the **pessimistic lock** is what serializes two action executions that both try to create.

## 11. If the audit log write fails, what does the caller see? Is the transport rolled back?

**Caller experience:** Additional save participates in the **same RAP save sequence** as the managed persistence of `z_s4a_config_root`. If `ZCL_S4A_CONFIGCHANGE_SAVE` raises (failed `INSERT` into `z_s4a_audit_log`), the **save fails**; the OData consumer gets a **failed response** with messages propagated from the failed save (same family as other RAP persistence errors for that service).

**Rollback:** The **UPDATE/INSERT of the business object buffer** to `z_s4a_config_root` is **rolled back** with the LUW — so **`transport_no` is not committed** in the application table.

**CTS side:** Whether the physical transport row in the CTS tables is already visible or is rolled back depends on **when CTS persists relative to your LUW** in that release and configuration. The safe architectural statement is: **application state stays consistent with audit** (no committed `transport_no` without audit), but you may still need **housekeeping** for orphan transports if CTS commits independently. Mitigation (not implemented here) would be to move CTS creation behind the same technical transaction guarantees your Basis team accepts, or add a compensating cleanup job.

## 12. `CL_CTS_API` — which method, and what quirk surprised you?

**What we settled on in code:** The maintainable, documented OO hook that always exists in classic CTS stacks is **`CL_CTS_TRANSPORT_FACTORY=>CREATE_TRANSPORT_REQUEST`**, passing a **`TY_DESCRIPTION` table** (not a flat string), a **`TY_REQUEST_TYPE`** (we set `trfunction = 'W'` for a **workbench** request; customizing would be `'K'`), and **`OWNER`**. The repository keeps **`ZCL_S4A_CL_CTS_API`** as the **only** gateway so you can replace the factory call with the **`CL_CTS_API` static/instance method your CAL image actually exposes** after one SE24 comparison — without touching the RAP code.

**Quirk (the “lived experience” detail):** `CREATE_TRANSPORT_REQUEST` is picky about **`TY_DESCRIPTION`**: you are really supposed to supply at least one line with **`LANGU` + `LFD` + `LINE`**. If you build only a single default line with the wrong **`LFD`** sequence or omit the language, SE01 can show a **blank short description** even though the request number exists, until another process “decorates” or updates text. That behavior is easy to miss in unit tests that only assert a non-empty `TRKORR`. A second quirk we watch in production code is the **factory-level buffering/caching** (`CL_CTS_TRANSPORT_FACTORY` keeps internal buffers for performance): after mass operations, assuming a **fresh read** without going through the documented read APIs can bite you — the API is object-oriented, but not “dumb CRUD”.
