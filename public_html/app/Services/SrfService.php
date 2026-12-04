<?php
namespace App\Services;

use App\Models\MessageModel;
use App\Models\NotifyModel;
use PDO;

/**
 * Shared lessor-side service for reviewing Security Request Forms (SRFs)
 * and uploading optional Signed / Stamped SRF Copies.
 */
final class SrfService
{
    public static function ensureTable(PDO $pdo): void
    {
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
            error_log('SrfService::ensureTable failed: ' . $e->getMessage());
        }
    }

    public static function listForLessor(PDO $pdo, int $lessorId): array
    {
        self::ensureTable($pdo);
        try {
            $st = $pdo->prepare("
                SELECT s.*, t.tenant_name AS roster_tenant_name, p.name AS roster_property_name
                FROM security_requests s
                LEFT JOIN tenants t ON t.id = s.tenant_id
                LEFT JOIN properties p ON p.id = t.property_id
                WHERE s.lessor_id = ?
                ORDER BY
                  CASE WHEN s.status = 'pending' THEN 0 ELSE 1 END,
                  s.created_at DESC,
                  s.id DESC
                LIMIT 100
            ");
            $st->execute([$lessorId]);
            return $st->fetchAll(PDO::FETCH_ASSOC) ?: [];
        } catch (\Throwable $e) {
            error_log('SrfService::listForLessor failed: ' . $e->getMessage());
            return [];
        }
    }

    public static function listForTenant(PDO $pdo, int $tenantId, int $lessorId): array
    {
        self::ensureTable($pdo);
        try {
            $st = $pdo->prepare("
                SELECT * FROM security_requests
                WHERE tenant_id = ? AND lessor_id = ?
                ORDER BY created_at DESC, id DESC
                LIMIT 50
            ");
            $st->execute([$tenantId, $lessorId]);
            return $st->fetchAll(PDO::FETCH_ASSOC) ?: [];
        } catch (\Throwable $e) {
            error_log('SrfService::listForTenant failed: ' . $e->getMessage());
            return [];
        }
    }

    /**
     * Approve or decline a pending SRF, notifying the tenant via chat + bell.
     * Returns ['ok' => bool, 'error' => string].
     */
    public static function review(PDO $pdo, int $srfId, int $lessorId, string $decision, string $remarks = ''): array
    {
        self::ensureTable($pdo);
        if (!in_array($decision, ['approved', 'declined'], true)) {
            return ['ok' => false, 'error' => 'Invalid decision.'];
        }
        $st = $pdo->prepare('SELECT * FROM security_requests WHERE id = ? AND lessor_id = ?');
        $st->execute([$srfId, $lessorId]);
        $row = $st->fetch(PDO::FETCH_ASSOC);
        if (!$row) {
            return ['ok' => false, 'error' => 'Security request not found.'];
        }

        $remarks = trim($remarks);
        $nowStr  = date('Y-m-d H:i:s');
        $upd = $pdo->prepare("
            UPDATE security_requests
            SET status = ?, lessor_remarks = ?, reviewed_at = ?
            WHERE id = ? AND lessor_id = ?
        ");
        $upd->execute([$decision, $remarks !== '' ? $remarks : null, $nowStr, $srfId, $lessorId]);

        $tenantId  = (int) $row['tenant_id'];
        $lesseeId  = (int) ($row['lessee_id'] ?? 0);
        $srfRef    = 'SRF-' . str_pad((string) $srfId, 4, '0', STR_PAD_LEFT);
        $propName  = (string) ($row['property_name'] ?: 'Commercial Space');
        $reqType   = (string) ($row['request_type'] ?? 'Security Request');
        $reqDate   = !empty($row['requested_date']) ? date('M j, Y', strtotime((string) $row['requested_date'])) : '';
        $nowFmt    = date('M j, Y \a\t g:i A');
        $isApproved = $decision === 'approved';

        $chatBody = ($isApproved ? "SECURITY REQUEST APPROVED ({$srfRef})\n\n" : "SECURITY REQUEST DECLINED ({$srfRef})\n\n")
            . "Your Security Request Form for {$propName} ({$reqType}" . ($reqDate ? " on {$reqDate}" : '') . ") has been "
            . ($isApproved ? 'APPROVED' : 'DECLINED') . " by Property Management on {$nowFmt}.\n"
            . ($remarks !== '' ? "\nRemarks / Reference: {$remarks}\n" : '')
            . "\nYou can view the status anytime under Profile > Security Request Form (SRF).";

        try {
            $messages = new MessageModel($pdo);
            $threadId = $messages->findOrCreateThread($lessorId, $tenantId);
            $messages->upsertNotice($threadId, 'lessor', 'Security Request Notice', $chatBody, "%({$srfRef})%");
        } catch (\Throwable $e) {
            error_log('SrfService::review chat failed: ' . $e->getMessage());
        }

        if ($lesseeId > 0) {
            try {
                $notify = new NotifyModel($pdo);
                $nid = $notify->logNotification(
                    $lessorId,
                    'tenant',
                    $isApproved ? "SRF Approved ({$srfRef})" : "SRF Declined ({$srfRef})",
                    "Your {$reqType} request ({$srfRef}) for {$propName} was " . ($isApproved ? 'approved' : 'declined') . " on {$nowFmt}."
                );
                $notify->addRecipients($nid, [$lesseeId]);
            } catch (\Throwable $e) {
                error_log('SrfService::review notify failed: ' . $e->getMessage());
            }
        }

        try {
            audit_log($pdo, $lessorId, ($isApproved ? 'Approved' : 'Declined') . " {$srfRef}", (string) ($row['tenant_representative'] ?? ''));
        } catch (\Throwable $e) {}

        return ['ok' => true, 'error' => ''];
    }

    /**
     * Upload or replace an optional Signed / Stamped SRF Copy (PDF/JPG/PNG).
     * Returns ['ok' => bool, 'error' => string].
     */
    public static function uploadSignedCopy(PDO $pdo, int $srfId, int $lessorId, array $file): array
    {
        self::ensureTable($pdo);
        $st = $pdo->prepare('SELECT * FROM security_requests WHERE id = ? AND lessor_id = ?');
        $st->execute([$srfId, $lessorId]);
        $row = $st->fetch(PDO::FETCH_ASSOC);
        if (!$row) {
            return ['ok' => false, 'error' => 'Security request not found.'];
        }

        if (empty($file['name']) || ($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            return ['ok' => false, 'error' => 'Please choose a PDF, JPG, or PNG file for the Signed SRF Copy.'];
        }
        $ext = strtolower(pathinfo((string) $file['name'], PATHINFO_EXTENSION));
        if (!in_array($ext, ['pdf', 'jpg', 'jpeg', 'png'], true)) {
            return ['ok' => false, 'error' => 'Invalid file type. Please upload a PDF, JPG, or PNG file.'];
        }

        $uploadDir = dirname(__DIR__, 2) . '/uploads/contracts';
        if (!is_dir($uploadDir)) {
            @mkdir($uploadDir, 0755, true);
        }
        $filename = 'srf_' . $srfId . '_' . time() . '.' . $ext;
        $dest = $uploadDir . '/' . $filename;
        if (!@move_uploaded_file((string) $file['tmp_name'], $dest)) {
            return ['ok' => false, 'error' => 'Failed to save Signed SRF Copy. Please check folder permissions.'];
        }

        $uploadedPath = 'uploads/contracts/' . $filename;
        $oldRelPath   = trim((string) ($row['signed_srf_path'] ?? ''));
        $hadPrevious  = $oldRelPath !== '';

        // If still pending, uploading a signed copy also marks it approved
        $newStatus = strtolower((string) ($row['status'] ?? 'pending')) === 'pending' ? 'approved' : (string) $row['status'];
        $reviewedAt = !empty($row['reviewed_at']) ? (string) $row['reviewed_at'] : date('Y-m-d H:i:s');

        $upd = $pdo->prepare("
            UPDATE security_requests
            SET signed_srf_path = ?, status = ?, reviewed_at = ?
            WHERE id = ? AND lessor_id = ?
        ");
        $upd->execute([$uploadedPath, $newStatus, $reviewedAt, $srfId, $lessorId]);

        if ($oldRelPath !== '' && $oldRelPath !== $uploadedPath) {
            $oldAbs = dirname(__DIR__, 2) . '/' . ltrim($oldRelPath, '/');
            if (is_file($oldAbs)) {
                @unlink($oldAbs);
            }
        }

        $tenantId = (int) $row['tenant_id'];
        $lesseeId = (int) ($row['lessee_id'] ?? 0);
        $srfRef   = 'SRF-' . str_pad((string) $srfId, 4, '0', STR_PAD_LEFT);
        $propName = (string) ($row['property_name'] ?: 'Commercial Space');
        $nowFmt   = date('M j, Y \a\t g:i A');
        $verb     = $hadPrevious ? 'uploaded an updated' : 'uploaded the';

        try {
            $messages = new MessageModel($pdo);
            $threadId = $messages->findOrCreateThread($lessorId, $tenantId);
            $chatBody = "SIGNED SRF COPY ON FILE ({$srfRef})\n\n"
                . "Your lessor has {$verb} signed / stamped Security Request Form copy for {$propName} on {$nowFmt}.\n\n"
                . "Status: Approved · Signed SRF Copy on File. You can view or download your copy anytime under Profile > Security Request Form (SRF).";
            $messages->upsertNotice($threadId, 'lessor', 'Security Request Notice', $chatBody, "%({$srfRef})%");
        } catch (\Throwable $e) {
            error_log('SrfService::uploadSignedCopy chat failed: ' . $e->getMessage());
        }

        if ($lesseeId > 0) {
            try {
                $notify = new NotifyModel($pdo);
                $nid = $notify->logNotification(
                    $lessorId,
                    'tenant',
                    $hadPrevious ? "Signed SRF Copy Updated ({$srfRef})" : "Signed SRF Copy on File ({$srfRef})",
                    "Your lessor {$verb} signed SRF copy ({$srfRef}) for {$propName} on {$nowFmt}."
                );
                $notify->addRecipients($nid, [$lesseeId]);
            } catch (\Throwable $e) {
                error_log('SrfService::uploadSignedCopy notify failed: ' . $e->getMessage());
            }
        }

        try {
            audit_log($pdo, $lessorId, ($hadPrevious ? 'Replaced' : 'Uploaded') . " Signed SRF Copy ({$srfRef})", (string) ($row['tenant_representative'] ?? ''));
        } catch (\Throwable $e) {}

        return ['ok' => true, 'error' => ''];
    }
}
