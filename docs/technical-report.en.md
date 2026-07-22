# Internal Procurement Request — Technical Report (Knowledge Transfer)


| Item                | Content                                          |
| ------------------- | ------------------------------------------------ |
| **Business object** | Internal Procurement Request                     |
| **Package**         | `ZS4D400_6789`                                   |
| **Object prefix**   | `Z6789_`                                         |
| **Extension type**  | Clean Core — In-App Extension (RAP on S/4HANA)   |
| **OData service**   | `Z6789_UI_PROC_REQ` / Binding `Z6789_UI_PROC_O4` |
| **Fiori app**       | `Z6789_UI_PROC`                                  |


---

## 1. Business Context and Goals

### 1.1 Business scenario

Employees submit procurement requests for indirect materials or services in SAP. After an approver approves or rejects the request, a purchaser processes it and finally closes it. This solution adds an **internal request layer before the standard purchasing process** and **does not modify** SAP standard purchase-order objects (e.g. ME21N, EBAN/EKKO).

### 1.2 Status flow

```
OPEN → PENDING → APPROVED → IN_PROCESS → COMPLETED
              ↘ REJECTED
```


| Status     | Meaning                                                                                         |
| ---------- | ----------------------------------------------------------------------------------------------- |
| OPEN       | Default after create; amount/quantity may be 0, but Title / Material still must pass validation |
| PENDING    | Submitted, waiting for approval                                                                 |
| APPROVED   | Approved                                                                                        |
| IN_PROCESS | Being processed by purchasing                                                                   |
| REJECTED   | Rejected (reject reason required)                                                               |
| COMPLETED  | Closed                                                                                          |




### 1.3 Project goals

- Deliver a complete, deployable **ABAP RAP** cloud-ready application
- Meet exam requirements: **≥5 Validations** (this project: **7**), **≥2 Determinations** (this project: **3**), **≥2 Value Helps**
- Follow **Clean Core**: customer namespace, no standard modifications, upgrade-stable

---



## 2. Architecture



### 2.1 Layered architecture

```mermaid
flowchart TB
  subgraph ui [UI layer]
    Fiori["Z6789_UI_PROC\nFiori Elements"]
  end
  subgraph service [Service layer]
    SRVB["Z6789_UI_PROC_O4\nOData V4 Binding"]
    SRVD["Z6789_UI_PROC_REQ\nService Definition"]
  end
  subgraph rap [RAP business layer]
    MDE["Z6789_C_PROC_REQ\nMetadata Extension"]
    CView["Z6789_C_PROC_REQ\nProjection CDS"]
    CBDEF["Z6789_C_PROC_REQ\nProjection BDEF"]
    BDEF["Z6789_I_PROC_REQ\nBehavior Definition"]
    BP["ZCL_BP_Z6789_I_PROC\nBehavior Handler"]
    DCL["Z6789_I_PROC_REQ\nAccess Control"]
    IView["Z6789_I_PROC_REQ\nInterface CDS"]
  end
  subgraph data [Data layer]
    TBL["Z6789_PROC_REQ"]
    DRAFT["Z6789_PROC_D"]
    CO["Z6789_CO_CODE"]
  end

  Fiori --> SRVB --> SRVD --> CView
  MDE --> CView
  CView --> IView
  CBDEF --> CView
  BDEF --> IView
  BP --> BDEF
  DCL --> IView
  IView --> TBL
  BDEF --> DRAFT
  CView --> CO
```





### 2.2 Data flow (one Approve operation)

1. User clicks **Approve** in Fiori
2. OData V4 Binding receives the HTTP request
3. Projection BDEF routes the Action to the Interface BDEF
4. Handler class `ZCL_BP_Z6789_I_PROC` runs method `Approve`
5. `MODIFY ENTITIES` updates `status`, `approver`, `approved_at`, `changed_at`
6. Data is persisted to table `Z6789_PROC_REQ`



### 2.3 Design principles


| Principle              | How it is realized                                                            |
| ---------------------- | ----------------------------------------------------------------------------- |
| Separation of concerns | Interface CDS models data; Projection serves UI; Handler holds business logic |
| Declarative behavior   | BDEF declares CRUD / Actions / Validations / Determinations                   |
| Secure by default      | DCL row filtering + instance authorization by status                          |
| Performance            | Managed BO, Draft optimized Activate, no SELECT inside validations            |


---



## 3. Object Inventory (Deliverable A checklist)


| Exam requirement        | Technical name                                                                     | Notes                                       |
| ----------------------- | ---------------------------------------------------------------------------------- | ------------------------------------------- |
| Database table          | `Z6789_PROC_REQ`                                                                   | Main persistence table                      |
| Draft table             | `Z6789_PROC_D`                                                                     | Draft persistence                           |
| CDS view entity         | `Z6789_I_PROC_REQ`                                                                 | Interface root entity                       |
| CDS projection          | `Z6789_C_PROC_REQ`                                                                 | Consumption view for UI/OData               |
| Metadata extension      | `Z6789_C_PROC_REQ` (MDE)                                                           | Fiori UI annotations                        |
| RAP behavior definition | `Z6789_I_PROC_REQ`                                                                 | Behavior declaration                        |
| RAP projection BDEF     | `Z6789_C_PROC_REQ`                                                                 | Projection behavior (`use draft` / actions) |
| Behavior pool class     | `ZCL_BP_Z6789_I_PROC`                                                              | Business logic implementation               |
| Access control          | `Z6789_I_PROC_REQ` (DCL)                                                           | Row-level authorization                     |
| Service definition      | `Z6789_UI_PROC_REQ`                                                                | OData service definition                    |
| Service binding         | `Z6789_UI_PROC_O4`                                                                 | OData V4 binding                            |
| ABAP Unit               | `ZCL_TC_Z6789_BP_PROC`                                                             | Unit tests                                  |
| Message class           | `Z6789_PROC`                                                                       | Standard messages (extensible)              |
| Value Help CDS          | `Z6789_I_CurrencyVH` / `Z6789_I_CompanyVH` / `Z6789_I_StatusVH` / `Z6789_I_UnitVH` | Value helps                                 |


---



## 4. Behavior Definition



### 4.1 Standard operations

- **create / update / delete** — full CRUD
- **Draft**: Edit, Activate (optimized), Discard, Resume, Prepare



### 4.2 Custom Actions


| Action   | Allowed statuses      | Result status | Fields written by Handler                                                                           |
| -------- | --------------------- | ------------- | --------------------------------------------------------------------------------------------------- |
| Approve  | OPEN / PENDING        | APPROVED      | status, approver, approved_at, changed_at (`approver` is readonly; Action or SetApprover writes it) |
| Reject   | OPEN / PENDING        | REJECTED      | status, changed_at (`reject_reason` must be filled by the user beforehand)                          |
| Complete | APPROVED / IN_PROCESS | COMPLETED     | status, completed_at, changed_at                                                                    |




### 4.3 Instance authorization

Controlled dynamically by `status`:

- **update**: blocked for COMPLETED / REJECTED
- **delete**: only OPEN
- **Approve / Reject**: only OPEN / PENDING
- **Complete**: only APPROVED / IN_PROCESS



### 4.4 Readonly vs editable fields


| Field                                                | Editable?       | Written by                                                            |
| ---------------------------------------------------- | --------------- | --------------------------------------------------------------------- |
| requester                                            | No              | SetDefaults (Create)                                                  |
| status                                               | Yes (Status VH) | Default OPEN; user may change; Approve/Reject/Complete also change it |
| req_id                                               | No (readonly)   | **SetDefaults** auto-generates `PR########` on Create                 |
| approver                                             | No (readonly)   | Approve Action **or** SetApprover (when status=APPROVED and empty)    |
| approved_at / completed_at / changed_at / created_at | No              | Determination or Action                                               |


---



## 5. Validations (7)


| #   | Name             | Trigger                     | Rule                                          |
| --- | ---------------- | --------------------------- | --------------------------------------------- |
| 1   | ValidateTitle    | on save { create; update; } | title and material_text required              |
| 2   | ValidateAmount   | on save { create; update; } | est_amount > 0 when status ≠ OPEN             |
| 3   | ValidateReject   | on save { create; update; } | reject_reason required when status = REJECTED |
| 4   | ValidateCompany  | on save { create; update; } | company_code required                         |
| 5   | ValidateCostCtr  | on save { create; update; } | cost_center required                          |
| 6   | ValidateQuantity | on save { create; update; } | quantity > 0 when status ≠ OPEN               |
| 7   | ValidateCurrency | on save { create; update; } | currency required                             |


**Design notes:**

- Validations use `READ ENTITIES ... IN LOCAL MODE`; **no SELECT inside validations**.
- Existence of company code, currency, and status is ensured via **Value Help**.
- Draft **Prepare** hooks all 7 validations.
- Request ID is generated by **SetDefaults**; **no** ValidateReqId.

**Trigger choice:** use `on save { create; update; }` so validations still run when empty fields were never touched (unlike `{ field ... }` triggers).

BDEF: `field ( mandatory ) title, material_text, company_code, cost_center, currency`; `req_id` is readonly + auto numbering.

---



## 6. Determinations (3)


| #   | Name           | Trigger                    | Rule                                                                                  |
| --- | -------------- | -------------------------- | ------------------------------------------------------------------------------------- |
| 1   | SetDefaults    | on save { create }         | requester, timestamps, status=OPEN; **also auto-generates req_id (**`PR########`**)** |
| 2   | SetBizDefaults | on save { create }         | quantity=1, unit=EA, currency=EUR (only when empty)                                   |
| 3   | SetApprover    | on save { create; update } | if status=APPROVED and approver empty → current user                                  |


**Important constraints:**

- Do **not** run an on-save determination that always updates `changed_at` (total etag) — risk of cyclical triggering / SHORTDUMP.
- SetDefaults generates Request ID (MAX+1); SetApprover does **not** write `changed_at`.
- Request ID numbering is a course-demo MAX+1 approach (not a formal Number Range).
- On Create save, Request ID is auto-assigned and readonly; Edit status to APPROVED → Approver is filled automatically.

---



## 7. Value Help (≥2)


| Field        | VH entity            | Data source                    | UI filter                              |
| ------------ | -------------------- | ------------------------------ | -------------------------------------- |
| currency     | `Z6789_I_CurrencyVH` | Released CDS `I_Currency`      | MDE `@UI.selectionField`               |
| company_code | `Z6789_I_CompanyVH`  | Custom table `Z6789_CO_CODE`   | MDE `@UI.selectionField`               |
| status       | `Z6789_I_StatusVH`   | Custom table `Z6789_STATUS`    | MDE `@UI.selectionField`; **editable** |
| unit (bonus) | `Z6789_I_UnitVH`     | Released CDS `I_UnitOfMeasure` | Optional                               |


**Trade-off:** The school system has no usable `T001` / `I_CompanyCode`, so a custom demo table `Z6789_CO_CODE` + seed class is used. Status uses custom table `Z6789_STATUS`; **status is editable** (F4). On Create, determination defaults to OPEN; Approve/Reject/Complete still overwrite status.

---



## 8. Security and Authorization



### 8.1 Access Control (DCL)

```abap
where ( requester = $session.user )
   or ( approver  = $session.user );
```

Requester or approver can see the request; in demo environments, if PFCG activation fails, temporarily use `where true;` and document it in the defense notes.

### 8.2 Authorization

- **Global authorization**: create / update / delete / all Actions allowed by default (can be tightened with PFCG)
- **Instance authorization**: blocks illegal operations by status (see §4.3)

---



## 9. Draft Strategy


| Item       | Choice                                                                  |
| ---------- | ----------------------------------------------------------------------- |
| Draft mode | `with draft` + draft table `Z6789_PROC_D`                               |
| Activate   | optimized                                                               |
| Prepare    | 7 validations                                                           |
| Fallback   | If OData V4 Draft is unavailable, use `*_no_draft.bdef` and document it |


With Draft enabled, Fiori Preview shows **Create**. Submit uses Draft Activate optimized; the list UI may not show a separate Activate label, but backend create/save + Prepare validations still run.

---



## 10. Clean Core and Upgradeability


| Clean Core principle | How this project applies it                                                                  |
| -------------------- | -------------------------------------------------------------------------------------------- |
| No standard changes  | Does not modify EBAN, EKKO, ME21N, etc.                                                      |
| Customer namespace   | All objects under package `ZS4D400_6789` and prefix `Z6789_*`                                |
| Released APIs        | Value Helps based on `I_Currency`, `I_UnitOfMeasure`                                         |
| Decoupling           | Business logic in own Handler, decoupled from standard purchasing                            |
| Transportable        | Objects can be transported to other S/4 systems via the package                              |
| Lifecycle            | Declarative BDEF evolution; Handler methods maintained independently; table changes via DDIC |


**Why not side-by-side:** Business data must integrate tightly with S/4 user sessions and approval flow; In-App RAP has lower latency and a consistent authorization model.

---



## 11. Testing Strategy



### 11.1 ABAP Unit — `ZCL_TC_Z6789_BP_PROC`

Rule-mirror tests (Harmless / Short) covering 7 validations, instance authorization, and determination / action rules:

| Test method | Covers |
|-------------|--------|
| test_title_material_req | Title / Material required |
| test_amount_positive | Amount > 0 when not OPEN |
| test_reject_reason | REJECTED requires reason |
| test_quantity_positive | Quantity > 0 when not OPEN |
| test_currency_required | Currency required |
| test_company_required | Company code required |
| test_cost_center_required | Cost center required |
| test_approve_auth | Approve only in OPEN / PENDING |
| test_reject_auth | Reject only in OPEN / PENDING |
| test_complete_auth | Complete only in APPROVED / IN_PROCESS |
| test_update_auth | No update for COMPLETED / REJECTED |
| test_delete_auth | Delete only in OPEN |
| test_default_status_open | SetDefaults → status=OPEN |
| test_biz_defaults | SetBizDefaults → 1 / EA / EUR |
| test_req_id_format | Request ID `PR########` sequence |
| test_set_approver_rule | Fill Approver when APPROVED and empty |
| test_approve_sets_status | Approve → APPROVED |
| test_reject_sets_status | Reject → REJECTED |
| test_complete_sets_status | Complete → COMPLETED |

### 11.2 Manual verification checklist

- [x] Service Binding Published
- [x] Fiori list / object page OK
- [x] Create → empty Title/Material blocked by validation
- [x] Value Help F4 (currency / company_code / status)
- [ ] Approve / Reject / Complete status flow
- [x] Validation error messages shown in UI
- [ ] ABAP Unit all green

---



## 12. Design Trade-offs


| Decision                | Option A (chosen)                     | Option B (not chosen)   | Rationale                                        |
| ----------------------- | ------------------------------------- | ----------------------- | ------------------------------------------------ |
| Extension style         | In-App RAP                            | Side-by-side BTP        | Same S/4 users/auth; fits internal request       |
| Company VH              | Custom `Z6789_CO_CODE`                | Standard T001           | No standard table access in school system        |
| Existence check         | VH + required validation              | SELECT in validation    | Avoid RAP transactional contract violations      |
| etag update             | Actions write changed_at              | on-save determination   | Prevent cyclical SHORTDUMP                       |
| Draft                   | `with draft`                          | no-draft simplified     | Enables Fiori Create; can fall back              |
| Validation trigger      | `on save { create; update; }`         | `on save { field ... }` | Untouched empty fields would skip field triggers |
| UI mandatory annotation | BDEF `field ( mandatory )`            | MDE `@Mandatory`        | School ADT does not recognize `@Mandatory`       |
| Audit log table         | Reserved `Z6789_PROC_LOG` (not wired) | Write log in Actions    | Main path does not depend on it; optional later  |


---



## 13. Environment and Known Limitations


| Limitation                            | Impact                                                       | Mitigation                                      |
| ------------------------------------- | ------------------------------------------------------------ | ----------------------------------------------- |
| Draft Admin include differs by system | Draft table generate may fail                                | Use `sych_bdl_draft_admin_inc`                  |
| OData V4 Draft / UI labels            | List mainly shows Create; Activate may not appear separately | Rely on BDEF create/update validation + Prepare |
| Method name ≤ 30 characters           | Unit test methods need short names                           | Use `test_*` short names                        |
| VH `@Search` errors                   | CDS activation fails                                         | Remove `@Search` annotations                    |
| MDE `@Mandatory` unknown              | Metadata Extension cannot activate                           | Do not use it; use BDEF mandatory + Validation  |


---



## 14. Maintenance and Evolution

1. **Add Validation**: declare in BDEF + implement in Handler + hook in Prepare + Unit Test
2. **Add Action**: BDEF `action` → Handler `FOR MODIFY` → Projection BDEF `use action`
3. **Extend fields**: table → Interface CDS → Projection → MDE → add Validation if needed
4. **Transport**: export package `ZS4D400_6789` and activate objects in order
5. **ATC**: run standard variant before submission; optionally ABAP Cleaner / ABAP Doc

---



## 15. Appendix — Quick Object Reference


| Type           | Name                                                                 |
| -------------- | -------------------------------------------------------------------- |
| Package        | `ZS4D400_6789`                                                       |
| Table          | `Z6789_PROC_REQ` / `Z6789_PROC_D` / `Z6789_CO_CODE` / `Z6789_STATUS` |
| Interface CDS  | `Z6789_I_PROC_REQ`                                                   |
| Projection CDS | `Z6789_C_PROC_REQ`                                                   |
| Handler        | `ZCL_BP_Z6789_I_PROC`                                                |
| OData V4       | `Z6789_UI_PROC_O4`                                                   |
| Fiori App      | `Z6789_UI_PROC`                                                      |
| ABAP Unit      | `ZCL_TC_Z6789_BP_PROC`                                               |


---

*Document version: 2026-07-21 · Validation triggers use create/update; empty Title on Create verified · Export to PDF as Deliverable B.*