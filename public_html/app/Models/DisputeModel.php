<?php
namespace App\Models;

use PDO;

/**
 * app/Models/DisputeModel.php
 * Account disputes between a DORMANT lessor (status = "suspended", which also covers
 * rejected verifications) and the SuperAdmin.
 *
 * Tables (created automatically on first use, also by tools/migrate.php):
 *   account_disputes          — one row per dispute case
 *   account_dispute_messages  — the conversation thread of a case
 *
 * Dispute status:
 *   open      — still being discussed
 *   resolved  — SuperAdmin decided. resolution = "reinstated" (account active again)
 *               or "upheld" (account stays dormant)
 *
 * Only ONE open dispute per lessor at a time.
 */
class DisputeModel extends Model
{
    public const CATEGORIES = [
        'suspension'   => 'Account suspension',
        'verification' => 'Rejected verification',
        'documents'    => 'Documents / compliance',
        'payments'     => 'Billing / payments',
        'other'        => 'Other concern',
    ];

    private static bool $tablesReady = false;

    public function __construct(PDO $pdo)
    {
        parent::__construct($pdo);
        $this->ensureTables();
    }

    /** Creates the tables on first use, so the feature works even before tools/migrate.php is run. */
    private function ensureTables(): void
    {
        if (self::$tablesReady) {
            return;
        }
        $this->pdo->exec("CREATE TABLE IF NOT EXISTS account_disputes (
            id INT AUTO_INCREMENT PRIMARY KEY,
            lessor_id INT NOT NULL,
            opened_by_role VARCHAR(20) NOT NULL DEFAULT 'lessor',
            opened_by INT NOT NULL,
            category VARCHAR(30) NOT NULL DEFAULT 'suspension',
            subject VARCHAR(150) NOT NULL,
            status VARCHAR(20) NOT NULL DEFAULT 'open',
            resolution VARCHAR(20) NULL,
            resolution_note TEXT NULL,
            resolved_by INT NULL,
            resolved_at DATETIME NULL,
            last_sender_role VARCHAR(20) NULL,
            last_message_at DATETIME NULL,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            KEY idx_lessor (lessor_id),
            KEY idx_status (status)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

        $this->pdo->exec("CREATE TABLE IF NOT EXISTS account_dispute_messages (
            id INT AUTO_INCREMENT PRIMARY KEY,
            dispute_id INT NOT NULL,
            sender_id INT NOT NULL,
            sender_role VARCHAR(20) NOT NULL,
            body TEXT NOT NULL,
            attachment_path VARCHAR(255) NULL,
            is_system TINYINT(1) NOT NULL DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            KEY idx_dispute (dispute_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

        // Why and since when a lessor account is dormant (set when suspended / rejected).
        foreach (['dormant_since' => 'DATETIME NULL', 'dormant_reason' => 'VARCHAR(255) NULL'] as $col => $def) {
            $has = $this->value(
                'SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ? AND COLUMN_NAME = ?',
                ['users', $col]
            );
            if (!$has) {
                $this->pdo->exec("ALTER TABLE users ADD COLUMN `$col` $def");   // fixed names from this file only
            }
        }

        self::$tablesReady = true;
    }

    // ------------------------------------------------------------------ dormancy

    public const DEFAULT_DORMANT_DAYS = 90;

    /** Reasons the SuperAdmin can pick when suspending a lessor. */
    public const SUSPEND_REASONS = [
        'Policy violation',
        'Expired or invalid business documents',
        'Unpaid platform fees',
        'Tenant complaints',
        'Fraudulent or misleading listings',
        'Requested by the lessor',
        'Other',
    ];

    /** Days without a login before an ACTIVE lessor is counted as dormant (Platform setting). */
    public function inactiveDays(): int
    {
        try {
            $v = $this->value("SELECT setting_value FROM platform_settings WHERE setting_key = 'dormant_after_days'");
        } catch (\Throwable $e) {
            return self::DEFAULT_DORMANT_DAYS;
        }
        $days = (int) $v;
        return $days >= 7 ? $days : self::DEFAULT_DORMANT_DAYS;
    }

    public function setInactiveDays(int $days): void
    {
        $days = max(7, min(730, $days));
        if ($this->value("SELECT 1 FROM platform_settings WHERE setting_key = 'dormant_after_days'")) {
            $this->run("UPDATE platform_settings SET setting_value = ? WHERE setting_key = 'dormant_after_days'", [(string) $days]);
        } else {
            $this->run("INSERT INTO platform_settings (setting_key, setting_value) VALUES ('dormant_after_days', ?)", [(string) $days]);
        }
    }

    /** Records why / since when a lessor became dormant (call right after suspending or rejecting). */
    public function markDormant(int $lessorId, string $reason): void
    {
        $this->run(
            "UPDATE users SET dormant_since = NOW(), dormant_reason = ? WHERE id = ? AND role = 'lessor'",
            [mb_substr($reason, 0, 255), $lessorId]
        );
    }

    /** Clears the dormant info when the account is active again. */
    public function clearDormant(int $lessorId): void
    {
        $this->run('UPDATE users SET dormant_since = NULL, dormant_reason = NULL WHERE id = ?', [$lessorId]);
    }

    /**
     * Every dormant lessor, longest-dormant first:
     *   type "suspended" — suspended or rejected by the SuperAdmin (reason + date recorded;
     *                      older suspensions fall back to the date in the audit log)
     *   type "inactive"  — account is active but the lessor has not logged in for $inactiveDays+ days
     */
    public function dormantList(int $inactiveDays): array
    {
        $lastLogin = "(SELECT MAX(al.created_at) FROM audit_logs al WHERE al.actor_id = u.id AND al.action = 'login')";
        $rows = $this->all(
            "SELECT u.id, u.company_name, u.full_name, u.email, u.phone, u.status, u.created_at,
                    u.dormant_since, u.dormant_reason,
                    $lastLogin AS last_login,
                    (SELECT MAX(al.created_at) FROM audit_logs al
                      WHERE (al.action = 'Suspended user' AND al.details = u.email)
                         OR al.action = CONCAT('Rejected lessor ID ', u.id)) AS audit_suspended_at,
                    (SELECT al.action FROM audit_logs al
                      WHERE (al.action = 'Suspended user' AND al.details = u.email)
                         OR al.action = CONCAT('Rejected lessor ID ', u.id)
                      ORDER BY al.created_at DESC LIMIT 1) AS audit_suspend_action,
                    (SELECT d.id FROM account_disputes d WHERE d.lessor_id = u.id AND d.status = 'open' LIMIT 1) AS open_dispute_id,
                    (SELECT d.last_sender_role FROM account_disputes d WHERE d.lessor_id = u.id AND d.status = 'open' LIMIT 1) AS open_dispute_last,
                    (SELECT COUNT(*) FROM properties p WHERE p.lessor_id = u.id) AS property_count
             FROM users u
             WHERE u.role = 'lessor'
               AND (u.status = 'suspended'
                    OR (u.status = 'active' AND COALESCE($lastLogin, u.created_at) < NOW() - INTERVAL ? DAY))",
            [$inactiveDays]
        );

        $out = [];
        foreach ($rows as $r) {
            if ($r['status'] === 'suspended') {
                $r['dormant_type'] = 'suspended';
                $r['since'] = $r['dormant_since'] ?: ($r['audit_suspended_at'] ?: $r['created_at']);
                $r['reason'] = $r['dormant_reason']
                    ?: (str_starts_with((string) $r['audit_suspend_action'], 'Rejected')
                        ? 'Verification documents rejected'
                        : 'Suspended by admin (no reason recorded)');
            } else {
                $r['dormant_type'] = 'inactive';
                $r['since'] = $r['last_login'] ?: $r['created_at'];
                $r['reason'] = $r['last_login']
                    ? 'No login for ' . $inactiveDays . '+ days'
                    : 'Never logged in since registering';
            }
            $r['days'] = max(0, (int) floor((time() - strtotime((string) $r['since'])) / 86400));
            $out[] = $r;
        }
        usort($out, fn ($a, $b) => $b['days'] <=> $a['days']);
        return $out;
    }

    /** Dormant info for one lessor (or null if the account is not dormant). */
    public function dormantInfo(int $lessorId): ?array
    {
        foreach ($this->dormantList($this->inactiveDays()) as $r) {
            if ((int) $r['id'] === $lessorId) {
                return $r;
            }
        }
        return null;
    }

    // ------------------------------------------------------------------ reading

    /** Every dispute, newest activity first, with the lessor's name and current account status. */
    public function allWithLessor(): array
    {
        return $this->all(
            "SELECT d.*, u.company_name, u.full_name, u.email, u.status AS account_status,
                    (SELECT COUNT(*) FROM account_dispute_messages m WHERE m.dispute_id = d.id AND m.is_system = 0) AS message_count
             FROM account_disputes d
             JOIN users u ON u.id = d.lessor_id
             ORDER BY CASE WHEN d.status = 'open' THEN 0 ELSE 1 END,
                      COALESCE(d.last_message_at, d.created_at) DESC"
        );
    }

    public function find(int $id): ?array
    {
        return $this->one(
            "SELECT d.*, u.company_name, u.full_name, u.email, u.phone, u.status AS account_status, u.created_at AS lessor_joined
             FROM account_disputes d
             JOIN users u ON u.id = d.lessor_id
             WHERE d.id = ?",
            [$id]
        );
    }

    /** A lessor's own dispute (access check for the lessor side). */
    public function findForLessor(int $id, int $lessorId): ?array
    {
        $row = $this->find($id);
        return ($row && (int) $row['lessor_id'] === $lessorId) ? $row : null;
    }

    public function messages(int $disputeId): array
    {
        return $this->all(
            "SELECT m.*, u.full_name, u.company_name
             FROM account_dispute_messages m
             LEFT JOIN users u ON u.id = m.sender_id
             WHERE m.dispute_id = ?
             ORDER BY m.created_at ASC, m.id ASC",
            [$disputeId]
        );
    }

    public function openForLessor(int $lessorId): ?array
    {
        return $this->one(
            "SELECT * FROM account_disputes WHERE lessor_id = ? AND status = 'open' ORDER BY id DESC LIMIT 1",
            [$lessorId]
        );
    }

    /** All disputes of one lessor (newest first) — for the lessor's history list. */
    public function forLessor(int $lessorId): array
    {
        return $this->all(
            'SELECT * FROM account_disputes WHERE lessor_id = ? ORDER BY id DESC',
            [$lessorId]
        );
    }

    /** lessor_id => open dispute id, used to show "View dispute" on the lessor / user lists. */
    public function openIdsByLessor(): array
    {
        $out = [];
        foreach ($this->all("SELECT id, lessor_id FROM account_disputes WHERE status = 'open'") as $r) {
            $out[(int) $r['lessor_id']] = (int) $r['id'];
        }
        return $out;
    }

    /** Open disputes where the lessor spoke last — the SuperAdmin owes a reply (sidebar badge). */
    public function awaitingAdminCount(): int
    {
        return (int) $this->value(
            "SELECT COUNT(*) FROM account_disputes WHERE status = 'open' AND last_sender_role = 'lessor'"
        );
    }

    /** Lessors whose account is dormant (suspended / rejected) — choices for "Open dispute". */
    public function dormantLessors(): array
    {
        return $this->all(
            "SELECT u.id, u.company_name, u.full_name, u.email,
                    (SELECT d.id FROM account_disputes d WHERE d.lessor_id = u.id AND d.status = 'open' LIMIT 1) AS open_dispute_id
             FROM users u
             WHERE u.role = 'lessor' AND u.status = 'suspended'
             ORDER BY u.company_name ASC"
        );
    }

    public function isDormantLessor(int $lessorId): bool
    {
        return (bool) $this->value(
            "SELECT 1 FROM users WHERE id = ? AND role = 'lessor' AND status = 'suspended'",
            [$lessorId]
        );
    }

    // ------------------------------------------------------------------ writing

    /** Opens a case and stores its first message. Returns the new dispute id. */
    public function open(int $lessorId, string $openedByRole, int $openedBy, string $category,
                         string $subject, string $body, ?string $attachment): int
    {
        $id = $this->insert(
            "INSERT INTO account_disputes (lessor_id, opened_by_role, opened_by, category, subject, status, last_sender_role, last_message_at)
             VALUES (?, ?, ?, ?, ?, 'open', ?, NOW())",
            [$lessorId, $openedByRole, $openedBy, $category, $subject, $openedByRole]
        );
        $this->addMessage($id, $openedBy, $openedByRole, $body, $attachment);
        return $id;
    }

    public function addMessage(int $disputeId, int $senderId, string $senderRole, string $body,
                               ?string $attachment = null, bool $isSystem = false): void
    {
        $this->run(
            'INSERT INTO account_dispute_messages (dispute_id, sender_id, sender_role, body, attachment_path, is_system)
             VALUES (?, ?, ?, ?, ?, ?)',
            [$disputeId, $senderId, $senderRole, $body, $attachment, $isSystem ? 1 : 0]
        );
        if (!$isSystem) {
            $this->run(
                'UPDATE account_disputes SET last_sender_role = ?, last_message_at = NOW() WHERE id = ?',
                [$senderRole, $disputeId]
            );
        }
    }

    /**
     * SuperAdmin decision. "reinstated" also sets the lessor's account back to active.
     * Runs in one transaction so the account and the case never disagree.
     */
    public function resolve(int $disputeId, int $adminId, string $resolution, string $note): void
    {
        $d = $this->find($disputeId);
        if (!$d || $d['status'] !== 'open') {
            throw new \RuntimeException('This dispute is already closed.');
        }

        $this->beginTransaction();
        try {
            $this->run(
                "UPDATE account_disputes
                 SET status = 'resolved', resolution = ?, resolution_note = ?, resolved_by = ?, resolved_at = NOW()
                 WHERE id = ?",
                [$resolution, $note, $adminId, $disputeId]
            );
            if ($resolution === 'reinstated') {
                $this->run("UPDATE users SET status = 'active', dormant_since = NULL, dormant_reason = NULL WHERE id = ? AND role = 'lessor'", [(int) $d['lessor_id']]);
            }
            $label = $resolution === 'reinstated'
                ? 'Dispute resolved — account REINSTATED. You can log in to your dashboard again.'
                : 'Dispute resolved — suspension UPHELD. The account stays dormant.';
            $this->addMessage($disputeId, $adminId, 'superadmin', $label . ($note !== '' ? "\n\n" . $note : ''), null, true);
            $this->commit();
        } catch (\Throwable $e) {
            $this->rollBack();
            throw $e;
        }
    }

    /**
     * Called when the SuperAdmin reinstates a lessor from User Management:
     * any open dispute of that lessor is closed as "reinstated" so nothing is left hanging.
     */
    public function closeOpenAsReinstated(int $lessorId, int $adminId): void
    {
        $open = $this->openForLessor($lessorId);
        if ($open) {
            $this->resolve((int) $open['id'], $adminId, 'reinstated', 'Account reinstated from User Management.');
        }
    }

    /** Who owns a dispute attachment (for the protected file viewer). */
    public function lessorOfAttachment(string $path): ?int
    {
        $id = $this->value(
            'SELECT d.lessor_id FROM account_dispute_messages m
             JOIN account_disputes d ON d.id = m.dispute_id
             WHERE m.attachment_path = ? LIMIT 1',
            [$path]
        );
        return $id === false ? null : (int) $id;
    }
}
