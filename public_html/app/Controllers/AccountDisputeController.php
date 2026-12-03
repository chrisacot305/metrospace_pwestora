<?php
namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Csrf;
use App\Core\Upload;
use App\Core\View;
use App\Models\DisputeModel;
use App\Services\DisputeService;

/**
 * AccountDisputeController — the LESSOR side of account disputes.
 *   /account_dispute.php  → show()
 *
 * Only for lessors whose account is dormant (status "suspended"). They can file a dispute
 * (one open at a time), read the SuperAdmin's replies, and answer with optional evidence.
 * When the SuperAdmin reinstates the account, this page sends them to the dashboard.
 */
final class AccountDisputeController extends Controller
{
    public function show(): void
    {
        Auth::requireLogin();
        $user = Auth::user();

        if (($user['role'] ?? '') !== 'lessor') {
            $this->redirect('/dashboard.php');
        }
        if ($user['status'] === 'active') {
            $this->redirect('/dashboard.php');
        }
        if ($user['status'] !== 'suspended') {     // still pending verification — nothing to dispute yet
            $this->redirect('/pending.php');
        }

        $lessorId = (int) $user['id'];
        $model    = new DisputeModel($this->pdo);
        $error    = '';
        $msg      = '';
        if (isset($_SESSION['dispute_flash'])) {
            $msg = (string) $_SESSION['dispute_flash'];
            unset($_SESSION['dispute_flash']);
        }

        if ($this->isPost()) {
            Csrf::check();
            $action = is_string($_POST['action'] ?? null) ? $_POST['action'] : '';
            try {
                if ($action === 'open') {
                    $this->open($model, $lessorId, $user);
                } elseif ($action === 'reply') {
                    $this->reply($model, $lessorId, $user);
                }
            } catch (\RuntimeException $e) {
                Upload::discardSaved();
                $error = $e->getMessage();
            } catch (\Throwable $e) {
                Upload::discardSaved();
                error_log('Lessor dispute action failed: ' . $e->getMessage());
                $error = 'Could not send this — the error has been logged. Please try again.';
            }
        }

        $open     = $model->openForLessor($lessorId);
        $current  = $open ? $model->find((int) $open['id']) : null;
        $messages = $current ? $model->messages((int) $current['id']) : [];

        // Past cases (closed), newest first — the latest one is shown so the lessor sees the decision.
        $history = array_values(array_filter($model->forLessor($lessorId), fn ($d) => $d['status'] !== 'open'));
        $lastClosed = (!$current && $history) ? $model->find((int) $history[0]['id']) : null;
        $lastClosedMessages = $lastClosed ? $model->messages((int) $lastClosed['id']) : [];

        View::render('auth/account_dispute', [
            'user'       => $user,
            'error'      => $error,
            'msg'        => $msg,
            'current'    => $current,
            'messages'   => $messages,
            'history'    => $history,
            'lastClosed' => $lastClosed,
            'lastClosedMessages' => $lastClosedMessages,
            'categories' => DisputeModel::CATEGORIES,
            'dormant'    => $model->dormantInfo($lessorId),
        ]);
    }

    private function open(DisputeModel $model, int $lessorId, array $user): void
    {
        if ($model->openForLessor($lessorId)) {
            throw new \RuntimeException('You already have an open dispute. Please continue the conversation below.');
        }
        $category = is_string($_POST['category'] ?? null) ? $_POST['category'] : '';
        $subject  = DisputeService::text('subject', 150);
        $body     = DisputeService::text('body', DisputeService::MAX_BODY);
        if (!isset(DisputeModel::CATEGORIES[$category])) {
            throw new \RuntimeException('Please choose what your dispute is about.');
        }
        if ($subject === '' || mb_strlen($body) < 20) {
            throw new \RuntimeException('Please add a subject and explain your dispute (at least 20 characters).');
        }

        $attachment = DisputeService::attachment($lessorId);
        $id = $model->open($lessorId, 'lessor', $lessorId, $category, $subject, $body, $attachment);
        audit_log($this->pdo, $lessorId, 'Filed account dispute ' . DisputeService::ref($id), $subject);

        $_SESSION['dispute_flash'] = 'Your dispute was sent. The Pwestora team will review it and reply here and by email.';
        $this->redirect('/account_dispute.php');
    }

    private function reply(DisputeModel $model, int $lessorId, array $user): void
    {
        $d = $model->findForLessor((int) ($_POST['dispute_id'] ?? 0), $lessorId);
        if (!$d || $d['status'] !== 'open') {
            throw new \RuntimeException('This dispute is already closed.');
        }
        $body = DisputeService::text('body', DisputeService::MAX_BODY);
        if ($body === '') {
            throw new \RuntimeException('Please write a message.');
        }
        $attachment = DisputeService::attachment($lessorId);
        $model->addMessage((int) $d['id'], $lessorId, 'lessor', $body, $attachment);
        audit_log($this->pdo, $lessorId, 'Replied to dispute ' . DisputeService::ref((int) $d['id']));

        $_SESSION['dispute_flash'] = 'Reply sent.';
        $this->redirect('/account_dispute.php');
    }
}
