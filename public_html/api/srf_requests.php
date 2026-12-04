<?php
/**
 * GET  /api/srf_requests.php?tenant_id=5   (list tenant's SRFs + pre-filled Section A defaults)
 * POST /api/srf_requests.php               (create a new SRF, or edit a Pending SRF when srf_id is provided)
 * Header: Authorization: Bearer <token>
 */
require __DIR__ . '/../app/init_api.php';

use Api\Http\Request;
use Api\Repositories\MessageRepository;
use Api\Repositories\TenantRepository;
use Api\Support\AppConfig;
use App\Models\NotifyModel;
use App\Models\TenantModel;

const SRF_REQUEST_TYPES = [
    'Security escort',
    'Temporary access assistance',
    'Construction / renovation activity',
    'After-hours access',
    'Delivery / equipment movement',
    'Other',
];

$lessee   = require_lessee_auth($pdo);
$lesseeId = (int) $lessee['id'];

// Ensure security_requests table exists (auto-heals before SQL migration is manually run)
try {
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS `security_requests` (
          `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
          `tenant_id` INT NOT NULL,
          `lessor_id` INT NOT NULL,
          `lessee_id` INT NULL,
          `tenant_representative` VARCHAR(255) NOT NULL DEFAULT '',
          `business_name` VARCHAR(255) NOT NULL DEFAULT '',
          `property_name` VARCHAR(255) NOT NULL DEFAULT '',
          `unit_label` VARCHAR(100) NOT NULL DEFAULT '',
          `contact_number` VARCHAR(60) NOT NULL DEFAULT '',
          `email_address` VARCHAR(180) NOT NULL DEFAULT '',
          `request_type` VARCHAR(120) NOT NULL,
          `date_submitted` DATE NOT NULL,
          `requested_date` DATE NOT NULL,
          `time_duration` VARCHAR(120) NOT NULL DEFAULT '',
          `personnel_count` INT NULL,
          `location_area` VARCHAR(255) NOT NULL DEFAULT '',
          `purpose_description` TEXT NOT NULL,
          `contractor_company` VARCHAR(255) NOT NULL DEFAULT '',
          `visitors_instructions` TEXT NULL,
          `acknowledged` TINYINT(1) NOT NULL DEFAULT 1,
          `status` VARCHAR(32) NOT NULL DEFAULT 'pending',
          `lessor_remarks` TEXT NULL,
          `reviewed_at` DATETIME NULL,
          `signed_srf_path` VARCHAR(255) NULL,
          `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
          `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          PRIMARY KEY (`id`),
          KEY `idx_srf_tenant` (`tenant_id`),
          KEY `idx_srf_lessor_status` (`lessor_id`, `status`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
} catch (\Throwable $e) {
    error_log('security_requests auto-create failed: ' . $e->getMessage());
}

$formatRow = static function (array $r): array {
    $status = strtolower((string) ($r['status'] ?? 'pending'));
    $signedPath = trim((string) ($r['signed_srf_path'] ?? ''));
    return [
        'id'                    => (int) $r['id'],
        'tenant_id'             => (int) $r['tenant_id'],
        'srf_ref'               => 'SRF-' . str_pad((string) $r['id'], 4, '0', STR_PAD_LEFT),
        'lease_ref'             => 'LC-' . str_pad((string) $r['tenant_id'], 4, '0', STR_PAD_LEFT),
        'tenant_representative' => (string) ($r['tenant_representative'] ?? ''),
        'business_name'         => (string) ($r['business_name'] ?? ''),
        'property_name'         => (string) ($r['property_name'] ?? ''),
        'unit_label'            => (string) ($r['unit_label'] ?? ''),
        'contact_number'        => (string) ($r['contact_number'] ?? ''),
        'email_address'         => (string) ($r['email_address'] ?? ''),
        'request_type'          => (string) ($r['request_type'] ?? ''),
        'date_submitted'        => (string) ($r['date_submitted'] ?? ''),
        'requested_date'        => (string) ($r['requested_date'] ?? ''),
        'time_duration'         => (string) ($r['time_duration'] ?? ''),
        'personnel_count'       => $r['personnel_count'] !== null ? (int) $r['personnel_count'] : null,
        'location_area'         => (string) ($r['location_area'] ?? ''),
        'purpose_description'   => (string) ($r['purpose_description'] ?? ''),
        'contractor_company'    => (string) ($r['contractor_company'] ?? ''),
        'visitors_instructions' => (string) ($r['visitors_instructions'] ?? ''),
        'acknowledged'          => !empty($r['acknowledged']),
        'status'                => $status,
        'can_edit'              => $status === 'pending',
        'lessor_remarks'        => (string) ($r['lessor_remarks'] ?? ''),
        'reviewed_at'           => $r['reviewed_at'] ?? null,
        'has_signed_srf'        => $signedPath !== '',
        'signed_srf_url'        => $signedPath !== '' ? AppConfig::publicUrl($signedPath) : null,
        'created_at'            => (string) ($r['created_at'] ?? ''),
        'updated_at'            => (string) ($r['updated_at'] ?? ''),
    ];
};

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
$input  = $method === 'POST' ? Request::json() : [];
$requestedTenantId = Request::positiveInt($method === 'POST' ? ($input['tenant_id'] ?? 0) : ($_GET['tenant_id'] ?? 0));

$found = (new TenantRepository($pdo))->contractForLessee($lesseeId, $requestedTenantId);
$lease = $found ? (new TenantModel($pdo))->leaseDocument((int) $found['tenant_id']) : null;

if (!$lease) {
    json_ok(['has_lease' => false, 'requests' => []]);
}

$tenantId = (int) $lease['id'];
$lessorId = (int) $lease['lessor_id'];
$leaseRef = 'LC-' . str_pad((string) $tenantId, 4, '0', STR_PAD_LEFT);

$defaults = [
    'tenant_id'             => $tenantId,
    'lease_ref'             => $leaseRef,
    'tenant_representative' => (string) ($lease['tenant_full_name'] ?: $lease['tenant_name'] ?: ($lessee['full_name'] ?? '')),
    'business_name'         => (string) ($lease['business_name'] ?? $lease['app_business_name'] ?? ''),
    'property_name'         => (string) ($lease['property_name'] ?? 'Commercial Property'),
    'unit_label'            => (string) ($lease['unit_label'] ?? ''),
    'lessor_name'           => (string) ($lease['lessor_name'] ?? 'Property Management'),
    'contact_number'        => (string) ($lessee['phone'] ?? $lease['offline_phone'] ?? ''),
    'email_address'         => (string) ($lessee['email'] ?? $lease['offline_email'] ?? ''),
];

if ($method === 'GET') {
    $st = $pdo->prepare('SELECT * FROM security_requests WHERE tenant_id = ? ORDER BY created_at DESC, id DESC');
    $st->execute([$tenantId]);
    $rows = $st->fetchAll(PDO::FETCH_ASSOC) ?: [];
    json_ok([
        'has_lease'      => true,
        'lease_defaults' => $defaults,
        'request_types'  => SRF_REQUEST_TYPES,
        'requests'       => array_map($formatRow, $rows),
    ]);
}

if ($method !== 'POST') {
    json_error('Method not allowed.', 405);
}

$srfId        = (int) ($input['srf_id'] ?? 0);
$tenantRep    = trim((string) ($input['tenant_representative'] ?? $defaults['tenant_representative']));
$businessName = trim((string) ($input['business_name'] ?? $defaults['business_name']));
$propertyName = trim((string) ($input['property_name'] ?? $defaults['property_name']));
$unitLabel    = trim((string) ($input['unit_label'] ?? $defaults['unit_label']));
$contactNum   = trim((string) ($input['contact_number'] ?? ''));
$emailAddr    = trim((string) ($input['email_address'] ?? ''));
$requestType  = trim((string) ($input['request_type'] ?? ''));
$dateSubmitted = trim((string) ($input['date_submitted'] ?? date('Y-m-d')));
$requestedDate = trim((string) ($input['requested_date'] ?? ''));
$timeDuration = trim((string) ($input['time_duration'] ?? ''));
$rawPersonnel = $input['personnel_count'] ?? null;
$personnelCount = ($rawPersonnel !== null && $rawPersonnel !== '') ? max(0, (int) $rawPersonnel) : null;
$locationArea = trim((string) ($input['location_area'] ?? ''));
$purposeDesc  = trim((string) ($input['purpose_description'] ?? ''));
$contractor   = trim((string) ($input['contractor_company'] ?? ''));
$visitors     = trim((string) ($input['visitors_instructions'] ?? ''));
$acknowledged = !empty($input['acknowledged']);

if ($tenantRep === '') {
    $tenantRep = $defaults['tenant_representative'];
}
if ($propertyName === '') {
    $propertyName = $defaults['property_name'];
}
if (!in_array($requestType, SRF_REQUEST_TYPES, true)) {
    json_error('Please select a valid Type of Request.');
}
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $requestedDate)) {
    json_error('Please select a valid Requested Date.');
}
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $dateSubmitted)) {
    $dateSubmitted = date('Y-m-d');
}
if ($purposeDesc === '') {
    json_error('Please enter the Purpose and Description of Request.');
}
if (!$acknowledged) {
    json_error('Please confirm the acknowledgment statement before submitting.');
}

$isEdit = false;
if ($srfId > 0) {
    $st = $pdo->prepare('SELECT * FROM security_requests WHERE id = ? AND tenant_id = ?');
    $st->execute([$srfId, $tenantId]);
    $existing = $st->fetch(PDO::FETCH_ASSOC);
    if (!$existing) {
        json_error('Security request not found.', 404);
    }
    if (strtolower((string) ($existing['status'] ?? '')) !== 'pending') {
        json_error('This Security Request has already been reviewed and is locked. Please tap "Request a New SRF" instead.', 400);
    }

    $upd = $pdo->prepare("
        UPDATE security_requests
        SET tenant_representative = ?, business_name = ?, property_name = ?, unit_label = ?,
            contact_number = ?, email_address = ?, request_type = ?, requested_date = ?,
            time_duration = ?, personnel_count = ?, location_area = ?, purpose_description = ?,
            contractor_company = ?, visitors_instructions = ?, acknowledged = 1
        WHERE id = ? AND tenant_id = ? AND status = 'pending'
    ");
    $upd->execute([
        $tenantRep, $businessName, $propertyName, $unitLabel,
        $contactNum, $emailAddr, $requestType, $requestedDate,
        $timeDuration, $personnelCount, $locationArea, $purposeDesc,
        $contractor, $visitors, $srfId, $tenantId,
    ]);
    $isEdit = true;
} else {
    $ins = $pdo->prepare("
        INSERT INTO security_requests (
            tenant_id, lessor_id, lessee_id,
            tenant_representative, business_name, property_name, unit_label,
            contact_number, email_address,
            request_type, date_submitted, requested_date, time_duration,
            personnel_count, location_area, purpose_description,
            contractor_company, visitors_instructions, acknowledged, status
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 'pending')
    ");
    $ins->execute([
        $tenantId, $lessorId, $lesseeId,
        $tenantRep, $businessName, $propertyName, $unitLabel,
        $contactNum, $emailAddr,
        $requestType, $dateSubmitted, $requestedDate, $timeDuration,
        $personnelCount, $locationArea, $purposeDesc,
        $contractor, $visitors,
    ]);
    $srfId = (int) $pdo->lastInsertId();
}

$srfRef = 'SRF-' . str_pad((string) $srfId, 4, '0', STR_PAD_LEFT);
$dateFmt = date('M j, Y', strtotime($requestedDate));
$nowFmt  = date('M j, Y \a\t g:i A');
$verb    = $isEdit ? 'updated a pending' : 'submitted a new';
$title   = $isEdit ? 'Security Request Updated' : 'New Security Request Form';

// Notify lessor in chat thread + notification bell
if ($lessorId > 0) {
    $chatNotice = ($isEdit ? "SECURITY REQUEST UPDATED ({$srfRef})\n\n" : "SECURITY REQUEST FORM SUBMITTED ({$srfRef})\n\n")
        . "{$tenantRep} {$verb} Security Request for {$propertyName}"
        . ($unitLabel !== '' ? " (Unit {$unitLabel})" : '') . " on {$nowFmt}.\n"
        . "• Type: {$requestType}\n"
        . "• Requested Date: {$dateFmt}" . ($timeDuration !== '' ? " ({$timeDuration})" : '') . "\n"
        . ($locationArea !== '' ? "• Location: {$locationArea}\n" : '')
        . "• Purpose: {$purposeDesc}\n\n"
        . "Status: Pending Property Management Approval. Please review in the Tenants or Contract panel.";

    try {
        $msgRepo = new MessageRepository($pdo);
        $threadId = $msgRepo->findOrCreateThread($lessorId, $tenantId);
        $msgRepo->upsertNotice($threadId, 'tenant', 'Security Request Notice', $chatNotice, "%({$srfRef})%");
    } catch (\Throwable $e) {
        error_log('SRF chat notice failed: ' . $e->getMessage());
    }

    try {
        $notify = new NotifyModel($pdo);
        $nid = $notify->logNotification(
            $lesseeId,
            'lessor',
            $title,
            "{$tenantRep} {$verb} SRF ({$requestType}) for {$dateFmt} at {$propertyName}."
        );
        $notify->addRecipients($nid, [$lessorId]);
    } catch (\Throwable $e) {
        error_log('SRF bell notify failed: ' . $e->getMessage());
    }
}

try {
    audit_log($pdo, $lesseeId, $isEdit ? "Updated pending SRF {$srfRef}" : "Submitted SRF {$srfRef}", $requestType);
} catch (\Throwable $e) {}

$st = $pdo->prepare('SELECT * FROM security_requests WHERE id = ?');
$st->execute([$srfId]);
$savedRow = $st->fetch(PDO::FETCH_ASSOC);

$allSt = $pdo->prepare('SELECT * FROM security_requests WHERE tenant_id = ? ORDER BY created_at DESC, id DESC');
$allSt->execute([$tenantId]);
$allRows = $allSt->fetchAll(PDO::FETCH_ASSOC) ?: [];

json_ok([
    'saved'    => $savedRow ? $formatRow($savedRow) : null,
    'requests' => array_map($formatRow, $allRows),
    'message'  => $isEdit
        ? 'Security Request updated and remains Pending lessor approval.'
        : 'Security Request submitted! Status is Pending lessor approval.',
]);
