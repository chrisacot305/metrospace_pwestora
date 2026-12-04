<?php
/**
 * Standalone printable lease attachment. Access is restricted to the lease's lessor or lessee.
 * These forms are independent documents, not clauses inserted into the lease agreement.
 */
require __DIR__ . '/app/init.php';

use App\Core\Auth;
use App\Models\TenantModel;

Auth::requireLogin();
$user = Auth::user();
$tenantId = filter_input(INPUT_GET, 'tenant_id', FILTER_VALIDATE_INT) ?: 0;
$lease = (new TenantModel($pdo))->leaseDocument($tenantId);
if (!$lease) {
    http_response_code(404);
    exit('Lease not found.');
}
$isOwner = ($user['role'] === 'lessor' && (int)$lease['lessor_id'] === (int)$user['id']);
$isTenant = ($user['role'] === 'lessee' && (int)($lease['lessee_id'] ?? 0) === (int)$user['id']);
if (!$isOwner && !$isTenant) {
    http_response_code(403);
    exit('You do not have access to this document.');
}
$e = static fn($v) => htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8');
$tenantName = (string)($lease['tenant_full_name'] ?: $lease['tenant_name']);
$propertyName = (string)($lease['property_name'] ?? 'Commercial Property');
$businessName = (string)($lease['business_name'] ?? '');
$unit = (string)($lease['unit_label'] ?? '');
$lessorName = (string)($lease['lessor_name'] ?? '');
$leaseRef = 'LC-' . str_pad((string)$tenantId, 4, '0', STR_PAD_LEFT);

// Auto-fill Mutual NDA fields from the linked application's checklist_negotiation['_nda']
$ndaData = [];
$linkedAppId = (int) ($lease['application_id'] ?? 0);
if ($linkedAppId > 0) {
    try {
        $st = $pdo->prepare('SELECT checklist_negotiation FROM applications WHERE id = ?');
        $st->execute([$linkedAppId]);
        $rawNeg = $st->fetchColumn();
        $decNeg = is_string($rawNeg) ? json_decode($rawNeg, true) : null;
        if (is_array($decNeg) && isset($decNeg['_nda']) && is_array($decNeg['_nda'])) {
            $ndaData = $decNeg['_nda'];
        }
    } catch (\Throwable $e) {}
}
$ndaDateRaw = $ndaData['lessor_agreed_at'] ?? $ndaData['agreed_at'] ?? ($lease['created_at'] ?? date('Y-m-d'));
$ndaDateStr = $ndaDateRaw ? date('F j, Y', strtotime((string) $ndaDateRaw)) : '';
$lessorAddress = (string) ($ndaData['lessor_address'] ?? $lease['property_address'] ?? '');
$lesseeAddress = (string) ($ndaData['lessee_address'] ?? '');
$postLeaseTerm = (string) ($ndaData['post_lease_term'] ?? 'three (3) years');
$placeOfSigning = (string) ($ndaData['place_of_signing'] ?? '');
$lessorAgreedAt = !empty($ndaData['lessor_agreed']) && !empty($ndaData['lessor_agreed_at'])
    ? date('F j, Y g:i A', strtotime((string) $ndaData['lessor_agreed_at'])) : '';
$lesseeAgreedAt = !empty($ndaData['agreed']) && !empty($ndaData['agreed_at'])
    ? date('F j, Y g:i A', strtotime((string) $ndaData['agreed_at'])) : '';
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Non-Disclosure Agreement - <?= $e($leaseRef) ?></title>
<style>
*{box-sizing:border-box}body{font:14px/1.55 Georgia,"Times New Roman",serif;color:#171717;background:#f3f4f6;margin:0;padding:24px}.sheet{max-width:850px;margin:auto;background:#fff;padding:48px 58px;box-shadow:0 2px 14px #0001}.actions{max-width:850px;margin:0 auto 14px;display:flex;gap:8px;font-family:Arial,sans-serif}.btn{padding:10px 16px;border:0;background:#222;color:white;border-radius:4px;text-decoration:none;cursor:pointer;font:13px Arial}.btn.secondary{background:#666}h1{text-align:center;font-size:21px;letter-spacing:1px;margin:10px 0 4px}h2{font-size:14px;margin:22px 0 6px}p{margin:9px 0;text-align:justify}.meta{font:12px Arial,sans-serif;text-align:center;color:#555;border-bottom:2px solid #222;padding-bottom:18px}.fill{display:inline-block;min-width:150px;border-bottom:1px solid #555;padding:0 4px}.wide{min-width:240px}.signatures{display:grid;grid-template-columns:1fr 1fr;gap:44px;margin-top:55px}.sig{border-top:1px solid #222;padding-top:7px;font-size:12px}.inputline{border:0;border-bottom:1px solid #555;font:inherit;min-width:150px}.ack{margin-top:35px}.note{font:11px Arial,sans-serif;color:#555;margin-top:30px}
@media print{body{background:#fff;padding:0}.sheet{box-shadow:none;margin:0;max-width:none;padding:20mm}.actions{display:none}}
@media(max-width:600px){body{padding:8px}.sheet{padding:24px 20px}.signatures{grid-template-columns:1fr}}
</style></head><body>
<div class="actions"><button class="btn" onclick="window.print()">Print / Save as PDF</button><a class="btn secondary" href="/dashboard.php?page=contract_templates&amp;tenant=<?= (int)$tenantId ?>">Back to Contract</a></div>
<main class="sheet">
<div class="meta">PWESTORA · COMMERCIAL LEASING DOCUMENT<br>LEASE REFERENCE: <?= $e($leaseRef) ?></div>
<h1>NON-DISCLOSURE AGREEMENT</h1><p style="text-align:center;font-size:12px">Independent Confidentiality Agreement</p>
<p>This Non-Disclosure Agreement ("Agreement") is entered into on <input class="inputline" aria-label="Date" placeholder="Date" value="<?= $e($ndaDateStr) ?>"> by and between:</p>
<p><strong>DISCLOSING / RECEIVING PARTY 1 (LESSOR):</strong> <?= $e($lessorName ?: '________________________________') ?>, with address at <input class="inputline wide" placeholder="Address" value="<?= $e($lessorAddress) ?>">; and</p>
<p><strong>DISCLOSING / RECEIVING PARTY 2 (LESSEE):</strong> <?= $e($tenantName) ?><?= $businessName ? ' / ' . $e($businessName) : '' ?>, with address at <input class="inputline wide" placeholder="Address" value="<?= $e($lesseeAddress) ?>">.</p>
<p>Each may be referred to as a "Party" and collectively as the "Parties". Depending on the information disclosed, either Party may be a Disclosing Party or a Receiving Party.</p>
<h2>1. PURPOSE</h2><p>The Parties may exchange confidential information in connection with the evaluation, negotiation, execution, administration, and performance of the commercial lease covering <strong><?= $e($propertyName) ?></strong><?= $unit ? ', Unit ' . $e($unit) : '' ?> (the "Permitted Purpose"). The Parties agree to protect such information under this Agreement.</p>
<h2>2. CONFIDENTIAL INFORMATION</h2><p>"Confidential Information" means non-public business, financial, operational, technical, security, access-control, tenant, customer, supplier, pricing, lease, and personal information disclosed in any form and identified as confidential or which reasonably should be understood to be confidential in the circumstances. It includes copies, notes, summaries, credentials, access details, and information derived from such material.</p>
<h2>3. OBLIGATIONS OF THE RECEIVING PARTY</h2><p>The Receiving Party shall: (a) use Confidential Information only for the Permitted Purpose; (b) protect it using at least reasonable care; (c) disclose it only to its employees, professional advisers, contractors, or representatives who need to know it for the Permitted Purpose and are bound by confidentiality obligations; (d) remain responsible for their compliance; and (e) not copy, publish, sell, misuse, or otherwise disclose it except as permitted by this Agreement.</p>
<h2>4. EXCLUSIONS</h2><p>Confidential Information does not include information the Receiving Party can demonstrate: (a) is or becomes public through no breach of this Agreement; (b) was lawfully known without a confidentiality duty before disclosure; (c) is received lawfully from a third party without a confidentiality restriction; or (d) is independently developed without use of the Confidential Information.</p>
<h2>5. LEGALLY REQUIRED DISCLOSURE</h2><p>If disclosure is required by law, regulation, court order, or competent government authority, the Receiving Party may disclose only the portion legally required and, where legally permitted, shall give the Disclosing Party reasonable prior notice and cooperate with efforts to seek confidential treatment.</p>
<h2>6. RETURN OR DESTRUCTION</h2><p>Upon written request or when the Permitted Purpose ends, the Receiving Party shall return or securely destroy Confidential Information within a reasonable period, except for copies required to be retained by law or maintained in routine backups, which remain subject to this Agreement.</p>
<h2>7. PERSONAL INFORMATION</h2><p>Where Confidential Information includes personal information, each Party shall handle it in accordance with applicable Philippine data-protection laws, including Republic Act No. 10173 (Data Privacy Act of 2012), its implementing rules, and applicable National Privacy Commission issuances. This Agreement does not replace any separate privacy notice, consent, or data-processing agreement that may be required.</p>
<h2>8. TERM</h2><p>This Agreement takes effect on the date signed by both Parties. The confidentiality obligations continue during the lease relationship and for <input class="inputline" placeholder="e.g. three (3) years" value="<?= $e($postLeaseTerm) ?>"> after its termination or expiration. Information qualifying as a trade secret shall remain protected for as long as it retains that status under applicable law.</p>
<h2>9. NO TRANSFER OF RIGHTS</h2><p>All Confidential Information remains the property of the Disclosing Party. No license or other intellectual-property right is granted except the limited right to use the information for the Permitted Purpose.</p>
<h2>10. REMEDIES AND LIABILITY</h2><p>The Parties acknowledge that unauthorized disclosure may cause harm. The affected Party may pursue remedies available under applicable law, subject to proof and the requirements imposed by law. Nothing in this Agreement excludes liability that cannot lawfully be excluded.</p>
<h2>11. GOVERNING LAW AND DISPUTES</h2><p>This Agreement shall be governed by the laws of the Republic of the Philippines. The Parties shall first attempt in good faith to resolve disputes through discussion. If unresolved, disputes shall be brought before the courts of competent jurisdiction, subject to applicable venue rules and mandatory law.</p>
<h2>12. GENERAL PROVISIONS</h2><p>This Agreement is the entire agreement between the Parties concerning confidentiality for the Permitted Purpose and may be amended only in a written instrument signed by both Parties. If any provision is held invalid, the remaining provisions shall continue in effect. This Agreement is separate from, and does not by itself amend, replace, or become a clause of, the Lease Agreement identified above.</p>
<div class="ack"><p><strong>IN WITNESS WHEREOF</strong>, the Parties have signed this Agreement on the date and at the place indicated below.</p><p>Place of signing: <input class="inputline wide" placeholder="City / Municipality, Province" value="<?= $e($placeOfSigning) ?>"></p></div>
<div class="signatures"><div class="sig"><strong>LESSOR</strong><br><br>Signature: __________________________<br>Name: <?= $e($lessorName) ?><br>Date: <?= $e($lessorAgreedAt ?: '______________________________') ?><?= $lessorAgreedAt ? '<br><em>Digitally agreed via Pwestora</em>' : '' ?></div><div class="sig"><strong>LESSEE</strong><br><br>Signature: __________________________<br>Name: <?= $e($tenantName) ?><br>Date: <?= $e($lesseeAgreedAt ?: '______________________________') ?><?= $lesseeAgreedAt ? '<br><em>Digitally agreed via Pwestora</em>' : '' ?></div><div class="sig">Witness 1 Signature / Printed Name</div><div class="sig">Witness 2 Signature / Printed Name</div></div>
<h2 style="margin-top:42px">ACKNOWLEDGMENT (FOR NOTARIZATION, IF REQUIRED)</h2>
<p>REPUBLIC OF THE PHILIPPINES )<br>__________________________ ) S.S.</p>
<p>BEFORE ME, a Notary Public for and in ______________________, this ____ day of __________, 20____, personally appeared the persons identified above, who proved their identities through competent evidence of identity and acknowledged that they executed this Agreement as their free and voluntary act and deed.</p>
<div style="display:flex; justify-content:space-between; align-items:flex-end; gap:24px; margin-top:28px; flex-wrap:wrap;">
  <div style="font-size:13px; line-height:1.7;">
    Doc. No. ______;<br>
    Page No. ______;<br>
    Book No. ______;<br>
    Series of 20____.
  </div>
  <div style="min-width:250px; border-top:1px solid #222; padding-top:7px; font-size:12px; text-align:center;">
    <strong>NOTARY PUBLIC</strong><br>
    Commission No. ______________________<br>
    Roll No. _________ · IBP No. _________<br>
    PTR No. _________ · MCLE Compliance _________
  </div>
</div>
<p class="note">LEGAL REVIEW REQUIRED: This is a general working template, not legal advice. Have Philippine counsel review the parties, scope, duration, remedies, and execution requirements before signing or notarization.</p>
</main></body></html>
