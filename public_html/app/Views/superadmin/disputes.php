<?php
/**
 * app/Views/superadmin/disputes.php
 * Presentation layer for Account Disputes (SuperAdmin ↔ dormant lessor).
 * Data comes from app/Controllers/SuperAdmin/DisputesController.php
 */
use App\Services\DisputeService;

$fmt = static fn (?string $dt): string => $dt ? date('M j, Y · g:i A', strtotime($dt)) : '—';
$statusBadge = static function (array $d): string {
    if ($d['status'] === 'open') {
        return $d['last_sender_role'] === 'lessor'
            ? '<span class="badge badge-pending">Awaiting your reply</span>'
            : '<span class="badge badge-accent">Waiting on lessor</span>';
    }
    return $d['resolution'] === 'reinstated'
        ? '<span class="badge badge-verified"><i class="ico ico-check-circle-fill"></i> Reinstated</span>'
        : '<span class="badge badge-suspended">Suspension upheld</span>';
};
$accountBadge = static fn (string $s): string => $s === 'active'
    ? '<span class="badge badge-verified">Active</span>'
    : ($s === 'suspended' ? '<span class="badge badge-suspended">Dormant</span>' : '<span class="badge badge-pending">' . e(ucfirst($s)) . '</span>');
$lessorName = static fn (array $d): string => (string) ($d['company_name'] ?: $d['full_name']);
?>

<div class="dsp-head">
  <div>
    <h2 class="page-title" style="margin:0;">Account Disputes</h2>
    <p class="text-muted dsp-sub">Conversations with dormant (suspended or rejected) lessor accounts.</p>
  </div>
  <a href="/dashboard.php?page=disputes&amp;new=1" class="btn btn-accent dsp-btn"><i class="ico ico-plus-lg"></i> Open Dispute</a>
</div>

<?php if ($msg): ?><div class="success-msg"><?= e($msg) ?></div><?php endif; ?>
<?php if ($error && !$composing): ?><div class="error-msg"><?= e($error) ?></div><?php endif; ?>

<div class="dsp-stats">
  <div class="dsp-stat"><span class="dsp-stat-num"><?= $counts['open'] ?></span><span class="dsp-stat-label">Open</span></div>
  <div class="dsp-stat dsp-stat-warn"><span class="dsp-stat-num"><?= $counts['awaiting'] ?></span><span class="dsp-stat-label">Need your reply</span></div>
  <div class="dsp-stat"><span class="dsp-stat-num"><?= $counts['resolved'] ?></span><span class="dsp-stat-label">Resolved</span></div>
  <a class="dsp-stat dsp-stat-link" href="/dashboard.php?page=disputes&amp;filter=dormant"><span class="dsp-stat-num"><?= $counts['dormant'] ?></span><span class="dsp-stat-label">Dormant lessors</span></a>
</div>

<nav class="sa-tabs dsp-tabs">
  <a href="/dashboard.php?page=disputes&amp;filter=open" class="<?= $filter === 'open' ? 'is-active' : '' ?>">Open <span class="pm-tab-count"><?= $counts['open'] ?></span></a>
  <a href="/dashboard.php?page=disputes&amp;filter=resolved" class="<?= $filter === 'resolved' ? 'is-active' : '' ?>">Resolved <span class="pm-tab-count"><?= $counts['resolved'] ?></span></a>
  <a href="/dashboard.php?page=disputes&amp;filter=all" class="<?= $filter === 'all' ? 'is-active' : '' ?>">All</a>
  <a href="/dashboard.php?page=disputes&amp;filter=dormant" class="<?= $filter === 'dormant' ? 'is-active' : '' ?>">Dormant lessors <span class="pm-tab-count"><?= $counts['dormant'] ?></span></a>
</nav>

<?php if ($filter === 'dormant'): ?>
<?php /* ---------------------------------------------------------------- dormant lessors */
  $nSusp = count(array_filter($dormant, fn ($r) => $r['dormant_type'] === 'suspended'));
  $nIdle = count($dormant) - $nSusp;
?>
<div class="card dsp-rule">
  <div>
    <p class="dsp-rule-title">When is a lessor dormant?</p>
    <p class="dsp-rule-text"><strong>Suspended</strong> — suspended or rejected by an admin (with the reason).<br>
      <strong>Inactive</strong> — account is active but the lessor has not logged in for
      <strong><?= (int) $inactiveDays ?> days</strong> (about <?= e(DisputeService::duration($inactiveDays)) ?>).</p>
  </div>
  <form method="POST" class="dsp-rule-form">
    <?= csrf_field() ?>
    <input type="hidden" name="action" value="dormant_days">
    <label for="dspDays">Inactive after</label>
    <div class="dsp-rule-input">
      <input id="dspDays" type="number" name="dormant_days" min="7" max="730" value="<?= (int) $inactiveDays ?>" required>
      <span>days</span>
    </div>
    <div class="dsp-chips">
      <?php foreach ([30 => '1 mo', 60 => '2 mo', 90 => '3 mo', 180 => '6 mo', 365 => '1 yr'] as $d => $lbl): ?>
        <button type="button" class="dsp-chip <?= $d === (int) $inactiveDays ? 'is-on' : '' ?>" onclick="document.getElementById('dspDays').value=<?= $d ?>;"><?= $lbl ?></button>
      <?php endforeach; ?>
    </div>
    <button type="submit" class="btn btn-primary btn-sm dsp-btn">Save rule</button>
  </form>
</div>

<div class="dsp-subtabs">
  <a href="/dashboard.php?page=disputes&amp;filter=dormant" class="<?= $dormantType === '' ? 'is-on' : '' ?>">All <?= count($dormant) ?></a>
  <a href="/dashboard.php?page=disputes&amp;filter=dormant&amp;type=suspended" class="<?= $dormantType === 'suspended' ? 'is-on' : '' ?>">Suspended <?= $nSusp ?></a>
  <a href="/dashboard.php?page=disputes&amp;filter=dormant&amp;type=inactive" class="<?= $dormantType === 'inactive' ? 'is-on' : '' ?>">Inactive <?= $nIdle ?></a>
</div>

<div class="dsp-list">
  <?php if (!$dormantShown): ?>
    <div class="card dsp-empty"><i class="ico ico-check-circle"></i><p>No dormant lessors here.</p></div>
  <?php else: foreach ($dormantShown as $r): $name = $r['company_name'] ?: $r['full_name']; ?>
    <div class="card dsp-item dsp-dormant">
      <div class="dsp-item-top">
        <strong class="dsp-dormant-name"><?= e($name) ?></strong>
        <span class="badge <?= DisputeService::durationTone((int) $r['days']) ?>" title="<?= (int) $r['days'] ?> days">
          <i class="ico ico-clock"></i> <?= e(DisputeService::duration((int) $r['days'])) ?>
        </span>
      </div>
      <p class="dsp-item-meta dsp-break"><?= e($r['email']) ?> · <?= (int) $r['property_count'] ?> propert<?= (int) $r['property_count'] === 1 ? 'y' : 'ies' ?></p>
      <div class="dsp-dormant-grid">
        <span>Type</span>
        <span><?= $r['dormant_type'] === 'suspended'
            ? '<span class="badge badge-suspended">Suspended</span>'
            : '<span class="badge badge-pending">Inactive</span>' ?></span>
        <span>Reason</span><strong><?= e($r['reason']) ?></strong>
        <span><?= $r['dormant_type'] === 'suspended' ? 'Dormant since' : 'Last login' ?></span>
        <strong><?= e(date('M j, Y', strtotime((string) $r['since']))) ?> <span class="text-muted">(<?= (int) $r['days'] ?> days)</span></strong>
        <span>Dispute</span>
        <span><?php if ($r['open_dispute_id']): ?>
            <?= $r['open_dispute_last'] === 'lessor' ? '<span class="badge badge-pending">Needs your reply</span>' : '<span class="badge badge-accent">Waiting on lessor</span>' ?>
          <?php else: ?><span class="text-muted">None</span><?php endif; ?></span>
      </div>
      <div class="dsp-dormant-actions">
        <?php if ($r['open_dispute_id']): ?>
          <a class="btn btn-primary btn-sm dsp-btn" href="/dashboard.php?page=disputes&amp;filter=dormant&amp;view=<?= (int) $r['open_dispute_id'] ?>"><i class="ico ico-chat-square-text"></i> View dispute</a>
        <?php elseif ($r['dormant_type'] === 'suspended'): ?>
          <a class="btn btn-primary btn-sm dsp-btn" href="/dashboard.php?page=disputes&amp;new=1&amp;lessor=<?= (int) $r['id'] ?>"><i class="ico ico-chat-square-text"></i> Open dispute</a>
        <?php endif; ?>
        <a class="btn btn-outline btn-sm dsp-btn" href="/dashboard.php?page=lessors&amp;review=<?= (int) $r['id'] ?>">Lessor details</a>
      </div>
    </div>
  <?php endforeach; endif; ?>
</div>
<?php else: ?>

<div class="dsp-list">
  <?php if (!$disputes): ?>
    <div class="card dsp-empty">
      <i class="ico ico-chat-square-text"></i>
      <p><?= $filter === 'open' ? 'No open disputes right now.' : 'No disputes to show.' ?></p>
    </div>
  <?php else: foreach ($disputes as $d): ?>
    <a class="card dsp-item <?= ($d['status'] === 'open' && $d['last_sender_role'] === 'lessor') ? 'is-unread' : '' ?>"
       href="/dashboard.php?page=disputes&amp;filter=<?= e($filter) ?>&amp;view=<?= (int) $d['id'] ?>">
      <div class="dsp-item-top">
        <span class="dsp-ref"><?= e(DisputeService::ref((int) $d['id'])) ?></span>
        <?= $statusBadge($d) ?>
      </div>
      <p class="dsp-item-subject"><?= e($d['subject']) ?></p>
      <p class="dsp-item-meta">
        <strong><?= e($lessorName($d)) ?></strong> · <?= e($categories[$d['category']] ?? 'Other') ?>
      </p>
      <p class="dsp-item-meta">
        Opened by <?= $d['opened_by_role'] === 'lessor' ? 'lessor' : 'admin' ?> ·
        <?= (int) $d['message_count'] ?> message<?= (int) $d['message_count'] === 1 ? '' : 's' ?> ·
        last activity <?= e($fmt($d['last_message_at'] ?: $d['created_at'])) ?>
      </p>
    </a>
  <?php endforeach; endif; ?>
</div>
<?php endif; ?>

<?php /* ---------------------------------------------------------------- case thread */ ?>
<?php if ($viewing): ?>
<div class="drawer-overlay">
  <div class="drawer-content dsp-drawer">
    <div class="drawer-header">
      <div>
        <h3 class="drawer-title"><?= e(DisputeService::ref((int) $viewing['id'])) ?></h3>
        <div style="margin-top:6px;"><?= $statusBadge($viewing) ?></div>
      </div>
      <a href="/dashboard.php?page=disputes&amp;filter=<?= e($filter) ?>" class="drawer-close" aria-label="Close">&times;</a>
    </div>

    <?php if ($error): ?><div class="error-msg"><?= e($error) ?></div><?php endif; ?>

    <div class="card drawer-card dsp-case">
      <p class="dsp-case-subject"><?= e($viewing['subject']) ?></p>
      <div class="dsp-case-grid">
        <span>Lessor</span><strong><?= e($lessorName($viewing)) ?></strong>
        <span>Email</span><strong class="dsp-break"><?= e($viewing['email']) ?></strong>
        <?php if (!empty($viewing['phone'])): ?><span>Phone</span><strong><?= e($viewing['phone']) ?></strong><?php endif; ?>
        <span>Account</span><span><?= $accountBadge((string) $viewing['account_status']) ?></span>
        <?php if ($viewingDormant): ?>
          <span>Why dormant</span><strong><?= e($viewingDormant['reason']) ?></strong>
          <span>Dormant for</span><strong><?= e(DisputeService::duration((int) $viewingDormant['days'])) ?>
            <span class="text-muted">(since <?= e(date('M j, Y', strtotime((string) $viewingDormant['since']))) ?>)</span></strong>
        <?php endif; ?>
        <span>Category</span><strong><?= e($categories[$viewing['category']] ?? 'Other') ?></strong>
        <span>Opened</span><strong><?= e($fmt($viewing['created_at'])) ?> by <?= $viewing['opened_by_role'] === 'lessor' ? 'lessor' : 'admin' ?></strong>
      </div>
      <a class="btn-link dsp-small-link" href="/dashboard.php?page=lessors&amp;review=<?= (int) $viewing['lessor_id'] ?>">View lessor documents →</a>
    </div>

    <p class="drawer-section-title">Conversation</p>
    <div class="dsp-thread" id="dspThread">
      <?php foreach ($messages as $m):
        if ((int) $m['is_system'] === 1): ?>
          <div class="dsp-system"><?= nl2br(e($m['body'])) ?><span><?= e($fmt($m['created_at'])) ?></span></div>
        <?php continue; endif;
        $mine = $m['sender_role'] === 'superadmin'; ?>
        <div class="dsp-msg <?= $mine ? 'me' : 'them' ?>">
          <p class="dsp-msg-who"><?= $mine ? 'Pwestora Admin' : e($m['company_name'] ?: $m['full_name'] ?: 'Lessor') ?></p>
          <div class="dsp-msg-body"><?= nl2br(e($m['body'])) ?>
            <?php if (!empty($m['attachment_path'])): ?>
              <a class="dsp-attach" href="<?= e(upload_url($m['attachment_path'])) ?>" target="_blank" rel="noopener">
                <i class="ico ico-file-earmark-text"></i> View attachment
              </a>
            <?php endif; ?>
          </div>
          <p class="dsp-msg-time"><?= e($fmt($m['created_at'])) ?></p>
        </div>
      <?php endforeach; ?>
    </div>

    <?php if ($viewing['status'] === 'open'): ?>
      <form method="POST" enctype="multipart/form-data" class="dsp-reply">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="reply">
        <input type="hidden" name="dispute_id" value="<?= (int) $viewing['id'] ?>">
        <div class="field">
          <label for="dspReplyBody">Reply to lessor</label>
          <textarea id="dspReplyBody" name="body" rows="3" maxlength="<?= DisputeService::MAX_BODY ?>" required placeholder="Ask for documents, explain the issue, or answer the lessor…"></textarea>
        </div>
        <div class="dsp-reply-row">
          <label class="dsp-file"><i class="ico ico-folder2-open"></i> <span class="dsp-file-name">Attach file (optional)</span>
            <input type="file" name="attachment" accept=".pdf,.jpg,.jpeg,.png,.webp">
          </label>
          <button type="submit" class="btn btn-primary dsp-btn"><i class="ico ico-send-fill"></i> Send</button>
        </div>
      </form>

      <p class="drawer-section-title" style="margin-top:22px;">Decision</p>
      <form method="POST" class="card drawer-card dsp-decide" onsubmit="return dspConfirmDecision(this);">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="resolve">
        <input type="hidden" name="dispute_id" value="<?= (int) $viewing['id'] ?>">
        <div class="dsp-choice">
          <label class="dsp-choice-opt is-good"><input type="radio" name="resolution" value="reinstated" required>
            <span><strong>Reinstate account</strong><small>Lessor can log in and use the dashboard again.</small></span></label>
          <label class="dsp-choice-opt is-bad"><input type="radio" name="resolution" value="upheld">
            <span><strong>Uphold suspension</strong><small>Account stays dormant. The case is closed.</small></span></label>
        </div>
        <div class="field">
          <label for="dspNote">Note to lessor (optional)</label>
          <textarea id="dspNote" name="note" rows="2" maxlength="1000" placeholder="Reason or instructions — included in the email."></textarea>
        </div>
        <button type="submit" class="btn btn-primary w-100 dsp-btn">Save decision</button>
      </form>
    <?php else: ?>
      <div class="card drawer-card dsp-closed">
        <strong><?= $viewing['resolution'] === 'reinstated' ? 'Account reinstated' : 'Suspension upheld' ?></strong>
        <span><?= e($fmt($viewing['resolved_at'])) ?></span>
        <?php if (!empty($viewing['resolution_note'])): ?><p><?= nl2br(e($viewing['resolution_note'])) ?></p><?php endif; ?>
      </div>
    <?php endif; ?>
  </div>
</div>
<?php endif; ?>

<?php /* ---------------------------------------------------------------- open dispute form */ ?>
<?php if ($composing): ?>
<div class="drawer-overlay">
  <div class="drawer-content dsp-drawer">
    <div class="drawer-header">
      <h3 class="drawer-title">Open a Dispute</h3>
      <a href="/dashboard.php?page=disputes" class="drawer-close" aria-label="Close">&times;</a>
    </div>
    <p class="text-muted dsp-sub" style="margin-bottom:16px;">Start a conversation with a dormant lessor — e.g. explain why the account was suspended and what they must submit to be reinstated.</p>

    <?php if ($error): ?><div class="error-msg"><?= e($error) ?></div><?php endif; ?>

    <?php if (!$dormantLessors): ?>
      <div class="card drawer-card dsp-empty"><p>There are no dormant lessor accounts right now.</p></div>
    <?php else: ?>
      <form method="POST" enctype="multipart/form-data">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="open">
        <div class="field">
          <label for="dspLessor">Dormant lessor</label>
          <select id="dspLessor" name="lessor_id" required>
            <option value="">Choose a lessor…</option>
            <?php foreach ($dormantLessors as $l): $has = !empty($l['open_dispute_id']); $di = $dormantById[(int) $l['id']] ?? null; ?>
              <option value="<?= (int) $l['id'] ?>" <?= $has ? 'disabled' : '' ?> <?= $preLessor === (int) $l['id'] && !$has ? 'selected' : '' ?>>
                <?= e(($l['company_name'] ?: $l['full_name']) . ' — ' . $l['email']) ?><?= $di ? e(' · dormant ' . DisputeService::duration((int) $di['days'])) : '' ?><?= $has ? ' (already has an open dispute)' : '' ?>
              </option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="field">
          <label for="dspCategory">Category</label>
          <select id="dspCategory" name="category" required>
            <?php foreach ($categories as $k => $label): ?>
              <option value="<?= e($k) ?>" <?= ($_POST['category'] ?? '') === $k ? 'selected' : '' ?>><?= e($label) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="field">
          <label for="dspSubject">Subject</label>
          <input id="dspSubject" type="text" name="subject" maxlength="150" required value="<?= e($_POST['subject'] ?? '') ?>" placeholder="e.g. Expired business permit">
        </div>
        <div class="field">
          <label for="dspBody">Message</label>
          <textarea id="dspBody" name="body" rows="5" maxlength="<?= DisputeService::MAX_BODY ?>" required placeholder="Explain the issue and what the lessor needs to do."><?= e($_POST['body'] ?? '') ?></textarea>
        </div>
        <div class="field">
          <label class="dsp-file"><i class="ico ico-folder2-open"></i> <span class="dsp-file-name">Attach file (optional · PDF/image, max 5 MB)</span>
            <input type="file" name="attachment" accept=".pdf,.jpg,.jpeg,.png,.webp">
          </label>
        </div>
        <button type="submit" class="btn btn-primary w-100 dsp-btn"><i class="ico ico-send-fill"></i> Open dispute &amp; notify lessor</button>
      </form>
    <?php endif; ?>
  </div>
</div>
<?php endif; ?>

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
  document.body.style.overflow = document.querySelector('.drawer-overlay') ? 'hidden' : '';
})();
function dspConfirmDecision(form) {
  var r = form.querySelector('input[name=resolution]:checked');
  if (!r) return false;
  return confirm(r.value === 'reinstated'
    ? 'Reinstate this lessor account? They will be able to log in again.'
    : 'Uphold the suspension and close this dispute?');
}
</script>
