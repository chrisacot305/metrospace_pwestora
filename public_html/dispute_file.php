<?php
/**
 * dispute_file.php — protected viewer for account-dispute evidence (?file=).
 * Entry point only: the logic lives in app/Controllers/DocumentController.php (disputeFile).
 */
require __DIR__ . '/app/init.php';

(new App\Controllers\DocumentController())->disputeFile();
