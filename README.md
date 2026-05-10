# S4A Transport governance — RAP reference code

ABAP sources for **Task 3**: managed RAP BO on `Z_S4A_ConfigChange`, action **`requestTransport`**, audit table **`Z_S4A_AUDIT_LOG`**, validation **`ValidateFourEyes`**, additional save for audit, CTS creation via **`ZCL_S4A_CL_CTS_API`** (swap in `CL_CTS_API` per your release — see `DECISIONS.md` §12).

## Import

Use **abapGit** or copy into an **ADT** package (e.g. `ZS4A_TRANSPORT_GOV`). Activate in order: tables → CDS → behavior definition → classes → service definition / binding.

## Proof artifacts (manual)

- **SE01/SE09:** two transports with **`S4A (`**…**`) -`** description pattern, status **modifiable / unreleased**.
- **SE16 / data preview:** `Z_S4A_AUDIT_LOG` after three OData calls: success, idempotent repeat (no second transport; typically **no second audit row** if `transport_no` was not modified again), four-eyes failure (**no** audit row).
- **Fiori preview / Postman:** four-eyes call returns **422** with RAP messages on the action.

Adjust field types in table DDL if your stack requires different built-ins (e.g. UUID, client field) for ABAP Cloud vs. classic.
