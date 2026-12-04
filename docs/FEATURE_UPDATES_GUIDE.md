# Pwestora Feature Updates & User Guide

This guide documents all features implemented across the **Flutter Tenant/Applicant App (`lib/`)** and the **PHP Lessor Web Admin & API (`public_html/`)**, including step-by-step instructions on how to use and deploy each update.

---

## 1. Mutual Non-Disclosure Agreement (NDA)

Protects confidential business, lease, and personal verification data submitted during leasing under Philippine law (**RA 10173 — Data Privacy Act of 2012**).

### What Was Built
- **4-Step Application Wizard** (`lib/screens/apply_screen.dart`):
  - Steps: `1 Proposal → 2 Documents → 3 Checklist → 4 NDA`.
  - Step 4 collects the applicant's address (with 61 Bacolod City barangay autocomplete suggestions + Street/Subdivision), editable Place of Signing (defaults to `Bacolod City, Negros Occidental`), and Post-Lease Confidentiality Term (defaults to `three (3) years`).
  - Displays the full 12-clause Mutual NDA (matching `public_html/nda.php` verbatim) with a required agreement checkbox.
- **Lessor Approval & Digital Signing** (`ApplicationsController.php`, `applications.php`, `ContractController.php`, `contract.php`):
  - The application review modal shows **Mutual NDA: Agreed by Applicant** and requires the lessor to check the RA 10173 NDA confirmation before clicking **Approve & Sign NDA**.
  - On the tenant's **Contract** modal, lessors can also digitally agree (for legacy tenants) and upload a physical **Signed NDA Copy** (PDF, JPG, or PNG).
  - Stored directly on `tenants.signed_nda_path` (mirroring `tenants.notarized_contract_path`).
  - **Tenant Safety Safeguard:** Once a **Signed NDA Copy on File** is uploaded, it is **replace-only** and cannot be removed to blank.
- **Tenant App Viewer** (`lib/screens/nda_screen.dart`, accessible from **Profile → Documents & Compliance → Non-Disclosure Agreement (NDA)**):
  - Status card switches automatically from **Digital NDA Copy** → **Signed NDA Copy on File**, with a **View / Download Signed NDA Copy** button once uploaded.
  - Shows clean 12-clause content and **Digitally approved via Pwestora** footer (witness and blank notary lines are kept only on the printable web copy `public_html/nda.php`).

### How to Use (Mutual NDA)
- **Applicant / Tenant:**
  1. Complete Step 4 (**NDA**) when applying for a commercial space.
  2. Once approved, open **Profile → Non-Disclosure Agreement (NDA)** anytime to read the agreement or tap **View / Download Signed NDA Copy** once uploaded by the lessor.
- **Lessor (Web Admin):**
  1. When approving an application in **Applications**, check the Mutual NDA box and click **Approve & Sign NDA**.
  2. In **Contracts → select tenant** (or **Tenants → ⋯ → Contract**), click **Print NDA Template ↗** (`public_html/nda.php`) if you need a wet-signed / notarized physical copy (includes Witness & Notary Public blocks).
  3. After signing on paper, upload the scan using **Upload Signed NDA Copy** (or **Replace Signed NDA Copy** later).

---

## 2. Security Request Form (SRF)

An optional, per-request operational form for active commercial tenants requesting building security services, after-hours access, equipment deliveries, contractor entry, or security escorts.

### What Was Built
- **Database Table (`security_requests`)**: Auto-created on first access by `public_html/api/srf_requests.php` and `public_html/app/Services/SrfService.php` (backup SQL also saved in `public_html/sql/srf_migration.sql`).
- **1-to-1 Form Parity with `public_html/srf.php`**:
  - **Section A (Tenant and Premises Information):** Auto-filled from the active lease & account (Tenant/Representative, Business Name, Property/Building, Unit/Suite, Contact Number, Email Address).
  - **Section B (Request Details):** Type of Request (`Security escort`, `Temporary access assistance`, `Construction / renovation activity`, `After-hours access`, `Delivery / equipment movement`, `Other`), Date Submitted, Requested Date, Time/Duration Required, Number of Security Personnel, Location/Area Involved, Purpose and Description, Contractor/Third-Party Company, and Personnel/Visitors & Instructions.
  - **Section C (Acknowledgment and Approval):** Exact building-compliance statement + required confirmation checkbox.
- **Editable While Pending, Permanent Once Reviewed**:
  - While **Pending**, tenants can tap **Edit Pending Request** to fix typos (stays **Pending** and notifies the lessor).
  - Once **Approved** or **Declined** by Property Management, the record becomes **permanent / locked** for audit safety, and a **Request a New SRF** button lets the tenant create a fresh **Pending** request.
- **Lessor Web Admin Review & Optional Signed Copy Upload**:
  - Available in **two places**:
    1. **Tenants page** (`/dashboard.php?page=tenants`) → **Security Request Forms (SRF)** panel right below the Tenants table.
    2. **Tenant's Contract modal** → **Security Request Forms (SRF)** card right below the Mutual NDA card.
  - Lessor can type optional **Reference / Remarks**, click **Approve SRF** or **Decline**, click **Print SRF ↗** (`public_html/srf.php?tenant_id=X&srf_id=Y` — auto-filled with every submitted detail), and optionally upload a **Signed / Stamped SRF Copy** (PDF, JPG, PNG) so the tenant gets a **View / Download Signed SRF Copy** button in the app.

### How to Use (SRF)
- **Active Tenant (Flutter App):**
  1. Go to **Profile → Documents & Compliance → Security Request Form (SRF)**.
  2. Tap **New Security Request (SRF)**, fill out Sections A–C, and tap **Submit Security Request**.
  3. Tap any submitted SRF to view status/remarks, edit it while **Pending**, download the **Signed SRF Copy** (if uploaded), or tap **Request a New SRF** once reviewed.
- **Lessor (Web Admin):**
  1. Go to **Tenants** and scroll to **Security Request Forms (SRF)** (or open the tenant's **Contract** modal).
  2. Review the request details, add optional remarks, and click **Approve SRF** or **Decline**.
  3. *(Optional)* Click **Print SRF ↗** to print/stamp the physical pass, then use **Upload Signed SRF** to give the tenant a downloadable copy in the app.

---

## 3. Single-Bubble Live Progress Notifications in Messages

Prevents chat spam while keeping both parties informed in real time (matching the **Maintenance Request** bubble style).

### What Was Built
- **In-Place Upsert (`MessageModel::upsertNotice` & `MessageRepository::upsertNotice`)**:
  - **Mutual NDA:** Posts **one** Mutual NDA bubble when the lessor approves & signs the NDA, and updates that **same bubble in-place** when the Signed NDA Copy is uploaded/replaced.
  - **SRF:** Posts **one** bubble per request (`SRF-0001`), and every edit, approval, decline, or Signed SRF upload updates **that exact bubble in-place** (a new `SRF-0002` creates its own bubble).
  - Bell notifications still fire on every step so no update is missed.
- **Live Cards in Flutter Chat (`lib/screens/messages_screen.dart`)**:
  - **SRF Bubble:** Navy (`Pending`) → Blue (`Approved`) → Green (`Signed Copy on File`) or Red (`Declined`), with inline step progress bar (`Submitted → Approved → Signed Copy`), remarks, and **View SRF →** button.
  - **Mutual NDA Bubble:** Blue (`Digital NDA Copy`) → Green (`Signed NDA Copy on File`), with inline step progress bar (`Lessee Agreed → Lessor Agreed → Signed Copy`) and **View NDA →** button.

---

## 4. Other Recent Updates Included in This Release

### Official / Notarized vs. Temporary Lease Contract
- **Web Admin (`ContractController.php`, `contract.php`):** Uploading a PDF/JPG/PNG automatically switches contract status from **Temporary / Unofficial** → **Official / Notarized** (`tenants.notarized_contract_path`) and notifies the tenant. Removing it reverts the status.
- **Flutter App (`lease_contract_screen.dart`):** Displays the status card at the top of Lease Agreement with **View / Download Notarized Contract**.

### Multi-File Verification Documents & My Documents Library
- **Application & Profile (`apply_screen.dart`, `my_documents_screen.dart`, `profile_documents.php`):**
  - Supports uploading up to **10 files per category** (Valid ID, DTI/SEC, Business Permit, BIR Form 2303) with horizontal thumbnail strips, `+N` overflow badge, and full gallery viewer.
  - Per-account **My Documents** screen under **Profile → Account → My Documents** lets tenants update documents with a single consolidated **Save Changes** (`batch_update`) notice to their lessor.

### 7-Day Pre-Occupancy Lease Cancellation
- **Flutter App & API (`lease_cancel.php`, `lease_cancellation_dialog.dart`, `dashboard_screen.dart`):**
  - Active tenants within 7 days of execution (prior to physical occupancy) can cancel directly in-app.
  - Cancelled leases display as a locked red card with a **Remove Building** action, and show **Lease ended** in the lessor's **Tenants** table.

### Monthly Rent Negotiation
- **Application & Negotiations (`apply_screen.dart`, `my_applications_screen.dart`, `lease_contract_screen.dart`):**
  - Applicants can propose a monthly rent offer (synced between Proposal & Checklist steps) and exchange counter-offers with the lessor before final contract approval.

---

## 5. Server Deployment & Upload Checklist (`public_html/`)

### Server Files Changed / Added for NDA, SRF & Live Bubbles

| Local File | Hostinger Destination | Status |
|---|---|---|
| `public_html/nda.php` | `public_html/nda.php` | Updated |
| `public_html/srf.php` | `public_html/srf.php` | Updated |
| `public_html/api/contract_view.php` | `public_html/api/contract_view.php` | Updated |
| `public_html/api/profile_documents.php` | `public_html/api/profile_documents.php` | Updated |
| `public_html/api/srf_requests.php` | `public_html/api/srf_requests.php` | **New** |
| `public_html/app/Api/Repositories/MessageRepository.php` | `public_html/app/Api/Repositories/MessageRepository.php` | Updated |
| `public_html/app/Models/MessageModel.php` | `public_html/app/Models/MessageModel.php` | Updated |
| `public_html/app/Services/SrfService.php` | `public_html/app/Services/SrfService.php` | **New** |
| `public_html/app/Controllers/Lessor/ApplicationsController.php` | `public_html/app/Controllers/Lessor/ApplicationsController.php` | Updated |
| `public_html/app/Controllers/Lessor/ContractController.php` | `public_html/app/Controllers/Lessor/ContractController.php` | Updated |
| `public_html/app/Controllers/Lessor/TenantsController.php` | `public_html/app/Controllers/Lessor/TenantsController.php` | Updated |
| `public_html/app/Views/lessor/applications.php` | `public_html/app/Views/lessor/applications.php` | Updated |
| `public_html/app/Views/lessor/contract.php` | `public_html/app/Views/lessor/contract.php` | Updated |
| `public_html/app/Views/lessor/tenants.php` | `public_html/app/Views/lessor/tenants.php` | Updated |

### Flutter App Files Changed / Added
- `lib/screens/apply_screen.dart` (4-step wizard + NDA step)
- `lib/screens/nda_screen.dart` *(new)*
- `lib/screens/srf_screen.dart` *(new)*
- `lib/screens/messages_screen.dart` (live-progress NDA & SRF bubbles)
- `lib/screens/profile_screen.dart` (NDA & SRF links under Documents & Compliance)
- `lib/services/api_service.dart` (`fetchSecurityRequests`, `saveSecurityRequest`)

### Database Notes (Zero Manual SQL Required)
- `tenants.signed_nda_path` is added automatically on first Signed NDA upload *(optional SQL: `ALTER TABLE tenants ADD COLUMN IF NOT EXISTS signed_nda_path VARCHAR(255) NULL;`)*.
- `security_requests` table is created automatically on first SRF access *(reference SQL saved in `public_html/sql/srf_migration.sql`)*.
- Ensure `public_html/uploads/contracts/` exists and is writable (`755`) for Notarized Contract, Signed NDA, and Signed SRF uploads.
