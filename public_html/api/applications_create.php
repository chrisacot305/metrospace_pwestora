<?php
/**
 * POST /api/applications_create.php
 * Header: Authorization: Bearer <token>
 * Body: JSON or multipart/form-data with fields:
 *   property_id (int)
 *   business_name (string)
 *   term_months (int)
 *   rent (float)
 *   checklist_negotiation (JSON string/object)
 * Files (optional, max 10MB each):
 *   valid_id, sec_dti, business_permit, bir_cert  (PDF/JPG/PNG/WEBP)
 * Response: { "ok": true, "application_id": 45 }
 */
require __DIR__ . '/../app/init_api.php';

use Api\Http\Request;
use Api\Repositories\ApplicationRepository;
use Api\Repositories\PropertyRepository;
use Api\Services\FileUploadService;

const DOC_ALLOWED_EXT = ['pdf', 'jpg', 'jpeg', 'png', 'webp'];
const DOC_MAX_MB      = 10;
const DOC_MAX_FILES_PER_FIELD = 10;
const NEGOTIATION_MAX_BYTES = 65535;

Request::requireMethod('POST');

$lessee = require_lessee_auth($pdo);

$propertyId   = Request::positiveInt(Request::input('property_id', 0));
$termMonths   = Request::positiveInt(Request::input('term_months', 0));
$rent         = Request::positiveFloat(Request::input('rent', 0));
$businessName = Request::inputString('business_name', 150);

if ($propertyId <= 0 || $termMonths <= 0 || $rent <= 0) {
    json_error('property_id, term_months, and rent are required and must be positive.');
}
if ($termMonths > 120) {
    json_error('term_months cannot be more than 120.');
}

$property = (new PropertyRepository($pdo))->findVerifiedForApplication($propertyId);
if (!$property) {
    json_error('Property not found or not currently accepting applications.', 404);
}

$applications = new ApplicationRepository($pdo);

// Prevent the same tenant from spamming duplicate pending applications on the same listing.
if ($applications->hasPending($propertyId, (int) $lessee['id'])) {
    json_error('You already have a pending application for this property.', 409);
}

// checklist_negotiation may arrive as a JSON string (form-data) or an object (JSON body).
$negotiation = Request::input('checklist_negotiation');
$negotiationJson = null;

if ($negotiation) {
    $decoded = is_string($negotiation) ? json_decode($negotiation, true) : $negotiation;
    if (!is_array($decoded)) {
        json_error('checklist_negotiation must be valid JSON.');
    }
    $negotiationJson = json_encode($decoded);
    if (strlen($negotiationJson) > NEGOTIATION_MAX_BYTES) {
        json_error('checklist_negotiation is too large.');
    }
}

// Normalize single or multi-file $_FILES entries for each required document slot.
$normalizedFiles = [];
$missingFields = [];
foreach (array_keys(ApplicationRepository::DOCUMENT_COLUMNS) as $field) {
    $fileList = [];
    if (!empty($_FILES[$field])) {
        $raw = $_FILES[$field];
        if (is_array($raw['name'] ?? null)) {
            $count = count($raw['name']);
            for ($i = 0; $i < $count && count($fileList) < DOC_MAX_FILES_PER_FIELD; $i++) {
                if (($raw['error'][$i] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
                    $fileList[] = [
                        'name'     => $raw['name'][$i] ?? '',
                        'type'     => $raw['type'][$i] ?? '',
                        'tmp_name' => $raw['tmp_name'][$i] ?? '',
                        'error'    => $raw['error'][$i] ?? UPLOAD_ERR_NO_FILE,
                        'size'     => $raw['size'][$i] ?? 0,
                    ];
                }
            }
        } elseif (($raw['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
            $fileList[] = $raw;
        }
    }
    if (empty($fileList)) {
        $missingFields[] = $field;
    } else {
        $normalizedFiles[$field] = $fileList;
    }
}

if (!empty($missingFields)) {
    json_error('All 4 verification documents are required (at least 1 image each). Missing: ' . implode(', ', $missingFields), 422);
}

$appId = $applications->create([
    'property_id'           => $propertyId,
    'lessor_id'             => $property['lessor_id'],
    'lessee_id'             => $lessee['id'],
    'tenant_name'           => $lessee['full_name'],
    'business_name'         => $businessName,
    'term_months'           => $termMonths,
    'rent'                  => $rent,
    'checklist_negotiation' => $negotiationJson,
]);

// Save uploaded verification documents (supports 1 or multiple files per document type).
$uploader = new FileUploadService();
$paths = [];
foreach ($normalizedFiles as $field => $fileList) {
    $savedForField = [];
    foreach ($fileList as $idx => $singleFile) {
        try {
            $prefix = count($fileList) > 1 ? "{$field}_" . ($idx + 1) : $field;
            $path = $uploader->save(
                $singleFile,
                UPLOAD_DIR . "/applications/{$appId}",
                "uploads/applications/{$appId}",
                $prefix,
                DOC_ALLOWED_EXT,
                DOC_MAX_MB
            );
            if ($path !== null) {
                $savedForField[] = $path;
            }
        } catch (RuntimeException $e) {
            error_log('Application doc upload error: ' . $e->getMessage());
        }
    }
    if (count($savedForField) === 1) {
        $paths[$field] = $savedForField[0];
    } elseif (count($savedForField) > 1) {
        $paths[$field] = json_encode($savedForField, JSON_UNESCAPED_SLASHES);
    }
}
$applications->setDocumentPaths($appId, $paths);

// Mirror uploaded verification docs into the user's Profile Document Library
if (!empty($paths)) {
    try {
        $uSets = [];
        $uParams = [];
        foreach ($paths as $field => $val) {
            if (!isset(ApplicationRepository::DOCUMENT_COLUMNS[$field])) continue;
            $col = ApplicationRepository::DOCUMENT_COLUMNS[$field];
            $uSets[] = "`$col` = ?";
            $uParams[] = $val;
        }
        if ($uSets) {
            $uParams[] = (int) $lessee['id'];
            $pdo->prepare('UPDATE users SET ' . implode(', ', $uSets) . ' WHERE id = ?')->execute($uParams);
        }
    } catch (\Throwable $e) {
        error_log('Mirror application docs to user library skipped: ' . $e->getMessage());
    }
}

json_ok(['application_id' => $appId], 201);
