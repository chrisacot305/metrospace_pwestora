<?php
namespace App\Controllers\SuperAdmin;

use App\Core\Controller;
use App\Core\Csrf;
use App\Core\Upload;
use App\Models\DisputeModel;
use App\Services\DisputeService;

/**
 * SuperAdmin → Account Disputes
 * A dispute is a conversation between the SuperAdmin and a DORMANT lessor
 * (account status "suspended" — suspended or rejected). Either side can open it.
 * The SuperAdmin closes it by reinstating the account or upholding the suspension.
 *
 *   ?page=disputes                       list (filter: open / resolved / all / dormant)
 *   ?page=disputes&filter=dormant        every dormant lessor: why, since when, for how long
 *   ?page=disputes&view=ID               case thread + reply + decision
 *   ?page=disputes&new=1[&lessor=ID]     open a dispute for a dormant lessor
 */
final class DisputesController extends Controller
{
    public function handle(array $user): array
    {
        $adminId  = (int) $user['id'];
        $model    = new DisputeModel($this->pdo);
        $error    = '';
        $msg      = '';
        $categories = DisputeModel::CATEGORIES;

        if (isset($_SESSION['dispute_flash'])) {
            $msg = (string) $_SESSION['dispute_flash'];
            unset($_SESSION['dispute_flash']);
        }

        if ($this->isPost()) {
            Csrf::check();
            $action = is_string($_POST['action'] ?? null) ? $_POST['action'] : '';
            try {
                if ($action === 'open') {
                    $this->openDispute($model, $adminId);
                } elseif ($action === 'reply') {
                    $this->reply($model, $adminId);
                } elseif ($action === 'resolve') {
                    $this->resolve($model, $adminId);
                } elseif ($action === 'dormant_days') {
                    $days = (int) ($_POST['dormant_days'] ?? 0);
                    if ($days < 7 || $days > 730) {
                        throw new \RuntimeException('Enter between 7 and 730 days.');
                    }
                    $model->setInactiveDays($days);
                    audit_log($this->pdo, $adminId, 'Changed dormant rule', "No login for $days days");
                    $_SESSION['dispute_flash'] = "Saved — active lessors with no login for $days days are now counted as dormant.";
                    $this->redirect('/dashboard.php?page=disputes&filter=dormant');
                }
            } catch (\RuntimeException $e) {
                Upload::discardSaved();
                $error = $e->getMessage();                    // friendly validation message
            } catch (\Throwable $e) {
                Upload::discardSaved();
                error_log('Dispute action failed: ' . $e->getMessage());
                $error = 'Could not save this — the error has been logged. Please try again.';
            }
        }

        $filter = is_string($_GET['filter'] ?? null) ? $_GET['filter'] : 'open';
        if (!in_array($filter, ['open', 'resolved', 'all', 'dormant'], true)) {
            $filter = 'open';
        }

        $disputes = $model->allWithLessor();
        $counts = ['open' => 0, 'resolved' => 0, 'all' => count($disputes), 'awaiting' => 0];
        foreach ($disputes as $d) {
            $counts[$d['status'] === 'open' ? 'open' : 'resolved']++;
            if ($d['status'] === 'open' && $d['last_sender_role'] === 'lessor') {
                $counts['awaiting']++;
            }
        }
        if ($filter === 'open' || $filter === 'resolved') {
            $disputes = array_values(array_filter($disputes, fn ($d) => ($d['status'] === 'open') === ($filter === 'open')));
        }

        // Dormant lessors: suspended/rejected, or active but no login for $inactiveDays days.
        $inactiveDays = $model->inactiveDays();
        $dormant = $model->dormantList($inactiveDays);
        $counts['dormant'] = count($dormant);
        $dormantType = is_string($_GET['type'] ?? null) && in_array($_GET['type'], ['suspended', 'inactive'], true) ? $_GET['type'] : '';
        $dormantShown = $dormantType === '' ? $dormant
            : array_values(array_filter($dormant, fn ($r) => $r['dormant_type'] === $dormantType));
        $dormantById = [];
        foreach ($dormant as $r) {
            $dormantById[(int) $r['id']] = $r;
        }

        // Case thread
        $viewing  = null;
        $messages = [];
        $viewingDormant = null;
        if (isset($_GET['view'])) {
            $viewing = $model->find((int) $_GET['view']);
            if ($viewing) {
                $messages = $model->messages((int) $viewing['id']);
                $viewingDormant = $dormantById[(int) $viewing['lessor_id']] ?? null;
            }
        }

        // "Open dispute" form
        $composing      = isset($_GET['new']) || ($error !== '' && ($_POST['action'] ?? '') === 'open');
        $dormantLessors = $composing ? $model->dormantLessors() : [];
        $preLessor      = (int) ($_POST['lessor_id'] ?? ($_GET['lessor'] ?? 0));

        return $this->view('superadmin/disputes', get_defined_vars());
    }

    private function openDispute(DisputeModel $model, int $adminId): void
    {
        $lessorId = (int) ($_POST['lessor_id'] ?? 0);
        $category = is_string($_POST['category'] ?? null) ? $_POST['category'] : '';
        $subject  = DisputeService::text('subject', 150);
        $body     = DisputeService::text('body', DisputeService::MAX_BODY);

        if (!$model->isDormantLessor($lessorId)) {
            throw new \RuntimeException('Disputes can only be opened for a dormant (suspended or rejected) lessor account.');
        }
        if ($model->openForLessor($lessorId)) {
            throw new \RuntimeException('This lessor already has an open dispute. Continue the conversation there.');
        }
        if (!isset(DisputeModel::CATEGORIES[$category])) {
            throw new \RuntimeException('Please choose a dispute category.');
        }
        if ($subject === '' || $body === '') {
            throw new \RuntimeException('Subject and message are required.');
        }

        $attachment = DisputeService::attachment($lessorId);
        $id = $model->open($lessorId, 'superadmin', $adminId, $category, $subject, $body, $attachment);
        audit_log($this->pdo, $adminId, 'Opened account dispute ' . DisputeService::ref($id), "Lessor ID $lessorId — $subject");

        $d = $model->find($id);
        DisputeService::emailLessor($d, 'Pwestora: a dispute was opened on your account',
            "The Pwestora team opened a dispute about your dormant account:\n\n\"$body\"\n\nPlease log in and respond so we can review your account.");

        $_SESSION['dispute_flash'] = 'Dispute ' . DisputeService::ref($id) . ' opened. The lessor was notified by email.';
        $this->redirect('/dashboard.php?page=disputes&view=' . $id);
    }

    private function reply(DisputeModel $model, int $adminId): void
    {
        $id = (int) ($_POST['dispute_id'] ?? 0);
        $d  = $model->find($id);
        if (!$d) {
            throw new \RuntimeException('Dispute not found.');
        }
        if ($d['status'] !== 'open') {
            throw new \RuntimeException('This dispute is already closed.');
        }
        $body = DisputeService::text('body', DisputeService::MAX_BODY);
        if ($body === '') {
            throw new \RuntimeException('Please write a message.');
        }

        $attachment = DisputeService::attachment((int) $d['lessor_id']);
        $model->addMessage($id, $adminId, 'superadmin', $body, $attachment);
        audit_log($this->pdo, $adminId, 'Replied to dispute ' . DisputeService::ref($id));
        DisputeService::emailLessor($d, 'Pwestora: new reply on your account dispute',
            "The Pwestora team replied to your dispute:\n\n\"$body\"");

        $_SESSION['dispute_flash'] = 'Reply sent.';
        $this->redirect('/dashboard.php?page=disputes&view=' . $id);
    }

    private function resolve(DisputeModel $model, int $adminId): void
    {
        $id         = (int) ($_POST['dispute_id'] ?? 0);
        $resolution = is_string($_POST['resolution'] ?? null) ? $_POST['resolution'] : '';
        $note       = DisputeService::text('note', 1000);
        if (!in_array($resolution, ['reinstated', 'upheld'], true)) {
            throw new \RuntimeException('Please choose a decision.');
        }
        $d = $model->find($id);
        if (!$d) {
            throw new \RuntimeException('Dispute not found.');
        }

        $model->resolve($id, $adminId, $resolution, $note);
        audit_log($this->pdo, $adminId,
            ($resolution === 'reinstated' ? 'Reinstated lessor via dispute ' : 'Upheld suspension via dispute ') . DisputeService::ref($id),
            (string) $d['email']);

        DisputeService::emailLessor($d,
            $resolution === 'reinstated' ? 'Pwestora: your account has been reinstated' : 'Pwestora: decision on your account dispute',
            $resolution === 'reinstated'
                ? "Good news — after reviewing your dispute, your Pwestora account has been reinstated. You can log in to your dashboard again."
                  . ($note !== '' ? "\n\nNote from the admin: $note" : '')
                : "After reviewing your dispute, the suspension on your account has been upheld."
                  . ($note !== '' ? "\n\nReason: $note" : '')
                  . "\n\nYou may open a new dispute later if you have new information.");

        $_SESSION['dispute_flash'] = $resolution === 'reinstated'
            ? 'Dispute resolved — the lessor account is active again.'
            : 'Dispute resolved — suspension upheld.';
        $this->redirect('/dashboard.php?page=disputes&view=' . $id);
    }
}
