-- Multi-file verification document upload + Profile Document Library migration
-- 1. Widens the 4 document path columns on `applications` from VARCHAR(255) to TEXT
-- 2. Adds the 4 document path columns (`TEXT NULL`) on `users` for the Profile Document Library

ALTER TABLE `applications`
  MODIFY COLUMN `valid_id_path` TEXT NULL,
  MODIFY COLUMN `sec_dti_path` TEXT NULL,
  MODIFY COLUMN `business_permit_path` TEXT NULL,
  MODIFY COLUMN `bir_cert_path` TEXT NULL;

ALTER TABLE `users`
  ADD COLUMN IF NOT EXISTS `valid_id_path` TEXT NULL,
  ADD COLUMN IF NOT EXISTS `sec_dti_path` TEXT NULL,
  ADD COLUMN IF NOT EXISTS `business_permit_path` TEXT NULL,
  ADD COLUMN IF NOT EXISTS `bir_cert_path` TEXT NULL;
