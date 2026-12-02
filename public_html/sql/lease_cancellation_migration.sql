-- 7-Day Pre-Occupancy Lease Cancellation Migration
-- Run this in phpMyAdmin / MySQL on your Pwestora database.

ALTER TABLE `tenants`
  MODIFY COLUMN `status` ENUM('active','grace_period','overdue','expired','terminated','lease_ended','cancelled') NOT NULL DEFAULT 'active',
  ADD COLUMN IF NOT EXISTS `has_taken_possession` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `possession_confirmed_at` DATETIME NULL,
  ADD COLUMN IF NOT EXISTS `cancelled_at` DATETIME NULL,
  ADD COLUMN IF NOT EXISTS `cancellation_reason` TEXT NULL,
  ADD COLUMN IF NOT EXISTS `cancelled_contract_version` INT NULL,
  ADD COLUMN IF NOT EXISTS `is_notarized` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `notarized_contract_path` VARCHAR(255) NULL;

CREATE TABLE IF NOT EXISTS `lease_cancellations` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `tenant_id` INT NOT NULL,
  `application_id` INT NULL,
  `property_id` INT NOT NULL,
  `lessor_id` INT NOT NULL,
  `lessee_id` INT NOT NULL,
  `contract_version` INT NOT NULL DEFAULT 1,
  `reason` TEXT NOT NULL,
  `status` VARCHAR(32) NOT NULL DEFAULT 'lease_ended',
  `fully_executed_at` DATETIME NULL,
  `cancelled_at` DATETIME NOT NULL,
  `unit_released` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_lc_tenant` (`tenant_id`),
  KEY `idx_lc_property` (`property_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
