<?php
/**
 * Standalone printable Security Request Form (SRF).
 * Access is restricted to the lease's lessor or lessee.
 * Supports ?tenant_id=X&srf_id=Y (auto-fills from a submitted SRF),
 * defaults to the tenant's latest SRF if one exists, or blank when ?blank=1.
 */
require __DIR__ . '/app/init.php';

use App\Core\Auth;
use App\Models\TenantModel;

Auth::requireLogin();
$user = Auth::user();
$tenantId = filter_input(INPUT_GET, 'tenant_id', FILTER_VALIDATE_INT) ?: 0;
$srfId    = filter_input(INPUT_GET, 'srf_id', FILTER_VALIDATE_INT) ?: 0;
$wantBlank = isset($_GET['blank']) && (string) $_GET['blank'] === '1';

$lease = (new TenantModel($pdo))->leaseDocument($tenantId);
if (!$lease) {
    http_response_code(404);
    exit('Lease not found.');
}
$isOwner  = ($user['role'] === 'lessor' && (int) $lease['lessor_id'] === (int) $user['id']);
$isTenant = ($user['role'] === 'lessee' && (int) ($lease['lessee_id'] ?? 0) === (int) $user['id']);
if (!$isOwner && !$isTenant) {
    http_response_code(403);
    exit('You do not have access to this document.');
}

// Load submitted SRF record if requested (or latest for this tenant unless ?blank=1)
$srf = null;
if (!$wantBlank) {
    try {
        if ($srfId > 0) {
            $st = $pdo->prepare('SELECT * FROM security_requests WHERE id = ? AND tenant_id = ?');
            $st->execute([$srfId, $tenantId]);
            $srf = $st->fetch(PDO::FETCH_ASSOC) ?: null;
        } else {
            $st = $pdo->prepare('SELECT * FROM security_requests WHERE tenant_id = ? ORDER BY created_at DESC, id DESC LIMIT 1');
            $st->execute([$tenantId]);
            $srf = $st->fetch(PDO::FETCH_ASSOC) ?: null;
        }
    } catch (\Throwable $e) {
        $srf = null;
    }
}

// Fallback contact details from linked lessee account if blank
$lesseeContact = ['phone' => (string) ($lease['offline_phone'] ?? ''), 'email' => (string) ($lease['offline_email'] ?? '')];
if (!empty($lease['lessee_id'])) {
    try {
        $uSt = $pdo->prepare('SELECT phone, email FROM users WHERE id = ?');
        $uSt->execute([(int) $lease['lessee_id']]);
        if ($uRow = $uSt->fetch(PDO::FETCH_ASSOC)) {
            if (!empty($uRow['phone'])) $lesseeContact['phone'] = (string) $uRow['phone'];
            if (!empty($uRow['email'])) $lesseeContact['email'] = (string) $uRow['email'];
        }
    } catch (\Throwable $e) {}
}

$e = static fn($v) => htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
$leaseRef     = 'LC-' . str_pad((string) $tenantId, 4, '0', STR_PAD_LEFT);
$srfRefLabel  = $srf ? ('SRF-' . str_pad((string) $srf['id'], 4, '0', STR_PAD_LEFT) . ' · ' . $leaseRef) : ('SRF · ' . $leaseRef);

$tenantName   = $srf ? (string) ($srf['tenant_representative'] ?: ($lease['tenant_full_name'] ?: $lease['tenant_name'])) : (string) ($lease['tenant_full_name'] ?: $lease['tenant_name']);
$businessName = $srf ? (string) ($srf['business_name'] ?? '') : (string) ($lease['business_name'] ?? '');
$propertyName = $srf ? (string) ($srf['property_name'] ?: ($lease['property_name'] ?? 'Commercial Property')) : (string) ($lease['property_name'] ?? 'Commercial Property');
$unit         = $srf ? (string) ($srf['unit_label'] ?? '') : (string) ($lease['unit_label'] ?? '');
$contactNum   = $srf ? (string) ($srf['contact_number'] ?? '') : $lesseeContact['phone'];
$emailAddr    = $srf ? (string) ($srf['email_address'] ?? '') : $lesseeContact['email'];
$lessorName   = (string) ($lease['lessor_name'] ?? 'Property Management');

$requestType   = $srf ? (string) ($srf['request_type'] ?? '') : '';
$dateSubmitted = $srf ? (string) ($srf['date_submitted'] ?? '') : date('Y-m-d');
$requestedDate = $srf ? (string) ($srf['requested_date'] ?? '') : '';
$timeDuration  = $srf ? (string) ($srf['time_duration'] ?? '') : '';
$personnelCnt  = ($srf && $srf['personnel_count'] !== null) ? (string) $srf['personnel_count'] : '';
$locationArea  = $srf ? (string) ($srf['location_area'] ?? '') : '';
$purposeDesc   = $srf ? (string) ($srf['purpose_description'] ?? '') : '';
$contractor    = $srf ? (string) ($srf['contractor_company'] ?? '') : '';
$visitors      = $srf ? (string) ($srf['visitors_instructions'] ?? '') : '';
$status        = $srf ? strtolower((string) ($srf['status'] ?? 'pending')) : '';
$remarks       = $srf ? (string) ($srf['lessor_remarks'] ?? '') : '';
$reviewedAt    = ($srf && !empty($srf['reviewed_at'])) ? date('M j, Y g:i A', strtotime((string) $srf['reviewed_at'])) : '';
$submittedFmt  = ($srf && !empty($srf['created_at'])) ? date('M j, Y g:i A', strtotime((string) $srf['created_at'])) : '';

$requestTypes = [
    'Security escort',
    'Temporary access assistance',
    'Construction / renovation activity',
    'After-hours access',
    'Delivery / equipment movement',
    'Other',
];
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Security Request Form - <?= $e($srfRefLabel) ?></title>
<style>
*{box-sizing:border-box}body{font:14px Arial,sans-serif;color:#171717;background:#f3f4f6;margin:0;padding:24px}.sheet{max-width:850px;margin:auto;background:#fff;padding:42px 48px;box-shadow:0 2px 14px #0001}.top{display:flex;justify-content:space-between;align-items:flex-start;border-bottom:3px solid #222;padding-bottom:16px}.muted{color:#555;font-size:12px}.ref{font-weight:bold;border:1px solid #555;padding:8px 12px;height:max-content;text-align:right}.status-tag{display:inline-block;margin-top:6px;padding:3px 8px;border-radius:4px;font-size:11px;font-weight:bold;text-transform:uppercase;letter-spacing:.4px}.status-approved{background:#dcfce7;color:#166534}.status-declined{background:#fee2e2;color:#991b1b}.status-pending{background:#fef3c7;color:#92400e}.intro{margin:22px 0}.section{font-weight:bold;text-transform:uppercase;font-size:12px;letter-spacing:.6px;border-bottom:1px solid #888;padding:8px 0;margin:22px 0 12px}.grid{display:grid;grid-template-columns:1fr 1fr;gap:14px 22px}.field label{display:block;font-size:11px;font-weight:bold;color:#444;margin-bottom:5px}.field input,.field textarea,.field select{width:100%;border:0;border-bottom:1px solid #777;padding:7px 2px;font:14px Arial;background:transparent;border-radius:0}.field textarea{border:1px solid #999;min-height:65px;padding:8px}.full{grid-column:1/-1}.sign{display:grid;grid-template-columns:1fr 1fr;gap:35px;margin-top:42px}.sig{border-top:1px solid #333;padding-top:8px;font-size:12px}.sig-meta{font-size:11.5px;color:#111;margin-top:4px;font-weight:600}.sig-sub{font-size:11px;color:#15803d;font-style:italic;margin-top:2px}.actions{max-width:850px;margin:0 auto 14px;display:flex;gap:8px;flex-wrap:wrap}.btn{padding:10px 16px;border:0;background:#222;color:white;border-radius:4px;text-decoration:none;cursor:pointer;font:inherit;font-size:13px}.btn.secondary{background:#666}
@media print{body{background:#fff;padding:0}.sheet{box-shadow:none;margin:0;max-width:none;padding:20mm}.actions{display:none}input,textarea,select{color:#000!important}}
@media(max-width:600px){body{padding:8px}.sheet{padding:22px 18px}.grid{grid-template-columns:1fr}.full{grid-column:auto}.top{gap:12px;flex-direction:column}}
</style></head><body>
<div class="actions">
  <button class="btn" onclick="window.print()">Print / Save as PDF</button>
  <?php if (!$wantBlank && $srf): ?>
    <a class="btn secondary" href="/srf.php?tenant_id=<?= (int) $tenantId ?>&amp;blank=1">Open Blank SRF</a>
  <?php endif; ?>
  <a class="btn secondary" href="/dashboard.php?page=contract&amp;tenant_id=<?= (int) $tenantId ?>">Back to Contract</a>
</div>
<main class="sheet">
<header class="top">
  <div>
    <h1 style="font-size:21px;margin:0 0 6px">SECURITY REQUEST FORM</h1>
    <div class="muted">Commercial Property / Tenant Security Services</div>
    <?php if ($status !== ''): ?>
      <span class="status-tag status-<?= $e($status) ?>">
        <?= $status === 'approved' ? 'Approved' : ($status === 'declined' ? 'Declined' : 'Pending Approval') ?>
      </span>
    <?php endif; ?>
  </div>
  <div class="ref"><?= $e($srfRefLabel) ?></div>
</header>
<p class="intro">Complete this form when requesting building security assistance, temporary access arrangements, security escort, or other security-related services. Submission is subject to property management and security office approval.</p>
<div class="section">A. Tenant and Premises Information</div>
<div class="grid">
  <div class="field"><label>Tenant / Authorized Representative</label><input value="<?= $e($tenantName) ?>"></div>
  <div class="field"><label>Business / Company Name</label><input value="<?= $e($businessName) ?>"></div>
  <div class="field"><label>Property / Building</label><input value="<?= $e($propertyName) ?>"></div>
  <div class="field"><label>Unit / Suite</label><input value="<?= $e($unit) ?>"></div>
  <div class="field"><label>Contact Number</label><input value="<?= $e($contactNum) ?>"></div>
  <div class="field"><label>Email Address</label><input type="email" value="<?= $e($emailAddr) ?>"></div>
</div>
<div class="section">B. Request Details</div>
<div class="grid">
  <div class="field">
    <label>Type of Request</label>
    <select>
      <option value="">Select request type</option>
      <?php foreach ($requestTypes as $opt): ?>
        <option value="<?= $e($opt) ?>" <?= $requestType === $opt ? 'selected' : '' ?>><?= $e($opt) ?></option>
      <?php endforeach; ?>
    </select>
  </div>
  <div class="field"><label>Date Submitted</label><input type="date" value="<?= $e($dateSubmitted) ?>"></div>
  <div class="field"><label>Requested Date</label><input type="date" value="<?= $e($requestedDate) ?>"></div>
  <div class="field"><label>Time / Duration Required</label><input placeholder="e.g. 8:00 AM–5:00 PM" value="<?= $e($timeDuration) ?>"></div>
  <div class="field"><label>Number of Security Personnel (if applicable)</label><input type="number" min="0" value="<?= $e($personnelCnt) ?>"></div>
  <div class="field"><label>Location / Area Involved</label><input value="<?= $e($locationArea) ?>"></div>
  <div class="field full"><label>Purpose and Description of Request</label><textarea><?= $e($purposeDesc) ?></textarea></div>
  <div class="field full"><label>Contractor / Third-Party Company (if applicable)</label><input value="<?= $e($contractor) ?>"></div>
  <div class="field full"><label>Names of Personnel / Visitors and Other Instructions</label><textarea><?= $e($visitors) ?></textarea></div>
</div>
<div class="section">C. Acknowledgment and Approval</div>
<p class="muted">The requesting tenant confirms that the information supplied is accurate and agrees to comply with building rules, security procedures, and any applicable service charges communicated by property management. Approval is not effective until confirmed by the authorized property management / security representative.</p>
<div class="sign">
  <div class="sig">
    Tenant / Authorized Representative Signature &amp; Date
    <?php if ($srf): ?>
      <div class="sig-meta"><?= $e($tenantName) ?></div>
      <div class="sig-sub">Digitally submitted via Pwestora · <?= $e($submittedFmt) ?></div>
    <?php endif; ?>
  </div>
  <div class="sig">
    Property Management Approval &amp; Date
    <?php if ($srf && $status === 'approved'): ?>
      <div class="sig-meta"><?= $e($lessorName) ?></div>
      <div class="sig-sub">Digitally approved via Pwestora<?= $reviewedAt ? ' · ' . $e($reviewedAt) : '' ?></div>
    <?php elseif ($srf && $status === 'declined'): ?>
      <div class="sig-meta"><?= $e($lessorName) ?></div>
      <div style="font-size:11px;color:#b91c1c;font-style:italic;margin-top:2px;">Declined via Pwestora<?= $reviewedAt ? ' · ' . $e($reviewedAt) : '' ?></div>
    <?php endif; ?>
  </div>
  <div class="sig">Security Office Acknowledgment &amp; Date</div>
  <div class="sig">
    Reference / Remarks
    <?php if ($remarks !== ''): ?>
      <div class="sig-meta" style="font-weight:400;"><?= nl2br($e($remarks)) ?></div>
    <?php endif; ?>
  </div>
</div>
<p class="muted" style="margin-top:30px">Related lease reference: <?= $e($leaseRef) ?> · This Security Request Form is a separate document and does not amend the Lease Agreement.</p>
</main></body></html>
