<?php
/**
 * GET /api/contract_view.php?tenant_id=5   (tenant_id optional — newest lease if omitted)
 * Header: Authorization: Bearer <token>
 *
 * Response: { "ok": true, "has_lease": true, "contract": {
 *   tenant_id, tenant_name, lessor_name, property_name, property_address, property_type,
 *   rent, term_months, since,
 *   clauses: [ { label, text, key, origin }, ... ],      ← origin: template | edited | custom
 *
 *   // added for negotiated contracts (old app versions can ignore these):
 *   is_custom (bool), status ("standard" | "finalized" | "accepted"), version,
 *   can_accept (bool), start_date, end_date, security_deposit, advance_rent, due_day,
 *   special_provisions, template_name, finalized_at, accepted_at,
 *   revision_pending (bool — lessor is preparing a new version; this is the previous one),
 *   rent_legal_basis, legal_references: [ { law, use } ], fingerprint
 * } }
 *
 * The tenant never sees a lessor's draft: while a contract is being drafted or revised,
 * this returns the last finalized version, or the standard contract if there is none yet.
 * Returns has_lease:false if the tenant doesn't have an active lease yet.
 */
require __DIR__ . '/../app/init_api.php';

use Api\Http\Request;
use Api\Repositories\TenantRepository;
use App\Models\TenantModel;
use App\Services\ContractService;

Request::requireMethod('GET');

$lessee   = require_lessee_auth($pdo);
$tenantId = Request::positiveInt($_GET['tenant_id'] ?? 0);

$found = (new TenantRepository($pdo))->contractForLessee((int) $lessee['id'], $tenantId);
$lease = $found ? (new TenantModel($pdo))->leaseDocument((int) $found['tenant_id']) : null;

if (!$lease) {
    json_ok(['has_lease' => false]);
}

$c = ContractService::effective($pdo, $lease, true);

$clauses = [];
foreach ($c['clauses'] as $item) {
    $clauses[] = [
        'label'  => $item['label'],
        'text'   => $item['text'],
        'key'    => $item['key'],
        'origin' => ContractService::origin($item),
        'legal_basis' => $item['ref'] ?? '',
    ];
}

$leaseStatus = strtolower((string) ($lease['status'] ?? ''));
$isPendingOnboarding = in_array($leaseStatus, ['pending', 'approved', 'draft', 'pending_approval'], true);
$contractVersion = (int) ($c['version'] ?? 1);
$isNewRevision = $contractVersion > 1;

// Only allow accept/reject if custom contract is finalized AND
// either it's a genuine new revision proposed by lessor (version > 1)
// OR it's a pending lease undergoing initial onboarding agreement.
$canAcceptReject = ($c['source'] === 'custom' &&
    $c['status'] === ContractService::STATUS_FINALIZED &&
    ($isNewRevision || $isPendingOnboarding));

// If the lease is already active/established and contract was finalized at version 1 (or baseline),
// auto-heal the status to 'accepted' so the active lease reflects agreement.
if ($c['source'] === 'custom' && $c['status'] === ContractService::STATUS_FINALIZED && !$isNewRevision && !$isPendingOnboarding) {
    try {
        $contracts = new \App\Models\LeaseContractModel($pdo);
        $contracts->accept((int) $lease['id'], $contractVersion);
        $c['status'] = 'accepted';
        $c['accepted_at'] = date('Y-m-d H:i:s');
    } catch (\Throwable $e) {}
}

// Load Mutual NDA metadata from linked application (if present) and tenants.signed_nda_path
$ndaPayload = [
    'agreed'                 => false,
    'agreed_at'              => null,
    'lessor_agreed'          => false,
    'lessor_agreed_at'       => null,
    'lessor_address'         => $lease['property_address'] ?? '',
    'lessee_address'         => '',
    'place_of_signing'       => '',
    'post_lease_term'        => 'three (3) years',
    'signed_nda_url'         => null,
    'signed_nda_uploaded_at' => null,
];
$linkedAppId = (int) ($lease['application_id'] ?? 0);
if ($linkedAppId > 0) {
    try {
        $st = $pdo->prepare('SELECT checklist_negotiation FROM applications WHERE id = ?');
        $st->execute([$linkedAppId]);
        $rawNeg = $st->fetchColumn();
        $decNeg = is_string($rawNeg) ? json_decode($rawNeg, true) : null;
        if (is_array($decNeg) && isset($decNeg['_nda']) && is_array($decNeg['_nda'])) {
            $m = $decNeg['_nda'];
            $ndaPayload['agreed']           = !empty($m['agreed']);
            $ndaPayload['agreed_at']        = $m['agreed_at'] ?? null;
            $ndaPayload['lessor_agreed']    = !empty($m['lessor_agreed']);
            $ndaPayload['lessor_agreed_at'] = $m['lessor_agreed_at'] ?? null;
            $ndaPayload['lessee_address']   = (string) ($m['lessee_address'] ?? '');
            $ndaPayload['place_of_signing'] = (string) ($m['place_of_signing'] ?? '');
            $ndaPayload['post_lease_term']  = (string) ($m['post_lease_term'] ?? 'three (3) years');
            if (!empty($m['lessor_address'])) {
                $ndaPayload['lessor_address'] = (string) $m['lessor_address'];
            }
            if (!empty($m['signed_file_path'])) {
                $ndaPayload['signed_nda_url'] = \Api\Support\AppConfig::publicUrl((string) $m['signed_file_path']);
            }
            if (!empty($m['signed_uploaded_at']) || !empty($m['signed_file_uploaded_at'])) {
                $ndaPayload['signed_nda_uploaded_at'] = (string) ($m['signed_uploaded_at'] ?? $m['signed_file_uploaded_at']);
            }
        }
    } catch (\Throwable $e) {}
}

// Primary source: tenants.signed_nda_path (mirrors tenants.notarized_contract_path)
if (!empty($lease['signed_nda_path'])) {
    $ndaPayload['signed_nda_url'] = \Api\Support\AppConfig::publicUrl((string) $lease['signed_nda_path']);
    $ndaPayload['lessor_agreed']  = true;
}

json_ok([
    'has_lease' => true,
    'contract'  => [
        'tenant_id'          => (int) $lease['id'],
        'tenant_name'        => $lessee['full_name'],
        'business_name'      => $lease['business_name'] ?? '',
        'unit_label'         => $lease['unit_label'] ?? '',
        'lessor_name'        => $lease['lessor_name'],
        'property_name'      => $lease['property_name'],
        'property_address'   => $lease['property_address'],
        'property_type'      => $lease['property_type'],
        'nda'                => $ndaPayload,
        'rent'               => $c['monthly_rent'],
        'term_months'        => $c['term_months'],
        'since'              => $lease['created_at'],
        'clauses'            => $clauses,

        'is_custom'          => $c['source'] !== 'standard',
        'status'             => $c['status'],
        'version'            => $c['version'],
        'can_accept'         => $canAcceptReject,
        'can_reject'         => $canAcceptReject,
        'start_date'         => $c['start_date'],
        'end_date'           => ContractService::computedEndDate($c['start_date'], $c['term_months'], $c['end_date']),
        'security_deposit'   => $c['security_deposit'],
        'advance_rent'       => $c['advance_rent'],
        'due_day'            => $c['due_day'],
        'special_provisions' => $c['special_provisions'],
        'template_name'      => $c['template_name'],
        'finalized_at'       => $c['finalized_at'],
        'accepted_at'        => $c['accepted_at'],
        'rejected_at'        => $c['rejected_at'] ?? null,
        'rejection_reason'   => $c['rejection_reason'] ?? '',
        'revision_pending'   => $c['source'] === 'archived',
        'rent_legal_basis'   => ContractService::RENT_REFERENCE,
        'legal_references'   => ContractService::legalReferences(),
        'fingerprint'        => ContractService::documentFingerprint((int) $lease['id'], $c),
        'is_notarized'       => !empty($lease['notarized_contract_path']) || !empty($lease['is_notarized']),
        'notarized_contract_url' => !empty($lease['notarized_contract_path'])
            ? \Api\Support\AppConfig::publicUrl((string) $lease['notarized_contract_path'])
            : null,
        'has_signed_nda'     => !empty($ndaPayload['signed_nda_url']),
        'signed_nda_url'     => $ndaPayload['signed_nda_url'],
    ],
]);
