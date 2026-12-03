<?php
/**
 * app/Views/auth/account_dispute.php — lessor side of an account dispute (dormant accounts only).
 * Data comes from app/Controllers/AccountDisputeController.php
 */
use App\Services\DisputeService;

$fmt = static fn (?string $dt): string => $dt ? date('M j, Y · g:i A', strtotime($dt)) : '—';
$thread = static function (array $messages) use ($fmt): void {
    foreach ($messages as $m) {
        if ((int) $m['is_system'] === 1) {
            echo '<div class="dsp-system">' . nl2br(e($m['body'])) . '<span>' . e($fmt($m['created_at'])) . '</span></div>';
            continue;
        }
        $mine = $m['sender_role'] === 'lessor';
        echo '<div class="dsp-msg ' . ($mine ? 'me' : 'them') . '">';
        echo '<p class="dsp-msg-who">' . ($mine ? 'You' : 'Pwestora Admin') . '</p>';
        echo '<div class="dsp-msg-body">' . nl2br(e($m['body']));
        if (!empty($m['attachment_path'])) {
            echo '<a class="dsp-attach" href="' . e(upload_url($m['attachment_path'])) . '" target="_blank" rel="noopener">'
               . '<i class="ico ico-file-earmark-text"></i> View attachment</a>';
        }
        echo '</div><p class="dsp-msg-time">' . e($fmt($m['created_at'])) . '</p></div>';
    }
};
?>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>Account Dispute · <?= APP_NAME ?></title>
<link rel="stylesheet" href="/assets/css/style.css?v=<?= @filemtime(APP_ROOT . '/assets/css/style.css') ?: 1 ?>">
<link rel="stylesheet" href="/assets/css/icons.css?v=<?= @filemtime(APP_ROOT . '/assets/css/icons.css') ?: 1 ?>">
<link rel="stylesheet" href="/assets/css/enhancements.css?v=<?= @filemtime(APP_ROOT . '/assets/css/enhancements.css') ?: 1 ?>">
<link rel="icon" type="image/png" href="/assets/img/icon.png">
<meta name="theme-color" content="#102340">
</head>
<body>
<div class="dsp-page">
  <div class="dsp-page-inner">

    <div class="dsp-page-top">
      <img src="/assets/img/logo-web.png?v=2" alt="Pwestora">
      <a href="/logout.php" class="btn btn-outline btn-sm">Log out</a>
    </div>

    <div class="dsp-banner">
      <strong>Your account is dormant</strong>
      Hi <?= e($user['name']) ?>, your lessor account is currently suspended. Use this page to dispute
      the decision and talk directly with the Pwestora admin team.
      <?php if (!empty($dormant)): ?>
        <div class="dsp-banner-facts">
          <span><b>Reason:</b> <?= e($dormant['reason']) ?></span>
          <span><b>Dormant for:</b> <?= e(DisputeService::duration((int) $dormant['days'])) ?>
            (since <?= e(date('M j, Y', strtotime((string) $dormant['since']))) ?>)</span>
        </div>
      <?php endif; ?>
    </div>

    <?php if ($msg): ?><div class="success-msg"><?= e($msg) ?></div><?php endif; ?>
    <?php if ($error): ?><div class="error-msg"><?= e($error) ?></div><?php endif; ?>

    <?php if ($current): ?>
      <!-- Open dispute: conversation + reply -->
      <div class="card" style="margin-bottom:16px;">
        <div class="dsp-item-top">
          <span class="dsp-ref"><?= e(DisputeService::ref((int) $current['id'])) ?></span>
          <?= $current['last_sender_role'] === 'lessor'
              ? '<span class="badge badge-pending">Under review</span>'
              : '<span class="badge badge-accent">Admin replied — your turn</span>' ?>
        </div>
        <p class="dsp-item-subject"><?= e($current['subject']) ?></p>
        <p class="dsp-item-meta"><?= e($categories[$current['category']] ?? 'Other') ?> · opened <?= e($fmt($current['created_at'])) ?></p>
      </div>

      <div class="card" style="margin-bottom:16px;">
        <p class="drawer-section-title">Conversation</p>
        <div class="dsp-thread" id="dspThread"><?php $thread($messages); ?></div>

        <form method="POST" enctype="multipart/form-data" class="dsp-reply">
          <?= csrf_field() ?>
          <input type="hidden" name="action" value="reply">
          <input type="hidden" name="dispute_id" value="<?= (int) $current['id'] ?>">
          <div class="field">
            <label for="dspReplyBody">Your reply</label>
            <textarea id="dspReplyBody" name="body" rows="3" maxlength="<?= DisputeService::MAX_BODY ?>" required placeholder="Answer the admin or add more details…"></textarea>
          </div>
          <div class="dsp-reply-row">
            <label class="dsp-file"><i class="ico ico-folder2-open"></i> <span class="dsp-file-name">Attach proof (optional)</span>
              <input type="file" name="attachment" accept=".pdf,.jpg,.jpeg,.png,.webp">
            </label>
            <button type="submit" class="btn btn-primary dsp-btn"><i class="ico ico-send-fill"></i> Send reply</button>
          </div>
        </form>
      </div>

    <?php else: ?>
      <?php if ($lastClosed): ?>
        <!-- Latest decision -->
        <div class="card" style="margin-bottom:16px;">
          <div class="dsp-item-top">
            <span class="dsp-ref"><?= e(DisputeService::ref((int) $lastClosed['id'])) ?></span>
            <span class="badge badge-suspended">Suspension upheld</span>
          </div>
          <p class="dsp-item-subject"><?= e($lastClosed['subject']) ?></p>
          <details>
            <summary class="btn-link" style="cursor:pointer; font-size:13px;">Show conversation</summary>
            <div class="dsp-thread" style="margin-top:10px;"><?php $thread($lastClosedMessages); ?></div>
          </details>
        </div>
      <?php endif; ?>

      <!-- File a new dispute -->
      <div class="card" style="margin-bottom:16px;">
        <h2 class="auth-title" style="font-size:19px; margin-bottom:4px;"><?= $lastClosed ? 'File a new dispute' : 'File a dispute' ?></h2>
        <p class="auth-sub" style="margin-bottom:16px;">Tell us why your account should be reinstated. Attach proof if you have it (e.g. a renewed permit).</p>
        <form method="POST" enctype="multipart/form-data">
          <?= csrf_field() ?>
          <input type="hidden" name="action" value="open">
          <div class="field">
            <label for="dspCategory">What is this about?</label>
            <select id="dspCategory" name="category" required>
              <?php foreach ($categories as $k => $label): ?>
                <option value="<?= e($k) ?>" <?= ($_POST['category'] ?? '') === $k ? 'selected' : '' ?>><?= e($label) ?></option>
              <?php endforeach; ?>
            </select>
          </div>
          <div class="field">
            <label for="dspSubject">Subject</label>
            <input id="dspSubject" type="text" name="subject" maxlength="150" required value="<?= e($_POST['subject'] ?? '') ?>" placeholder="e.g. My permit has been renewed">
          </div>
          <div class="field">
            <label for="dspBody">Explain your dispute</label>
            <textarea id="dspBody" name="body" rows="5" minlength="20" maxlength="<?= DisputeService::MAX_BODY ?>" required placeholder="Describe what happened and why you believe the suspension should be lifted."><?= e($_POST['body'] ?? '') ?></textarea>
          </div>
          <div class="field">
            <label class="dsp-file"><i class="ico ico-folder2-open"></i> <span class="dsp-file-name">Attach proof (optional · PDF/image, max 5 MB)</span>
              <input type="file" name="attachment" accept=".pdf,.jpg,.jpeg,.png,.webp">
            </label>
          </div>
          <button type="submit" class="btn btn-primary w-100 dsp-btn"><i class="ico ico-send-fill"></i> Submit dispute</button>
        </form>
      </div>
    <?php endif; ?>

    <?php if (count($history) > ($current ? 0 : 1)): ?>
      <div class="card">
        <p class="drawer-section-title">Past disputes</p>
        <ul class="dsp-history">
          <?php foreach ($history as $h): ?>
            <li><strong><?= e(DisputeService::ref((int) $h['id'])) ?></strong> — <?= e($h['subject']) ?>
              · <?= $h['resolution'] === 'reinstated' ? 'Reinstated' : 'Upheld' ?> (<?= e(date('M j, Y', strtotime((string) $h['resolved_at']))) ?>)</li>
          <?php endforeach; ?>
        </ul>
      </div>
    <?php endif; ?>

  </div>
</div>
<script>
(function () {
  var t = document.getElementById('dspThread');
  if (t) t.scrollTop = t.scrollHeight;
  document.querySelectorAll('.dsp-file input[type=file]').forEach(function (inp) {
    inp.addEventListener('change', function () {
      var label = inp.parentNode.querySelector('.dsp-file-name');
      if (label && inp.files.length) label.textContent = inp.files[0].name;
    });
  });
})();
</script>
</body>
</html>
