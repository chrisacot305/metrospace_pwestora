<?php
/**
 * POST /api/lease_cancel.php
 * Header: Authorization: Bearer <token>
 * Body: { "tenant_id": 5, "contract_version": 1, "reason": "...", "acknowledged_final": true }
 */
require __DIR__ . '/../app/init_api.php';

use Api\Http\Request;
use Api\Repositories\MessageRepository;
use App\Models\NotifyModel;

Request::requireMethod('POST');

$lessee = require_lessee_auth($pdo);
$body   = Request::json();

$tenantId          = Request::positiveInt($body['tenant_id'] ?? 0);
$contractVersion   = Request::positiveInt($body['contract_version'] ?? 1);
$reason            = trim((string) ($body['reason'] ?? ''));
$acknowledgedFinal = ($body['acknowledged_final'] ?? false) === true;

if ($tenantId <= 0) {
    json_error('tenant_id is required.');
}
if ($reason === '') {
    json_error('Please provide a cancellation reason.');
}
if (!$acknowledgedFinal) {
    json_error('You must acknowledge that the cancellation is final.');
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare(
        "SELECT t.*, lc.accepted_at AS contract_accepted_at, lc.version AS current_contract_version,
                p.name AS property_name
         FROM tenants t
         LEFT JOIN lease_contracts lc ON lc.tenant_id = t.id
         LEFT JOIN properties p ON p.id = t.property_id
         WHERE t.id = ? AND t.lessee_id = ?
         FOR UPDATE"
    );
    $stmt->execute([$tenantId, (int) $lessee['id']]);
    $tenant = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$tenant) {
        $pdo->rollBack();
        json_error('Lease not found.', 404);
    }

    $currentStatus = strtolower((string) ($tenant['status'] ?? ''));
    if (in_array($currentStatus, ['cancelled', 'lease_ended', 'terminated'], true)) {
        $pdo->rollBack();
        json_error('This lease has already ended or been cancelled.', 409);
    }

    $hasPossession = !empty($tenant['has_taken_possession']) || !empty($tenant['possession_confirmed_at']);
    if ($hasPossession) {
        $pdo->rollBack();
        json_error('Pre-occupancy cancellation is no longer available after taking physical possession.', 409);
    }

    $executedRaw = $tenant['contract_accepted_at'] ?? $tenant['created_at'] ?? null;
    if (!empty($executedRaw)) {
        $executedTs = strtotime((string) $executedRaw);
        if ($executedTs !== false) {
            $deadlineTs = strtotime('+7 days', $executedTs);
            if (time() > $deadlineTs) {
                $pdo->rollBack();
                json_error('The 7-day pre-occupancy cancellation period has expired.', 409);
            }
        }
    }

    $nowStr       = date('Y-m-d H:i:s');
    $propertyId   = (int) ($tenant['property_id'] ?? 0);
    $lessorId     = (int) ($tenant['lessor_id'] ?? 0);
    $appId        = (int) ($tenant['application_id'] ?? 0);
    $finalVersion = (int) ($tenant['current_contract_version'] ?? $contractVersion);

    // Update tenant status to lease_ended (and cancellation columns if present)
    try {
        $upd = $pdo->prepare(
            "UPDATE tenants
             SET status = 'lease_ended',
                 cancelled_at = ?,
                 cancellation_reason = ?,
                 cancelled_contract_version = ?
             WHERE id = ?"
        );
        $upd->execute([$nowStr, $reason, $finalVersion, $tenantId]);
    } catch (Throwable $e) {
        $upd = $pdo->prepare("UPDATE tenants SET status = 'lease_ended' WHERE id = ?");
        $upd->execute([$tenantId]);
    }

    if ($appId > 0) {
        try {
            $pdo->prepare("UPDATE applications SET status = 'cancelled' WHERE id = ?")->execute([$appId]);
        } catch (Throwable $e) {
            // Ignore if applications status enum differs
        }
    }

    // Release unit back to available only if no other active lease or approved application exists
    $unitReleased = 0;
    if ($propertyId > 0) {
        $chkTenant = $pdo->prepare(
            "SELECT COUNT(*) FROM tenants
             WHERE property_id = ? AND id <> ?
               AND LOWER(COALESCE(status, '')) NOT IN ('lease_ended', 'cancelled', 'terminated')"
        );
        $chkTenant->execute([$propertyId, $tenantId]);
        $otherTenants = (int) $chkTenant->fetchColumn();

        $chkApp = $pdo->prepare(
            "SELECT COUNT(*) FROM applications
             WHERE property_id = ? AND id <> ? AND LOWER(COALESCE(status, '')) = 'approved'"
        );
        $chkApp->execute([$propertyId, $appId]);
        $otherApps = (int) $chkApp->fetchColumn();

        if ($otherTenants === 0 && $otherApps === 0) {
            $pdo->prepare("UPDATE properties SET occupancy_status = 'available' WHERE id = ?")->execute([$propertyId]);
            $unitReleased = 1;
        }
    }

    // Audit table insert (if migration has been run)
    try {
        $ins = $pdo->prepare(
            "INSERT INTO lease_cancellations
             (tenant_id, application_id, property_id, lessor_id, lessee_id, contract_version, reason, status, fully_executed_at, cancelled_at, unit_released)
             VALUES (?, ?, ?, ?, ?, ?, ?, 'lease_ended', ?, ?, ?)"
        );
        $ins->execute([
            $tenantId,
            $appId > 0 ? $appId : null,
            $propertyId,
            $lessorId,
            (int) $lessee['id'],
            $finalVersion,
            $reason,
            $executedRaw,
            $nowStr,
            $unitReleased,
        ]);
    } catch (Throwable $e) {
        error_log('lease_cancellations insert skipped: ' . $e->getMessage());
    }

    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    json_error('Unable to cancel lease right now. Please try again.', 500);
}

// Notify lessor
try {
    $notify = new NotifyModel($pdo);
    $nid = $notify->logNotification(
        (int) $lessee['id'],
        'lessor',
        'Lease Cancelled (7-Day Policy)',
        ($lessee['full_name'] ?? 'Your tenant') . ' cancelled their lease for ' . ($tenant['property_name'] ?? 'your property') . '. Reason: ' . $reason
    );
    if ($lessorId > 0) {
        $notify->addRecipients($nid, [$lessorId]);
    }
} catch (Throwable $e) {
    error_log('Lease cancel notification failed: ' . $e->getMessage());
}

// Post cancellation reason to the tenant-lessor chat
try {
    if ($lessorId > 0) {
        $repo = new MessageRepository($pdo);
        $threadId = $repo->findOrCreateThread($lessorId, $tenantId);
        $chatMsg = "LEASE CANCELLED (7-Day Pre-Occupancy Policy)\n\n"
            . ($lessee['full_name'] ?? 'Tenant') . " has cancelled the lease agreement for "
            . ($tenant['property_name'] ?? 'the premises') . " (Contract v{$finalVersion}).\n\n"
            . "Reason: {$reason}\n"
            . "Cancelled at: {$nowStr}";
        $repo->add($threadId, 'tenant', $chatMsg);
    }
} catch (Throwable $e) {
    error_log('Lease cancel chat message failed: ' . $e->getMessage());
}

audit_log($pdo, (int) $lessee['id'], 'Tenant cancelled lease under 7-day pre-occupancy policy', 'tenant_id ' . $tenantId);

json_ok([
    'status'       => 'lease_ended',
    'cancelled_at' => $nowStr,
    'reason'       => $reason,
]);
