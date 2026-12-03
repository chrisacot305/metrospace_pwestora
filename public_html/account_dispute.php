<?php
/**
 * account_dispute.php — Dormant (suspended / rejected) lessors file and follow up an
 * account dispute with the SuperAdmin.
 * Entry point only: the logic lives in app/Controllers/AccountDisputeController.php (show).
 */
require __DIR__ . '/app/init.php';

(new App\Controllers\AccountDisputeController())->show();
