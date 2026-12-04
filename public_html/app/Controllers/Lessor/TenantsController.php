<?php
namespace App\Controllers\Lessor;

use App\Core\Controller;
use App\Core\Csrf;
use App\Models\TenantModel;
use App\Services\LeaseChecklist;
use App\Services\RentBillingService;
use App\Services\SrfService;
use DateTime;

/**
 * Lessor → Tenants (was modules/tenants.php)
 * Roster with lease status, negotiated checklist, counter-offers and next due date.
 */
final class TenantsController extends Controller
{
    public function handle(array $user): array
    {
        $LEASE_CHECKLIST_ITEMS = LeaseChecklist::items();
        $lessorId = (int) $user['id'];
        $error = '';
        $srfNotice = match ($_GET['msg'] ?? '') {
            'srf_approved' => 'Security Request Form approved. The tenant has been notified.',
            'srf_declined' => 'Security Request Form declined. The tenant has been notified.',
            'srf_uploaded' => 'Signed SRF Copy uploaded. The tenant can now view and download it in the app.',
            default => '',
        };
        $tenantsModel = new TenantModel($this->pdo);

        // Security Request Form (SRF) actions
        if ($this->isPost() && in_array((string) ($_POST['action'] ?? ''), ['approve_srf', 'decline_srf', 'upload_signed_srf'], true)) {
            Csrf::check();
            $srfAction = (string) $_POST['action'];
            $srfId = (int) ($_POST['srf_id'] ?? 0);
            if ($srfAction === 'approve_srf' || $srfAction === 'decline_srf') {
                $decision = $srfAction === 'approve_srf' ? 'approved' : 'declined';
                $remarks = (string) ($_POST['lessor_remarks'] ?? '');
                $res = SrfService::review($this->pdo, $srfId, $lessorId, $decision, $remarks);
                if ($res['ok']) {
                    $this->redirect('/dashboard.php?page=tenants&msg=' . ($decision === 'approved' ? 'srf_approved' : 'srf_declined') . '#srf-section');
                }
                $error = $res['error'];
            } elseif ($srfAction === 'upload_signed_srf') {
                $res = SrfService::uploadSignedCopy($this->pdo, $srfId, $lessorId, $_FILES['signed_srf_file'] ?? []);
                if ($res['ok']) {
                    $this->redirect('/dashboard.php?page=tenants&msg=srf_uploaded#srf-section');
                }
                $error = $res['error'];
            }
        }

        // End lease / eviction (Post-Redirect-Get)
        if ($this->isPost() && ($_POST['action'] ?? '') === 'evict') {
            Csrf::check();
            $evictId = (int) ($_POST['tenant_id'] ?? 0);
            try {
                // Formally terminate lease & execute eviction (status = terminated)
                $tenantsModel->terminateLease($evictId, $lessorId);
                $this->redirect('/dashboard.php?page=tenants&msg=evicted');
            } catch (\Throwable $e) {
                error_log('Eviction failed: ' . $e->getMessage());
                $error = 'Failed to process eviction — the error has been logged. Please try again.';
            }
        }

        $tenants = $tenantsModel->rosterForLessor($lessorId);
        $contractStatuses = (new \App\Models\LeaseContractModel($this->pdo))->statusesForLessor($lessorId);
        $billingService = new RentBillingService($this->pdo);

        $now = new DateTime();
        $totalActive = count($tenants);
        $expiringSoon = 0;
        $monthlyRentTotal = 0;

        foreach ($tenants as &$t) {
            $billing = $billingService->compute($t, false);
            $hasContract = in_array((string) ($t['contract_status'] ?? ''), ['finalized', 'accepted'], true);

            $t['rent'] = (float) $billing['base_rent'];
            $monthlyRentTotal += $t['rent'];

            $effectiveStart = ($hasContract && !empty($t['contract_start_date']))
                ? $t['contract_start_date']
                : (!empty($t['start_date']) ? $t['start_date'] : $t['created_at']);
            $effectiveEnd = ($hasContract && !empty($t['contract_end_date']))
                ? $t['contract_end_date']
                : ($t['end_date'] ?? null);
            $effectiveTerm = ($hasContract && (int) ($t['contract_term_months'] ?? 0) > 0)
                ? (int) $t['contract_term_months']
                : (int) ($t['term_months'] ?? 0);

            $t['term_months']  = $effectiveTerm;
            $t['lease_end']    = $effectiveEnd ? new DateTime($effectiveEnd) : null;
            $t['status_label'] = 'Active';
            $t['status_style'] = 'background:var(--success-soft); color:var(--success);';
            $t['move_in_date'] = new DateTime($effectiveStart);

            if ($t['lease_end']) {
                $daysLeft = (int) $now->diff($t['lease_end'])->format('%r%a');
                if ($daysLeft <= 30 && $daysLeft >= 0) {
                    $expiringSoon++;
                    $t['status_label'] = 'Expiring (' . $daysLeft . 'd)';
                    $t['status_style'] = 'background:var(--warning-soft); color:var(--warning);';
                } elseif ($daysLeft < 0) {
                    $t['status_label'] = 'Lease ended';
                    $t['status_style'] = 'background:var(--bg); color:var(--ink-500);';
                }
            } elseif ($effectiveTerm > 0) {
                $end = (clone $t['move_in_date']);
                $end->modify('+' . $effectiveTerm . ' months');
                $t['lease_end'] = $end;

                $daysLeft = (int) $now->diff($end)->format('%r%a');
                if ($daysLeft <= 30 && $daysLeft >= 0) {
                    $expiringSoon++;
                    $t['status_label'] = 'Expiring (' . $daysLeft . 'd)';
                    $t['status_style'] = 'background:var(--warning-soft); color:var(--warning);';
                } elseif ($daysLeft < 0) {
                    $t['status_label'] = 'Lease ended';
                    $t['status_style'] = 'background:var(--bg); color:var(--ink-500);';
                }
            }

            $rawTenantStatus = strtolower((string) ($t['status'] ?? $t['tenant_status'] ?? ''));
            if (in_array($rawTenantStatus, ['lease_ended', 'cancelled'], true)) {
                $t['status_label'] = 'Lease ended';
                $t['status_style'] = 'background:var(--bg); color:var(--ink-500);';
            } elseif (!empty($billing['is_terminated'])) {
                $t['status_label'] = 'Terminated / Evicted';
                $t['status_style'] = 'background:var(--error-soft, #fee2e2); color:var(--error); font-weight:700;';
            } elseif (!empty($billing['is_pre_eviction'])) {
                if (!empty($billing['is_cure_expired'])) {
                    $t['status_label'] = 'Pre-Eviction Expired';
                    $t['status_style'] = 'background:#fef2f2; color:#b91c1c; border:1px solid #f87171; font-weight:700;';
                } else {
                    $days = (int) ($billing['pre_eviction_days_remaining'] ?? 5);
                    $t['status_label'] = 'Pre-Eviction (' . $days . 'd left)';
                    $t['status_style'] = 'background:#fef3c7; color:#92400e; border:1px solid #fde68a; font-weight:700;';
                }
            } elseif (!empty($billing['is_eviction'])) {
                $t['status_label'] = 'Pre-Eviction Notice';
                $t['status_style'] = 'background:var(--error-soft, #fee2e2); color:var(--error);';
            }

            $t['last_payment_date']    = !empty($billing['last_paid_at'])
                ? new DateTime($billing['last_paid_at'])
                : (!empty($t['last_paid_at']) ? new DateTime($t['last_paid_at']) : null);
            $t['billing']              = $billing;
            $t['is_overdue']           = (bool) $billing['is_overdue'];
            $t['is_grace_period']      = (bool) $billing['is_grace_period'];
            $t['grace_days_remaining'] = (int) $billing['grace_days_remaining'];

            if ($t['status_label'] === 'Lease ended' && $billing['outstanding_rent_total'] <= 0.009) {
                $t['next_due_date'] = null;
                $t['is_overdue']    = false;
            } else {
                $t['next_due_date'] = $billing['active_due_date_obj'];
            }

            $negotiation = [];
            if (!empty($t['checklist_negotiation'])) {
                $decoded = json_decode($t['checklist_negotiation'], true);
                if (is_array($decoded)) $negotiation = $decoded;
            }

            $clauseKeys = array_filter(array_keys($negotiation), function ($k) { return $k !== 'messages'; });
            $totalClauses = !empty($clauseKeys) ? count($clauseKeys) : count($LEASE_CHECKLIST_ITEMS);
            $counterOffers = [];
            $agreedCount = 0;

            if (empty($clauseKeys)) {
                $agreedCount = $totalClauses;
            } else {
                foreach ($clauseKeys as $key) {
                    $clauseStatus = $negotiation[$key];
                    $isAgreed = true;
                    $note = '';
                    if (is_array($clauseStatus)) {
                        $isAgreed = !isset($clauseStatus['agreed']) || $clauseStatus['agreed'] === true || $clauseStatus['agreed'] === 1 || $clauseStatus['agreed'] === 'true';
                        $note = trim($clauseStatus['rebuttal_note'] ?? $clauseStatus['counter_note'] ?? $clauseStatus['note'] ?? '');
                    }
                    if (!$isAgreed || !empty($note)) {
                        $label = $LEASE_CHECKLIST_ITEMS[$key]['label'] ?? ucwords(str_replace('_', ' ', $key));
                        $counterOffers[] = [
                            'key'   => $key,
                            'label' => $label,
                            'note'  => !empty($note) ? $note : 'Counter-offer proposed.',
                        ];
                    } else {
                        $agreedCount++;
                    }
                }
            }
            $t['checklist_total'] = $totalClauses;
            $t['checklist_agreed'] = $agreedCount;
            $t['counter_offers'] = $counterOffers;
            $t['negotiation'] = $negotiation;
        }
        unset($t);

        // Transaction history for the "History" popup (payments, deposits, installments, violations).
        $tenantHistory = [];
        try {
            $allHistory = (new \App\Models\TenantHistoryModel($this->pdo))->forLessor($lessorId);
            foreach ($tenants as $t) {
                $tid = (int) $t['id'];
                $tenantHistory[$tid] = [
                    'tenant'   => (string) $t['tenant_name'],
                    'business' => (string) ($t['business_name'] ?? ''),
                    'property' => (string) ($t['property_name'] ?? ''),
                    'events'   => $allHistory[$tid]['events'] ?? [],
                    'summary'  => $allHistory[$tid]['summary'] ?? ['paid' => 0, 'pending' => 0, 'held' => 0, 'unpaid' => 0, 'strikes' => 0],
                ];
            }
        } catch (\Throwable $e) {
            error_log('Tenant history failed: ' . $e->getMessage());
        }

        $viewTermsId = isset($_GET['view_terms']) ? (int) $_GET['view_terms'] : null;
        $viewingTenant = null;
        $viewingTenantDocs = [];
        if ($viewTermsId) {
            foreach ($tenants as $t) {
                if ((int) $t['id'] === $viewTermsId) { $viewingTenant = $t; break; }
            }
            if ($viewingTenant) {
                $parseDocList = static function ($raw): array {
                    if (empty($raw)) return [];
                    $str = trim((string) $raw);
                    if ($str === '') return [];
                    if ($str[0] === '[') {
                        $decoded = json_decode($str, true);
                        if (is_array($decoded)) {
                            return array_values(array_filter(array_map('strval', $decoded)));
                        }
                    }
                    return [$str];
                };
                $uRow = [];
                $aRow = [];
                $vLesseeId = (int) ($viewingTenant['lessee_id'] ?? 0);
                $vAppId    = (int) ($viewingTenant['application_id'] ?? 0);
                if ($vLesseeId > 0) {
                    try {
                        $st = $this->pdo->prepare("SELECT valid_id_path, sec_dti_path, business_permit_path, bir_cert_path FROM users WHERE id = ?");
                        $st->execute([$vLesseeId]);
                        $uRow = $st->fetch(\PDO::FETCH_ASSOC) ?: [];
                    } catch (\Throwable $e) {}
                }
                if ($vAppId > 0) {
                    try {
                        $st = $this->pdo->prepare("SELECT valid_id_path, sec_dti_path, business_permit_path, bir_cert_path FROM applications WHERE id = ?");
                        $st->execute([$vAppId]);
                        $aRow = $st->fetch(\PDO::FETCH_ASSOC) ?: [];
                    } catch (\Throwable $e) {}
                }
                foreach (['valid_id_path', 'sec_dti_path', 'business_permit_path', 'bir_cert_path'] as $col) {
                    $list = $parseDocList($aRow[$col] ?? null);
                    if (empty($list)) $list = $parseDocList($uRow[$col] ?? null);
                    $viewingTenantDocs[$col] = $list;
                }
            }
        }

        $srfRequests = SrfService::listForLessor($this->pdo, $lessorId);
        $pendingSrfCount = 0;
        foreach ($srfRequests as $sr) {
            if (strtolower((string) ($sr['status'] ?? '')) === 'pending') {
                $pendingSrfCount++;
            }
        }

        unset($tenantsModel);
        return $this->view('lessor/tenants', get_defined_vars());
    }
}
