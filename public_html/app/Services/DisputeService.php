<?php
namespace App\Services;

use App\Core\Upload;

require_once APP_PATH . '/Services/Mailer.php';

/**
 * DisputeService — small helpers shared by the SuperAdmin and the lessor side of
 * account disputes: input cleaning, the optional evidence attachment, and email alerts.
 */
final class DisputeService
{
    public const MAX_BODY = 3000;

    /** Trimmed text from $_POST, cut to $max characters. */
    public static function text(string $key, int $max): string
    {
        $v = is_string($_POST[$key] ?? null) ? trim($_POST[$key]) : '';
        return mb_substr($v, 0, $max);
    }

    /**
     * Saves the optional evidence file (PDF / image, max 5 MB) into uploads/disputes/{lessorId}/.
     * That folder is blocked from direct download; files are served by /dispute_file.php.
     * Returns null when no file was chosen. Throws RuntimeException with a friendly message on bad files.
     */
    public static function attachment(int $lessorId): ?string
    {
        $file = $_FILES['attachment'] ?? null;
        if (!is_array($file) || ($file['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
            return null;
        }
        self::protectFolder();
        return Upload::save(
            $file,
            'disputes/' . $lessorId,
            'evidence',
            ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
            5,
            'Attachment must be a PDF, JPG, PNG or WEBP file.',
            'Attachment is too large (max 5 MB).'
        );
    }

    /** Makes sure uploads/disputes/.htaccess exists (dispute evidence is private). */
    private static function protectFolder(): void
    {
        $dir = UPLOAD_DIR . '/disputes';
        if (!is_dir($dir)) {
            @mkdir($dir, 0755, true);
        }
        $ht = $dir . '/.htaccess';
        if (!is_file($ht)) {
            @file_put_contents($ht, "# Dispute evidence is private. Served only through /dispute_file.php.\nRequire all denied\n");
        }
    }

    /** Email the lessor (they can't see in-app notices while their account is dormant). Never throws. */
    public static function emailLessor(array $dispute, string $subject, string $message): void
    {
        try {
            $name = (string) ($dispute['full_name'] ?: $dispute['company_name']);
            send_email(
                (string) $dispute['email'],
                $name,
                $subject,
                "Hi $name,\n\n$message\n\n"
                . 'Dispute #' . self::ref((int) $dispute['id']) . ' — ' . $dispute['subject'] . "\n"
                . 'Log in to view and reply: ' . APP_URL . "/account_dispute.php\n\n— Pwestora Admin"
            );
        } catch (\Throwable $e) {
            error_log('Dispute email failed: ' . $e->getMessage());
        }
    }

    /** Human-friendly length of time: "5 days", "3 weeks", "4 months", "1 year 2 months". */
    public static function duration(int $days): string
    {
        $plural = static fn (int $n, string $w): string => $n . ' ' . $w . ($n === 1 ? '' : 's');
        if ($days < 1)   return 'Less than a day';
        if ($days < 14)  return $plural($days, 'day');
        if ($days < 60)  return $plural(intdiv($days, 7), 'week');
        if ($days < 365) return $plural(intdiv($days, 30), 'month');
        $y = intdiv($days, 365);
        $m = intdiv($days % 365, 30);
        return $plural($y, 'year') . ($m > 0 ? ' ' . $plural($m, 'month') : '');
    }

    /** Badge tone for how long an account has been dormant. */
    public static function durationTone(int $days): string
    {
        return $days >= 180 ? 'badge-suspended' : ($days >= 60 ? 'badge-pending' : 'badge-accent');
    }

    public static function ref(int $id): string
    {
        return 'DSP-' . str_pad((string) $id, 4, '0', STR_PAD_LEFT);
    }
}
