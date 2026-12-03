<?php
/**
 * GET  /api/profile_documents.php[?tenant_id=5]
 * POST /api/profile_documents.php
 * Header: Authorization: Bearer <token>
 *
 * Manages verification documents (valid_id, sec_dti, business_permit, bir_cert).
 * - When `tenant_id` is provided: scoped to that specific tenant/business account
 *   (reads & writes that tenant's linked application row, and notifies/chats only
 *   with that tenant's lessor).
 * - When `tenant_id` is omitted (Applicant View): manages the user's default library
 *   on `users` (and syncs to any pending applications).
 */
require __DIR__ . '/../app/init_api.php';

use Api\Http\Request;
use Api\Repositories\ApplicationRepository;
use Api\Repositories\MessageRepository;
use Api\Services\FileUploadService;
use Api\Support\AppConfig;
use App\Models\NotifyModel;

const PROFILE_DOC_ALLOWED_EXT = ['pdf', 'jpg', 'jpeg', 'png', 'webp'];
const PROFILE_DOC_MAX_MB = 10;
const PROFILE_DOC_MAX_PER_KEY = 10;

const PROFILE_DOC_LABELS = [
    'valid_id' => 'Valid Government ID',
    'sec_dti' => 'DTI / SEC Registration',
    'business_permit' => "Mayor's / Business Permit",
    'bir_cert' => 'BIR Registration (Form 2303)',
];

$lessee = require_lessee_auth($pdo);
$lesseeId = (int) $lessee['id'];

// Ensure document columns exist on `users`
foreach (ApplicationRepository::DOCUMENT_COLUMNS as $col) {
    try {
        $pdo->exec("ALTER TABLE `users` ADD COLUMN `$col` TEXT NULL");
    } catch (\Throwable $e) {
    }
}

$parsePaths = static function ($raw): array {
    if (empty($raw))
        return [];
    $str = trim((string) $raw);
    if ($str === '')
        return [];
    if ($str[0] === '[') {
        $decoded = json_decode($str, true);
        if (is_array($decoded)) {
            return array_values(array_filter(array_map('strval', $decoded)));
        }
    }
    return [$str];
};

$encodePaths = static function (array $list): ?string {
    $clean = array_values(array_unique(array_filter(array_map('strval', $list))));
    if (empty($clean))
        return null;
    if (count($clean) === 1)
        return $clean[0];
    return json_encode($clean, JSON_UNESCAPED_SLASHES);
};

// Resolve optional tenant_id scope (must belong to this lessee)
$rawTenantId = $_SERVER['REQUEST_METHOD'] === 'GET'
    ? ($_GET['tenant_id'] ?? 0)
    : Request::input('tenant_id', 0);
$tenantId = Request::positiveInt($rawTenantId);

$scopedTenant = null;
if ($tenantId > 0) {
    $tStmt = $pdo->prepare(
        "SELECT id, application_id, lessor_id, property_id, business_name, status
         FROM tenants WHERE id = ? AND lessee_id = ?"
    );
    $tStmt->execute([$tenantId, $lesseeId]);
    $scopedTenant = $tStmt->fetch(PDO::FETCH_ASSOC) ?: null;
    if (!$scopedTenant) {
        json_error('Selected tenant account not found.', 404);
    }
}

$hasActiveOrPending = static function (PDO $pdo, int $lesseeId, ?array $scopedTenant): bool {
    if ($scopedTenant !== null) {
        $st = strtolower((string) ($scopedTenant['status'] ?? ''));
        return !in_array($st, ['lease_ended', 'cancelled', 'terminated'], true);
    }
    $q1 = $pdo->prepare(
        "SELECT COUNT(*) FROM applications WHERE lessee_id = ? AND LOWER(COALESCE(status, '')) = 'pending'"
    );
    $q1->execute([$lesseeId]);
    if ((int) $q1->fetchColumn() > 0)
        return true;

    $q2 = $pdo->prepare(
        "SELECT COUNT(*) FROM tenants WHERE lessee_id = ? AND LOWER(COALESCE(status, '')) NOT IN ('lease_ended', 'cancelled', 'terminated')"
    );
    $q2->execute([$lesseeId]);
    return (int) $q2->fetchColumn() > 0;
};

$loadDocs = static function (PDO $pdo, int $lesseeId, ?array $scopedTenant) use ($parsePaths): array {
    $uStmt = $pdo->prepare(
        "SELECT valid_id_path, sec_dti_path, business_permit_path, bir_cert_path FROM users WHERE id = ?"
    );
    $uStmt->execute([$lesseeId]);
    $uRow = $uStmt->fetch(PDO::FETCH_ASSOC) ?: [];

    if ($scopedTenant !== null) {
        $aRow = [];
        $appId = (int) ($scopedTenant['application_id'] ?? 0);
        if ($appId > 0) {
            $aStmt = $pdo->prepare(
                "SELECT valid_id_path, sec_dti_path, business_permit_path, bir_cert_path
                 FROM applications WHERE id = ?"
            );
            $aStmt->execute([$appId]);
            $aRow = $aStmt->fetch(PDO::FETCH_ASSOC) ?: [];
        }
        $result = [];
        foreach (ApplicationRepository::DOCUMENT_COLUMNS as $key => $col) {
            $paths = $parsePaths($aRow[$col] ?? null);
            if (empty($paths)) {
                $paths = $parsePaths($uRow[$col] ?? null);
            }
            $result[$key] = $paths;
        }
        return $result;
    }

    // Applicant / global library mode: read from users, fallback to latest application
    $appStmt = $pdo->prepare(
        "SELECT valid_id_path, sec_dti_path, business_permit_path, bir_cert_path
         FROM applications WHERE lessee_id = ? ORDER BY submitted_at DESC LIMIT 1"
    );
    $appStmt->execute([$lesseeId]);
    $aRow = $appStmt->fetch(PDO::FETCH_ASSOC) ?: [];

    $result = [];
    foreach (ApplicationRepository::DOCUMENT_COLUMNS as $key => $col) {
        $paths = $parsePaths($uRow[$col] ?? null);
        if (empty($paths)) {
            $paths = $parsePaths($aRow[$col] ?? null);
        }
        $result[$key] = $paths;
    }
    return $result;
};

$formatResponseDocs = static function (array $rawDocs): array {
    $out = [];
    foreach ($rawDocs as $key => $paths) {
        $items = [];
        foreach ($paths as $p) {
            $items[] = [
                'path' => $p,
                'url' => AppConfig::publicUrl($p),
                'filename' => basename($p),
            ];
        }
        $out[$key] = $items;
    }
    return $out;
};

$syncAndNotify = static function (PDO $pdo, array $lessee, ?array $scopedTenant, string $docKey, ?string $encodedValue, int $fileCount, string $verb): void {
    $lesseeId = (int) $lessee['id'];
    $col = ApplicationRepository::DOCUMENT_COLUMNS[$docKey];
    $label = PROFILE_DOC_LABELS[$docKey] ?? $docKey;
    $name = trim((string) ($lessee['full_name'] ?? 'Tenant'));
    $dateStr = date('M j, Y \a\t g:i A');
    $fileWord = $fileCount === 1 ? 'file' : 'files';
    $chatNotice = "DOCUMENT UPDATE NOTICE\n\n"
        . "{$name} has updated their {$label} ({$fileCount} {$fileWord} on file) on {$dateStr}.\n\n"
        . "The latest document is now available for review in the Tenant Details panel.";
    $notifBody = "{$name} updated their {$label} on {$dateStr} ({$fileCount} {$fileWord}).";

    if ($scopedTenant !== null) {
        $tid = (int) $scopedTenant['id'];
        $lid = (int) ($scopedTenant['lessor_id'] ?? 0);
        $appId = (int) ($scopedTenant['application_id'] ?? 0);

        // Update this specific business's application row
        if ($appId > 0) {
            try {
                $pdo->prepare("UPDATE applications SET `$col` = ? WHERE id = ?")
                    ->execute([$encodedValue, $appId]);
            } catch (\Throwable $e) {
                error_log('Scoped app doc update failed: ' . $e->getMessage());
            }
        } else {
            // Legacy tenant without application_id: store on users
            $pdo->prepare("UPDATE users SET `$col` = ? WHERE id = ?")
                ->execute([$encodedValue, $lesseeId]);
        }

        // Notify & post chat notice ONLY to this specific business's lessor
        if ($lid > 0) {
            try {
                $msgRepo = new MessageRepository($pdo);
                $threadId = $msgRepo->findOrCreateThread($lid, $tid);
                $msgRepo->add($threadId, 'tenant', $chatNotice);
            } catch (\Throwable $e) {
                error_log('Scoped doc chat notice failed: ' . $e->getMessage());
            }
            try {
                $notify = new NotifyModel($pdo);
                $nid = $notify->logNotification($lesseeId, 'lessor', 'Verification Document Updated', $notifBody);
                $notify->addRecipients($nid, [$lid]);
            } catch (\Throwable $e) {
                error_log('Scoped doc notify failed: ' . $e->getMessage());
            }
        }

        audit_log($pdo, $lesseeId, "Tenant document {$verb}: {$label}", "tenant_id {$tid}");
        return;
    }

    // Applicant / global library mode: update users + pending applications only
    $pdo->prepare("UPDATE users SET `$col` = ? WHERE id = ?")->execute([$encodedValue, $lesseeId]);
    try {
        $pdo->prepare(
            "UPDATE applications SET `$col` = ? WHERE lessee_id = ? AND LOWER(COALESCE(status, '')) = 'pending'"
        )->execute([$encodedValue, $lesseeId]);
    } catch (\Throwable $e) {
        error_log('Sync profile doc to pending applications failed: ' . $e->getMessage());
    }

    try {
        $aStmt = $pdo->prepare(
            "SELECT DISTINCT lessor_id FROM applications WHERE lessee_id = ? AND LOWER(COALESCE(status, '')) = 'pending'"
        );
        $aStmt->execute([$lesseeId]);
        $pendingLessors = array_values(array_filter(array_map('intval', $aStmt->fetchAll(PDO::FETCH_COLUMN))));
        if (!empty($pendingLessors)) {
            $notify = new NotifyModel($pdo);
            $nid = $notify->logNotification($lesseeId, 'lessor', 'Verification Document Updated', $notifBody);
            $notify->addRecipients($nid, $pendingLessors);
        }
    } catch (\Throwable $e) {
        error_log('Pending app doc notify failed: ' . $e->getMessage());
    }

    audit_log($pdo, $lesseeId, "Profile document {$verb}: {$label}", "lessee_id {$lesseeId}");
};

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $docs = $loadDocs($pdo, $lesseeId, $scopedTenant);
    json_ok([
        'tenant_id' => $tenantId > 0 ? $tenantId : null,
        'has_active_or_pending' => $hasActiveOrPending($pdo, $lesseeId, $scopedTenant),
        'documents' => $formatResponseDocs($docs),
    ]);
}

Request::requireMethod('POST');

$action = strtolower(trim((string) Request::input('action', 'upload')));
$docs = $loadDocs($pdo, $lesseeId, $scopedTenant);
$locked = $hasActiveOrPending($pdo, $lesseeId, $scopedTenant);

$scopedAppId = (int) ($scopedTenant['application_id'] ?? 0);
$uploadAbsDir = $scopedAppId > 0
    ? UPLOAD_DIR . "/applications/{$scopedAppId}"
    : UPLOAD_DIR . "/users/{$lesseeId}";
$uploadRelDir = $scopedAppId > 0
    ? "uploads/applications/{$scopedAppId}"
    : "uploads/users/{$lesseeId}";

// ------------------------------------------------------------------ batch_update
// Saves multiple document category additions/removals in ONE request and sends
// ONE consolidated formal chat message + ONE lessor notification.
if ($action === 'batch_update') {
    $rawChanged = Request::input('changed_types', '[]');
    $changedTypes = is_string($rawChanged) ? json_decode($rawChanged, true) : $rawChanged;
    if (!is_array($changedTypes)) {
        $changedTypes = [];
    }
    $changedTypes = array_values(array_unique(array_filter(
        array_map('strval', $changedTypes),
        static fn($k) => isset(ApplicationRepository::DOCUMENT_COLUMNS[$k])
    )));

    $rawKept = Request::input('kept_paths', '{}');
    $keptMap = is_string($rawKept) ? json_decode($rawKept, true) : $rawKept;
    if (!is_array($keptMap)) {
        $keptMap = [];
    }

    if (empty($changedTypes)) {
        json_error('No document changes were submitted.', 422);
    }

    $uploader = new FileUploadService();
    $updatedByField = [];
    $encodedByField = [];

    foreach ($changedTypes as $docKey) {
        // Keep only paths that actually belonged to this document before (prevents arbitrary path injection)
        $allowedExisting = array_flip($docs[$docKey] ?? []);
        $keptForKey = [];
        if (isset($keptMap[$docKey]) && is_array($keptMap[$docKey])) {
            foreach ($keptMap[$docKey] as $kp) {
                $kpStr = trim((string) $kp);
                if ($kpStr !== '' && isset($allowedExisting[$kpStr])) {
                    $keptForKey[] = $kpStr;
                }
            }
        }

        // Collect newly uploaded files for this docKey (supports single or multi-file array)
        $incomingForKey = [];
        $rawUpload = $_FILES[$docKey] ?? null;
        if (!empty($rawUpload)) {
            if (is_array($rawUpload['name'] ?? null)) {
                $n = count($rawUpload['name']);
                for ($i = 0; $i < $n; $i++) {
                    if (($rawUpload['error'][$i] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
                        $incomingForKey[] = [
                            'name' => $rawUpload['name'][$i] ?? '',
                            'type' => $rawUpload['type'][$i] ?? '',
                            'tmp_name' => $rawUpload['tmp_name'][$i] ?? '',
                            'error' => $rawUpload['error'][$i] ?? UPLOAD_ERR_NO_FILE,
                            'size' => $rawUpload['size'][$i] ?? 0,
                        ];
                    }
                }
            } elseif (($rawUpload['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
                $incomingForKey[] = $rawUpload;
            }
        }

        $remaining = max(0, PROFILE_DOC_MAX_PER_KEY - count($keptForKey));
        $savedNew = [];
        foreach (array_slice($incomingForKey, 0, $remaining) as $idx => $file) {
            try {
                $path = $uploader->save(
                    $file,
                    $uploadAbsDir,
                    $uploadRelDir,
                    "{$docKey}_" . (count($keptForKey) + $idx + 1),
                    PROFILE_DOC_ALLOWED_EXT,
                    PROFILE_DOC_MAX_MB
                );
                if ($path !== null) {
                    $savedNew[] = $path;
                }
            } catch (RuntimeException $e) {
                error_log("Batch profile doc upload error ({$docKey}): " . $e->getMessage());
            }
        }

        $finalList = array_values(array_unique(array_merge($keptForKey, $savedNew)));
        if ($locked && empty($finalList)) {
            $lbl = PROFILE_DOC_LABELS[$docKey] ?? $docKey;
            json_error("At least 1 image is required for {$lbl} while you have an active lease or pending application.", 422);
        }

        $updatedByField[$docKey] = $finalList;
        $encodedByField[$docKey] = $encodePaths($finalList);
        $docs[$docKey] = $finalList;
    }

    // Build single UPDATE query for all changed columns
    $sets = [];
    $params = [];
    foreach ($encodedByField as $docKey => $encVal) {
        $col = ApplicationRepository::DOCUMENT_COLUMNS[$docKey];
        $sets[] = "`$col` = ?";
        $params[] = $encVal;
    }

    $name = trim((string) ($lessee['full_name'] ?? 'Tenant'));
    $dateStr = date('M j, Y \a\t g:i A');
    $bulletLines = [];
    $shortLabels = [];
    foreach ($updatedByField as $docKey => $finalList) {
        $lbl = PROFILE_DOC_LABELS[$docKey] ?? $docKey;
        $cnt = count($finalList);
        $fw = $cnt === 1 ? 'file' : 'files';
        $bulletLines[] = "• {$lbl} ({$cnt} {$fw})";
        $shortLabels[] = $lbl;
    }

    $chatNotice = "DOCUMENT UPDATE NOTICE\n\n"
        . "{$name} has updated the following verification " . (count($bulletLines) === 1 ? 'document' : 'documents') . " on {$dateStr}:\n"
        . implode("\n", $bulletLines) . "\n\n"
        . "The latest documents are now available for review in the Tenant Details panel.";
    $notifBody = "{$name} updated " . implode(', ', $shortLabels) . " on {$dateStr}.";

    if ($scopedTenant !== null) {
        $tid = (int) $scopedTenant['id'];
        $lid = (int) ($scopedTenant['lessor_id'] ?? 0);
        $appId = (int) ($scopedTenant['application_id'] ?? 0);

        if ($appId > 0) {
            try {
                $pdo->prepare('UPDATE applications SET ' . implode(', ', $sets) . ' WHERE id = ?')
                    ->execute([...$params, $appId]);
            } catch (\Throwable $e) {
                error_log('Batch scoped app doc update failed: ' . $e->getMessage());
            }
        } else {
            $pdo->prepare('UPDATE users SET ' . implode(', ', $sets) . ' WHERE id = ?')
                ->execute([...$params, $lesseeId]);
        }

        if ($lid > 0) {
            try {
                $msgRepo = new MessageRepository($pdo);
                $threadId = $msgRepo->findOrCreateThread($lid, $tid);
                $msgRepo->add($threadId, 'tenant', $chatNotice);
            } catch (\Throwable $e) {
                error_log('Batch scoped chat notice failed: ' . $e->getMessage());
            }
            try {
                $notify = new NotifyModel($pdo);
                $nid = $notify->logNotification($lesseeId, 'lessor', 'Verification Documents Updated', $notifBody);
                $notify->addRecipients($nid, [$lid]);
            } catch (\Throwable $e) {
                error_log('Batch scoped notify failed: ' . $e->getMessage());
            }
        }

        audit_log($pdo, $lesseeId, 'Tenant updated verification documents: ' . implode(', ', $shortLabels), "tenant_id {$tid}");
    } else {
        $pdo->prepare('UPDATE users SET ' . implode(', ', $sets) . ' WHERE id = ?')
            ->execute([...$params, $lesseeId]);
        try {
            $pdo->prepare('UPDATE applications SET ' . implode(', ', $sets) . " WHERE lessee_id = ? AND LOWER(COALESCE(status, '')) = 'pending'")
                ->execute([...$params, $lesseeId]);
        } catch (\Throwable $e) {
            error_log('Batch sync to pending applications failed: ' . $e->getMessage());
        }

        try {
            $aStmt = $pdo->prepare(
                "SELECT DISTINCT lessor_id FROM applications WHERE lessee_id = ? AND LOWER(COALESCE(status, '')) = 'pending'"
            );
            $aStmt->execute([$lesseeId]);
            $pendingLessors = array_values(array_filter(array_map('intval', $aStmt->fetchAll(PDO::FETCH_COLUMN))));
            if (!empty($pendingLessors)) {
                $notify = new NotifyModel($pdo);
                $nid = $notify->logNotification($lesseeId, 'lessor', 'Verification Documents Updated', $notifBody);
                $notify->addRecipients($nid, $pendingLessors);
            }
        } catch (\Throwable $e) {
            error_log('Batch pending notify failed: ' . $e->getMessage());
        }

        audit_log($pdo, $lesseeId, 'Profile documents updated: ' . implode(', ', $shortLabels), "lessee_id {$lesseeId}");
    }

    json_ok([
        'tenant_id' => $tenantId > 0 ? $tenantId : null,
        'has_active_or_pending' => $locked,
        'updated_types' => $changedTypes,
        'documents' => $formatResponseDocs($docs),
    ]);
}

$docType = trim((string) Request::input('doc_type', ''));

if (!isset(ApplicationRepository::DOCUMENT_COLUMNS[$docType])) {
    json_error('Invalid doc_type. Expected one of: valid_id, sec_dti, business_permit, bir_cert.', 422);
}

$currentList = $docs[$docType] ?? [];

if ($action === 'delete') {
    $targetPath = trim((string) Request::input('path', ''));
    if ($targetPath === '') {
        json_error('path is required to delete a document.', 422);
    }
    if ($locked && count($currentList) <= 1) {
        json_error('At least 1 image is required while you have a pending application or active lease. Add a new photo or use Replace first.', 422);
    }
    $updated = array_values(array_filter($currentList, static fn($p) => $p !== $targetPath));
    $syncAndNotify($pdo, $lessee, $scopedTenant, $docType, $encodePaths($updated), count($updated), 'updated');
    $docs[$docType] = $updated;
    json_ok([
        'tenant_id' => $tenantId > 0 ? $tenantId : null,
        'has_active_or_pending' => $locked,
        'documents' => $formatResponseDocs($docs),
    ]);
}

// Collect uploaded files from $_FILES['files'] or $_FILES['file']
$incoming = [];
$rawUpload = $_FILES['files'] ?? $_FILES['file'] ?? null;
if (!empty($rawUpload)) {
    if (is_array($rawUpload['name'] ?? null)) {
        $n = count($rawUpload['name']);
        for ($i = 0; $i < $n; $i++) {
            if (($rawUpload['error'][$i] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
                $incoming[] = [
                    'name' => $rawUpload['name'][$i] ?? '',
                    'type' => $rawUpload['type'][$i] ?? '',
                    'tmp_name' => $rawUpload['tmp_name'][$i] ?? '',
                    'error' => $rawUpload['error'][$i] ?? UPLOAD_ERR_NO_FILE,
                    'size' => $rawUpload['size'][$i] ?? 0,
                ];
            }
        }
    } elseif (($rawUpload['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
        $incoming[] = $rawUpload;
    }
}

if (empty($incoming)) {
    json_error('Please attach at least one valid image or PDF file.', 422);
}

$uploader = new FileUploadService();
$savedNew = [];

if ($action === 'replace') {
    $oldPath = trim((string) Request::input('old_path', ''));
    try {
        $newPath = $uploader->save(
            $incoming[0],
            $uploadAbsDir,
            $uploadRelDir,
            $docType,
            PROFILE_DOC_ALLOWED_EXT,
            PROFILE_DOC_MAX_MB
        );
        if ($newPath === null) {
            json_error('Could not save replacement file.', 422);
        }
        $updated = [];
        $replaced = false;
        foreach ($currentList as $p) {
            if ($oldPath !== '' && $p === $oldPath && !$replaced) {
                $updated[] = $newPath;
                $replaced = true;
            } else {
                $updated[] = $p;
            }
        }
        if (!$replaced) {
            $updated = [$newPath];
        }
        $syncAndNotify($pdo, $lessee, $scopedTenant, $docType, $encodePaths($updated), count($updated), 'updated');
        $docs[$docType] = $updated;
        json_ok([
            'tenant_id' => $tenantId > 0 ? $tenantId : null,
            'has_active_or_pending' => $locked,
            'documents' => $formatResponseDocs($docs),
        ]);
    } catch (RuntimeException $e) {
        json_error($e->getMessage(), 422);
    }
}

// Default: upload / append
$remaining = PROFILE_DOC_MAX_PER_KEY - count($currentList);
if ($remaining <= 0) {
    json_error('Maximum ' . PROFILE_DOC_MAX_PER_KEY . ' files allowed per document.', 422);
}

foreach (array_slice($incoming, 0, $remaining) as $idx => $file) {
    try {
        $path = $uploader->save(
            $file,
            $uploadAbsDir,
            $uploadRelDir,
            "{$docType}_" . (count($currentList) + $idx + 1),
            PROFILE_DOC_ALLOWED_EXT,
            PROFILE_DOC_MAX_MB
        );
        if ($path !== null) {
            $savedNew[] = $path;
        }
    } catch (RuntimeException $e) {
        error_log('Profile doc upload error: ' . $e->getMessage());
    }
}

if (empty($savedNew)) {
    json_error('No valid files could be uploaded.', 422);
}

$updated = array_merge($currentList, $savedNew);
$syncAndNotify($pdo, $lessee, $scopedTenant, $docType, $encodePaths($updated), count($updated), 'updated');
$docs[$docType] = $updated;

json_ok([
    'tenant_id' => $tenantId > 0 ? $tenantId : null,
    'has_active_or_pending' => $locked,
    'documents' => $formatResponseDocs($docs),
]);
