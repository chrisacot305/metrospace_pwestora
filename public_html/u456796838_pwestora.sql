-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Dec 02, 2026 at 02:16 PM
-- Server version: 11.8.9-MariaDB-log
-- PHP Version: 7.2.34

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `u456796838_pwestora`
--

-- --------------------------------------------------------

--
-- Table structure for table `applications`
--

CREATE TABLE `applications` (
  `id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `lessee_id` int(11) DEFAULT NULL,
  `tenant_name` varchar(150) NOT NULL,
  `business_name` varchar(150) DEFAULT NULL,
  `term_months` int(11) NOT NULL,
  `rent` decimal(12,2) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `submitted_at` datetime NOT NULL DEFAULT current_timestamp(),
  `checklist_negotiation` longtext DEFAULT NULL,
  `lessor_rebuttal` text DEFAULT NULL,
  `rebuttal_at` datetime DEFAULT NULL,
  `valid_id_path` varchar(255) DEFAULT NULL,
  `sec_dti_path` varchar(255) DEFAULT NULL,
  `business_permit_path` varchar(255) DEFAULT NULL,
  `bir_cert_path` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `applications`
--

INSERT INTO `applications` (`id`, `property_id`, `lessor_id`, `lessee_id`, `tenant_name`, `business_name`, `term_months`, `rent`, `status`, `submitted_at`, `checklist_negotiation`, `lessor_rebuttal`, `rebuttal_at`, `valid_id_path`, `sec_dti_path`, `business_permit_path`, `bir_cert_path`) VALUES
(4, 1, 2, NULL, 'Chris Daniel Acot', 'Kapegaduhon', 24, 7000.00, 'rejected', '2026-09-06 14:15:34', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 1, 2, NULL, 'Daniel Pastor', 'Angels Hotdog', 24, 7000.00, 'approved', '2026-09-06 15:01:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, 1, 2, 12, 'Jake Peralta', 'BabyCakes', 12, 2500.00, 'approved', '2026-09-07 10:01:14', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, 1, 2, 17, 'Charmain Acot', 'MangJuan Store', 12, 4500.00, 'rejected', '2026-09-14 11:25:32', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(8, 1, 2, 17, 'Charmain Acot', 'Perfume Treats', 12, 1500.00, 'approved', '2026-09-14 12:03:45', '{\"security_deposit\":{\"agreed\":false,\"rebuttal_note\":\"Is it ok that I will pay 1 month rent? becuase this is beyond my cost and my budget is limited. I hope you will understand, Thankyou.\"},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"messages\":[{\"sender\":\"lessee\",\"sender_name\":\"Charmain Acot\",\"message\":\"Yes I assure you that!\",\"sent_at\":\"2026-09-14 12:18:27\"}]}', 'Yes but how I can assure that you are really will be consistent tenant', '2026-09-14 12:09:00', NULL, NULL, NULL, NULL),
(9, 5, 2, NULL, 'Jeremy Gonzales', 'Uncle Brew (General / Other)', 36, 3000.00, 'rejected', '2026-09-28 09:51:22', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"General / Other\",\"target_move_in\":\"2026-10-30\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(10, 4, 2, NULL, 'Jeremy Gonzales', 'Bilbalos (Food & Beverage)', 24, 5000.00, 'pending', '2026-09-28 10:00:07', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-10-31\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(11, 5, 2, NULL, 'Jeremy Gonzales', 'Uncle Bro (Retail & Fashion)', 36, 3000.00, 'approved', '2026-09-28 10:46:07', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Retail & Fashion\",\"target_move_in\":\"2026-10-23\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/11/valid_id_5d6fea2e.jpeg', 'uploads/applications/11/sec_dti_f595cc1b.jpg', 'uploads/applications/11/business_permit_e790c688.jpg', 'uploads/applications/11/bir_cert_f728a3fe.jpg'),
(12, 4, 2, 30, 'Chris Acot', 'Uncle Brew (Food & Beverage)', 36, 5000.00, 'approved', '2026-10-12 15:59:14', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-10-29\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/12/valid_id_26941a09.png', 'uploads/applications/12/sec_dti_ca079bb1.jpg', 'uploads/applications/12/business_permit_2ca71dc8.jpg', 'uploads/applications/12/bir_cert_b1e10337.jpg'),
(13, 5, 2, 30, 'Chris Acot', 'Gether\'s (Food & Beverage)', 6, 3000.00, 'approved', '2026-10-19 04:47:17', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-02\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/13/valid_id_6a627626.png', 'uploads/applications/13/sec_dti_59c55658.jpg', 'uploads/applications/13/business_permit_dc239f57.jpg', 'uploads/applications/13/bir_cert_cfc6b282.jpg'),
(14, 5, 2, 31, 'Anton', 'Gether (Food & Beverage)', 12, 3000.00, 'pending', '2026-10-19 05:12:49', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":false,\"rebuttal_note\":\"\"},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-02\",\"fitout_grace_requested\":false}}', NULL, NULL, 'uploads/applications/14/valid_id_eb9b81e2.jpg', 'uploads/applications/14/sec_dti_2d627cea.jpg', 'uploads/applications/14/business_permit_b95220ab.jpg', 'uploads/applications/14/bir_cert_0b19195a.jpg'),
(15, 5, 2, 32, 'Roger Intong', 'Uncle Brew (Food & Beverage)', 24, 3000.00, 'approved', '2026-10-19 08:00:44', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-19\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/15/valid_id_bc84cfc8.jpg', 'uploads/applications/15/sec_dti_6da6191c.jpg', 'uploads/applications/15/business_permit_95663299.jpg', 'uploads/applications/15/bir_cert_86f71bce.jpg'),
(16, 4, 2, 12, 'Jake Peralta', 'Uncle Dog Food (Food & Beverage)', 36, 5000.00, 'approved', '2026-10-20 15:26:58', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-30\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/16/valid_id_1d60f3ec.jpg', 'uploads/applications/16/sec_dti_3af16ec0.jpg', 'uploads/applications/16/business_permit_6cb74fc0.jpg', 'uploads/applications/16/bir_cert_7375d510.jpg'),
(17, 7, 34, NULL, 'Barbie Demor', 'Kylie\'s Cosmetic Retail', 12, 100000.00, 'approved', '2026-10-20 16:48:02', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(18, 7, 34, NULL, 'Melova Heim', 'Colourette Cosmetics', 12, 100000.00, 'pending', '2026-10-20 16:52:44', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(19, 7, 34, NULL, 'Melova Heim', 'Colourette Cosmetics', 12, 100000.00, 'rejected', '2026-10-20 16:53:32', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(20, 7, 34, NULL, 'Melova Heim', 'Colourette Cosmetics', 12, 100000.00, 'rejected', '2026-10-20 16:53:37', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(21, 7, 34, NULL, 'Hemish Hems', 'Cloud Center', 12, 150000.00, 'pending', '2026-10-20 17:00:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(22, 7, 34, NULL, 'Anton Corrales', 'Minev Corp', 12, 150000.00, 'approved', '2026-10-20 17:29:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(23, 8, 34, NULL, 'Alice Hitch', 'Nerva VA', 12, 50000.00, 'approved', '2026-10-20 18:55:54', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(25, 8, 34, NULL, 'Hemish Hems', 'Potato', 4, 40000.00, 'approved', '2026-10-21 00:36:42', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(29, 8, 34, 32, 'Roger Intong', 'Mrs.  DiWHY (Food & Beverage)', 24, 200000.00, 'approved', '2026-10-22 00:19:31', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-23\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/29/valid_id_3fa152cd.jpg', 'uploads/applications/29/sec_dti_693f860a.jpg', 'uploads/applications/29/business_permit_feb68a17.jpg', 'uploads/applications/29/bir_cert_42bbf25e.jpg'),
(30, 4, 2, 40, 'Sanji Santos', 'BabyCakes', 36, 5000.00, 'approved', '2026-10-27 15:21:00', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-10\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/30/valid_id_8f5446bb.jpg', 'uploads/applications/30/sec_dti_2b392306.jpg', 'uploads/applications/30/business_permit_f0643aba.jpg', 'uploads/applications/30/bir_cert_2f873f44.jpg'),
(31, 17, 34, 32, 'Roger Intong', 'Guild Devata', 6, 250000.00, 'rejected', '2026-10-28 02:43:19', '{\"security_deposit\":{\"agreed\":false,\"rebuttal_note\":\"\"},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-11\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(32, 19, 2, 41, 'Dave M', 'GoodItems', 36, 15000.00, 'approved', '2026-10-28 04:43:13', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"General \\/ Other\",\"target_move_in\":\"2026-11-11\",\"fitout_grace_requested\":true},\"messages\":[{\"sender\":\"lessor\",\"sender_name\":\"Lessor\",\"message\":\"hello\",\"sent_at\":\"2026-10-28 04:45:58\"},{\"sender\":\"lessee\",\"sender_name\":\"Dave M\",\"message\":\"pwede ka ayu sng monthly payment\",\"sent_at\":\"2026-10-28 04:46:26\"}]}', 'hello', '2026-10-28 04:45:58', NULL, NULL, 'uploads/applications/32/business_permit_95a72f18.jpg', NULL),
(33, 19, 2, 42, 'Zoro', 'Uncle coffee Shop', 24, 15000.00, 'approved', '2026-10-28 06:59:51', '{\"security_deposit\":{\"agreed\":false,\"rebuttal_note\":\"pwede 1 month lang\"},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-11\",\"fitout_grace_requested\":true},\"messages\":[{\"sender\":\"lessor\",\"sender_name\":\"Lessor\",\"message\":\"Can we meet up\",\"sent_at\":\"2026-10-28 07:00:55\"},{\"sender\":\"lessee\",\"sender_name\":\"Zoro\",\"message\":\"where?\",\"sent_at\":\"2026-10-28 07:01:55\"}]}', 'Can we meet up', '2026-10-28 07:00:55', NULL, NULL, NULL, NULL),
(34, 1, 2, 45, 'Raymundo Sudo', 'LaSole Avenue', 36, 2000.00, 'rejected', '2026-11-09 22:42:35', '{\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-24\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(35, 1, 2, 45, 'Raymundo Sudo', 'LaSole Avenue', 36, 2000.00, 'pending', '2026-11-09 22:46:14', '{\"security_deposit\":{\"agreed\":false,\"rebuttal_note\":\"is it okay that I will pay the first month for now?\"},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null},\"lease_term\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance\":{\"agreed\":true,\"rebuttal_note\":null},\"subleasing\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance_compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-24\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(36, 21, 2, 18, 'James Bondey', 'Sole Society', 36, 15000.00, 'approved', '2026-11-15 10:21:51', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":true,\"rebuttal_note\":null},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Services & Care\",\"target_move_in\":\"2026-11-29\",\"fitout_grace_requested\":true}}', NULL, NULL, 'uploads/applications/36/valid_id_5cb01b12d0187eec.png', 'uploads/applications/36/sec_dti_94a90b9fbb6165a7.png', 'uploads/applications/36/business_permit_2f6a307cbe70c1bb.png', 'uploads/applications/36/bir_cert_71ad4fe2f0b9422a.png'),
(37, 21, 2, 18, 'James Bondey', 'meow', 12, 15000.00, 'pending', '2026-11-15 12:41:33', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":true,\"rebuttal_note\":null},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-29\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(38, 21, 2, 45, 'Raymundo Sudo', 'Mahaw', 12, 15000.00, 'rejected', '2026-11-17 17:12:38', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":true,\"rebuttal_note\":null},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-23\",\"fitout_grace_requested\":true},\"messages\":[{\"sender\":\"lessee\",\"sender_name\":\"Raymundo Sudo\",\"message\":\"\\ud83d\\udcc5 TARGET MOVE-IN SCHEDULE PROPOSAL\\n\\nScheduled Turnover Date: December 23, 2026\\nCommercial Space: Commercial Space\\nBusiness Name: Mahaw\\n\\nTarget space turnover and occupancy commencement requested by applicant.\",\"sent_at\":\"2026-11-17 17:12:38\"}]}', NULL, NULL, 'uploads/applications/38/valid_id_3705c16042cb9d3e.jpg', 'uploads/applications/38/sec_dti_3d5fa92e5a064e31.jpg', 'uploads/applications/38/business_permit_80418718e2bfe8d8.jpg', 'uploads/applications/38/bir_cert_87f88577c354b190.png'),
(39, 21, 2, 45, 'Raymundo Sudo', 'Mahaw', 12, 15000.00, 'rejected', '2026-11-17 17:18:31', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":true,\"rebuttal_note\":null},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-02\",\"fitout_grace_requested\":true}}', NULL, NULL, NULL, NULL, NULL, NULL),
(40, 21, 2, 45, 'Raymundo Sudo', 'Mahaw', 12, 15000.00, 'approved', '2026-11-17 17:21:16', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":true,\"rebuttal_note\":null},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-30\",\"fitout_grace_requested\":false}}', NULL, NULL, 'uploads/applications/40/valid_id_8c288673ebb93c44.jpg', 'uploads/applications/40/sec_dti_632ae7c68eb6f70e.png', 'uploads/applications/40/business_permit_183693e265980281.png', 'uploads/applications/40/bir_cert_4db4d9dfbb11cc71.jpg'),
(41, 21, 2, 12, 'Jake Peralta', 'Prettz Café', 12, 15000.00, 'pending', '2026-11-18 10:57:27', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":true,\"rebuttal_note\":null},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-01\"}}', NULL, NULL, NULL, NULL, NULL, NULL),
(42, 26, 46, 45, 'Raymundo Sudo', 'StrawHot Shawarma', 12, 8000.00, 'approved', '2026-11-18 17:03:20', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"meow\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-30\"}}', NULL, NULL, NULL, NULL, NULL, NULL),
(43, 17, 34, 31, 'Anton', 'DailyCafe', 60, 250000.00, 'approved', '2026-11-20 12:50:29', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":false,\"rebuttal_note\":\"No escalation first 2 Years\"},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":false,\"rebuttal_note\":\"\"},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-11-30\"}}', NULL, NULL, NULL, NULL, NULL, NULL),
(44, 26, 46, 12, 'Jake Peralta', 'DIY', 12, 8000.00, 'approved', '2026-11-20 16:16:52', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"meow\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-17\"},\"messages\":[{\"sender\":\"lessor\",\"sender_name\":\"JYP Enterprise\",\"message\":\"sure ka?\",\"sent_at\":\"2026-11-20 16:20:36\"}]}', 'sure ka?', '2026-11-20 16:20:36', NULL, NULL, NULL, 'uploads/applications/44/bir_cert_31cd8b5af855d0e2.jpg'),
(45, 26, 46, 47, 'Glenn Sazon Jr.', 'THIS IS STORE', 12, 1000.00, 'approved', '2026-11-20 17:07:09', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-31\"}}', NULL, NULL, 'uploads/applications/45/valid_id_472a1d0f2d1298da.jpg', 'uploads/applications/45/sec_dti_752babf80117a03e.jpg', 'uploads/applications/45/business_permit_cd857768a1a96fb3.jpg', 'uploads/applications/45/bir_cert_a5ccdf1fc57e6155.jpg'),
(46, 21, 2, 45, 'Raymundo Sudo', 'Dairy Cream', 12, 15000.00, 'pending', '2026-11-21 05:57:04', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":false,\"rebuttal_note\":\"\"},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"front_parking_allocation\":{\"agreed\":false,\"rebuttal_note\":\"make me priority to park\"},\"noise_odor_control\":{\"agreed\":true,\"rebuttal_note\":null},\"operating_hours_security\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-18\"}}', NULL, NULL, 'uploads/applications/46/valid_id_7818ddc2f04521e1.jpg', 'uploads/applications/46/sec_dti_369bf174c43ccbaf.jpg', NULL, NULL),
(47, 20, 2, 45, 'Raymundo Sudo', 'The comapnay', 36, 150000.00, 'approved', '2026-11-21 06:00:12', '{\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":false,\"rebuttal_note\":\"60 DAYS\"},\"insurance\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-28\"},\"messages\":[{\"sender\":\"lessor\",\"sender_name\":\"JM Enterprise\",\"message\":\"45 days lng ni\",\"sent_at\":\"2026-11-21 06:00:59\"}]}', '45 days lng ni', '2026-11-21 06:00:59', NULL, NULL, NULL, NULL),
(48, 26, 46, 12, 'Jake Peralta', 'Aluakbar', 12, 7000.00, 'approved', '2026-12-02 13:46:57', '{\"monthly_rent\":{\"agreed\":false,\"asking_rent\":8000,\"proposed_rent\":7000,\"rebuttal_note\":\"Proposed monthly rent: \\u20b17,000 \\/ mo (Listed: \\u20b18,000 \\/ mo)\"},\"rent_grace_period\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"violations_discipline_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"rent_restructuring_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"pre_occupancy_cancellation_policy\":{\"agreed\":true,\"rebuttal_note\":null,\"is_platform_rule\":true},\"security_deposit\":{\"agreed\":true,\"rebuttal_note\":null},\"rent_escalation\":{\"agreed\":true,\"rebuttal_note\":null},\"use_of_premises\":{\"agreed\":true,\"rebuttal_note\":null},\"maintenance_responsibility\":{\"agreed\":true,\"rebuttal_note\":null},\"no_sublease\":{\"agreed\":true,\"rebuttal_note\":null},\"termination_notice\":{\"agreed\":true,\"rebuttal_note\":null},\"insurance\":{\"agreed\":true,\"rebuttal_note\":null},\"compliance\":{\"agreed\":true,\"rebuttal_note\":null},\"_proposal_meta\":{\"category\":\"Food & Beverage\",\"target_move_in\":\"2026-12-17\"},\"messages\":[{\"sender\":\"lessor\",\"sender_name\":\"JYP Enterprise\",\"message\":\"why?\",\"sent_at\":\"2026-12-02 13:47:14\"},{\"sender\":\"lessee\",\"sender_name\":\"Jake Peralta\",\"message\":\"kay indi ko ka sarang\",\"sent_at\":\"2026-12-02 13:47:35\"},{\"sender\":\"lessor\",\"sender_name\":\"JYP Enterprise\",\"message\":\"ah ok\",\"sent_at\":\"2026-12-02 13:47:57\"}]}', 'ah ok', '2026-12-02 13:47:57', NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` int(11) NOT NULL,
  `actor_id` int(11) DEFAULT NULL,
  `action` varchar(150) NOT NULL,
  `details` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `actor_id`, `action`, `details`, `created_at`) VALUES
(1, 1, 'login', '', '2026-08-21 02:23:42'),
(2, 2, 'register', 'New lessor: Secret', '2026-08-21 02:32:16'),
(3, 1, 'login', '', '2026-08-21 02:32:42'),
(4, 1, 'Approved lessor verification', 'Lessor #2', '2026-08-21 02:33:07'),
(5, 2, 'login', '', '2026-08-21 02:33:40'),
(6, 1, 'login', '', '2026-08-21 02:49:24'),
(7, 2, 'login', '', '2026-08-21 02:50:32'),
(8, 2, 'Submitted property for verification', 'pwestora', '2026-08-21 02:59:19'),
(9, 1, 'login', '', '2026-08-21 02:59:24'),
(10, 1, 'Approved property verification', 'Property #1', '2026-08-21 03:00:01'),
(11, 2, 'login', '', '2026-08-21 03:01:00'),
(12, 1, 'login', '', '2026-08-21 03:05:56'),
(13, 1, 'login', '', '2026-08-21 06:08:33'),
(14, 1, 'login', '', '2026-08-21 06:23:59'),
(15, 2, 'login', '', '2026-08-21 06:24:20'),
(16, 2, 'login', '', '2026-08-21 06:25:29'),
(17, 1, 'login', '', '2026-08-21 06:26:23'),
(18, 2, 'login', '', '2026-08-21 06:29:58'),
(19, 1, 'login', '', '2026-08-21 07:15:23'),
(20, 2, 'login', '', '2026-08-21 07:15:40'),
(21, 2, 'login', '', '2026-08-21 07:20:43'),
(22, 1, 'login', '', '2026-08-21 07:29:06'),
(23, 2, 'login', '', '2026-08-21 07:34:31'),
(24, 1, 'login', '', '2026-08-21 07:38:17'),
(25, 1, 'Suspended user', 'jmantinola54@gmail.com', '2026-08-21 07:38:43'),
(26, 2, 'login', '', '2026-08-21 07:39:04'),
(27, 2, 'login', '', '2026-08-21 07:39:33'),
(28, 1, 'login', '', '2026-08-21 07:39:48'),
(29, 1, 'Active user', 'jmantinola54@gmail.com', '2026-08-21 07:39:51'),
(30, 2, 'login', '', '2026-08-21 07:40:03'),
(31, 1, 'login', '', '2026-08-21 07:42:14'),
(32, 1, 'Sent lessor notice', 'Compliance Notice to 1 lessor(s)', '2026-08-21 07:42:35'),
(33, 2, 'login', '', '2026-08-21 07:44:04'),
(34, 2, 'login', '', '2026-08-21 07:47:49'),
(35, 1, 'login', '', '2026-08-21 07:49:02'),
(36, 1, 'Sent lessor notice', 'Policy Update to 1 lessor(s)', '2026-08-21 07:49:31'),
(37, 2, 'login', '', '2026-08-21 07:49:58'),
(38, 1, 'login', '', '2026-08-21 08:04:11'),
(39, 3, 'Lessee registered via app', 'jm@gmail.com', '2026-08-21 09:27:25'),
(40, 2, 'login', '', '2026-08-21 09:33:10'),
(41, 2, 'Approved application', 'jm', '2026-08-21 09:33:24'),
(42, 2, 'Approved application', 'jm', '2026-08-21 10:02:16'),
(43, 2, 'Advanced maintenance ticket', 'hhh → Under Review', '2026-08-21 10:18:08'),
(44, 2, 'Advanced maintenance ticket', 'hhh → Approved', '2026-08-21 10:18:48'),
(45, 2, 'Advanced maintenance ticket', 'hhh → Contractor Assigned', '2026-08-21 10:44:30'),
(46, 2, 'Advanced maintenance ticket', 'hhh → Scheduled', '2026-08-21 10:44:33'),
(47, 2, 'Advanced maintenance ticket', 'hhh → In Progress', '2026-08-21 10:44:40'),
(48, 2, 'Advanced maintenance ticket', 'hhh → Inspection', '2026-08-21 10:44:45'),
(49, 4, 'register', 'New lessor: gwapo ako', '2026-08-21 14:16:11'),
(50, 4, 'login', '', '2026-08-21 14:16:23'),
(51, 5, 'Lessee registered via app', 'glenn@gmail.com', '2026-08-21 22:11:11'),
(52, 2, 'Issued violation', 'Late Operating Hours — strike 1', '2026-08-22 04:39:09'),
(53, 2, 'Logged rent payment', '₱1000 via Cash', '2026-08-22 04:54:21'),
(54, 2, 'Logged rent payment', '₱1000 via Cash', '2026-08-22 04:54:44'),
(55, 2, 'Issued violation', 'Late Operating Hours — strike 2', '2026-08-22 05:06:46'),
(56, 4, 'login', '', '2026-08-22 06:11:34'),
(57, 1, 'login', '', '2026-08-22 06:14:13'),
(58, 1, 'Approved lessor verification', 'Lessor #4', '2026-08-22 06:14:27'),
(59, 1, 'Suspended user', 'jmantinola54@gmail.com', '2026-08-22 06:14:35'),
(60, 1, 'Active user', 'jmantinola54@gmail.com', '2026-08-22 06:14:37'),
(61, 1, 'login', '', '2026-08-23 06:52:28'),
(62, 2, 'login (OTP verified)', '', '2026-08-23 07:04:55'),
(63, 6, 'register', 'New lessor: Sample', '2026-08-23 07:20:22'),
(64, 1, 'login (OTP verified)', '', '2026-08-23 07:52:00'),
(65, 1, 'Approved lessor verification', 'Lessor #6', '2026-08-23 07:52:15'),
(66, 6, 'login (OTP verified)', '', '2026-08-23 07:55:09'),
(67, 2, 'login (OTP verified)', '', '2026-08-23 07:59:41'),
(68, 1, 'login (OTP verified)', '', '2026-08-23 08:50:49'),
(69, 2, 'login (OTP verified)', '', '2026-08-23 08:58:02'),
(70, 4, 'login (OTP verified)', '', '2026-08-23 13:57:24'),
(71, 4, 'login (OTP verified)', '', '2026-08-23 14:04:18'),
(72, 2, 'login', '', '2026-08-25 04:43:31'),
(73, 1, 'login', '', '2026-08-25 07:42:56'),
(74, 1, 'login', '', '2026-08-25 07:54:33'),
(75, 1, 'login', '', '2026-08-25 07:59:44'),
(76, 2, 'login', '', '2026-08-25 08:00:00'),
(77, 1, 'login', '', '2026-08-25 08:06:35'),
(78, 2, 'login', '', '2026-08-25 08:11:18'),
(79, 2, 'Advanced maintenance ticket', 'hhh → Completed', '2026-08-25 08:11:50'),
(80, 4, 'login', '', '2026-08-25 11:55:47'),
(81, 2, 'login', '', '2026-08-25 12:32:12'),
(82, 4, 'login', '', '2026-08-25 12:35:19'),
(83, 4, 'login', '', '2026-08-26 00:14:09'),
(84, 1, 'login', '', '2026-08-27 00:34:01'),
(85, 2, 'login', '', '2026-08-27 00:34:27'),
(86, 7, 'Lessee registered via app', 'witness.22.15@gmail.com', '2026-08-27 01:01:54'),
(87, 2, 'login', '', '2026-08-27 01:04:15'),
(88, 2, 'Approved application', 'glenn', '2026-08-27 01:04:28'),
(89, 2, 'login', '', '2026-08-27 01:22:10'),
(90, 8, 'Lessee registered via app', 'paolopastorcot305@gmail.com', '2026-08-27 01:36:11'),
(91, 2, 'login', '', '2026-08-27 09:49:01'),
(92, 2, 'login', '', '2026-08-29 01:15:42'),
(93, 4, 'login', '', '2026-09-03 03:51:11'),
(94, 4, 'login', '', '2026-09-03 17:58:22'),
(95, NULL, 'Lessee registered via app', 'chrisdanielacot5226@gmail.com', '2026-09-06 14:14:42'),
(96, NULL, 'Lessee registered via app', 'chrisdaniel305@gmail.com', '2026-09-06 14:56:32'),
(97, 1, 'login', '', '2026-09-06 14:58:28'),
(98, 2, 'login', '', '2026-09-06 15:00:32'),
(99, 2, 'Approved application', 'Daniel Pastor', '2026-09-06 15:01:51'),
(100, 11, 'Lessee registered via app', 'it.prolifemanagement@gmail.com', '2026-09-07 05:34:38'),
(101, 2, 'login', '', '2026-09-07 06:09:36'),
(102, 4, 'login', '', '2026-09-07 06:10:09'),
(103, 12, 'Lessee registered via app', 'jakeperalta@gmail.com', '2026-09-07 10:00:21'),
(104, 2, 'login', '', '2026-09-07 10:02:51'),
(105, 2, 'Approved application', 'Jake Peralta', '2026-09-07 10:03:01'),
(106, 13, 'Lessee registered via app', 'johnsazon@gmail.com', '2026-09-07 13:48:40'),
(107, 2, 'login', '', '2026-09-08 00:45:50'),
(108, 1, 'login', '', '2026-09-08 00:56:29'),
(109, 14, 'Lessee registered via app', 'holt@gmail.com', '2026-09-12 04:33:22'),
(110, 1, 'login', '', '2026-09-12 04:34:22'),
(111, 2, 'login', '', '2026-09-12 04:37:28'),
(112, 2, 'Rejected application', 'Chris Daniel Acot', '2026-09-12 04:37:49'),
(113, NULL, 'register', 'New lessor: KapeNagus2', '2026-09-12 04:46:52'),
(114, NULL, 'register', 'New lessor: KapeNagus2', '2026-09-12 04:47:34'),
(115, NULL, 'login (OTP verified)', '', '2026-09-12 04:48:02'),
(116, 1, 'login', '', '2026-09-12 04:48:15'),
(117, 1, 'Rejected lessor verification', 'Lessor #15', '2026-09-12 04:48:38'),
(118, 1, 'Approved lessor verification', 'Lessor #16', '2026-09-12 04:48:44'),
(119, NULL, 'login', '', '2026-09-12 04:49:00'),
(120, NULL, 'Submitted property for verification', 'KapeNagus2', '2026-09-12 04:51:13'),
(121, 1, 'Approved property verification', 'Property #2', '2026-09-12 04:51:51'),
(122, 1, 'login', '', '2026-09-13 03:17:15'),
(123, 1, 'Suspended user', 'paolopastoracot305@gmail.com', '2026-09-13 03:17:22'),
(124, 17, 'Lessee registered via app', 'charmaine@gmail.com', '2026-09-14 11:12:40'),
(125, 2, 'login', '', '2026-09-14 11:19:22'),
(126, 1, 'login', '', '2026-09-14 11:20:00'),
(127, 2, 'Rejected application', 'Charmain Acot', '2026-09-14 12:02:18'),
(128, 2, 'Sent counter-proposal/rebuttal', 'Charmain Acot', '2026-09-14 12:09:00'),
(129, 2, 'Approved application', 'Charmain Acot', '2026-09-14 12:32:28'),
(130, 2, 'Updated property details', 'Atrium Commercial Plaza', '2026-09-14 12:52:31'),
(131, 18, 'Lessee registered via app', 'james@gmail.com', '2026-09-14 13:05:28'),
(132, 2, 'login', '', '2026-09-15 06:10:05'),
(133, 2, 'login', '', '2026-09-15 07:46:19'),
(134, 2, 'login', '', '2026-09-15 08:51:57'),
(135, 2, 'login', '', '2026-09-19 14:29:03'),
(136, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → Under Review', '2026-09-19 14:29:24'),
(137, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → Approved', '2026-09-19 14:29:32'),
(138, 2, 'login', '', '2026-09-19 14:43:51'),
(139, 2, 'login', '', '2026-09-19 15:55:55'),
(140, 19, 'Lessee registered via app', 'glennsazon@gmail.com', '2026-09-21 15:24:54'),
(141, 2, 'login', '', '2026-09-22 11:00:20'),
(142, NULL, 'Lessee registered via app', 'jeremy@gmail.com', '2026-09-22 15:21:50'),
(143, 23, 'Lessee registered via app', 'garry@gmail.com', '2026-09-22 15:34:44'),
(144, 1, 'login', '', '2026-09-22 15:41:49'),
(145, 2, 'login', '', '2026-09-22 15:43:46'),
(146, 2, 'login', '', '2026-09-23 13:16:18'),
(147, 2, 'Submitted property for verification', 'MS City Bacolod', '2026-09-23 13:25:34'),
(148, 1, 'login', '', '2026-09-23 13:25:55'),
(149, 1, 'Approved property verification', 'Property #4', '2026-09-23 13:26:08'),
(150, 2, 'Submitted property for verification', 'The J&R Commercial Center', '2026-09-23 13:35:54'),
(151, 1, 'Approved property verification', 'Property #5', '2026-09-23 13:36:08'),
(152, 1, 'login', '', '2026-09-25 08:23:25'),
(153, 4, 'login', '', '2026-09-25 10:16:31'),
(154, 24, 'Lessee registered via app', 'gwapoako@gmail.com', '2026-09-28 05:04:12'),
(155, 2, 'login', '', '2026-09-28 09:13:29'),
(156, 2, 'Rejected application', 'Jeremy Gonzales', '2026-09-28 10:12:17'),
(157, 2, 'Approved application', 'Jeremy Gonzales', '2026-09-28 10:48:16'),
(158, 2, 'login', '', '2026-09-29 00:48:19'),
(159, 25, 'Lessee registered via app', 'jason@gmail.com', '2026-09-29 00:56:06'),
(160, 4, 'login', '', '2026-09-29 01:08:11'),
(161, 2, 'login', '', '2026-09-29 01:08:20'),
(162, 2, 'login', '', '2026-09-29 01:11:05'),
(163, NULL, 'Lessee registered via app', 'george@gmail.com', '2026-10-05 01:24:23'),
(164, 2, 'login', '', '2026-10-07 03:07:39'),
(165, 3, 'Tenant Submitted Payment', '₱2500 for Monthly Rent (Ref: TEST-123456)', '2026-10-07 03:40:14'),
(166, 2, 'Confirmed Tenant Payment', '₱2,500.00 from jm', '2026-10-07 03:45:22'),
(167, 3, 'Tenant Submitted Payment', '₱2500 for Monthly Rent (Ref: JP-REF-998877)', '2026-10-07 04:01:24'),
(168, 2, 'login', '', '2026-10-07 04:05:03'),
(169, 2, 'login', '', '2026-10-07 05:03:10'),
(170, 2, 'Declined Tenant Payment', '₱2,500.00 from jm (Declined by lessor)', '2026-10-07 05:03:17'),
(171, 2, 'login', '', '2026-10-07 05:15:23'),
(172, 12, 'Tenant Submitted Payment', '₱2500 for Monthly Rent (Ref: 2301876)', '2026-10-07 05:16:53'),
(173, 2, 'Confirmed Tenant Payment', '₱2,500.00 from Jake Peralta', '2026-10-07 05:17:06'),
(174, 2, 'login', '', '2026-10-07 14:41:47'),
(175, 2, 'login', '', '2026-10-07 14:46:59'),
(176, NULL, 'Lessee registered via app', 'amy@gmail.com', '2026-10-07 14:49:48'),
(177, NULL, 'Lessee registered via app', 'jose@gmail.com', '2026-10-12 14:05:37'),
(178, 30, 'Lessee registered & phone verified via app', 'chrisdanielacot305@gmai.com', '2026-10-12 14:45:54'),
(179, 2, 'login', '', '2026-10-12 15:48:04'),
(180, NULL, 'Tenant Submitted Payment', '₱2300 for Monthly Rent (Ref: 1029481920)', '2026-10-12 15:49:00'),
(181, NULL, 'Updated profile details', 'Jeremy Gonzales (jeremy@gmail.com, 09266931720)', '2026-10-12 15:49:32'),
(182, 2, 'Confirmed Tenant Payment', '₱2,300.00 from Jeremy Gonzales', '2026-10-12 15:49:54'),
(183, 30, 'Updated profile details', 'Chris Acot (chrisdanielacot305@gmail.com, 09945884126)', '2026-10-12 15:58:14'),
(184, 2, 'Approved application', 'Chris Acot', '2026-10-12 15:59:55'),
(185, 30, 'Tenant Submitted Payment', '₱2800 for Monthly Rent (Ref: 911691315)', '2026-10-12 16:00:55'),
(186, 2, 'Confirmed Tenant Payment', '₱2,800.00 from Chris Acot', '2026-10-12 16:01:04'),
(187, 12, 'Updated profile details', 'Jake Peralta (jakeperalta@gmail.com, 09123141146)', '2026-10-12 16:32:00'),
(188, 12, 'Updated profile details', 'Jake Peralta (jakeperalta@gmail.com, 09123141146)', '2026-10-12 16:34:38'),
(189, 2, 'login', '', '2026-10-13 05:14:30'),
(190, 30, 'Tenant Submitted Payment', '₱500 for Monthly Rent (Ref: 0193810019)', '2026-10-13 05:18:06'),
(191, 2, 'Confirmed Tenant Payment', '₱500.00 from Chris Acot', '2026-10-13 05:18:16'),
(192, 2, 'Confirmed Tenant Payment', '₱500.00 from Chris Acot', '2026-10-13 05:18:18'),
(193, 2, 'Confirmed Tenant Payment', '₱500.00 from Chris Acot', '2026-10-13 05:18:21'),
(194, 2, 'login', '', '2026-10-13 15:30:22'),
(195, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → Contractor Assigned', '2026-10-13 15:30:33'),
(196, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → Scheduled', '2026-10-13 15:30:38'),
(197, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → In Progress', '2026-10-13 15:30:43'),
(198, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → Inspection', '2026-10-13 15:30:50'),
(199, 2, 'Advanced maintenance ticket', '[Electrical] Breaker tripped → Completed', '2026-10-13 15:30:54'),
(200, 2, 'login', '', '2026-10-14 15:33:29'),
(201, 2, 'login', '', '2026-10-14 17:18:39'),
(202, 2, 'Approved installment plan', '2 payments', '2026-10-14 17:19:02'),
(203, 2, 'login', '', '2026-10-15 01:31:49'),
(204, 2, 'login', '', '2026-10-19 04:55:20'),
(205, 2, 'Issued violation', 'Safety Violation — strike 1', '2026-10-19 04:57:19'),
(206, 31, 'Lessee registered & phone verified via app', 'anton@gmail.com', '2026-10-19 05:09:01'),
(207, 1, 'login', '', '2026-10-19 05:24:18'),
(208, 2, 'login', '', '2026-10-19 07:47:00'),
(209, 32, 'Lessee registered & phone verified via app', 'roger@gmail.com', '2026-10-19 07:56:19'),
(210, 2, 'Approved application', 'Roger Intong', '2026-10-19 08:01:23'),
(211, NULL, 'register', 'New lessor: Ayala Malls', '2026-10-19 08:09:03'),
(212, NULL, 'login (OTP verified)', '', '2026-10-19 08:09:27'),
(213, 1, 'login', '', '2026-10-19 08:10:06'),
(214, 1, 'Approved lessor verification', 'Lessor #33', '2026-10-19 08:10:17'),
(215, NULL, 'login', '', '2026-10-19 08:10:48'),
(216, NULL, 'Submitted property for verification', 'Ayala', '2026-10-19 08:11:52'),
(217, 1, 'Approved property verification', 'Property #6', '2026-10-19 08:12:00'),
(218, 2, 'login', '', '2026-10-19 14:36:27'),
(219, 2, 'Approved application', 'Chris Acot', '2026-10-19 14:36:46'),
(220, 1, 'login', '', '2026-10-20 14:38:19'),
(221, 2, 'login', '', '2026-10-20 14:38:50'),
(222, 1, 'login', '', '2026-10-20 14:50:21'),
(223, 2, 'login', '', '2026-10-20 15:27:12'),
(224, 2, 'Approved application', 'Jake Peralta', '2026-10-20 15:27:23'),
(225, 34, 'register', 'New lessor: Mattel Cosmetic', '2026-10-20 15:56:43'),
(226, 34, 'login (OTP verified)', '', '2026-10-20 15:57:35'),
(227, 1, 'login', '', '2026-10-20 16:14:54'),
(228, 1, 'Approved lessor verification', 'Lessor #34', '2026-10-20 16:15:31'),
(229, 34, 'login', '', '2026-10-20 16:15:58'),
(230, 34, 'Submitted property for verification', 'Mattel\'s Buidling', '2026-10-20 16:30:39'),
(231, 1, 'Approved property verification', 'Property #7', '2026-10-20 16:31:19'),
(232, 34, 'Rejected application', 'Melova Heim', '2026-10-20 16:59:49'),
(233, 34, 'Rejected application', 'Melova Heim', '2026-10-20 17:20:32'),
(234, 34, 'login', '', '2026-10-20 17:23:23'),
(235, 34, 'login', '', '2026-10-20 17:36:24'),
(236, 34, 'Approved application', 'Barbie Demor', '2026-10-20 17:36:43'),
(237, 34, 'Submitted property for verification', 'BeeHive', '2026-10-20 17:43:22'),
(238, 1, 'login', '', '2026-10-20 17:46:09'),
(239, 1, 'Approved property verification', 'Property #8', '2026-10-20 17:46:19'),
(240, 34, 'Submitted property for verification', 'NotScoobs', '2026-10-20 17:54:12'),
(241, 34, 'login', '', '2026-10-20 17:54:25'),
(242, 34, 'Updated property details', 'NotScoobs', '2026-10-20 17:54:41'),
(243, 1, 'Approved property verification', 'Property #9', '2026-10-20 17:56:23'),
(244, 34, 'Approved application', 'Alice Hitch', '2026-10-20 18:56:08'),
(245, 34, 'Sent notification', 'General Notice to 1 tenant(s)', '2026-10-20 20:04:09'),
(246, 34, 'Logged rent payment', '₱20000 via Cash for Alice Hitch', '2026-10-20 20:07:41'),
(247, 34, 'login', '', '2026-10-21 00:29:39'),
(248, 34, 'Advanced maintenance ticket', 'dusty cabinets → Under Review', '2026-10-21 00:39:48'),
(249, 34, 'Advanced maintenance ticket', 'dusty cabinets → Approved', '2026-10-21 00:40:00'),
(250, 2, 'login', '', '2026-10-21 00:46:20'),
(251, 34, 'Advanced maintenance ticket', 'dusty cabinets → Contractor Assigned', '2026-10-21 00:56:48'),
(252, 34, 'Advanced maintenance ticket', 'dusty cabinets → Scheduled', '2026-10-21 01:03:01'),
(253, 2, 'login', '', '2026-10-21 01:03:11'),
(254, 34, 'Advanced maintenance ticket', 'Flickering Lights → Under Review', '2026-10-21 01:05:15'),
(255, 34, 'Advanced maintenance ticket', 'Flickering Lights → Approved', '2026-10-21 01:05:17'),
(256, 34, 'login', '', '2026-10-21 02:35:47'),
(257, 2, 'login', '', '2026-10-21 03:15:32'),
(258, 34, 'login', '', '2026-10-21 04:26:21'),
(259, 34, 'Advanced maintenance ticket', 'Flickering Lights → Contractor Assigned', '2026-10-21 04:32:51'),
(260, 34, 'Advanced maintenance ticket', 'dusty cabinets → In Progress', '2026-10-21 04:33:00'),
(261, 34, 'Advanced maintenance ticket', 'Flickering Lights → Scheduled', '2026-10-21 04:33:10'),
(262, 34, 'login', '', '2026-10-21 05:00:57'),
(263, 34, 'Emergency deposit release', '12 — ₱200000.00', '2026-10-21 05:05:13'),
(264, 34, 'login', '', '2026-10-21 05:07:23'),
(265, 2, 'login', '', '2026-10-21 05:10:30'),
(266, 2, 'Emergency deposit release', '5 — ₱500000.00', '2026-10-21 05:11:44'),
(267, 2, 'Logged rent payment', '₱5000 via Cash for Jake Peralta', '2026-10-21 05:16:44'),
(268, 2, 'Advanced maintenance ticket', '[Lighting] Bulb replacement → Under Review', '2026-10-21 05:24:18'),
(269, 2, 'Advanced maintenance ticket', '[Lighting] Bulb replacement → Approved', '2026-10-21 05:25:42'),
(270, 1, 'login', '', '2026-10-21 05:41:33'),
(271, 2, 'login', '', '2026-10-21 05:43:27'),
(272, 2, 'login', '', '2026-10-21 05:45:25'),
(273, 1, 'login', '', '2026-10-21 05:45:35'),
(274, 1, 'Suspended user', 'aireysanni@gmail.com', '2026-10-21 05:50:27'),
(275, 1, 'Active user', 'aireysanni@gmail.com', '2026-10-21 05:50:29'),
(276, 1, 'Suspended user', 'aireysanni@gmail.com', '2026-10-21 05:50:29'),
(277, 1, 'Active user', 'aireysanni@gmail.com', '2026-10-21 05:50:33'),
(278, 1, 'Suspended user', 'roger@gmail.com', '2026-10-21 05:50:35'),
(279, 1, 'Active user', 'roger@gmail.com', '2026-10-21 05:50:35'),
(280, 1, 'Suspended user', 'roger@gmail.com', '2026-10-21 05:50:36'),
(281, 1, 'Active user', 'roger@gmail.com', '2026-10-21 05:50:37'),
(282, 1, 'Suspended user', 'roger@gmail.com', '2026-10-21 05:50:37'),
(283, 1, 'Active user', 'roger@gmail.com', '2026-10-21 05:50:38'),
(284, 1, 'Suspended user', 'roger@gmail.com', '2026-10-21 05:50:39'),
(285, 1, 'Active user', 'roger@gmail.com', '2026-10-21 05:50:39'),
(286, 35, 'register', 'New lessor: Gether\'s Business', '2026-10-21 05:54:16'),
(287, 35, 'login (OTP verified)', '', '2026-10-21 05:56:22'),
(288, 1, 'Approved lessor verification', 'Lessor #35', '2026-10-21 05:56:43'),
(289, 35, 'login', '', '2026-10-21 05:57:34'),
(290, 35, 'Submitted property for verification', 'Testing Building 1', '2026-10-21 05:58:07'),
(291, 1, 'Approved property verification', 'Property #10', '2026-10-21 05:58:50'),
(292, 1, 'Suspended user', 'g.medel@usls.edu.ph', '2026-10-21 06:00:20'),
(293, 1, 'Active user', 'g.medel@usls.edu.ph', '2026-10-21 06:00:20'),
(294, 1, 'Sent lessor notice', 'Policy Update to 1 lessor(s)', '2026-10-21 06:01:04'),
(295, 35, 'Approved application', 'Jake Peralta', '2026-10-21 06:06:35'),
(296, 12, 'Tenant Submitted Payment', '₱140000 for Monthly Rent (Ref: 23716371)', '2026-10-21 06:07:37'),
(297, 35, 'Confirmed Tenant Payment', '₱140,000.00 from Jake Peralta', '2026-10-21 06:08:11'),
(298, 12, 'Tenant Submitted Payment', '₱10000 for Monthly Rent (Ref: 174737271)', '2026-10-21 06:09:14'),
(299, 35, 'Confirmed Tenant Payment', '₱10,000.00 from Jake Peralta', '2026-10-21 06:09:33'),
(300, 35, 'Submitted property for verification', 'Building 2', '2026-10-21 06:11:36'),
(301, 1, 'Approved property verification', 'Property #11', '2026-10-21 06:11:44'),
(302, 35, 'Approved application', 'Jake Peralta', '2026-10-21 06:13:37'),
(303, 12, 'Tenant Submitted Payment', '₱100000 for Monthly Rent (Ref: 1454)', '2026-10-21 06:14:24'),
(304, 4, 'login', '', '2026-10-21 12:57:54'),
(305, 2, 'login', '', '2026-10-21 15:44:31'),
(306, 2, 'login', '', '2026-10-21 18:13:33'),
(307, 30, 'login', '', '2026-10-21 18:15:10'),
(308, 34, 'login', '', '2026-10-21 18:57:53'),
(309, 34, 'Approved application', 'Merida Clan', '2026-10-21 19:03:24'),
(310, 34, 'Approved application', 'Anton Corrales', '2026-10-21 19:03:35'),
(311, 34, 'Approved application', 'Hemish Hems', '2026-10-21 19:03:42'),
(312, 34, 'login', '', '2026-10-21 19:11:41'),
(313, 34, 'Approved installment plan', '2 payments', '2026-10-21 21:08:45'),
(314, 34, 'Approved installment plan', '3 payments', '2026-10-21 21:09:30'),
(315, 34, 'Logged rent payment', '₱10000 via Cash for Merida Clan', '2026-10-21 22:17:41'),
(316, 34, 'Logged rent payment', '₱5000 via Bank Transfer / InstaPay for Barbie Demor', '2026-10-21 22:21:41'),
(317, 34, 'Logged rent payment', '₱1000 via Cash for Barbie Demor', '2026-10-21 22:21:55'),
(318, 34, 'Logged rent payment', '₱5000 via cash for Merida Clan', '2026-10-21 22:26:38'),
(319, 34, 'Logged rent payment', '₱2000 via Palawan for Alice Hitch', '2026-10-21 22:32:09'),
(320, 34, 'login', '', '2026-10-21 22:53:43'),
(321, 34, 'Logged pending rent payment', '₱2500 via gcash for Hemish Hems', '2026-10-21 22:54:21'),
(322, 34, 'Advanced maintenance ticket', 'Flickering Lights → In Progress', '2026-10-21 23:21:31'),
(323, 4, 'login', '', '2026-10-21 23:27:57'),
(324, 1, 'login', '', '2026-10-21 23:30:20'),
(325, 4, 'login', '', '2026-10-21 23:30:40'),
(326, 4, 'Submitted property for verification', 'Glenn\'s Team', '2026-10-21 23:32:00'),
(327, 34, 'Advanced maintenance ticket', 'Water Licking → Under Review', '2026-10-21 23:33:00'),
(328, 34, 'Advanced maintenance ticket', 'Water Licking → Approved', '2026-10-21 23:34:57'),
(329, 34, 'Advanced maintenance ticket', 'Water Licking → Contractor Assigned', '2026-10-21 23:35:04'),
(330, 34, 'Advanced maintenance ticket', 'leakage from the ventilation → Under Review', '2026-10-21 23:35:19'),
(331, 34, 'Advanced maintenance ticket', 'Wall cracks appear → Under Review', '2026-10-21 23:38:27'),
(332, 34, 'Advanced maintenance ticket', 'leakage from the ventilation → Approved', '2026-10-21 23:52:45'),
(333, 34, 'Advanced maintenance ticket', 'leakage from the ventilation → Contractor Assigned', '2026-10-21 23:53:02'),
(334, 34, 'Issued violation', 'Noise Complaint — strike 1', '2026-10-22 00:03:33'),
(335, 34, 'Approved application', 'Roger Intong', '2026-10-22 00:20:41'),
(336, 32, 'Tenant Submitted Payment', '₱10000 for Monthly Rent (Ref: 23019931)', '2026-10-22 00:23:24'),
(337, 34, 'Advanced maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!! → Under Review', '2026-10-22 00:24:07'),
(338, 34, 'Advanced maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!! → Approved', '2026-10-22 00:24:09'),
(339, 34, 'Advanced maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!! → Contractor Assigned', '2026-10-22 00:24:23'),
(340, 34, 'Issued violation', 'Noise Complaint — strike 1', '2026-10-22 00:28:03'),
(341, 34, 'Advanced maintenance ticket', 'Flickering Lights → Inspection', '2026-10-22 00:45:13'),
(342, 34, 'Advanced maintenance ticket', 'Flickering Lights → Completed', '2026-10-22 00:45:14'),
(343, 30, 'Tenant Submitted Payment', '₱2000 for Monthly Rent (Ref: 213213213)', '2026-10-22 00:47:11'),
(344, 34, 'login', '', '2026-10-22 02:50:29'),
(345, 1, 'login', '', '2026-10-22 03:01:40'),
(346, 1, 'Sent lessor notice', 'Compliance Notice to 1 lessor(s)', '2026-10-22 03:17:51'),
(347, 1, 'Sent lessor notice', 'Verification Reminder to 1 lessor(s)', '2026-10-22 03:22:34'),
(348, 34, 'Updated property details', 'Mattel\'s Buidling', '2026-10-22 03:27:50'),
(349, 1, 'login', '', '2026-10-22 04:38:37'),
(350, 1, 'Approved property verification', 'Property #12', '2026-10-22 05:29:01'),
(351, 1, 'Suspended user', 'gwapoako@gmail.com', '2026-10-22 05:29:19'),
(352, 1, 'Suspended user', 'jason@gmail.com', '2026-10-22 05:32:52'),
(353, 1, 'Active user', 'jason@gmail.com', '2026-10-22 05:32:57'),
(354, 1, 'Suspended user', 'jason@gmail.com', '2026-10-22 05:33:05'),
(355, 1, 'Active user', 'jason@gmail.com', '2026-10-22 05:33:18'),
(356, 1, 'Suspended user', 'jason@gmail.com', '2026-10-22 05:34:42'),
(357, 1, 'Suspended user', 'jakeperalta@gmail.com', '2026-10-22 05:36:42'),
(358, 1, 'Suspended user', 'glennxlord@gmail.com', '2026-10-22 05:37:25'),
(359, 1, 'Suspended user', 'glenn@gmail.com', '2026-10-22 05:40:29'),
(360, 1, 'Active user', 'glenn@gmail.com', '2026-10-22 05:44:58'),
(361, 1, 'Suspended user', 'glenn@gmail.com', '2026-10-22 05:45:04'),
(362, 1, 'Active user', 'glenn@gmail.com', '2026-10-22 05:45:11'),
(363, 1, 'Suspended user', 'glenn@gmail.com', '2026-10-22 05:45:25'),
(364, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 05:54:19'),
(365, 1, 'Active user', 'jose@gmail.com', '2026-10-22 05:57:35'),
(366, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 05:57:39'),
(367, 1, 'Active user', 'jose@gmail.com', '2026-10-22 05:57:48'),
(368, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 05:57:50'),
(369, 1, 'Active user', 'jose@gmail.com', '2026-10-22 05:58:22'),
(370, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 05:58:23'),
(371, 34, 'login', '', '2026-10-22 06:18:07'),
(372, 4, 'login', '', '2026-10-22 06:33:05'),
(373, 1, 'login', '', '2026-10-22 06:38:13'),
(374, 34, 'login', '', '2026-10-22 06:40:36'),
(375, 34, 'Issued violation', 'Lease Violation — strike 2', '2026-10-22 06:41:20'),
(376, 34, 'Sent notification', 'Payment Reminder to 1 tenant(s)', '2026-10-22 06:42:34'),
(377, 4, 'login', '', '2026-10-22 06:44:01'),
(378, 1, 'login', '', '2026-10-22 06:44:12'),
(379, 1, 'Active user', 'gwapoako@gmail.com', '2026-10-22 06:44:44'),
(380, 4, 'login', '', '2026-10-22 06:45:28'),
(381, 1, 'login', '', '2026-10-22 06:45:37'),
(382, 1, 'Suspended user', 'gwapoako@gmail.com', '2026-10-22 06:45:45'),
(383, 1, 'Active user', 'gwapoako@gmail.com', '2026-10-22 06:45:54'),
(384, 4, 'login', '', '2026-10-22 06:46:03'),
(385, 34, 'Advanced maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!! → Scheduled', '2026-10-22 06:46:13'),
(386, 1, 'login', '', '2026-10-22 08:34:01'),
(387, 1, 'login', '', '2026-10-22 10:23:33'),
(388, 1, 'Active user', 'jose@gmail.com', '2026-10-22 10:26:36'),
(389, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 10:26:38'),
(390, 1, 'Active user', 'jose@gmail.com', '2026-10-22 13:57:48'),
(391, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 13:57:51'),
(392, 34, 'login', '', '2026-10-22 19:02:17'),
(393, 34, 'Submitted property for verification', 'CyberPunk', '2026-10-22 19:08:28'),
(394, 36, 'register', 'New lessor: Barroness Tower', '2026-10-22 19:14:30'),
(395, 36, 'login (OTP verified)', '', '2026-10-22 19:15:11'),
(396, 34, 'Submitted property for verification', 'CyberPunk', '2026-10-22 19:15:39'),
(397, 1, 'Active user', 'jose@gmail.com', '2026-10-22 19:36:57'),
(398, 1, 'Active user', 'jason@gmail.com', '2026-10-22 19:43:21'),
(399, 1, 'Suspended user', 'jason@gmail.com', '2026-10-22 19:44:02'),
(400, 1, 'Suspended user', 'jose@gmail.com', '2026-10-22 19:47:21'),
(401, 1, 'Active user', 'jose@gmail.com', '2026-10-22 19:47:24'),
(402, 1, 'Sent lessor notice', 'Verification Reminder to 5 lessor(s)', '2026-10-22 20:04:12'),
(403, 1, 'Sent lessor notice', 'Policy Update to 5 lessor(s)', '2026-10-22 20:06:41'),
(404, 1, 'Sent lessor notice', 'Policy Update to 5 lessor(s)', '2026-10-22 20:11:46'),
(405, 34, 'login', '', '2026-10-22 21:27:47'),
(406, 2, 'login', '', '2026-10-22 22:33:46'),
(407, 1, 'login', '', '2026-10-22 23:05:07'),
(408, 1, 'Approved lessor verification', 'Lessor #36', '2026-10-22 23:05:17'),
(409, 1, 'Approved property verification', 'Property #14', '2026-10-22 23:05:27'),
(410, 37, 'register', 'New lessor: Lux Tower', '2026-10-22 23:18:20'),
(411, 37, 'login (OTP verified)', '', '2026-10-22 23:18:40'),
(412, 1, 'Approved lessor ID 37', '', '2026-10-22 23:29:40'),
(413, 37, 'login', '', '2026-10-22 23:40:24'),
(414, 38, 'register', 'New lessor: Flower TOwer', '2026-10-22 23:43:50'),
(415, 38, 'login (OTP verified)', '', '2026-10-22 23:44:09'),
(416, 1, 'Approved lessor ID 38', '', '2026-10-22 23:44:19'),
(417, 1, 'Approved property verification', 'Property #13', '2026-10-22 23:50:10'),
(418, 2, 'login', '', '2026-10-22 23:51:45'),
(419, 2, 'Updated property details', 'The J&R Commercial Center', '2026-10-22 23:52:03'),
(420, 2, 'Updated property details', 'MS City Bacolod', '2026-10-22 23:52:09'),
(421, 2, 'Updated property details', 'Atrium Commercial Plaza', '2026-10-22 23:52:20'),
(422, 2, 'Updated property details', 'The J&R Commercial Center', '2026-10-22 23:54:09'),
(423, 2, 'Updated property details', 'MS City Bacolod', '2026-10-22 23:58:39'),
(424, 2, 'Updated property details', 'MS City Bacolod', '2026-10-22 23:59:01'),
(425, 2, 'Updated property details', 'The J&R Commercial Center', '2026-10-22 23:59:13'),
(426, 2, 'Updated property details', 'Atrium Commercial Plaza', '2026-10-22 23:59:32'),
(427, 2, 'Updated property details', 'Atrium Commercial Plaza', '2026-10-23 00:53:47'),
(428, 12, 'login', '', '2026-10-23 01:02:47'),
(429, 1, 'login', '', '2026-10-23 01:08:56'),
(430, NULL, 'Lessee registered & phone verified via app', 'george@gmail.com', '2026-10-23 01:14:08'),
(431, 12, 'login', '', '2026-10-23 02:13:42'),
(432, 1, 'login', '', '2026-10-23 02:14:23'),
(433, 1, 'Active user', 'jakeperalta@gmail.com', '2026-10-23 02:14:43'),
(434, 1, 'login', '', '2026-10-23 02:14:51'),
(435, 12, 'login', '', '2026-10-23 02:15:06'),
(436, 1, 'login', '', '2026-10-23 04:40:15'),
(437, 34, 'login', '', '2026-10-23 04:41:15'),
(438, 2, 'login', '', '2026-10-23 04:49:24'),
(439, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → Under Review', '2026-10-23 04:49:43'),
(440, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → Approved', '2026-10-23 04:50:20'),
(441, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → Contractor Assigned', '2026-10-23 04:50:52'),
(442, 2, 'Updated property details', 'MS City Bacolod', '2026-10-23 04:56:22'),
(443, 2, 'Approved installment plan', '2 payments', '2026-10-23 04:58:27'),
(444, 2, 'Confirmed Tenant Payment', '₱2,000.00 from Chris Acot', '2026-10-23 05:07:16'),
(445, 30, 'Tenant Submitted Payment', '₱5000 for Monthly Rent (Ref: 1234567890)', '2026-10-23 05:09:37'),
(446, 2, 'Confirmed Tenant Payment', '₱5,000.00 from Chris Acot', '2026-10-23 05:09:43'),
(447, 2, 'Logged pending rent payment', '₱9000 via cash for Chris Acot', '2026-10-23 05:11:10'),
(448, 2, 'Confirmed Tenant Payment', '₱9,000.00 from Chris Acot', '2026-10-23 05:11:27'),
(449, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → Scheduled', '2026-10-23 05:12:15'),
(450, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → In Progress', '2026-10-23 05:12:18'),
(451, 2, 'Issued violation', 'Noise Complaint — strike 2', '2026-10-23 05:12:41'),
(452, 1, 'Suspended user', 'george@gmail.com', '2026-10-23 05:15:27'),
(453, 1, 'Active user', 'george@gmail.com', '2026-10-23 05:15:29'),
(454, 1, 'Active user', 'jason@gmail.com', '2026-10-23 05:15:33'),
(455, 1, 'Suspended user', 'jason@gmail.com', '2026-10-23 05:15:36'),
(456, 1, 'Suspended user', 'chrisdanielacot305@gmail.com', '2026-10-23 05:15:43'),
(457, 1, 'Active user', 'chrisdanielacot305@gmail.com', '2026-10-23 05:15:50'),
(458, 1, 'Suspended user', 'chrisdanielacot305@gmail.com', '2026-10-23 05:15:53'),
(459, 12, 'login', '', '2026-10-23 05:17:27'),
(460, 2, 'login', '', '2026-10-26 13:23:52'),
(461, 2, 'login', '', '2026-10-26 15:32:40'),
(462, 32, 'Tenant Submitted Payment', '₱1800 for Monthly Rent (Ref: 2301876212)', '2026-10-26 15:33:07'),
(463, 2, 'Confirmed Tenant Payment', '₱1,800.00 from Roger Intong', '2026-10-26 15:33:26'),
(464, 2, 'login', '', '2026-10-27 04:31:57'),
(465, 40, 'Lessee registered & phone verified via app', 'sanji@gmail.com', '2026-10-27 15:18:06'),
(466, 34, 'login', '', '2026-10-27 15:38:13'),
(467, 34, 'Confirmed Tenant Payment', '₱2,500.00 from Hemish Hems', '2026-10-27 15:41:04'),
(468, 34, 'Advanced maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!! → In Progress', '2026-10-27 15:41:58'),
(469, 34, 'Advanced maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!! → Inspection', '2026-10-27 15:42:01'),
(470, 34, 'Rejected/Deleted maintenance ticket', '[Air Conditioning - Not cooling] Waay mn ni ga andar nga aircon!!!', '2026-10-27 15:42:07'),
(471, 2, 'login', '', '2026-10-27 16:31:30'),
(472, 2, 'Approved application', 'Sanji Santos', '2026-10-27 16:31:47'),
(473, 1, 'login', '', '2026-10-27 16:33:01'),
(474, 34, 'login', '', '2026-10-27 16:33:36'),
(475, 2, 'Issued violation', 'Late Operating Hours — strike 3', '2026-10-27 16:58:51'),
(476, 34, 'Confirmed Tenant Payment', '₱10,000.00 from Roger Intong', '2026-10-27 17:01:54'),
(477, 34, 'Logged pending rent payment', '₱50000 via cash for Alice Hitch', '2026-10-27 17:14:52'),
(478, 34, 'Confirmed Tenant Payment', '₱50,000.00 from Alice Hitch', '2026-10-27 17:14:56'),
(479, 1, 'Active user', 'glennxlord@gmail.com', '2026-10-27 17:52:30'),
(480, 1, 'Suspended user', 'glennxlord@gmail.com', '2026-10-27 17:52:34'),
(481, 1, 'Suspended user', 'jmantinola54@gmail.com', '2026-10-27 17:52:40'),
(482, 1, 'Suspended user', 'jmantinola58@gmail.com', '2026-10-27 17:52:43'),
(483, 34, 'login', '', '2026-10-27 18:00:14'),
(484, 34, 'Submitted property for verification', 'Lacson Retail Strip', '2026-10-27 18:13:10'),
(485, 34, 'Submitted property for verification', 'Bacolod Cyber Plaza', '2026-10-27 18:17:15'),
(486, 34, 'login', '', '2026-10-27 18:18:13'),
(487, 34, 'Submitted property for verification', 'Alijis Logistics Hub', '2026-10-27 18:20:49'),
(488, 34, 'Updated property details', 'Alijis Logistics Hub', '2026-10-27 18:21:11'),
(489, 34, 'Updated property details', 'Alijis Logistics Hub', '2026-10-27 18:22:07'),
(490, 34, 'Submitted property for verification', 'MedCare Clinic Suites', '2026-10-27 18:26:03'),
(491, 2, 'login', '', '2026-10-28 00:43:30'),
(492, 1, 'login', '', '2026-10-28 00:55:17'),
(493, 1, 'Active user', 'jmantinola58@gmail.com', '2026-10-28 00:55:54'),
(494, 2, 'login', '', '2026-10-28 00:56:33'),
(495, 1, 'Active user', 'jmantinola54@gmail.com', '2026-10-28 00:56:44'),
(496, 1, 'Active user', 'glennxlord@gmail.com', '2026-10-28 00:57:07'),
(497, 2, 'login', '', '2026-10-28 00:57:27'),
(498, 34, 'login', '', '2026-10-28 01:00:11'),
(499, 1, 'Approved property verification', 'Property #18', '2026-10-28 01:00:23'),
(500, 1, 'Approved property verification', 'Property #17', '2026-10-28 01:00:43'),
(501, 1, 'Approved property verification', 'Property #16', '2026-10-28 01:00:52'),
(502, 1, 'Approved property verification', 'Property #15', '2026-10-28 01:01:22'),
(503, 2, 'Submitted property for verification', 'Loopwest', '2026-10-28 01:07:47'),
(504, 2, 'Updated property details', 'Loopwest', '2026-10-28 01:09:04'),
(505, 1, 'Approved property verification', 'Property #19', '2026-10-28 01:09:12'),
(506, 2, 'Updated property details', 'Loopwest', '2026-10-28 01:09:16'),
(507, 2, 'Updated property details', 'Loopwest', '2026-10-28 01:10:41'),
(508, 2, 'login', '', '2026-10-28 01:35:25'),
(509, 34, 'Advanced maintenance ticket', '[Air Conditioning - Unpleasant odor] gatubod → Under Review', '2026-10-28 02:15:18'),
(510, 34, 'Rejected application', 'Roger Intong', '2026-10-28 02:44:46'),
(511, 34, 'login', '', '2026-10-28 03:35:59'),
(512, 1, 'login', '', '2026-10-28 03:44:07'),
(513, 34, 'Approved installment plan', '2 payments', '2026-10-28 03:48:44'),
(514, 1, 'login', '', '2026-10-28 03:54:59'),
(515, 34, 'login', '', '2026-10-28 03:56:28'),
(516, 1, 'login', '', '2026-10-28 03:57:57'),
(517, 1, 'login', '', '2026-10-28 03:58:27'),
(518, 41, 'Lessee registered & phone verified via app', 'any@any.com', '2026-10-28 04:29:26'),
(519, 2, 'login', '', '2026-10-28 04:30:39'),
(520, 2, 'Sent counter-proposal/rebuttal', 'Dave M', '2026-10-28 04:45:58'),
(521, 2, 'Approved application', 'Dave M', '2026-10-28 04:47:52'),
(522, 41, 'Tenant Submitted Payment', '₱10000 for Security Deposit Top-Up (Ref: 1029333444555)', '2026-10-28 04:51:58'),
(523, 34, 'login', '', '2026-10-28 05:49:13'),
(524, 2, 'login', '', '2026-10-28 05:50:26'),
(525, 2, 'Rejected installment plan', '3 payments', '2026-10-28 05:50:37'),
(526, 2, 'login', '', '2026-10-28 06:18:33'),
(527, 34, 'login', '', '2026-10-28 06:19:09'),
(528, 42, 'Lessee registered & phone verified via app', 'zoro@gmail.com', '2026-10-28 06:45:20'),
(529, 43, 'register', 'New lessor: Lopues Build', '2026-10-28 06:48:56'),
(530, 43, 'login (OTP verified)', '', '2026-10-28 06:49:16'),
(531, 1, 'Approved lessor ID 43', '', '2026-10-28 06:50:14'),
(532, 1, 'Suspended user', 's1010287@usls.edu.ph', '2026-10-28 06:50:46'),
(533, 43, 'login', '', '2026-10-28 06:51:11'),
(534, 1, 'Active user', 's1010287@usls.edu.ph', '2026-10-28 06:51:22'),
(535, 43, 'login', '', '2026-10-28 06:51:28'),
(536, 34, 'login', '', '2026-10-28 06:52:10'),
(537, 2, 'Sent counter-proposal/rebuttal', 'Zoro', '2026-10-28 07:00:55'),
(538, 2, 'Approved application', 'Zoro', '2026-10-28 07:02:55'),
(539, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → Under Review', '2026-10-28 07:05:17'),
(540, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → Approved', '2026-10-28 07:05:20'),
(541, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → Contractor Assigned', '2026-10-28 07:05:38'),
(542, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → Scheduled', '2026-10-28 07:05:42'),
(543, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → In Progress', '2026-10-28 07:05:44'),
(544, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → Inspection', '2026-10-28 07:05:46'),
(545, 2, 'Advanced maintenance ticket', '[Plumbing - Clogged pipe] clogged → Completed', '2026-10-28 07:05:50'),
(546, 2, 'Issued violation', 'Unpaid Rent Default (Past Due) — strike 1', '2026-10-28 07:07:22'),
(547, 1, 'Suspended user', 's1010287@usls.edu.ph', '2026-10-28 07:09:07'),
(548, 1, 'Active user', 's1010287@usls.edu.ph', '2026-10-28 07:09:14'),
(549, 1, 'Suspended user', 's1010287@usls.edu.ph', '2026-10-28 07:09:32'),
(550, 43, 'login', '', '2026-10-28 07:09:41'),
(551, 1, 'Sent lessor notice', 'Policy Update to 1 lessor(s)', '2026-10-28 07:10:27'),
(552, 1, 'Sent lessor notice', 'Policy Update to 1 lessor(s)', '2026-10-28 07:10:53'),
(553, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] gatuko → Under Review', '2026-10-28 07:46:22'),
(554, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] gatuko → Approved', '2026-10-28 07:46:24'),
(555, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] gatuko → Contractor Assigned', '2026-10-28 07:46:38'),
(556, 1, 'login', '', '2026-11-03 14:40:02'),
(557, 2, 'login', '', '2026-11-03 14:40:59'),
(558, 2, 'login', '', '2026-11-03 14:43:19'),
(559, 2, 'login', '', '2026-11-03 14:44:44'),
(560, 1, 'login', '', '2026-11-03 15:19:57'),
(561, 2, 'login', '', '2026-11-03 15:20:25'),
(562, 1, 'login', '', '2026-11-03 15:56:56'),
(563, 4, 'login', '', '2026-11-05 05:08:22'),
(564, 1, 'login', '', '2026-11-06 00:59:58'),
(565, 2, 'login', '', '2026-11-06 01:10:02'),
(566, 2, 'login', '', '2026-11-06 02:01:04'),
(567, 2, 'Updated property details', 'Loopwest', '2026-11-06 02:19:18'),
(568, 2, 'Updated property details', 'Loopwest', '2026-11-06 02:19:37'),
(569, 2, 'Updated property details', 'The J&R Commercial Center', '2026-11-06 02:19:54'),
(570, 2, 'Updated property details', 'MS City Bacolod', '2026-11-06 02:20:23'),
(571, 2, 'Updated property details', 'Atrium Commercial Plaza', '2026-11-06 02:20:41'),
(572, 2, 'login', '', '2026-11-07 11:15:08'),
(573, 1, 'login', '', '2026-11-08 10:37:54'),
(574, 2, 'login', '', '2026-11-08 10:38:19'),
(575, 2, 'login', '', '2026-11-08 12:00:54'),
(576, 2, 'Started lease contract', 'Zoro', '2026-11-08 12:01:55'),
(577, 2, 'Started lease contract', 'Sanji Santos', '2026-11-08 12:04:22'),
(578, 2, 'Started lease contract', 'Charmain Acot', '2026-11-08 12:27:32'),
(579, 2, 'Started lease contract', 'Daniel Pastor', '2026-11-08 12:28:38'),
(580, 2, 'login', '', '2026-11-08 13:51:38'),
(581, 2, 'login', '', '2026-11-08 14:45:14'),
(582, 2, 'Started lease contract', 'jm', '2026-11-08 14:55:41'),
(583, 2, 'Started lease contract', 'Roger Intong', '2026-11-08 14:56:38'),
(584, 2, 'Finalized lease contract v1', 'Roger Intong', '2026-11-08 14:57:08'),
(585, 4, 'login', '', '2026-11-08 14:57:48'),
(586, 4, 'Created contract template', 'Copy of Pwestora Standard', '2026-11-08 15:10:26'),
(587, 2, 'Opened revision of lease contract (v2)', 'Roger Intong', '2026-11-08 15:14:27'),
(588, 2, 'Finalized lease contract v2', 'Roger Intong', '2026-11-08 15:14:32'),
(589, 2, 'Opened revision of lease contract (v3)', 'Roger Intong', '2026-11-08 15:34:05'),
(590, 2, 'Finalized lease contract v3', 'Roger Intong', '2026-11-08 16:15:52'),
(591, 32, 'Tenant declined lease contract v3', 'tenant_id 9', '2026-11-08 16:16:15'),
(592, 1, 'login', '', '2026-11-09 00:01:43'),
(593, 1, 'login', '', '2026-11-09 00:48:31'),
(594, 1, 'login', '', '2026-11-09 06:40:57'),
(595, 4, 'login', '', '2026-11-09 06:56:46'),
(596, 4, 'login', '', '2026-11-09 07:16:13'),
(597, 2, 'login', '', '2026-11-09 07:18:36'),
(598, 2, 'login', '', '2026-11-09 07:42:31'),
(599, 44, 'register', 'New lessor: Ribbon Inc', '2026-11-09 17:20:15'),
(600, 44, 'login (OTP verified)', '', '2026-11-09 17:25:13'),
(601, 34, 'login', '', '2026-11-09 17:26:41'),
(602, 34, 'login', '', '2026-11-09 18:59:05'),
(603, 1, 'login', '', '2026-11-09 19:12:19'),
(604, 45, 'Lessee registered & phone verified via app', 'raymundsudo@gmail.com', '2026-11-09 22:28:23'),
(605, 2, 'login', '', '2026-11-09 22:31:58'),
(606, 2, 'Updated property details', 'Atrium Commercial Plaza', '2026-11-09 22:33:02'),
(607, 2, 'Rejected application', 'Raymundo Sudo', '2026-11-09 22:44:08'),
(608, 1, 'login', '', '2026-11-09 23:37:12'),
(609, 1, 'login', '', '2026-11-09 23:38:13'),
(610, 2, 'login', '', '2026-11-10 04:33:10'),
(611, 2, 'login', '', '2026-11-11 13:22:07'),
(612, 1, 'login', '', '2026-11-11 13:24:52'),
(613, 2, 'login', '', '2026-11-11 13:25:03'),
(614, 2, 'Updated property details', 'Loopwest', '2026-11-11 13:31:40'),
(615, 1, 'login', '', '2026-11-11 14:23:23'),
(616, 4, 'login', '', '2026-11-11 14:27:09'),
(617, 2, 'login', '', '2026-11-11 15:33:12'),
(618, 2, 'Submitted property for verification', 'Robindoter Malls', '2026-11-11 15:46:46'),
(619, 1, 'login', '', '2026-11-11 15:46:58'),
(620, 1, 'Approved property verification', 'Property #20', '2026-11-11 15:47:06'),
(621, 2, 'Deleted property photo', 'Property #20', '2026-11-11 15:49:11'),
(622, 2, 'Updated property details', 'Robindoter Malls', '2026-11-11 15:49:38'),
(623, 2, 'Updated property details', 'Robindoter Malls', '2026-11-11 15:51:14'),
(624, 34, 'login', '', '2026-11-11 17:54:14'),
(625, 1, 'login', '', '2026-11-12 00:47:54'),
(626, 2, 'login', '', '2026-11-13 06:48:28'),
(627, 2, 'login', '', '2026-11-13 09:43:25'),
(628, 2, 'login', '', '2026-11-13 14:19:08'),
(629, 2, 'login', '', '2026-11-13 15:02:49'),
(630, 2, 'Created contract template', 'The Lounge Building', '2026-11-13 15:10:41'),
(631, 2, 'Submitted property for verification', 'The Lounge Building', '2026-11-13 16:05:30'),
(632, 1, 'login', '', '2026-11-13 16:05:47'),
(633, 1, 'Approved property verification', 'Property #21', '2026-11-13 16:06:03'),
(634, 1, 'login', '', '2026-11-14 00:39:34'),
(635, 2, 'login', '', '2026-11-14 01:44:34'),
(636, 1, 'login', '', '2026-11-14 01:55:02'),
(637, 4, 'login', '', '2026-11-14 01:55:21'),
(638, 12, 'login', '', '2026-11-14 01:56:08'),
(639, 1, 'login', '', '2026-11-14 01:56:27'),
(640, 2, 'login', '', '2026-11-14 01:57:42'),
(641, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → Inspection', '2026-11-14 02:12:43'),
(642, 2, 'Advanced maintenance ticket', '[Plumbing - Water leakage] testing → Completed', '2026-11-14 02:12:49'),
(643, 2, 'Confirmed Tenant Payment', '₱10,000.00 from Dave M', '2026-11-14 02:39:52'),
(644, 1, 'login', '', '2026-11-14 03:00:16'),
(645, 12, 'login', '', '2026-11-14 03:17:09'),
(646, 2, 'login', '', '2026-11-14 03:17:27'),
(647, 1, 'login', '', '2026-11-14 07:02:37'),
(648, 1, 'login', '', '2026-11-14 07:04:42'),
(649, 12, 'login', '', '2026-11-14 09:37:31'),
(650, 2, 'login', '', '2026-11-14 09:37:46'),
(651, 2, 'login', '', '2026-11-14 15:07:42'),
(652, 2, 'login', '', '2026-11-15 03:12:41'),
(653, 2, 'login', '', '2026-11-15 03:14:04'),
(654, 2, 'login', '', '2026-11-15 07:15:19'),
(655, 2, 'login', '', '2026-11-15 08:43:09'),
(656, 2, 'Sent notification', 'Maintenance Update to 14 tenant(s)', '2026-11-15 08:52:31'),
(657, 2, 'Approved application', 'James Bondey', '2026-11-15 10:22:37'),
(658, 2, 'Issued violation', 'Noise & Odor Control (LC-0023-v1 · Clause 9) — strike 1', '2026-11-15 10:25:29'),
(659, 2, 'Revoked violation', 'Citation #13 revoked', '2026-11-15 10:41:15'),
(660, 2, 'Revoked violation', 'Citation #13 revoked', '2026-11-15 10:41:19'),
(661, 2, 'login', '', '2026-11-15 12:05:49'),
(662, 2, 'Issued violation', 'Front Parking Allocation (LC-0023-v1 · Clause 8) — strike 2', '2026-11-15 12:42:40'),
(663, 2, 'Revoked violation', 'Citation #14 revoked', '2026-11-15 12:44:29'),
(664, 2, 'Revoked violation', 'Citation #14 revoked', '2026-11-15 12:47:27'),
(665, 34, 'login', '', '2026-11-15 13:08:49'),
(666, 34, 'login', '', '2026-11-15 13:11:45'),
(667, 2, 'Revoked violation', 'Citation #14 revoked', '2026-11-15 13:19:57'),
(668, 2, 'Revoked violation', 'Citation #13 revoked', '2026-11-15 13:19:59'),
(669, 2, 'Issued violation', 'Maintenance Responsibility (LC-0023-v1 · Clause 4) — strike 1', '2026-11-15 13:35:38'),
(670, 2, 'Rejected violation dispute', 'Citation #15 dispute rejected; strike upheld', '2026-11-15 13:36:43'),
(671, 12, 'Tenant Submitted Payment', '₱5000 for Overdue Rent + Strike Penalty (Ref: 231029193)', '2026-11-15 22:42:34'),
(672, 2, 'login', '', '2026-11-16 03:30:11'),
(673, 2, 'login', '', '2026-11-16 04:45:37'),
(674, 1, 'login', '', '2026-11-16 10:54:02'),
(675, 34, 'login', '', '2026-11-17 04:42:10'),
(676, 18, 'Tenant Submitted Payment', '₱15000 for Monthly Rent (Ref: 20193819301)', '2026-11-17 10:07:44'),
(677, 2, 'login', '', '2026-11-17 17:09:09'),
(678, 2, 'Declined Tenant Payment', '₱15,000.00 from James Bondey (not recieved check your payment again)', '2026-11-17 17:09:33'),
(679, 2, 'Rejected application', 'Raymundo Sudo', '2026-11-17 17:17:21'),
(680, 2, 'Rejected application', 'Raymundo Sudo', '2026-11-17 17:18:53'),
(681, 2, 'Approved application', 'Raymundo Sudo', '2026-11-17 17:21:37'),
(682, 2, 'login', '', '2026-11-17 23:23:10'),
(683, 18, 'Tenant Submitted Payment', '₱15000 for Monthly Rent (Ref: TRX-840895)', '2026-11-17 23:24:01'),
(684, 2, 'login', '', '2026-11-17 23:24:18'),
(685, 2, 'Confirmed Tenant Payment', '₱15,000.00 from James Bondey', '2026-11-17 23:24:26'),
(686, 12, 'Tenant Submitted Payment', '₱8000 for Full Balance (Overdue + Advance) (Ref: 0294719103)', '2026-11-17 23:54:43'),
(687, 2, 'login', '', '2026-11-17 23:54:49'),
(688, 2, 'login', '', '2026-11-17 23:55:06'),
(689, 2, 'Confirmed Tenant Payment', '₱8,000.00 from Jake Peralta', '2026-11-17 23:55:15'),
(690, 12, 'Tenant Submitted Payment', '₱2000 for Monthly Rent (Ref: TRX-752544)', '2026-11-17 23:55:52'),
(691, 2, 'Declined Tenant Payment', '₱2,000.00 from Jake Peralta (wala ko baton ya)', '2026-11-17 23:57:35'),
(692, 2, 'Declined Tenant Payment', '₱5,000.00 from Jake Peralta (wala)', '2026-11-17 23:57:41'),
(693, 12, 'Tenant Submitted Payment', '₱2000 for Monthly Rent (Ref: TRX-866008)', '2026-11-17 23:57:46'),
(694, 2, 'Declined Tenant Payment', '₱2,000.00 from Jake Peralta (waay)', '2026-11-17 23:57:56'),
(695, 12, 'Tenant Submitted Payment', '₱1000 for Monthly Rent (Ref: 10274910)', '2026-11-17 23:58:08'),
(696, 2, 'Confirmed Tenant Payment', '₱1,000.00 from Jake Peralta', '2026-11-17 23:58:17'),
(697, 12, 'Tenant Submitted Payment', '₱1000 for Monthly Rent (Ref: TRX-969167)', '2026-11-17 23:59:29'),
(698, 2, 'Confirmed Tenant Payment', '₱1,000.00 from Jake Peralta', '2026-11-17 23:59:34'),
(699, 2, 'login', '', '2026-11-18 04:12:25'),
(700, 2, 'password reset requested', 'IP 124.217.14.190', '2026-11-18 07:20:32'),
(701, 2, 'password reset completed', 'IP 124.217.14.190', '2026-11-18 07:21:25'),
(702, 2, 'login', '', '2026-11-18 07:21:49'),
(703, 2, 'login', '', '2026-11-18 07:22:39'),
(704, 34, 'login', '', '2026-11-18 07:25:59'),
(705, 34, 'login', '', '2026-11-18 07:47:20'),
(706, 1, 'login', '', '2026-11-18 07:49:38'),
(707, 1, 'login', '', '2026-11-18 07:50:49'),
(708, 34, 'login', '', '2026-11-18 07:50:58'),
(709, 46, 'register', 'New lessor: JYP Enterprise', '2026-11-18 16:41:37'),
(710, 46, 'login (OTP verified)', '', '2026-11-18 16:42:36'),
(711, 1, 'login', '', '2026-11-18 16:42:55'),
(712, 1, 'Approved lessor ID 46', '', '2026-11-18 16:43:02'),
(713, 46, 'login', '', '2026-11-18 16:43:25'),
(714, 46, 'Submitted property for verification', 'OVY Building', '2026-11-18 16:58:11'),
(715, 1, 'Approved property verification', 'Property #26', '2026-11-18 16:58:23'),
(716, 46, 'Created contract template', 'Copy of Pwestora Standard', '2026-11-18 16:59:46'),
(717, 46, 'Created contract template', 'OVY Building', '2026-11-18 17:00:28'),
(718, 46, 'Updated property details', 'OVY Building', '2026-11-18 17:00:59'),
(719, 46, 'Approved application', 'Raymundo Sudo', '2026-11-18 17:04:02'),
(720, 46, 'Issued violation', 'Maintenance Responsibility (LC-0025-v1 · Clause 4) — strike 1', '2026-11-18 17:04:46'),
(721, 34, 'login', '', '2026-11-18 17:16:14'),
(722, 1, 'login', '', '2026-11-18 19:07:15'),
(723, 34, 'password reset requested', 'IP 2001:4454:72e:4f00:d147:f233:d303:cfa9', '2026-11-18 19:10:42'),
(724, 34, 'login', '', '2026-11-18 19:13:39'),
(725, 1, 'login', '', '2026-11-18 19:16:24'),
(726, 1, 'login', '', '2026-11-18 19:18:56'),
(727, 46, 'password reset requested', 'IP 2001:fd8:c418:d400:20ae:7588:3f6e:c0c8', '2026-11-19 13:26:05'),
(728, 46, 'password reset completed', 'IP 2001:fd8:c418:d400:20ae:7588:3f6e:c0c8', '2026-11-19 13:26:39'),
(729, 46, 'login', '', '2026-11-19 13:26:47'),
(730, 2, 'password reset requested', 'IP 110.54.175.61', '2026-11-19 13:30:11'),
(731, 2, 'password reset completed', 'IP 110.54.175.61', '2026-11-19 13:31:10');
INSERT INTO `audit_logs` (`id`, `actor_id`, `action`, `details`, `created_at`) VALUES
(732, 32, 'Tenant Submitted Payment', '₱191500 for Overdue Rent + Strike Penalty (Ref: 019838193)', '2026-11-19 13:36:10'),
(733, 2, 'login', '', '2026-11-19 13:36:41'),
(734, 2, 'Issued violation', 'Non-payment of Rent (LC-0009-v3 · Term & Rent) — strike 2', '2026-11-19 13:37:56'),
(735, 2, 'Issued violation', 'Bawal Inadik (LC-0009-v3 · Clause 9) — strike 3', '2026-11-19 13:39:00'),
(736, 2, 'login', '', '2026-11-20 09:20:40'),
(737, 34, 'password reset requested', 'IP 2001:4454:72e:4f00:e432:2866:9d6:6b55', '2026-11-20 11:42:55'),
(738, 34, 'password reset requested', 'IP 2001:4454:72e:4f00:e432:2866:9d6:6b55', '2026-11-20 11:43:16'),
(739, 34, 'password reset completed', 'IP 2001:4454:72e:4f00:e432:2866:9d6:6b55', '2026-11-20 11:44:17'),
(740, 34, 'login', '', '2026-11-20 11:44:34'),
(741, 34, 'Approved application', 'Anton', '2026-11-20 12:53:02'),
(742, 34, 'Opened revision of lease contract (v2)', 'Anton', '2026-11-20 12:54:26'),
(743, 34, 'Finalized lease contract v2', 'Anton', '2026-11-20 12:55:44'),
(744, 31, 'Tenant accepted lease contract v2', 'tenant_id 26', '2026-11-20 12:57:05'),
(745, 34, 'Advanced maintenance ticket', '[Air Conditioning - Unpleasant odor] gatubod → Approved', '2026-11-20 12:59:18'),
(746, 34, 'Issued violation', 'No Subleasing (LC-0026-v2 · Clause 5) — strike 1', '2026-11-20 13:02:20'),
(747, 34, 'Revoked violation', 'Citation #19 revoked', '2026-11-20 13:04:12'),
(748, 34, 'Issued violation', 'Use of Premises (LC-0026-v2 · Clause 3) — strike 1', '2026-11-20 13:05:45'),
(749, 34, 'password reset requested', 'IP 2001:4454:72e:4f00:e432:2866:9d6:6b55', '2026-11-20 13:14:26'),
(750, 34, 'password reset completed', 'IP 2001:4454:72e:4f00:e432:2866:9d6:6b55', '2026-11-20 13:15:14'),
(751, 34, 'login', '', '2026-11-20 13:15:22'),
(752, 34, 'login', '', '2026-11-20 13:15:41'),
(753, 2, 'login', '', '2026-11-20 13:24:17'),
(754, 2, 'Updated property details', 'The Lounge Building', '2026-11-20 13:25:41'),
(755, 2, 'Deleted property photo', 'Property #21', '2026-11-20 13:26:01'),
(756, 34, 'Issued violation', 'Non-payment of Rent (LC-0026-v2 · Term & Rent) — strike 1', '2026-11-20 13:35:32'),
(757, 34, 'Revoked violation', 'Citation #20 revoked', '2026-11-20 13:35:44'),
(758, 1, 'login', '', '2026-11-20 13:35:54'),
(759, 2, 'login', '', '2026-11-20 13:57:47'),
(760, 2, 'login', '', '2026-11-20 14:12:08'),
(761, 31, 'login', '', '2026-11-20 14:17:00'),
(762, 1, 'login', '', '2026-11-20 14:17:57'),
(763, 44, 'password reset requested', 'IP 2001:4454:72e:4f00:e432:2866:9d6:6b55', '2026-11-20 14:18:22'),
(764, 44, 'password reset completed', 'IP 2001:4454:72e:4f00:dce4:fa4:b8aa:9df0', '2026-11-20 14:19:34'),
(765, 44, 'login', '', '2026-11-20 14:20:00'),
(766, 1, 'login', '', '2026-11-20 14:20:59'),
(767, 1, 'Approved lessor ID 44', '', '2026-11-20 14:21:11'),
(768, 1, 'Suspended user', 'antonluiscorrales3601@gmail.com', '2026-11-20 14:21:23'),
(769, 44, 'login', '', '2026-11-20 14:21:55'),
(770, 34, 'login', '', '2026-11-20 14:33:53'),
(771, 2, 'login', '', '2026-11-20 15:16:31'),
(772, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → Under Review', '2026-11-20 15:16:50'),
(773, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → Approved', '2026-11-20 15:17:15'),
(774, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → Contractor Assigned', '2026-11-20 15:17:28'),
(775, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → Scheduled', '2026-11-20 15:17:33'),
(776, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → In Progress', '2026-11-20 15:18:09'),
(777, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → Inspection', '2026-11-20 15:18:12'),
(778, 2, 'Advanced maintenance ticket', '[Comfort Room - No water] away ga andar ang tubig sir → Completed', '2026-11-20 15:18:14'),
(779, 46, 'login', '', '2026-11-20 15:23:55'),
(780, 46, 'Opened revision of lease contract (v2)', 'Raymundo Sudo', '2026-11-20 15:24:09'),
(781, 46, 'Finalized lease contract v2', 'Raymundo Sudo', '2026-11-20 15:24:18'),
(782, 46, 'login', '', '2026-11-20 16:20:21'),
(783, 46, 'Sent counter-proposal/rebuttal', 'Jake Peralta', '2026-11-20 16:20:36'),
(784, 46, 'Approved application', 'Jake Peralta', '2026-11-20 16:24:24'),
(785, 12, 'Tenant Submitted Payment', '₱3000 for Security Deposit Top-Up (Ref: 5162762526171)', '2026-11-20 16:49:06'),
(786, 12, 'Tenant Submitted Payment', '₱5000 for Security Deposit Top-Up (Ref: 626271625256161)', '2026-11-20 16:49:37'),
(787, 46, 'login', '', '2026-11-20 16:55:05'),
(788, 46, 'Updated contract template', 'OVY Building', '2026-11-20 16:55:20'),
(789, 47, 'Lessee registered & phone verified via app', 'glennsazonjr@gmail.com', '2026-11-20 17:04:59'),
(790, 46, 'login', '', '2026-11-20 17:12:02'),
(791, 46, 'Approved application', 'Glenn Sazon Jr.', '2026-11-20 17:12:18'),
(792, 47, 'login', '', '2026-11-20 17:47:00'),
(793, 1, 'login', '', '2026-11-20 17:47:18'),
(794, 12, 'login', '', '2026-11-20 17:49:58'),
(795, 2, 'login', '', '2026-11-20 17:50:39'),
(796, 47, 'Updated profile details', 'Glenn Sazon Jr. (glennsazonjr@gmail.com, 09945884126)', '2026-11-20 18:13:49'),
(797, 1, 'login', '', '2026-11-20 18:15:35'),
(798, 46, 'login', '', '2026-11-20 23:51:11'),
(799, 12, 'login', '', '2026-11-20 23:53:54'),
(800, 45, 'Tenant accepted lease contract v2', 'tenant_id 25', '2026-11-21 00:07:48'),
(801, 45, 'Tenant Submitted Payment', '₱6000 for Security Deposit Top-Up (Ref: 142467)', '2026-11-21 04:12:21'),
(802, 46, 'login', '', '2026-11-21 04:13:03'),
(803, 46, 'Confirmed Tenant Payment', '₱6,000.00 from Raymundo Sudo', '2026-11-21 04:13:26'),
(804, 45, 'Updated profile details', 'Raymundo Sudo (raymundsudo@gmail.com, 092301994821)', '2026-11-21 04:37:39'),
(805, 2, 'login', '', '2026-11-21 04:51:51'),
(806, 1, 'login', '', '2026-11-21 04:52:02'),
(807, 1, 'login', '', '2026-11-21 05:02:22'),
(808, 2, 'login', '', '2026-11-21 05:05:54'),
(809, 1, 'login', '', '2026-11-21 05:14:46'),
(810, 1, 'login', '', '2026-11-21 05:15:26'),
(811, 48, 'Lessee registered & phone verified via app', 'justin@gmail.com', '2026-11-21 05:24:44'),
(812, 1, 'login', '', '2026-11-21 05:25:48'),
(813, 1, 'login', '', '2026-11-21 05:54:52'),
(814, 2, 'Sent counter-proposal/rebuttal', 'Raymundo Sudo', '2026-11-21 06:00:59'),
(815, 2, 'Approved application', 'Raymundo Sudo', '2026-11-21 06:01:38'),
(816, 45, 'Tenant Submitted Payment', '₱6000 for Monthly Rent (Ref: 817491824)', '2026-11-21 06:30:54'),
(817, 45, 'Tenant Submitted Payment', '₱10000 for Monthly Rent (Ref: 13214214)', '2026-11-21 06:31:35'),
(818, 2, 'Confirmed Tenant Payment', '₱10,000.00 from Raymundo Sudo', '2026-11-21 06:32:10'),
(819, 1, 'login', '', '2026-11-21 06:32:40'),
(820, 2, 'login', '', '2026-11-21 06:36:38'),
(821, 2, 'login', '', '2026-11-21 09:24:59'),
(822, 2, 'password reset requested', 'IP 175.176.77.62', '2026-11-30 08:50:36'),
(823, 2, 'password reset completed', 'IP 175.176.77.62', '2026-11-30 08:51:19'),
(824, 2, 'login', '', '2026-11-30 08:51:42'),
(825, 1, 'login', '', '2026-12-02 13:43:25'),
(826, 46, 'login', '', '2026-12-02 13:44:52'),
(827, 46, 'Sent counter-proposal/rebuttal', 'Jake Peralta', '2026-12-02 13:47:14'),
(828, 46, 'Sent counter-proposal/rebuttal', 'Jake Peralta', '2026-12-02 13:47:57'),
(829, 46, 'Approved application', 'Jake Peralta', '2026-12-02 13:48:03');

-- --------------------------------------------------------

--
-- Table structure for table `contract_templates`
--

CREATE TABLE `contract_templates` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `name` varchar(120) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `clauses` longtext NOT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `contract_templates`
--

INSERT INTO `contract_templates` (`id`, `lessor_id`, `name`, `description`, `clauses`, `is_default`, `created_at`, `updated_at`) VALUES
(1, 4, 'Copy of Pwestora Standard', 'w', '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', 1, '2026-11-08 15:10:26', '2026-11-08 15:13:40'),
(2, 2, 'The Lounge Building', '', '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (2%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"63dea9c2b5876b4a1da42330615fe9c127ec4e85\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"},{\"key\":\"front_parking_allocation\",\"label\":\"Front Parking Allocation\",\"text\":\"Front parking slots are shared on a first-come, first-served basis strictly for active customers and short-term loading\\/unloading. Overnight parking, vehicle repairs, or blocking the corner driveway and sidewalk access are not allowed.\",\"ref\":\"\",\"base\":\"e5fd944c1eca27ff8a7f766fb69e8ee924314b6b\"},{\"key\":\"noise_odor_control\",\"label\":\"Noise & Odor Control\",\"text\":\"Loudspeakers, live music, or equipment producing excessive vibration must be kept within decibel limits so as not to disturb neighboring commercial units. Kitchens and workshops must install proper exhaust ducting directed away from adjacent balconies and upper-floor windows.\",\"ref\":\"\",\"base\":\"61178bf67ac070cb00a4c0583f1c2c48d0bba986\"},{\"key\":\"operating_hours_security\",\"label\":\"Operating Hours & Security\",\"text\":\"Tenants must coordinate after-hours deliveries, late-night operations, or overnight maintenance work with building security in advance. Each tenant is responsible for locking their glass doors and roll-up shutters upon closing.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties)\",\"base\":\"42936aeb81ff73415f565513228f07adfe58869d\"}]', 0, '2026-11-13 15:10:41', '2026-11-13 15:10:41'),
(3, 46, 'Copy of Pwestora Standard', '', '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"},{\"key\":\"meow\",\"label\":\"Meow\",\"text\":\"meow meow\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties)\",\"base\":\"bacea530803666ee660916c35c29a4fefabeec59\"}]', 0, '2026-11-18 16:59:46', '2026-11-18 16:59:46'),
(4, 46, 'OVY Building', '', '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', 0, '2026-11-18 17:00:28', '2026-11-20 16:55:20');

-- --------------------------------------------------------

--
-- Table structure for table `contract_template_properties`
--

CREATE TABLE `contract_template_properties` (
  `property_id` int(11) NOT NULL,
  `template_id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `contract_template_properties`
--

INSERT INTO `contract_template_properties` (`property_id`, `template_id`, `lessor_id`) VALUES
(21, 2, 2),
(26, 4, 46);

-- --------------------------------------------------------

--
-- Table structure for table `deposits`
--

CREATE TABLE `deposits` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `method` varchar(50) DEFAULT 'Cash',
  `status` enum('locked','released') NOT NULL DEFAULT 'locked',
  `note` varchar(255) DEFAULT NULL,
  `released_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `deposits`
--

INSERT INTO `deposits` (`id`, `lessor_id`, `tenant_id`, `amount`, `created_at`, `method`, `status`, `note`, `released_at`) VALUES
(1, 34, 12, 200000.00, '2026-10-21 21:33:41', 'Cash', 'released', 'Emergency release · Oct 21 · replenishment scheduled', '2026-10-21 05:05:13'),
(2, 34, 13, 50000.00, '2026-10-21 21:33:41', 'Cash', 'locked', NULL, NULL),
(3, 2, 5, 500000.00, '2026-10-21 21:33:41', 'Cash', 'released', 'Emergency release · Oct 21 · replenishment scheduled', '2026-10-21 05:11:44'),
(6, 34, 13, 100000.00, '2026-10-21 21:33:41', 'Cash', 'locked', NULL, NULL),
(8, 2, 22, 10000.00, '2026-10-28 07:58:17', 'Cash', 'locked', NULL, NULL),
(9, 2, 21, 10000.00, '2026-11-14 02:39:52', 'bank_transfer', 'locked', 'Tenant Deposit Top-Up Verified', NULL),
(10, 2, 22, 10000.00, '2026-11-15 08:53:15', 'Bank Transfer', 'locked', NULL, NULL),
(11, 46, 25, 6000.00, '2026-11-21 04:13:26', 'bank_transfer', 'locked', 'Tenant Deposit Top-Up Verified', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `disputes`
--

CREATE TABLE `disputes` (
  `id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `type` varchar(150) NOT NULL,
  `status` enum('open','resolved') NOT NULL DEFAULT 'open',
  `filed_at` datetime NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `installment_requests`
--

CREATE TABLE `installment_requests` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `plan_label` varchar(60) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `current_part` tinyint(4) NOT NULL DEFAULT 1,
  `total_parts` tinyint(4) NOT NULL DEFAULT 2,
  `part1_due_date` date DEFAULT NULL,
  `part2_due_date` date DEFAULT NULL,
  `part1_paid` tinyint(1) NOT NULL DEFAULT 0,
  `part2_paid` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `installment_requests`
--

INSERT INTO `installment_requests` (`id`, `lessor_id`, `tenant_id`, `reason`, `plan_label`, `amount`, `status`, `created_at`, `current_part`, `total_parts`, `part1_due_date`, `part2_due_date`, `part1_paid`, `part2_paid`) VALUES
(2, 2, 5, 'Cash flow delay this month', '2 payments', 2500.00, 'approved', '2026-10-14 17:17:35', 1, 2, NULL, NULL, 0, 0),
(3, 34, 12, 'Seasonal Business Slowdown', '2 payments', 50000.00, 'pending', '2026-10-20 20:08:39', 1, 2, NULL, NULL, 0, 0),
(4, 34, 13, 'Kitchen Accidental Fire', '2 payments', 40000.00, 'pending', '2026-10-21 00:52:43', 1, 2, NULL, NULL, 0, 0),
(5, 34, 13, 'Costly renovation', '2 payments', 65000.00, 'approved', '2026-10-21 01:16:10', 1, 2, NULL, NULL, 0, 0),
(6, 34, 13, 'testing', '3 payments', 3500.00, 'approved', '2026-10-21 05:04:29', 1, 2, NULL, NULL, 0, 0),
(7, 34, 12, 'Seasonal Business Slowdown', '2 payments', 20000.00, 'approved', '2026-10-21 19:01:19', 1, 2, NULL, NULL, 0, 0),
(8, 2, 8, 'Cash flow delay this month', '2 payments', 5000.00, 'approved', '2026-10-23 04:58:18', 1, 2, NULL, NULL, 0, 0),
(9, 2, 21, 'Unexpected business expense', '3 payments', 15000.00, 'rejected', '2026-10-28 04:53:17', 1, 2, NULL, NULL, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `lease_checklist_acknowledgments`
--

CREATE TABLE `lease_checklist_acknowledgments` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `item_key` varchar(60) NOT NULL,
  `acknowledged_at` datetime NOT NULL DEFAULT current_timestamp(),
  `tenant_id` int(11) DEFAULT NULL,
  `application_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `lease_checklist_acknowledgments`
--

INSERT INTO `lease_checklist_acknowledgments` (`id`, `user_id`, `item_key`, `acknowledged_at`, `tenant_id`, `application_id`) VALUES
(1, 7, 'security_deposit', '2026-08-27 01:03:04', NULL, NULL),
(2, 7, 'rent_escalation', '2026-08-27 01:03:04', NULL, NULL),
(3, 7, 'use_of_premises', '2026-08-27 01:03:04', NULL, NULL),
(4, 7, 'maintenance_responsibility', '2026-08-27 01:03:04', NULL, NULL),
(5, 7, 'no_sublease', '2026-08-27 01:03:04', NULL, NULL),
(6, 7, 'termination_notice', '2026-08-27 01:03:04', NULL, NULL),
(7, 7, 'insurance', '2026-08-27 01:03:04', NULL, NULL),
(8, 7, 'compliance', '2026-08-27 01:03:04', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `lease_contracts`
--

CREATE TABLE `lease_contracts` (
  `id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `template_id` int(11) DEFAULT NULL,
  `template_name` varchar(120) DEFAULT NULL,
  `monthly_rent` decimal(12,2) NOT NULL DEFAULT 0.00,
  `term_months` int(11) NOT NULL DEFAULT 0,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `security_deposit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `advance_rent` decimal(12,2) NOT NULL DEFAULT 0.00,
  `due_day` tinyint(4) NOT NULL DEFAULT 1,
  `clauses` longtext NOT NULL,
  `special_provisions` text DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'draft',
  `version` int(11) NOT NULL DEFAULT 1,
  `finalized_at` datetime DEFAULT NULL,
  `accepted_at` datetime DEFAULT NULL,
  `rejected_at` datetime DEFAULT NULL,
  `rejection_reason` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `lease_contracts`
--

INSERT INTO `lease_contracts` (`id`, `tenant_id`, `lessor_id`, `template_id`, `template_name`, `monthly_rent`, `term_months`, `start_date`, `end_date`, `security_deposit`, `advance_rent`, `due_day`, `clauses`, `special_provisions`, `status`, `version`, `finalized_at`, `accepted_at`, `rejected_at`, `rejection_reason`, `created_at`, `updated_at`) VALUES
(1, 22, 2, NULL, 'Pwestora Standard', 15000.00, 24, '2026-10-28', NULL, 30000.00, 15000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'draft', 1, NULL, NULL, NULL, NULL, '2026-11-08 12:01:55', '2026-11-08 12:01:55'),
(2, 20, 2, NULL, 'Pwestora Standard', 5000.00, 36, '2026-10-27', NULL, 10000.00, 5000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'draft', 1, NULL, NULL, NULL, NULL, '2026-11-08 12:04:22', '2026-11-08 12:04:22'),
(3, 6, 2, NULL, 'Pwestora Standard', 1500.00, 12, '2026-09-14', NULL, 3000.00, 1500.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'draft', 1, NULL, NULL, NULL, NULL, '2026-11-08 12:27:32', '2026-11-08 12:27:32'),
(4, 4, 2, NULL, 'Pwestora Standard', 7000.00, 24, '2026-09-06', NULL, 14000.00, 7000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'draft', 1, NULL, NULL, NULL, NULL, '2026-11-08 12:28:38', '2026-11-08 12:29:12'),
(5, 2, 2, NULL, 'Pwestora Standard', 0.00, 12, '2026-08-21', NULL, 0.00, 0.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'draft', 1, NULL, NULL, NULL, NULL, '2026-11-08 14:55:41', '2026-11-08 14:55:41'),
(6, 9, 2, NULL, 'Pwestora Standard', 3000.00, 24, '2026-10-19', NULL, 6000.00, 3000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"},{\"key\":\"custom_262d0661\",\"label\":\"Bawal Inadik\",\"text\":\"nugay inadik di ha\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties)\",\"base\":\"\"}]', '', 'terminated', 3, '2026-11-08 16:15:52', NULL, '2026-11-08 16:16:15', 'ano gina mean mo nga inadik?', '2026-11-08 14:56:38', '2026-11-19 14:47:57'),
(7, 23, 2, 2, 'The Lounge Building', 15000.00, 36, '2026-11-15', '2029-11-14', 30000.00, 15000.00, 15, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (2%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"63dea9c2b5876b4a1da42330615fe9c127ec4e85\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"},{\"key\":\"front_parking_allocation\",\"label\":\"Front Parking Allocation\",\"text\":\"Front parking slots are shared on a first-come, first-served basis strictly for active customers and short-term loading\\/unloading. Overnight parking, vehicle repairs, or blocking the corner driveway and sidewalk access are not allowed.\",\"ref\":\"\",\"base\":\"e5fd944c1eca27ff8a7f766fb69e8ee924314b6b\"},{\"key\":\"noise_odor_control\",\"label\":\"Noise & Odor Control\",\"text\":\"Loudspeakers, live music, or equipment producing excessive vibration must be kept within decibel limits so as not to disturb neighboring commercial units. Kitchens and workshops must install proper exhaust ducting directed away from adjacent balconies and upper-floor windows.\",\"ref\":\"\",\"base\":\"61178bf67ac070cb00a4c0583f1c2c48d0bba986\"},{\"key\":\"operating_hours_security\",\"label\":\"Operating Hours & Security\",\"text\":\"Tenants must coordinate after-hours deliveries, late-night operations, or overnight maintenance work with building security in advance. Each tenant is responsible for locking their glass doors and roll-up shutters upon closing.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties)\",\"base\":\"42936aeb81ff73415f565513228f07adfe58869d\"}]', '', 'accepted', 1, '2026-11-15 10:22:37', '2026-11-15 15:45:25', NULL, NULL, '2026-11-15 10:22:37', '2026-11-15 15:45:25'),
(8, 24, 2, 2, 'The Lounge Building', 15000.00, 12, '2026-11-30', '2027-11-29', 30000.00, 15000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (2%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"63dea9c2b5876b4a1da42330615fe9c127ec4e85\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"},{\"key\":\"front_parking_allocation\",\"label\":\"Front Parking Allocation\",\"text\":\"Front parking slots are shared on a first-come, first-served basis strictly for active customers and short-term loading\\/unloading. Overnight parking, vehicle repairs, or blocking the corner driveway and sidewalk access are not allowed.\",\"ref\":\"\",\"base\":\"e5fd944c1eca27ff8a7f766fb69e8ee924314b6b\"},{\"key\":\"noise_odor_control\",\"label\":\"Noise & Odor Control\",\"text\":\"Loudspeakers, live music, or equipment producing excessive vibration must be kept within decibel limits so as not to disturb neighboring commercial units. Kitchens and workshops must install proper exhaust ducting directed away from adjacent balconies and upper-floor windows.\",\"ref\":\"\",\"base\":\"61178bf67ac070cb00a4c0583f1c2c48d0bba986\"},{\"key\":\"operating_hours_security\",\"label\":\"Operating Hours & Security\",\"text\":\"Tenants must coordinate after-hours deliveries, late-night operations, or overnight maintenance work with building security in advance. Each tenant is responsible for locking their glass doors and roll-up shutters upon closing.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties)\",\"base\":\"42936aeb81ff73415f565513228f07adfe58869d\"}]', '', 'accepted', 1, '2026-11-17 17:21:37', '2026-11-17 17:54:27', NULL, NULL, '2026-11-17 17:21:37', '2026-11-17 17:54:27'),
(9, 25, 46, 4, 'OVY Building', 8000.00, 12, '2026-11-30', '2027-11-29', 16000.00, 8000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'accepted', 2, '2026-11-20 15:24:18', '2026-11-21 00:07:48', NULL, NULL, '2026-11-18 17:04:01', '2026-11-21 00:07:48'),
(10, 26, 34, NULL, 'Pwestora Standard', 250000.00, 60, '2026-11-30', '2031-11-29', 500000.00, 250000.00, 30, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice. No escalation first 2 years\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'accepted', 2, '2026-11-20 12:55:44', '2026-11-20 12:57:05', NULL, NULL, '2026-11-20 12:53:02', '2026-11-20 12:57:05'),
(11, 27, 46, 4, 'OVY Building', 8000.00, 12, '2026-12-17', '2027-12-16', 16000.00, 8000.00, 17, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"},{\"key\":\"meow\",\"label\":\"mEOW\",\"text\":\"Meow\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties)\",\"base\":\"5cbacf2ad232e0d53d05f271de966bf600e6bd03\"}]', '', 'accepted', 1, '2026-11-20 16:24:24', '2026-11-20 16:27:20', NULL, NULL, '2026-11-20 16:24:24', '2026-11-20 16:27:20'),
(12, 28, 46, 4, 'OVY Building', 1000.00, 12, '2026-12-31', '2027-12-30', 2000.00, 1000.00, 31, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'accepted', 1, '2026-11-20 17:12:18', '2026-11-20 17:42:43', NULL, NULL, '2026-11-20 17:12:18', '2026-11-20 17:42:43'),
(13, 29, 2, NULL, 'Pwestora Standard', 150000.00, 36, '2026-12-28', '2029-12-27', 300000.00, 150000.00, 28, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'terminated', 1, '2026-11-21 06:01:38', '2026-11-21 06:05:06', NULL, NULL, '2026-11-21 06:01:38', '2026-11-21 06:08:20'),
(14, 30, 46, 4, 'OVY Building', 7000.00, 12, '2026-12-17', '2027-12-16', 14000.00, 7000.00, 17, '[{\"key\":\"security_deposit\",\"label\":\"Security Deposit\",\"text\":\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\",\"ref\":\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\",\"base\":\"a64587579015558ea97c8b1abfde91d440cccd14\"},{\"key\":\"rent_escalation\",\"label\":\"Rent Escalation\",\"text\":\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\",\"ref\":\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\",\"base\":\"8178e907b97c7ca15c94a219928b71cfa9876f35\"},{\"key\":\"use_of_premises\",\"label\":\"Use of Premises\",\"text\":\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\",\"ref\":\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\",\"base\":\"2cd9e20f10ff9342abecb43736b3509fae344710\"},{\"key\":\"maintenance_responsibility\",\"label\":\"Maintenance Responsibility\",\"text\":\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\",\"ref\":\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\",\"base\":\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\"},{\"key\":\"no_sublease\",\"label\":\"No Subleasing\",\"text\":\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\",\"ref\":\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\",\"base\":\"5c8460e714c44422135d234cf2ad3b92737b62c2\"},{\"key\":\"termination_notice\",\"label\":\"Termination Notice\",\"text\":\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\",\"base\":\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\"},{\"key\":\"insurance\",\"label\":\"Insurance\",\"text\":\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\",\"ref\":\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\",\"base\":\"0f7a51ceefce151310520d29e1a937b5b14479e4\"},{\"key\":\"compliance\",\"label\":\"Legal Compliance\",\"text\":\"The tenant will comply with all applicable national and local laws — including business permits, fire safety, and zoning regulations — for the duration of the lease.\",\"ref\":\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\",\"base\":\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\"}]', '', 'accepted', 1, '2026-12-02 13:48:03', '2026-12-02 13:50:24', NULL, NULL, '2026-12-02 13:48:03', '2026-12-02 13:50:24');

-- --------------------------------------------------------

--
-- Table structure for table `lease_contract_history`
--

CREATE TABLE `lease_contract_history` (
  `id` int(11) NOT NULL,
  `contract_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `version` int(11) NOT NULL,
  `snapshot` longtext NOT NULL,
  `status_at_archive` varchar(20) NOT NULL,
  `archived_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `lease_contract_history`
--

INSERT INTO `lease_contract_history` (`id`, `contract_id`, `tenant_id`, `version`, `snapshot`, `status_at_archive`, `archived_at`) VALUES
(1, 6, 9, 1, '{\"id\":6,\"tenant_id\":9,\"lessor_id\":2,\"template_id\":null,\"template_name\":\"Pwestora Standard\",\"monthly_rent\":\"3000.00\",\"term_months\":24,\"start_date\":\"2026-10-19\",\"end_date\":null,\"security_deposit\":\"6000.00\",\"advance_rent\":\"3000.00\",\"due_day\":30,\"clauses\":\"[{\\\"key\\\":\\\"security_deposit\\\",\\\"label\\\":\\\"Security Deposit\\\",\\\"text\\\":\\\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\\\",\\\"ref\\\":\\\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\\\",\\\"base\\\":\\\"a64587579015558ea97c8b1abfde91d440cccd14\\\"},{\\\"key\\\":\\\"rent_escalation\\\",\\\"label\\\":\\\"Rent Escalation\\\",\\\"text\\\":\\\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\\\",\\\"base\\\":\\\"8178e907b97c7ca15c94a219928b71cfa9876f35\\\"},{\\\"key\\\":\\\"use_of_premises\\\",\\\"label\\\":\\\"Use of Premises\\\",\\\"text\\\":\\\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\\\",\\\"ref\\\":\\\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\\\",\\\"base\\\":\\\"2cd9e20f10ff9342abecb43736b3509fae344710\\\"},{\\\"key\\\":\\\"maintenance_responsibility\\\",\\\"label\\\":\\\"Maintenance Responsibility\\\",\\\"text\\\":\\\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\\\",\\\"ref\\\":\\\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\\\",\\\"base\\\":\\\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\\\"},{\\\"key\\\":\\\"no_sublease\\\",\\\"label\\\":\\\"No Subleasing\\\",\\\"text\\\":\\\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\\\",\\\"ref\\\":\\\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\\\",\\\"base\\\":\\\"5c8460e714c44422135d234cf2ad3b92737b62c2\\\"},{\\\"key\\\":\\\"termination_notice\\\",\\\"label\\\":\\\"Termination Notice\\\",\\\"text\\\":\\\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\\\",\\\"base\\\":\\\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\\\"},{\\\"key\\\":\\\"insurance\\\",\\\"label\\\":\\\"Insurance\\\",\\\"text\\\":\\\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\\\",\\\"base\\\":\\\"0f7a51ceefce151310520d29e1a937b5b14479e4\\\"},{\\\"key\\\":\\\"compliance\\\",\\\"label\\\":\\\"Legal Compliance\\\",\\\"text\\\":\\\"The tenant will comply with all applicable national and local laws \\u2014 including business permits, fire safety, and zoning regulations \\u2014 for the duration of the lease.\\\",\\\"ref\\\":\\\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\\\",\\\"base\\\":\\\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\\\"},{\\\"key\\\":\\\"custom_262d0661\\\",\\\"label\\\":\\\"Bawal Inadik\\\",\\\"text\\\":\\\"nugay inadik di ha\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties)\\\",\\\"base\\\":\\\"\\\"}]\",\"special_provisions\":\"\",\"status\":\"finalized\",\"version\":1,\"finalized_at\":\"2026-11-08 14:57:08\",\"accepted_at\":null,\"created_at\":\"2026-11-08 14:56:38\",\"updated_at\":\"2026-11-08 14:57:08\"}', 'finalized', '2026-11-08 15:14:27'),
(2, 6, 9, 2, '{\"id\":6,\"tenant_id\":9,\"lessor_id\":2,\"template_id\":null,\"template_name\":\"Pwestora Standard\",\"monthly_rent\":\"3000.00\",\"term_months\":24,\"start_date\":\"2026-10-19\",\"end_date\":null,\"security_deposit\":\"6000.00\",\"advance_rent\":\"3000.00\",\"due_day\":30,\"clauses\":\"[{\\\"key\\\":\\\"security_deposit\\\",\\\"label\\\":\\\"Security Deposit\\\",\\\"text\\\":\\\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\\\",\\\"ref\\\":\\\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\\\",\\\"base\\\":\\\"a64587579015558ea97c8b1abfde91d440cccd14\\\"},{\\\"key\\\":\\\"rent_escalation\\\",\\\"label\\\":\\\"Rent Escalation\\\",\\\"text\\\":\\\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\\\",\\\"base\\\":\\\"8178e907b97c7ca15c94a219928b71cfa9876f35\\\"},{\\\"key\\\":\\\"use_of_premises\\\",\\\"label\\\":\\\"Use of Premises\\\",\\\"text\\\":\\\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\\\",\\\"ref\\\":\\\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\\\",\\\"base\\\":\\\"2cd9e20f10ff9342abecb43736b3509fae344710\\\"},{\\\"key\\\":\\\"maintenance_responsibility\\\",\\\"label\\\":\\\"Maintenance Responsibility\\\",\\\"text\\\":\\\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\\\",\\\"ref\\\":\\\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\\\",\\\"base\\\":\\\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\\\"},{\\\"key\\\":\\\"no_sublease\\\",\\\"label\\\":\\\"No Subleasing\\\",\\\"text\\\":\\\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\\\",\\\"ref\\\":\\\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\\\",\\\"base\\\":\\\"5c8460e714c44422135d234cf2ad3b92737b62c2\\\"},{\\\"key\\\":\\\"termination_notice\\\",\\\"label\\\":\\\"Termination Notice\\\",\\\"text\\\":\\\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\\\",\\\"base\\\":\\\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\\\"},{\\\"key\\\":\\\"insurance\\\",\\\"label\\\":\\\"Insurance\\\",\\\"text\\\":\\\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\\\",\\\"base\\\":\\\"0f7a51ceefce151310520d29e1a937b5b14479e4\\\"},{\\\"key\\\":\\\"compliance\\\",\\\"label\\\":\\\"Legal Compliance\\\",\\\"text\\\":\\\"The tenant will comply with all applicable national and local laws \\u2014 including business permits, fire safety, and zoning regulations \\u2014 for the duration of the lease.\\\",\\\"ref\\\":\\\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\\\",\\\"base\\\":\\\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\\\"},{\\\"key\\\":\\\"custom_262d0661\\\",\\\"label\\\":\\\"Bawal Inadik\\\",\\\"text\\\":\\\"nugay inadik di ha\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties)\\\",\\\"base\\\":\\\"\\\"}]\",\"special_provisions\":\"\",\"status\":\"finalized\",\"version\":2,\"finalized_at\":\"2026-11-08 15:14:32\",\"accepted_at\":null,\"created_at\":\"2026-11-08 14:56:38\",\"updated_at\":\"2026-11-08 15:14:32\"}', 'finalized', '2026-11-08 15:34:05'),
(3, 10, 26, 1, '{\"id\":10,\"tenant_id\":26,\"lessor_id\":34,\"template_id\":null,\"template_name\":\"Pwestora Standard\",\"monthly_rent\":\"250000.00\",\"term_months\":60,\"start_date\":\"2026-11-30\",\"end_date\":\"2031-11-29\",\"security_deposit\":\"500000.00\",\"advance_rent\":\"250000.00\",\"due_day\":30,\"clauses\":\"[{\\\"key\\\":\\\"security_deposit\\\",\\\"label\\\":\\\"Security Deposit\\\",\\\"text\\\":\\\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\\\",\\\"ref\\\":\\\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\\\",\\\"base\\\":\\\"a64587579015558ea97c8b1abfde91d440cccd14\\\"},{\\\"key\\\":\\\"rent_escalation\\\",\\\"label\\\":\\\"Rent Escalation\\\",\\\"text\\\":\\\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\\\",\\\"base\\\":\\\"8178e907b97c7ca15c94a219928b71cfa9876f35\\\"},{\\\"key\\\":\\\"use_of_premises\\\",\\\"label\\\":\\\"Use of Premises\\\",\\\"text\\\":\\\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\\\",\\\"ref\\\":\\\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\\\",\\\"base\\\":\\\"2cd9e20f10ff9342abecb43736b3509fae344710\\\"},{\\\"key\\\":\\\"maintenance_responsibility\\\",\\\"label\\\":\\\"Maintenance Responsibility\\\",\\\"text\\\":\\\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\\\",\\\"ref\\\":\\\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\\\",\\\"base\\\":\\\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\\\"},{\\\"key\\\":\\\"no_sublease\\\",\\\"label\\\":\\\"No Subleasing\\\",\\\"text\\\":\\\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\\\",\\\"ref\\\":\\\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\\\",\\\"base\\\":\\\"5c8460e714c44422135d234cf2ad3b92737b62c2\\\"},{\\\"key\\\":\\\"termination_notice\\\",\\\"label\\\":\\\"Termination Notice\\\",\\\"text\\\":\\\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\\\",\\\"base\\\":\\\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\\\"},{\\\"key\\\":\\\"insurance\\\",\\\"label\\\":\\\"Insurance\\\",\\\"text\\\":\\\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\\\",\\\"base\\\":\\\"0f7a51ceefce151310520d29e1a937b5b14479e4\\\"},{\\\"key\\\":\\\"compliance\\\",\\\"label\\\":\\\"Legal Compliance\\\",\\\"text\\\":\\\"The tenant will comply with all applicable national and local laws \\u2014 including business permits, fire safety, and zoning regulations \\u2014 for the duration of the lease.\\\",\\\"ref\\\":\\\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\\\",\\\"base\\\":\\\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\\\"}]\",\"special_provisions\":\"\",\"status\":\"finalized\",\"version\":1,\"finalized_at\":\"2026-11-20 12:53:02\",\"accepted_at\":null,\"rejected_at\":null,\"rejection_reason\":null,\"created_at\":\"2026-11-20 12:53:02\",\"updated_at\":\"2026-11-20 12:53:02\"}', 'finalized', '2026-11-20 12:54:26'),
(4, 9, 25, 1, '{\"id\":9,\"tenant_id\":25,\"lessor_id\":46,\"template_id\":4,\"template_name\":\"OVY Building\",\"monthly_rent\":\"8000.00\",\"term_months\":12,\"start_date\":\"2026-11-30\",\"end_date\":\"2027-11-29\",\"security_deposit\":\"16000.00\",\"advance_rent\":\"8000.00\",\"due_day\":30,\"clauses\":\"[{\\\"key\\\":\\\"security_deposit\\\",\\\"label\\\":\\\"Security Deposit\\\",\\\"text\\\":\\\"A security deposit equivalent to two (2) months\' rent will be collected and held. It is refundable within 30 days of lease-end, less any deductions for damages or unpaid obligations.\\\",\\\"ref\\\":\\\"Civil Code (RA 386) Art. 1306 (freedom of stipulation); Arts. 1665 & 1667 (return of premises; lessee liable for deterioration)\\\",\\\"base\\\":\\\"a64587579015558ea97c8b1abfde91d440cccd14\\\"},{\\\"key\\\":\\\"rent_escalation\\\",\\\"label\\\":\\\"Rent Escalation\\\",\\\"text\\\":\\\"Monthly rent may increase by up to five percent (5%) upon each annual renewal, consistent with standard commercial leasing practice.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties). RA 9653 (Rent Control Act) covers residential units only, so commercial escalation is by agreement\\\",\\\"base\\\":\\\"8178e907b97c7ca15c94a219928b71cfa9876f35\\\"},{\\\"key\\\":\\\"use_of_premises\\\",\\\"label\\\":\\\"Use of Premises\\\",\\\"text\\\":\\\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\\\",\\\"ref\\\":\\\"Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\\\",\\\"base\\\":\\\"2cd9e20f10ff9342abecb43736b3509fae344710\\\"},{\\\"key\\\":\\\"maintenance_responsibility\\\",\\\"label\\\":\\\"Maintenance Responsibility\\\",\\\"text\\\":\\\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\\\",\\\"ref\\\":\\\"Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\\\",\\\"base\\\":\\\"5facdff01e1161b4c4d6ec64bca0a2c69fc023b5\\\"},{\\\"key\\\":\\\"no_sublease\\\",\\\"label\\\":\\\"No Subleasing\\\",\\\"text\\\":\\\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\\\",\\\"ref\\\":\\\"Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\\\",\\\"base\\\":\\\"5c8460e714c44422135d234cf2ad3b92737b62c2\\\"},{\\\"key\\\":\\\"termination_notice\\\",\\\"label\\\":\\\"Termination Notice\\\",\\\"text\\\":\\\"At least thirty (30) days\' written notice is required before vacating the premises or terminating the lease early.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Arts. 1659 & 1673 (rescission; grounds for judicial ejectment)\\\",\\\"base\\\":\\\"c6c4ef85b8ccd054294868dfbc0ab2d5519212a4\\\"},{\\\"key\\\":\\\"insurance\\\",\\\"label\\\":\\\"Insurance\\\",\\\"text\\\":\\\"The tenant is responsible for insuring their own business property, inventory, and equipment within the premises.\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation); Insurance Code (PD 612, as amended by RA 10607)\\\",\\\"base\\\":\\\"0f7a51ceefce151310520d29e1a937b5b14479e4\\\"},{\\\"key\\\":\\\"compliance\\\",\\\"label\\\":\\\"Legal Compliance\\\",\\\"text\\\":\\\"The tenant will comply with all applicable national and local laws \\u2014 including business permits, fire safety, and zoning regulations \\u2014 for the duration of the lease.\\\",\\\"ref\\\":\\\"Local Government Code (RA 7160) on business permits; Fire Code of the Philippines (RA 9514); Civil Code Art. 1657\\\",\\\"base\\\":\\\"036ccccf18f9a7b67ac0b32c559ea5116fbbd9fe\\\"},{\\\"key\\\":\\\"meow\\\",\\\"label\\\":\\\"mEOW\\\",\\\"text\\\":\\\"Meow\\\",\\\"ref\\\":\\\"Civil Code Art. 1306 (stipulation of the parties)\\\",\\\"base\\\":\\\"5cbacf2ad232e0d53d05f271de966bf600e6bd03\\\"}]\",\"special_provisions\":\"\",\"status\":\"finalized\",\"version\":1,\"finalized_at\":\"2026-11-18 17:04:01\",\"accepted_at\":null,\"rejected_at\":null,\"rejection_reason\":null,\"created_at\":\"2026-11-18 17:04:01\",\"updated_at\":\"2026-11-18 17:04:01\"}', 'finalized', '2026-11-20 15:24:09');

-- --------------------------------------------------------

--
-- Table structure for table `lessor_profiles`
--

CREATE TABLE `lessor_profiles` (
  `user_id` int(11) NOT NULL,
  `business_permit_path` varchar(255) DEFAULT NULL,
  `sec_dti_path` varchar(255) DEFAULT NULL,
  `bir_cert_path` varchar(255) DEFAULT NULL,
  `land_title_path` varchar(255) DEFAULT NULL,
  `gov_id_path` varchar(255) DEFAULT NULL,
  `bank_account` varchar(150) DEFAULT NULL,
  `verified_by` int(11) DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `lessor_profiles`
--

INSERT INTO `lessor_profiles` (`user_id`, `business_permit_path`, `sec_dti_path`, `bir_cert_path`, `land_title_path`, `gov_id_path`, `bank_account`, `verified_by`, `verified_at`) VALUES
(2, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-08-21 02:33:07'),
(4, 'uploads/verification/4/business_permit_77f52372.png', 'uploads/verification/4/sec_dti_ac9c0fb6.png', 'uploads/verification/4/bir_cert_055d3d64.png', 'uploads/verification/4/land_title_191e3c3f.png', 'uploads/verification/4/gov_id_8b50f31c.png', NULL, 1, '2026-08-22 06:14:27'),
(6, 'uploads/verification/6/business_permit_b9265cfc.jpg', 'uploads/verification/6/sec_dti_14341017.jpg', 'uploads/verification/6/bir_cert_a60de5f8.jpg', 'uploads/verification/6/land_title_f401abd3.png', 'uploads/verification/6/gov_id_9e8bc6e2.jpg', NULL, 1, '2026-08-23 07:52:15'),
(34, 'uploads/verification/34/business_permit_97e1da93.png', 'uploads/verification/34/sec_dti_dd5c7b6d.png', 'uploads/verification/34/bir_cert_a027ea4f.png', 'uploads/verification/34/land_title_40e5bbaf.png', 'uploads/verification/34/gov_id_da4eb2fd.png', NULL, 1, '2026-10-20 16:15:31'),
(35, 'uploads/verification/35/business_permit_9764bd12.png', 'uploads/verification/35/sec_dti_419161f4.png', 'uploads/verification/35/bir_cert_79a5bc68.png', 'uploads/verification/35/land_title_c8f6fd25.png', 'uploads/verification/35/gov_id_102b6922.png', NULL, 1, '2026-10-21 05:56:43'),
(36, 'uploads/verification/36/business_permit_5987a525.png', 'uploads/verification/36/sec_dti_c14cefb2.png', 'uploads/verification/36/bir_cert_cfbe587c.png', 'uploads/verification/36/land_title_abb9f4f5.png', 'uploads/verification/36/gov_id_154aa5b6.png', NULL, 1, '2026-10-22 23:05:17'),
(37, 'uploads/verification/37/business_permit_d69c94ab.png', 'uploads/verification/37/sec_dti_a3180853.png', 'uploads/verification/37/bir_cert_8ecd7cea.png', 'uploads/verification/37/land_title_47b77b1b.png', 'uploads/verification/37/gov_id_51b6ad2c.png', NULL, 1, '2026-10-22 23:29:40'),
(38, 'uploads/verification/38/business_permit_6243f954.png', 'uploads/verification/38/sec_dti_c7c7065c.png', 'uploads/verification/38/bir_cert_97cc11fd.png', 'uploads/verification/38/land_title_0e6f834b.png', 'uploads/verification/38/gov_id_323bd5b7.png', NULL, 1, '2026-10-22 23:44:19'),
(43, 'uploads/verification/43/business_permit_f9a951ab.png', 'uploads/verification/43/sec_dti_133500aa.png', 'uploads/verification/43/bir_cert_633217c7.png', 'uploads/verification/43/land_title_d56770c7.png', 'uploads/verification/43/gov_id_a687515a.png', NULL, 1, '2026-10-28 06:50:14'),
(44, 'uploads/verification/44/business_permit_f04683c3.png', 'uploads/verification/44/sec_dti_63495880.png', 'uploads/verification/44/bir_cert_f4ceb07e.png', 'uploads/verification/44/land_title_6d7dbf8f.png', 'uploads/verification/44/gov_id_3de1416b.png', NULL, 1, '2026-11-20 14:21:11'),
(46, 'uploads/verification/46/business_permit_f713a304.jpg', 'uploads/verification/46/sec_dti_0590b2eb.png', 'uploads/verification/46/bir_cert_ac83339f.png', 'uploads/verification/46/land_title_daa3c9dd.png', 'uploads/verification/46/gov_id_e0d8edba.png', NULL, 1, '2026-11-18 16:43:02');

-- --------------------------------------------------------

--
-- Table structure for table `maintenance_tickets`
--

CREATE TABLE `maintenance_tickets` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `category` varchar(40) NOT NULL,
  `priority` enum('low','medium','high','urgent') NOT NULL DEFAULT 'medium',
  `title` varchar(255) NOT NULL,
  `stage` tinyint(4) NOT NULL DEFAULT 0,
  `contractor` varchar(150) DEFAULT NULL,
  `photos` text DEFAULT NULL,
  `sla_due_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `description` text DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `resolution_notes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `maintenance_tickets`
--

INSERT INTO `maintenance_tickets` (`id`, `lessor_id`, `tenant_id`, `category`, `priority`, `title`, `stage`, `contractor`, `photos`, `sla_due_at`, `created_at`, `description`, `photo_path`, `resolution_notes`) VALUES
(1, 2, 2, 'plumbing', 'medium', 'hhh', 7, NULL, NULL, NULL, '2026-08-21 10:17:48', NULL, NULL, NULL),
(2, 2, 5, 'electrical', 'medium', '[Electrical] Breaker tripped', 7, NULL, NULL, NULL, '2026-09-19 14:27:59', NULL, NULL, NULL),
(3, 2, 8, 'lighting', 'medium', '[Lighting] Bulb replacement', 2, NULL, NULL, NULL, '2026-10-19 04:53:57', NULL, NULL, NULL),
(4, 34, 13, 'cleaning', 'medium', 'dusty cabinets', 5, NULL, NULL, '2026-10-21 03:07:02', '2026-10-20 20:07:02', NULL, NULL, NULL),
(5, 34, 12, 'lighting', 'medium', 'Flickering Lights', 7, NULL, NULL, '2026-10-20 22:11:00', '2026-10-20 20:11:00', NULL, NULL, NULL),
(6, 2, 10, 'comfort room', 'urgent', '[Comfort Room - Clogged toilet] Ga bara na di mga e ats ho pls fix', 0, NULL, '[\"uploads\\/maintenance\\/6\\/photo_0f22ef79.jpg\",\"uploads\\/maintenance\\/6\\/photo_292dde81.jpg\"]', NULL, '2026-10-21 02:42:03', NULL, NULL, NULL),
(7, 2, 10, 'electrical', 'medium', 'Flickering Light BuLBS', 0, NULL, NULL, NULL, '2026-10-21 02:44:31', NULL, NULL, NULL),
(9, 34, 13, 'hvac', 'high', 'leakage from the ventilation', 3, 'Johnny Bravo', NULL, '2026-10-22 19:28:09', '2026-10-21 23:28:09', NULL, NULL, NULL),
(12, 2, 10, 'cleaning', 'urgent', '[Cleanliness - Trash disposal] Ang basura please ga tambak na', 0, NULL, '[\"uploads\\/maintenance\\/12\\/photo_359ef739.png\"]', NULL, '2026-10-22 00:46:57', NULL, NULL, NULL),
(13, 2, 8, 'plumbing', 'medium', '[Plumbing - Water leakage] testing', 7, 'John Doe', '[\"uploads\\/maintenance\\/13\\/photo_ba86fd95.jpg\"]', NULL, '2026-10-23 04:48:43', NULL, NULL, NULL),
(14, 34, 19, 'hvac', 'medium', '[Air Conditioning - Unpleasant odor] gatubod', 2, NULL, '[\"uploads\\/maintenance\\/14\\/photo_64a5266e.jpg\"]', NULL, '2026-10-28 02:14:33', NULL, NULL, NULL),
(15, 34, 19, 'plumbing', 'medium', '[Plumbing - Water leakage] sfj', 0, NULL, '[\"uploads\\/maintenance\\/15\\/photo_e9ca790d.jpg\"]', NULL, '2026-10-28 03:52:08', NULL, NULL, NULL),
(16, 2, 22, 'plumbing', 'urgent', '[Plumbing - Clogged pipe] clogged', 7, 'John Doe', '[\"uploads\\/maintenance\\/16\\/photo_2da7a6c8.jpg\"]', NULL, '2026-10-28 07:05:06', NULL, NULL, NULL),
(17, 2, 22, 'plumbing', 'medium', '[Plumbing - Water leakage] gatuko', 3, 'John Doe', '[\"uploads\\/maintenance\\/17\\/photo_54ead74f.jpg\"]', NULL, '2026-10-28 07:17:43', NULL, NULL, NULL),
(18, 2, 11, 'comfort room', 'urgent', '[Comfort Room - No water] away ga andar ang tubig sir', 7, 'Joel Navarro', '[\"uploads\\/maintenance\\/18\\/photo_4c9f381fa04bb007.jpg\"]', NULL, '2026-11-20 15:15:22', NULL, NULL, NULL),
(19, 46, 28, 'other', 'high', '[Other - Window repair] Yung is islayding window namin na boka, nag throw kasi ng bato yung kapitbahay namin sa subrang egit', 0, NULL, '[\"uploads\\/maintenance\\/19\\/photo_4e5a89f859b5fe4d.jpg\"]', NULL, '2026-11-20 17:15:55', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `id` int(11) NOT NULL,
  `thread_id` int(11) NOT NULL,
  `sender` enum('lessor','tenant') NOT NULL,
  `notice_type` varchar(60) DEFAULT NULL,
  `body` text NOT NULL,
  `sent_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`id`, `thread_id`, `sender`, `notice_type`, `body`, `sent_at`) VALUES
(1, 1, 'tenant', NULL, 'Hey', '2026-08-22 05:06:33'),
(2, 1, 'lessor', NULL, 'gahod', '2026-08-22 05:07:09'),
(3, 2, 'lessor', NULL, 'hello', '2026-09-07 10:04:20'),
(4, 1, 'tenant', NULL, 'Sabad simo glenn', '2026-09-08 00:51:54'),
(5, 1, 'lessor', NULL, 'gwapo ko', '2026-09-08 00:51:58'),
(6, 1, 'lessor', NULL, 'gwapo ko', '2026-09-08 00:52:07'),
(7, 2, 'tenant', NULL, 'boss musta', '2026-09-14 10:54:17'),
(8, 3, 'tenant', NULL, 'hi', '2026-09-14 13:18:58'),
(9, 2, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00002)\nCategory: Electrical • Breaker tripped\nDescription: Breaker tripped\nStatus: Pending Review', '2026-09-19 14:27:59'),
(10, 2, 'tenant', NULL, 'salamat gd boss', '2026-09-19 14:30:05'),
(11, 2, 'tenant', NULL, 'meow', '2026-09-21 14:52:40'),
(12, 2, 'tenant', NULL, 'nice bakod', '2026-09-21 15:22:33'),
(13, 4, 'tenant', NULL, '👋 Hello! Just checking in.', '2026-09-28 10:57:33'),
(14, 4, 'tenant', NULL, 'Hello', '2026-09-29 00:47:41'),
(15, 4, 'tenant', NULL, 'meow', '2026-09-29 00:48:33'),
(16, 2, 'tenant', NULL, 'hello kamusta', '2026-10-06 14:09:46'),
(17, 2, 'tenant', NULL, 'arigatou', '2026-10-13 00:48:19'),
(18, 5, 'tenant', NULL, '👋 Hello! Just checking in.', '2026-10-14 14:30:02'),
(19, 5, 'tenant', NULL, 'hh', '2026-10-14 14:46:29'),
(20, 2, 'tenant', NULL, '📋 Payment Restructuring Request\nPlan: 2 payments\nReason: Cash flow delay this month\nSchedule:\n• Payment 1 (50%): ₱1,250 (Oct 31, 2026)\n• Payment 2 (50%): ₱1,250 (Nov 15, 2026)\nStatus: Pending Review (48h Cooling-off Active)', '2026-10-14 17:17:35'),
(21, 5, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00003)\nCategory: Lighting • Bulb replacement\nDescription: Bulb replacement\nStatus: Pending Review', '2026-10-19 04:53:58'),
(22, 5, 'lessor', NULL, 'test gether', '2026-10-19 04:55:53'),
(23, 5, 'lessor', NULL, 'test', '2026-10-19 04:56:10'),
(24, 5, 'lessor', NULL, 'test', '2026-10-19 04:56:24'),
(25, 5, 'lessor', NULL, 'gether', '2026-10-19 04:57:00'),
(26, 6, 'lessor', NULL, 'hihi', '2026-10-20 19:56:45'),
(27, 6, 'lessor', NULL, 'hello', '2026-10-20 20:00:03'),
(28, 6, 'lessor', NULL, 'Konichiwa', '2026-10-20 20:00:23'),
(29, 6, 'lessor', NULL, 'konbawa', '2026-10-20 20:02:49'),
(30, 6, 'lessor', 'General Notice', 'Prepare for a sudden blackout', '2026-10-20 20:04:09'),
(31, 7, 'lessor', NULL, 'hello', '2026-10-21 00:32:32'),
(32, 7, 'lessor', NULL, 'hi', '2026-10-21 00:32:34'),
(33, 7, 'lessor', NULL, 'konbanwa', '2026-10-21 00:36:06'),
(34, 8, 'tenant', NULL, 'hello po', '2026-10-21 01:02:53'),
(35, 7, 'lessor', NULL, 'hi', '2026-10-21 01:13:12'),
(36, 8, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00006)\nCategory: Comfort Room • Clogged toilet\nDescription: Ga bara na di mga e ats ho pls fix\nAttachments: 2 photo(s) attached\nStatus: Pending Review', '2026-10-21 02:42:10'),
(37, 5, 'lessor', NULL, 'sanity check', '2026-10-21 05:26:20'),
(38, 9, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00011)\nCategory: Air Conditioning • Not cooling\nDescription: Waay mn ni ga andar nga aircon!!!\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-22 00:22:58'),
(39, 9, 'lessor', NULL, 'Okay', '2026-10-22 00:26:33'),
(40, 9, 'lessor', NULL, 'noted', '2026-10-22 00:26:36'),
(41, 9, 'tenant', NULL, 'so what', '2026-10-22 00:26:56'),
(42, 9, 'lessor', NULL, 'sir raymund will come', '2026-10-22 00:27:18'),
(43, 9, 'lessor', NULL, 'kape kape', '2026-10-22 00:27:28'),
(44, 8, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00012)\nCategory: Cleanliness • Trash disposal\nDescription: Ang basura please ga tambak na\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-22 00:46:58'),
(45, 7, 'lessor', NULL, 'tiyi', '2026-10-22 03:06:15'),
(46, 9, 'lessor', 'Payment Reminder', 'Pay', '2026-10-22 06:42:34'),
(47, 8, 'tenant', NULL, 'hello pa follow up pls ang payment thank you', '2026-10-23 02:25:47'),
(48, 5, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00013)\nCategory: Plumbing • Water leakage\nDescription: testing\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-23 04:48:43'),
(49, 5, 'tenant', NULL, '📋 Payment Restructuring Request\nPlan: 2 payments\nReason: Cash flow delay this month\nSchedule:\n• Payment 1 (50%): ₱2,500 (Oct 31, 2026)\n• Payment 2 (50%): ₱2,500 (Nov 15, 2026)\nStatus: Pending Review (48h Cooling-off Active)', '2026-10-23 04:58:18'),
(50, 5, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 2 OF 3)\nCategory: Noise Complaint\nPenalty Injected: ₱500.00 late/infraction penalty added to billing statement.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-10-23 05:12:41'),
(51, 10, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 2301876212\nAmount Submitted: ₱1,800.00\nTarget: Monthly Rent\nDate: Oct 26, 2026 03:33 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-10-26 15:33:07'),
(52, 8, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-10 has been received and verified. Your account is in excellent standing with zero arrears. Thank you!', '2026-10-26 23:05:16'),
(53, 5, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-10 has been received and verified. Your account is in excellent standing with zero arrears. Thank you!', '2026-10-26 23:05:16'),
(55, 12, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-11 has been received and verified. Your account is in good standing with zero arrears. Thank you!', '2026-11-17 23:59:41'),
(56, 2, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-11 has been received and verified. Your account is in good standing with zero arrears. Thank you!', '2026-11-11 17:20:25'),
(57, 13, 'lessor', 'Rent Due Reminder', '📅 OFFICIAL RENT NOTICE (Due in 2 Days)\n\nFriendly reminder: Your monthly rent of ₱5,000.00 is due in 2 days. Please prepare your payment.', '2026-10-28 03:41:32'),
(58, 5, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 3 OF 3)\nCategory: Late Operating Hours\nPenalty Injected: ₱1,500.00 penalty & Formal Lease Termination / Eviction proceedings initiated.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-10-27 16:58:51'),
(59, 9, 'lessor', 'Rent Due Reminder', '🚨 OFFICIAL OVERDUE & INFRACTION NOTICE\n\nYour 5-day grace period has ended and your balance (October + November) remains unpaid. Total Due: ₱391,000.00. Strike 3 Eviction Lock is active (includes ₱1,000.00 penalty). Please settle your full balance in the Rent Payment page to lift the account lock.', '2026-11-19 14:25:51'),
(60, 10, 'lessor', 'Rent Due Reminder', '🚨 OFFICIAL OVERDUE & INFRACTION NOTICE\n\nYour 5-day grace period has ended and your balance (October + November) remains unpaid. Total Due: ₱5,200.00. Strike 3 Eviction Lock is active (includes ₱1,000.00 penalty). Please settle your full balance in the Rent Payment page to lift the account lock.', '2026-11-19 13:39:16'),
(61, 9, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00014)\nCategory: Air Conditioning • Unpleasant odor\nDescription: gatubod\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-28 02:14:34'),
(62, 9, 'lessor', NULL, 'h', '2026-10-28 02:16:04'),
(63, 9, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00015)\nCategory: Plumbing • Water leakage\nDescription: sfj\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-28 03:52:14'),
(64, 14, 'lessor', 'Rent Due Reminder', '📅 OFFICIAL RENT NOTICE (Due in 2 Days)\n\nFriendly reminder: Your monthly rent of ₱15,000.00 is due in 2 days. Please prepare your payment.', '2026-10-28 04:47:56'),
(65, 14, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 1029333444555\nAmount Submitted: ₱10,000.00\nTarget: Security Deposit Top-Up\nDate: Oct 28, 2026 04:51 AM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-10-28 04:51:58'),
(66, 14, 'tenant', NULL, '📋 Payment Restructuring Request\nPlan: 3 payments\nReason: Unexpected business expense\nSchedule:\n• Payment 1 (33%): ₱5,000 (Oct 31, 2026)\n• Payment 2 (33%): ₱5,000 (Nov 10, 2026)\n• Payment 3 (33%): ₱5,000 (Nov 20, 2026)\nStatus: Pending Review (48h Cooling-off Active)', '2026-10-28 04:53:18'),
(67, 15, 'lessor', 'Rent Due Reminder', '📅 OFFICIAL RENT NOTICE (Due in 2 Days)\n\nFriendly reminder: Your monthly rent of ₱15,000.00 is due in 2 days. Please prepare your payment.', '2026-10-28 07:02:58'),
(68, 15, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00016)\nCategory: Plumbing • Clogged pipe\nDescription: clogged\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-28 07:05:07'),
(69, 15, 'tenant', NULL, 'guba mn ni gyapon?', '2026-10-28 07:06:08'),
(70, 15, 'lessor', NULL, 'gub a pagid', '2026-10-28 07:06:21'),
(71, 15, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: Unpaid Rent Default (Past Due)\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-10-28 07:07:22'),
(72, 15, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00017)\nCategory: Plumbing • Water leakage\nDescription: gatuko\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-10-28 07:17:44'),
(73, 12, 'lessor', NULL, 'meg', '2026-11-03 14:48:35'),
(74, 12, 'tenant', NULL, 'op?', '2026-11-03 14:48:43'),
(75, 10, 'lessor', 'Contract Revision Notice', '📝 NOTICE: CONTRACT REVISION IN PROGRESS (Draft v2)\n\nYour lessor has opened a revision for your lease contract at The J&R Commercial Center. Terms and clauses are currently being updated. You will receive an official notification once the revised contract is finalized for your review.', '2026-11-08 15:14:27'),
(76, 10, 'lessor', 'Contract Notice', '📋 OFFICIAL NOTICE: LEASE CONTRACT FINALIZED (Version 2)\n\nYour lessor has finalized your customized lease contract for The J&R Commercial Center.\n\n• Monthly Rent: ₱3,000.00\n• Lease Term: 24 Months\n• Rent Payment Due: Every 30th of each month\n• Lease Start Date: 2026-10-19\n• Agreed Clauses: 9 terms\n\nAction Required: Please open your Pwestora app under Lease Agreement to review the finalized clauses and accept the agreement.', '2026-11-08 15:14:32'),
(77, 10, 'lessor', 'Contract Revision Notice', '📝 NOTICE: CONTRACT REVISION IN PROGRESS (Draft v3)\n\nYour lessor has opened a revision for your lease contract at The J&R Commercial Center. Terms and clauses are currently being updated. You will receive an official notification once the revised contract is finalized for your review.', '2026-11-08 15:34:05'),
(78, 10, 'tenant', NULL, 'hi', '2026-11-08 15:36:55'),
(79, 10, 'lessor', 'Contract Notice', '📋 OFFICIAL NOTICE: LEASE CONTRACT FINALIZED (Version 3)\n\nYour lessor has finalized your customized lease contract for The J&R Commercial Center.\n\n• Monthly Rent: ₱3,000.00\n• Lease Term: 24 Months\n• Rent Payment Due: Every 30th of each month\n• Lease Start Date: 2026-10-19\n• Agreed Clauses: 9 terms\n\nAction Required: Please open your Pwestora app under Lease Agreement to review the finalized clauses and accept the agreement.', '2026-11-08 16:15:52'),
(80, 10, 'tenant', 'Contract Notice', '⚠️ OFFICIAL NOTICE: CONTRACT REVISION REQUESTED (Version 3)\n\nRoger Intong has reviewed the lease agreement for The J&R Commercial Center and declined acceptance.\n\nTenant Feedback / Requested Revisions:\n\"ano gina mean mo nga inadik?\"\n\nAction Required: Please open your Lessor Dashboard under Contracts, review the feedback, and click \'Revise Contract\' to update the terms.', '2026-11-08 16:16:15'),
(81, 2, 'tenant', NULL, 'Test', '2026-11-09 11:41:01'),
(82, 2, 'tenant', NULL, 'Test', '2026-11-09 11:41:06'),
(83, 2, 'tenant', NULL, 'Welcome to PWESTORA!.', '2026-11-09 11:43:13'),
(84, 2, 'tenant', NULL, 'Test', '2026-11-09 11:43:25'),
(85, 2, 'tenant', NULL, '📋 Payment Restructuring Request\nPlan: 2 payments\nReason: Cash flow delay this month\nSchedule:\n• Payment 1 (50%): ₱1,250 (Nov 30, 2026)\n• Payment 2 (50%): ₱1,250 (Dec 15, 2026)\nStatus: Pending Review (48h Cooling-off Active)', '2026-11-11 15:56:12'),
(86, 12, 'tenant', NULL, '↩️ Restructuring Request Revoked\nThe pending payment restructuring request has been canceled within the 48-hour cooling-off window. Standard rent terms remain active.', '2026-11-11 15:56:22'),
(87, 14, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #1029333444555.\nAmount Settled: ₱10,000.00\nRemaining Balance: ₱30,000.00\nDate: Nov 14, 2026 02:39 AM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-14 02:39:52'),
(88, 16, 'lessor', NULL, 'hello test 123', '2026-11-15 08:51:47'),
(89, 16, 'lessor', NULL, '123 test', '2026-11-15 08:51:53'),
(90, 3, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(91, 17, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(92, 18, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(93, 2, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(94, 16, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(95, 1, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(96, 14, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(97, 15, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(98, 5, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(99, 12, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(100, 13, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(101, 8, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(102, 4, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(103, 10, 'lessor', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(104, 19, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-11 has been received and verified. Your account is in good standing with zero arrears. Thank you!', '2026-11-17 23:24:34'),
(105, 19, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: Noise & Odor Control\nContract provision: Clause 9 (Noise & Odor Control) of LC-0023-v1\n\"Loudspeakers, live music, or equipment producing excessive vibration must be kept within decibel limits so as not to disturb neighboring commercial units. Kitchens and workshops must install proper exhaust ducting directed away from adjacent balconies and upper-floor windows.\"\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-15 10:25:29'),
(106, 19, 'tenant', 'Dispute Notice', '⚠️ CITATION DISPUTE FILED (Strike 1 • Noise & Odor Control)\n\nTenant Explanation:\n\"hello daw indi mn to kami ang ga gahod sir, ang piyak to na tenant\"\n\nThis citation has been flagged for dispute review. You may discuss the circumstances in this conversation thread. If the explanation is accepted, you can revoke the strike from the Violations dashboard.', '2026-11-15 10:27:57'),
(107, 19, 'lessor', NULL, 'te ano karon', '2026-11-15 10:41:04'),
(108, 19, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #13 (Strike 1 · Noise & Odor Control).\n\nExplanation / Note: Dispute reviewed and approved by lessor.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-15 10:41:15'),
(109, 19, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #13 (Strike 1 · Noise & Odor Control).\n\nExplanation / Note: Dispute reviewed and approved by lessor.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-15 10:41:19'),
(110, 19, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 2 OF 3)\nCategory: Front Parking Allocation\nContract provision: Clause 8 (Front Parking Allocation) of LC-0023-v1\n\"Front parking slots are shared on a first-come, first-served basis strictly for active customers and short-term loading/unloading. Overnight parking, vehicle repairs, or blocking the corner driveway and sidewalk access are not allowed.\"\nPenalty Injected: ₱0.00 (Strike 2 recorded. Action required to prevent escalation to Strike 3 eviction).\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-15 12:42:40'),
(111, 19, 'tenant', 'Dispute Notice', '⚠️ CITATION DISPUTE FILED (Strike 2 • Front Parking Allocation)\n\nTenant Explanation:\n\"sino hmbal?\"\n\nThis citation has been flagged for dispute review. You may discuss the circumstances in this conversation thread. If the explanation is accepted, you can revoke the strike from the Violations dashboard.', '2026-11-15 12:43:04'),
(112, 19, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #14 (Strike 2 · Front Parking Allocation).\n\nExplanation / Note: Dispute reviewed and approved by lessor.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-15 12:44:29'),
(113, 19, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #14 (Strike 2 · Front Parking Allocation).\n\nExplanation / Note: Dispute reviewed and approved by lessor.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-15 12:47:27'),
(114, 19, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #14 (Strike 2 · Front Parking Allocation).\n\nExplanation / Note: Dispute reviewed and approved by lessor. Strike cleared.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-15 13:19:57'),
(115, 19, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #13 (Strike 1 · Noise & Odor Control).\n\nExplanation / Note: Dispute reviewed and approved by lessor. Strike cleared.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-15 13:19:59'),
(116, 19, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: Maintenance Responsibility\nContract provision: Clause 4 (Maintenance Responsibility) of LC-0023-v1\n\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\"\nLegal basis: Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-15 13:35:38'),
(117, 19, 'tenant', 'Dispute Notice', '⚠️ CITATION DISPUTE FILED (Strike 1 • Maintenance Responsibility)\n\nTenant Explanation:\n\"sino nag hmbal?\"\n\nThis citation has been flagged for dispute review. You may discuss the circumstances in this conversation thread. If the explanation is accepted, you can revoke the strike from the Violations dashboard.', '2026-11-15 13:36:06'),
(118, 19, 'lessor', 'Dispute Resolution', '🔴 DISPUTE REJECTED: Lessor has reviewed your explanation for Citation #15 (Strike 1 · Maintenance Responsibility) and upheld the violation.\n\nDecision / Reason: Dispute explanation reviewed and rejected by lessor. Violation upheld.\n\nStrike 1 is now confirmed active on your lease compliance record.', '2026-11-15 13:36:43'),
(119, 12, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 231029193\nAmount Submitted: ₱5,000.00\nTarget: Overdue Rent + Strike Penalty\nDate: Nov 15, 2026 10:42 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-15 22:42:34'),
(120, 2, 'tenant', NULL, 'te ano', '2026-11-16 01:16:14'),
(121, 19, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 20193819301\nAmount Submitted: ₱15,000.00\nTarget: Monthly Rent\nDate: Nov 17, 2026 10:07 AM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 10:07:44'),
(122, 20, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: November 30, 2026\nCommercial Space: Commercial Space\nBusiness Name: Mahaw\n\nSpace turnover and occupancy commencement scheduled for November 30, 2026 under approved commercial lease terms.', '2026-11-17 17:21:37'),
(123, 19, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: TRX-840895\nAmount Submitted: ₱15,000.00\nTarget: Monthly Rent\nDate: Nov 17, 2026 11:24 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 23:24:01'),
(124, 19, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #TRX-840895.\nAmount Settled: ₱15,000.00\nRemaining Balance: ₱0.00\nDate: Nov 17, 2026 11:24 PM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-17 23:24:26'),
(125, 12, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 0294719103\nAmount Submitted: ₱8,000.00\nTarget: Full Balance (Overdue + Advance)\nDate: Nov 17, 2026 11:54 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 23:54:43'),
(126, 12, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #0294719103.\nAmount Settled: ₱8,000.00\nRemaining Balance: ₱2,000.00\nDate: Nov 17, 2026 11:55 PM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-17 23:55:15'),
(127, 12, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: TRX-752544\nAmount Submitted: ₱2,000.00\nTarget: Monthly Rent\nDate: Nov 17, 2026 11:55 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 23:55:52'),
(128, 12, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: TRX-866008\nAmount Submitted: ₱2,000.00\nTarget: Monthly Rent\nDate: Nov 17, 2026 11:57 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 23:57:46'),
(129, 12, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 10274910\nAmount Submitted: ₱1,000.00\nTarget: Monthly Rent\nDate: Nov 17, 2026 11:58 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 23:58:08'),
(130, 12, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #10274910.\nAmount Settled: ₱1,000.00\nRemaining Balance: ₱1,000.00\nDate: Nov 17, 2026 11:58 PM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-17 23:58:17'),
(131, 12, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: TRX-969167\nAmount Submitted: ₱1,000.00\nTarget: Monthly Rent\nDate: Nov 17, 2026 11:59 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-17 23:59:29'),
(132, 12, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #TRX-969167.\nAmount Settled: ₱1,000.00\nRemaining Balance: ₱0.00\nDate: Nov 17, 2026 11:59 PM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-17 23:59:34'),
(133, 21, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: November 30, 2026\nCommercial Space: Commercial Space\nBusiness Name: StrawHot Shawarma\n\nSpace turnover and occupancy commencement scheduled for November 30, 2026 under approved commercial lease terms.', '2026-11-18 17:04:02'),
(134, 21, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: Maintenance Responsibility\nContract provision: Clause 4 (Maintenance Responsibility) of LC-0025-v1\n\"Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.\"\nLegal basis: Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-18 17:04:44'),
(135, 9, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 019838193\nAmount Submitted: ₱191,500.00\nTarget: Overdue Rent + Strike Penalty\nDate: Nov 19, 2026 01:36 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-19 13:36:10'),
(136, 10, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 2 OF 3)\nCategory: Non-payment of Rent\nContract provision: Term & Rent (Non-payment of Rent) of LC-0009-v3\n\"Monthly rent of PHP 3,000.00, due on or before day 30 of each month.\"\nLegal basis: Civil Code Art. 1657(1) (lessee must pay the rent as stipulated); Art. 1673 (non-payment is a ground for judicial ejectment)\nPenalty Injected: ₱0.00 (Strike 2 recorded. Action required to prevent escalation to Strike 3 eviction).\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-19 13:37:54'),
(137, 10, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 3 OF 3)\nCategory: Bawal Inadik\nContract provision: Clause 9 (Bawal Inadik) of LC-0009-v3\n\"nugay inadik di ha\"\nLegal basis: Civil Code Art. 1306 (stipulation of the parties)\nPenalty Injected: ₱1,000.00 penalty & Formal Lease Termination / Eviction proceedings initiated.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-19 13:38:58'),
(138, 22, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: November 30, 2026\nCommercial Space: Commercial Space\nBusiness Name: DailyCafe\n\nSpace turnover and occupancy commencement scheduled for November 30, 2026 under approved commercial lease terms.', '2026-11-20 12:53:02'),
(139, 22, 'lessor', 'Contract Revision Notice', '📝 NOTICE: CONTRACT REVISION IN PROGRESS (Draft v2)\n\nYour lessor has opened a revision for your lease contract at Alijis Logistics Hub. Terms and clauses are currently being updated. You will receive an official notification once the revised contract is finalized for your review.', '2026-11-20 12:54:26'),
(140, 22, 'lessor', 'Contract Notice', '📋 OFFICIAL NOTICE: LEASE CONTRACT FINALIZED (Version 2)\n\nYour lessor has finalized your customized lease contract for Alijis Logistics Hub.\n\n• Monthly Rent: ₱250,000.00\n• Lease Term: 60 Months\n• Rent Payment Due: Every 30th of each month\n• Lease Start Date: 2026-11-30\n• Agreed Clauses: 8 terms\n\nAction Required: Please open your Pwestora app under Lease Agreement to review the finalized clauses and accept the agreement.', '2026-11-20 12:55:44'),
(141, 22, 'tenant', NULL, '✅ OFFICIAL NOTICE: LEASE CONTRACT ACCEPTED (Version 2)\n\nAnton has officially reviewed and accepted the finalized lease contract LC-0026 (Version 2).\n\nBoth parties are officially bound by the agreed terms and clauses recorded on this platform.', '2026-11-20 12:57:05'),
(142, 22, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: No Subleasing\nContract provision: Clause 5 (No Subleasing) of LC-0026-v2\n\"The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.\"\nLegal basis: Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-20 13:02:19'),
(143, 22, 'tenant', 'Dispute Notice', '⚠️ CITATION DISPUTE FILED (Strike 1 • No Subleasing)\n\nTenant Explanation:\n\"Misunderstanding wrongful issue\"\n\nThis citation has been flagged for dispute review. You may discuss the circumstances in this conversation thread. If the explanation is accepted, you can revoke the strike from the Violations dashboard.', '2026-11-20 13:03:50'),
(144, 2, 'tenant', NULL, 'hello', '2026-11-20 13:04:08'),
(145, 22, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #19 (Strike 1 · No Subleasing).\n\nExplanation / Note: Dispute reviewed and approved by lessor. Strike cleared.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-20 13:04:12'),
(146, 22, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: Use of Premises\nContract provision: Clause 3 (Use of Premises) of LC-0026-v2\n\"The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.\"\nLegal basis: Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-20 13:05:43'),
(147, 22, 'tenant', 'Dispute Notice', '⚠️ CITATION DISPUTE FILED (Strike 1 • Use of Premises)\n\nTenant Explanation:\n\"It was not me\"\n\nThis citation has been flagged for dispute review. You may discuss the circumstances in this conversation thread. If the explanation is accepted, you can revoke the strike from the Violations dashboard.', '2026-11-20 13:06:10'),
(148, 22, 'lessor', 'Infraction Notice', '⚠️ OFFICIAL NOTICE OF INFRACTION (STRIKE 1 OF 3)\nCategory: Non-payment of Rent\nContract provision: Term & Rent (Non-payment of Rent) of LC-0026-v2\n\"Monthly rent of PHP 250,000.00, due on or before day 30 of each month.\"\nLegal basis: Civil Code Art. 1657(1) (lessee must pay the rent as stipulated); Art. 1673 (non-payment is a ground for judicial ejectment)\nAction Required: Immediate compliance with commercial property guidelines.\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.', '2026-11-20 13:35:30'),
(149, 22, 'lessor', 'Dispute Resolution', '🟢 CITATION REVOKED: Lessor has reviewed and revoked Citation #20 (Strike 1 · Use of Premises).\n\nExplanation / Note: Dispute reviewed and approved by lessor. Strike cleared.\n\nThis strike has been dismissed and cleared from your active compliance record.', '2026-11-20 13:35:44'),
(150, 2, 'lessor', NULL, 'hello', '2026-11-20 13:40:55'),
(151, 2, 'lessor', NULL, 'test 123', '2026-11-20 13:40:58'),
(152, 2, 'tenant', NULL, 'maano ka?', '2026-11-20 13:45:24'),
(153, 2, 'lessor', NULL, 'secret', '2026-11-20 13:58:18'),
(154, 2, 'lessor', NULL, 'check', '2026-11-20 13:59:27'),
(155, 2, 'lessor', NULL, 'check', '2026-11-20 13:59:51'),
(156, 2, 'lessor', NULL, 'check', '2026-11-20 14:00:10'),
(157, 12, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00018)\nCategory: Comfort Room • No water\nDescription: away ga andar ang tubig sir\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-11-20 15:15:22'),
(158, 21, 'lessor', 'Contract Revision Notice', '📝 NOTICE: CONTRACT REVISION IN PROGRESS (Draft v2)\n\nYour lessor has opened a revision for your lease contract at OVY Building. Terms and clauses are currently being updated. You will receive an official notification once the revised contract is finalized for your review.', '2026-11-20 15:24:09'),
(159, 21, 'lessor', 'Contract Notice', '📋 OFFICIAL NOTICE: LEASE CONTRACT FINALIZED (Version 2)\n\nYour lessor has finalized your customized lease contract for OVY Building.\n\n• Monthly Rent: ₱8,000.00\n• Lease Term: 12 Months\n• Rent Payment Due: Every 30th of each month\n• Lease Start Date: 2026-11-30\n• Agreed Clauses: 8 terms\n\nAction Required: Please open your Pwestora app under Lease Agreement to review the finalized clauses and accept the agreement.', '2026-11-20 15:24:18'),
(160, 2, 'tenant', NULL, 'check 123', '2026-11-20 16:18:41'),
(161, 12, 'tenant', NULL, 'hello', '2026-11-20 16:19:23'),
(162, 23, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: December 17, 2026\nCommercial Space: Commercial Space\nBusiness Name: DIY\n\nSpace turnover and occupancy commencement scheduled for December 17, 2026 under approved commercial lease terms.', '2026-11-20 16:24:24'),
(163, 23, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-12 has been received and verified. Your account is in good standing with zero arrears. Thank you!', '2026-11-20 16:24:43'),
(164, 12, 'tenant', NULL, 'hola', '2026-11-20 16:25:55'),
(165, 23, 'tenant', NULL, 'hi dad', '2026-11-20 16:26:08'),
(166, 23, 'tenant', NULL, 'Mini miss u', '2026-11-20 16:26:55'),
(167, 23, 'lessor', NULL, 'bwesit nga section', '2026-11-20 16:27:20'),
(168, 23, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 5162762526171\nAmount Submitted: ₱3,000.00\nTarget: Security Deposit Top-Up\nDate: Nov 20, 2026 04:49 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-20 16:49:06'),
(169, 23, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 626271625256161\nAmount Submitted: ₱5,000.00\nTarget: Security Deposit Top-Up\nDate: Nov 20, 2026 04:49 PM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-20 16:49:37'),
(170, 24, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: December 31, 2026\nCommercial Space: Commercial Space\nBusiness Name: THIS IS STORE\n\nSpace turnover and occupancy commencement scheduled for December 31, 2026 under approved commercial lease terms.', '2026-11-20 17:12:18'),
(171, 24, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-12 has been received and verified. Your account is in good standing with zero arrears. Thank you!', '2026-11-20 17:13:03'),
(172, 24, 'tenant', NULL, '🛠️ Maintenance Report (#SL-00019)\nCategory: Other • Window repair\nDescription: Yung is islayding window namin na boka, nag throw kasi ng bato yung kapitbahay namin sa subrang egit\nAttachments: 1 photo(s) attached\nStatus: Pending Review', '2026-11-20 17:15:55'),
(173, 24, 'tenant', NULL, 'PWESTORA', '2026-11-20 23:50:43'),
(174, 24, 'lessor', NULL, 'ara', '2026-11-20 23:55:19'),
(175, 21, 'tenant', NULL, '✅ OFFICIAL NOTICE: LEASE CONTRACT ACCEPTED (Version 2)\n\nRaymundo Sudo has officially reviewed and accepted the finalized lease contract LC-0025 (Version 2).\n\nBoth parties are officially bound by the agreed terms and clauses recorded on this platform.', '2026-11-21 00:07:48'),
(176, 21, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 142467\nAmount Submitted: ₱6,000.00\nTarget: Security Deposit Top-Up\nDate: Nov 21, 2026 04:12 AM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-21 04:12:21'),
(177, 21, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #142467.\nAmount Settled: ₱6,000.00\nRemaining Balance: ₱8,000.00\nDate: Nov 21, 2026 04:13 AM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-21 04:13:26'),
(178, 25, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: December 28, 2026\nCommercial Space: Commercial Space\nBusiness Name: The comapnay\n\nSpace turnover and occupancy commencement scheduled for December 28, 2026 under approved commercial lease terms.', '2026-11-21 06:01:38'),
(179, 25, 'lessor', 'Rent Due Reminder', '✅ RENT FULLY SETTLED\n\nYour monthly rent for 2026-11 has been received and verified. Your account is in good standing with zero arrears. Thank you!', '2026-11-23 02:07:27'),
(180, 25, 'lessor', NULL, 'Ready kana?', '2026-11-21 06:06:18'),
(181, 21, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 817491824\nAmount Submitted: ₱6,000.00\nTarget: Monthly Rent\nDate: Nov 21, 2026 06:30 AM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-21 06:30:54'),
(182, 20, 'tenant', 'Payment Receipt', '🧾 DIGITAL PAYMENT RECEIPT\n\nPayment Ref: 13214214\nAmount Submitted: ₱10,000.00\nTarget: Monthly Rent\nDate: Nov 21, 2026 06:31 AM\nStatus: ⏳ Submitted for Verification\n\nYour payment has been received and submitted for lessor verification. Thank you!', '2026-11-21 06:31:35'),
(183, 20, 'lessor', 'Payment Receipt', '🧾 OFFICIAL PAYMENT RECEIPT (VERIFIED)\n\nPayment Ref:  Ref #13214214.\nAmount Settled: ₱10,000.00\nRemaining Balance: ₱5,000.00\nDate: Nov 21, 2026 06:32 AM\nStatus: ✅ VERIFIED & POSTED\n\nYour payment has been officially verified and posted to your account ledger. Thank you!', '2026-11-21 06:32:10'),
(184, 21, 'lessor', 'Rent Due Reminder', '⏳ GRACE PERIOD ACTIVE (4d Grace)\n\nYour monthly rent for 2026-11 is past due (₱8,000.00 remaining). You have 4 days of your 5-day grace period remaining before carryover and Strike escalation.', '2026-12-02 07:56:50'),
(185, 20, 'lessor', 'Rent Due Reminder', '⏳ GRACE PERIOD ACTIVE (4d Grace)\n\nYour monthly rent for 2026-11 is past due (₱5,000.00 remaining). You have 4 days of your 5-day grace period remaining before carryover and Strike escalation.', '2026-12-02 07:56:50'),
(186, 26, 'lessor', 'Move-In Schedule', '📅 OFFICIAL NOTICE: TARGET MOVE-IN SCHEDULE CONFIRMED\n\nScheduled Turnover Date: December 17, 2026\nCommercial Space: Commercial Space\nBusiness Name: Aluakbar\n\nSpace turnover and occupancy commencement scheduled for December 17, 2026 under approved commercial lease terms.', '2026-12-02 13:48:03');

-- --------------------------------------------------------

--
-- Table structure for table `message_threads`
--

CREATE TABLE `message_threads` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `message_threads`
--

INSERT INTO `message_threads` (`id`, `lessor_id`, `tenant_id`) VALUES
(1, 2, 2),
(2, 2, 5),
(3, 2, 6),
(4, 2, 7),
(5, 2, 8),
(6, 34, 12),
(7, 34, 13),
(8, 2, 10),
(9, 34, 19),
(10, 2, 9),
(12, 2, 11),
(13, 2, 20),
(14, 2, 21),
(15, 2, 22),
(16, 2, 1),
(17, 2, 4),
(18, 2, 3),
(19, 2, 23),
(20, 2, 24),
(21, 46, 25),
(22, 34, 26),
(23, 46, 27),
(24, 46, 28),
(25, 2, 29),
(26, 46, 30);

-- --------------------------------------------------------

--
-- Table structure for table `notice_types`
--

CREATE TABLE `notice_types` (
  `id` int(11) NOT NULL,
  `name` varchar(60) NOT NULL,
  `template` text DEFAULT NULL,
  `color` varchar(20) NOT NULL DEFAULT 'blue',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `notice_types`
--

INSERT INTO `notice_types` (`id`, `name`, `template`, `color`, `is_active`, `sort_order`, `created_at`, `updated_at`) VALUES
(1, 'General Announcement', 'Good day, Pwestora Partner!\n\nWe would like to share an update with all Pwestora partners:\n\n[Write your announcement here]\n\nThank you for being part of Pwestora.\n— Pwestora Admin', 'blue', 1, 1, '2026-11-11 14:20:56', '2026-11-11 14:20:56'),
(2, 'Policy Update', 'Good day, Pwestora Partner!\n\nPlease be informed that Pwestora has updated the following policy:\n\n[Describe the policy change and its effective date]\n\nKindly review and comply. Reply through the platform if you have questions.\n— Pwestora Admin', 'purple', 1, 2, '2026-11-11 14:20:56', '2026-11-11 14:20:56'),
(3, 'Verification Reminder', 'Good day, Pwestora Partner!\n\nThis is a reminder to complete or update your verification documents on Pwestora.\n\n[List the missing or expiring documents]\n\nUnverified listings will not be shown to tenants.\n— Pwestora Admin', 'orange', 1, 3, '2026-11-11 14:20:56', '2026-11-11 14:20:56'),
(4, 'Compliance Notice', 'Good day, Pwestora Partner!\n\nWe noticed an item on your account that needs your attention:\n\n[Describe the compliance issue and the deadline]\n\nPlease settle this as soon as possible to avoid restrictions.\n— Pwestora Admin', 'red', 1, 4, '2026-11-11 14:20:56', '2026-11-11 14:20:56');

-- --------------------------------------------------------

--
-- Table structure for table `notifications_log`
--

CREATE TABLE `notifications_log` (
  `id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `audience` varchar(60) NOT NULL,
  `title` varchar(150) NOT NULL,
  `body` text NOT NULL,
  `sent_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications_log`
--

INSERT INTO `notifications_log` (`id`, `sender_id`, `audience`, `title`, `body`, `sent_at`) VALUES
(1, 1, 'Secret', 'Compliance Notice', 'Pakabuot', '2026-08-21 07:42:35'),
(2, 1, 'All lessors (1)', 'Policy Update', 'gwapo', '2026-08-21 07:49:31'),
(3, 34, '1 selected', 'General Notice', 'Prepare for a sudden blackout', '2026-10-20 20:04:09'),
(4, 1, 'Gether\'s Business', 'Policy Update', 'Testing', '2026-10-21 06:01:04'),
(5, 1, 'Mattel Cosmetic', 'Compliance Notice', 'test', '2026-10-22 03:17:51'),
(6, 1, 'Mattel Cosmetic', 'Verification Reminder', 'test2', '2026-10-22 03:22:34'),
(7, 34, '1 selected', 'Payment Reminder', 'Pay', '2026-10-22 06:42:34'),
(8, 1, 'All lessors (5)', 'Verification Reminder', 'Reminder', '2026-10-22 20:04:12'),
(9, 1, 'All lessors (5)', 'Policy Update', 'Prepare', '2026-10-22 20:06:41'),
(10, 1, 'All lessors (5)', 'Policy Update', 'Please Prepare', '2026-10-22 20:11:46'),
(11, 1, 'Barroness Tower', 'Policy Update', 'kfyuuf', '2026-10-28 07:10:27'),
(12, 1, 'Secret', 'Policy Update', 'jkagkjrt', '2026-10-28 07:10:53'),
(13, 2, 'tenant', 'Contract Revision Opened', 'A revision has been opened for your lease contract at The J&R Commercial Center (v2). You will be notified once it is finalized.', '2026-11-08 15:14:27'),
(14, 2, 'tenant', 'Contract Finalized', 'Your lease contract for The J&R Commercial Center (Version 2) has been finalized and is ready for your review and acceptance.', '2026-11-08 15:14:32'),
(15, 2, 'tenant', 'Contract Revision Opened', 'A revision has been opened for your lease contract at The J&R Commercial Center (v3). You will be notified once it is finalized.', '2026-11-08 15:34:05'),
(16, 2, 'tenant', 'Contract Finalized', 'Your lease contract for The J&R Commercial Center (Version 3) has been finalized and is ready for your review and acceptance.', '2026-11-08 16:15:52'),
(17, 32, 'lessor', 'Contract Revision Requested', 'Roger Intong declined Lease Agreement v3 for The J&R Commercial Center. Reason: \"ano gina mean mo nga inadik?\"', '2026-11-08 16:16:15'),
(18, 2, 'all_tenants', 'Maintenance Update', 'hello 123', '2026-11-15 08:52:31'),
(19, 2, 'tenant', 'Notice of Infraction', 'A Strike 1 citation was recorded under your lease (Noise & Odor Control).', '2026-11-15 10:25:29'),
(20, 2, 'tenant', 'Notice of Infraction', 'A Strike 2 citation was recorded under your lease (Front Parking Allocation).', '2026-11-15 12:42:40'),
(21, 2, 'tenant', 'Notice of Infraction', 'A Strike 1 citation was recorded under your lease (Maintenance Responsibility).', '2026-11-15 13:35:38'),
(22, 46, 'tenant', 'Notice of Infraction', 'A Strike 1 citation was recorded under your lease (Maintenance Responsibility).', '2026-11-18 17:04:44'),
(23, 2, 'tenant', 'Notice of Infraction', 'A Strike 2 citation was recorded under your lease (Non-payment of Rent).', '2026-11-19 13:37:54'),
(24, 2, 'tenant', 'Notice of Infraction', 'A Strike 3 citation was recorded under your lease (Bawal Inadik).', '2026-11-19 13:38:58'),
(25, 34, 'tenant', 'Contract Revision Opened', 'A revision has been opened for your lease contract at Alijis Logistics Hub (v2). You will be notified once it is finalized.', '2026-11-20 12:54:26'),
(26, 34, 'tenant', 'Contract Finalized', 'Your lease contract for Alijis Logistics Hub (Version 2) has been finalized and is ready for your review and acceptance.', '2026-11-20 12:55:44'),
(27, 31, 'lessor', 'Contract accepted', 'Anton accepted lease contract LC-0026 (version 2).', '2026-11-20 12:57:05'),
(28, 34, 'tenant', 'Notice of Infraction', 'A Strike 1 citation was recorded under your lease (No Subleasing).', '2026-11-20 13:02:19'),
(29, 34, 'tenant', 'Notice of Infraction', 'A Strike 1 citation was recorded under your lease (Use of Premises).', '2026-11-20 13:05:43'),
(30, 34, 'tenant', 'Notice of Infraction', 'A Strike 1 citation was recorded under your lease (Non-payment of Rent).', '2026-11-20 13:35:30'),
(31, 46, 'tenant', 'Contract Revision Opened', 'A revision has been opened for your lease contract at OVY Building (v2). You will be notified once it is finalized.', '2026-11-20 15:24:09'),
(32, 46, 'tenant', 'Contract Finalized', 'Your lease contract for OVY Building (Version 2) has been finalized and is ready for your review and acceptance.', '2026-11-20 15:24:18'),
(33, 45, 'lessor', 'Contract accepted', 'Raymundo Sudo accepted lease contract LC-0025 (version 2).', '2026-11-21 00:07:48');

-- --------------------------------------------------------

--
-- Table structure for table `notification_recipients`
--

CREATE TABLE `notification_recipients` (
  `id` int(11) NOT NULL,
  `notification_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `read_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notification_recipients`
--

INSERT INTO `notification_recipients` (`id`, `notification_id`, `user_id`, `read_at`) VALUES
(1, 2, 2, '2026-08-21 08:01:39'),
(2, 4, 35, NULL),
(3, 5, 34, '2026-10-22 03:20:32'),
(4, 6, 34, '2026-10-22 03:22:44'),
(6, 8, 35, NULL),
(7, 8, 34, '2026-10-27 16:23:59'),
(8, 8, 6, NULL),
(9, 8, 2, '2026-10-23 05:13:44'),
(11, 9, 35, NULL),
(12, 9, 34, '2026-10-27 16:23:59'),
(13, 9, 6, NULL),
(14, 9, 2, '2026-10-23 05:13:38'),
(16, 10, 35, NULL),
(17, 10, 34, '2026-10-27 16:23:59'),
(18, 10, 6, NULL),
(19, 10, 2, '2026-10-23 05:13:32'),
(20, 11, 36, NULL),
(21, 12, 2, '2026-11-03 14:41:51'),
(22, 13, 32, NULL),
(23, 14, 32, NULL),
(24, 15, 32, NULL),
(25, 16, 32, NULL),
(26, 17, 2, '2026-11-20 13:24:33'),
(27, 19, 18, NULL),
(28, 20, 18, NULL),
(29, 21, 18, NULL),
(30, 22, 45, NULL),
(31, 23, 32, NULL),
(32, 24, 32, NULL),
(33, 25, 31, NULL),
(34, 26, 31, NULL),
(35, 27, 34, NULL),
(36, 28, 31, NULL),
(37, 29, 31, NULL),
(38, 30, 31, NULL),
(39, 31, 45, NULL),
(40, 32, 45, NULL),
(41, 33, 46, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--

CREATE TABLE `password_resets` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `request_ip` varchar(45) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `password_resets`
--

INSERT INTO `password_resets` (`id`, `user_id`, `token_hash`, `expires_at`, `used_at`, `request_ip`, `created_at`) VALUES
(9, 2, '4160c685e63c2435d9a96db71b76f7b96a851703514996a4060daca93f4a48b1', '2026-11-30 09:20:36', '2026-11-30 08:51:19', '175.176.77.62', '2026-11-30 08:50:36');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `method` enum('cash','bank_transfer','gcash','check','other') NOT NULL DEFAULT 'cash',
  `note` varchar(255) DEFAULT NULL,
  `paid_at` date NOT NULL,
  `logged_by` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `status` enum('pending','approved','declined') NOT NULL DEFAULT 'approved',
  `or_number` varchar(100) DEFAULT NULL,
  `proof_image` varchar(255) DEFAULT NULL,
  `billing_period` varchar(30) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `tenant_id`, `lessor_id`, `amount`, `method`, `note`, `paid_at`, `logged_by`, `created_at`, `status`, `or_number`, `proof_image`, `billing_period`) VALUES
(1, 1, 2, 1000.00, 'cash', NULL, '2026-08-22', 2, '2026-08-22 04:54:21', 'approved', NULL, NULL, NULL),
(2, 2, 2, 1000.00, 'cash', NULL, '2026-08-22', 2, '2026-08-22 04:54:44', 'approved', NULL, NULL, NULL),
(3, 2, 2, 2500.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: TEST-123456 | Testing payment insertion', '2026-10-07', 2, '2026-10-07 03:40:14', 'approved', NULL, NULL, NULL),
(4, 2, 2, 2500.00, 'bank_transfer', '[DECLINED: Declined by lessor] Target: Monthly Rent | Ref: JP-REF-998877 | Payment from Jake Peralta mobile', '2026-10-07', NULL, '2026-10-07 04:01:24', 'approved', NULL, NULL, NULL),
(5, 5, 2, 2500.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 2301876', '2026-10-07', 2, '2026-10-07 05:16:53', 'approved', NULL, NULL, NULL),
(6, 7, 2, 2300.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 1029481920', '2026-10-12', 2, '2026-10-12 15:49:00', 'approved', NULL, NULL, NULL),
(7, 8, 2, 2800.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 911691315', '2026-10-12', 2, '2026-10-12 16:00:55', 'approved', NULL, NULL, NULL),
(8, 8, 2, 500.00, 'bank_transfer', '[VERIFIED] [VERIFIED] [VERIFIED] Target: Monthly Rent | Ref: 0193810019', '2026-10-13', 2, '2026-10-13 05:18:06', 'approved', NULL, NULL, NULL),
(9, 13, 34, 20000.00, 'cash', NULL, '2026-10-19', 34, '2026-10-20 20:07:41', 'approved', NULL, NULL, NULL),
(10, 5, 2, 5000.00, 'cash', NULL, '2026-10-21', 2, '2026-10-21 05:16:42', 'approved', NULL, NULL, NULL),
(15, 12, 34, 5000.00, 'bank_transfer', NULL, '2026-10-21', 34, '2026-10-21 22:21:41', 'approved', NULL, NULL, NULL),
(16, 12, 34, 1000.00, 'cash', NULL, '2026-10-21', 34, '2026-10-21 22:21:55', 'approved', NULL, NULL, NULL),
(18, 13, 34, 2000.00, '', NULL, '2026-10-21', 34, '2026-10-21 22:32:09', 'approved', NULL, NULL, NULL),
(19, 18, 34, 2500.00, 'gcash', '[VERIFIED] Offline manual entry', '2026-10-21', 34, '2026-10-21 22:54:21', 'approved', NULL, NULL, NULL),
(20, 19, 34, 10000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 23019931', '2026-10-22', 34, '2026-10-22 00:23:24', 'approved', NULL, NULL, NULL),
(21, 10, 2, 2000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 213213213', '2026-10-22', 2, '2026-10-22 00:47:11', 'approved', NULL, NULL, NULL),
(22, 10, 2, 5000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 1234567890', '2026-10-23', 2, '2026-10-23 05:09:37', 'approved', NULL, NULL, NULL),
(23, 8, 2, 9000.00, 'cash', '[VERIFIED] Offline manual entry', '2026-10-23', 2, '2026-10-23 05:11:10', 'approved', NULL, NULL, NULL),
(24, 9, 2, 1800.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 2301876212', '2026-10-26', 2, '2026-10-26 15:33:07', 'approved', NULL, NULL, NULL),
(25, 13, 34, 50000.00, 'cash', '[VERIFIED] Offline manual entry', '2026-10-27', 34, '2026-10-27 17:14:52', 'approved', NULL, NULL, NULL),
(26, 21, 2, 10000.00, 'bank_transfer', '[VERIFIED] Target: Security Deposit Top-Up | Ref: 1029333444555', '2026-10-28', 2, '2026-10-28 04:51:58', 'approved', NULL, NULL, NULL),
(27, 11, 2, 5000.00, 'bank_transfer', '[DECLINED: wala] Target: Overdue Rent + Strike Penalty | Ref: 231029193', '2026-11-15', NULL, '2026-11-15 22:42:34', 'approved', NULL, NULL, NULL),
(28, 23, 2, 15000.00, 'bank_transfer', '[DECLINED: not recieved check your payment again] Target: Monthly Rent | Ref: 20193819301', '2026-11-17', NULL, '2026-11-17 10:07:44', 'approved', NULL, NULL, NULL),
(29, 23, 2, 15000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: TRX-840895', '2026-11-17', 2, '2026-11-17 23:24:01', 'approved', NULL, NULL, NULL),
(30, 11, 2, 8000.00, 'bank_transfer', '[VERIFIED] Target: Full Balance (Overdue + Advance) | Ref: 0294719103', '2026-11-17', 2, '2026-11-17 23:54:43', 'approved', NULL, NULL, NULL),
(31, 11, 2, 2000.00, 'bank_transfer', '[DECLINED: wala ko baton ya] Target: Monthly Rent | Ref: TRX-752544', '2026-11-17', NULL, '2026-11-17 23:55:52', 'approved', NULL, NULL, NULL),
(32, 11, 2, 2000.00, 'bank_transfer', '[DECLINED: waay] Target: Monthly Rent | Ref: TRX-866008', '2026-11-17', NULL, '2026-11-17 23:57:46', 'approved', NULL, NULL, NULL),
(33, 11, 2, 1000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 10274910', '2026-11-17', 2, '2026-11-17 23:58:08', 'approved', NULL, NULL, NULL),
(34, 11, 2, 1000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: TRX-969167', '2026-11-17', 2, '2026-11-17 23:59:29', 'approved', NULL, NULL, NULL),
(35, 19, 34, 191500.00, 'bank_transfer', '[PENDING] Target: Overdue Rent + Strike Penalty | Ref: 019838193', '2026-11-19', NULL, '2026-11-19 13:36:10', 'approved', NULL, NULL, NULL),
(36, 27, 46, 3000.00, 'bank_transfer', '[PENDING] Target: Security Deposit Top-Up | Ref: 5162762526171', '2026-11-20', NULL, '2026-11-20 16:49:06', 'approved', NULL, NULL, NULL),
(37, 27, 46, 5000.00, 'bank_transfer', '[PENDING] Target: Security Deposit Top-Up | Ref: 626271625256161', '2026-11-20', NULL, '2026-11-20 16:49:37', 'approved', NULL, NULL, NULL),
(38, 25, 46, 6000.00, 'bank_transfer', '[VERIFIED] Target: Security Deposit Top-Up | Ref: 142467', '2026-11-21', 46, '2026-11-21 04:12:21', 'approved', NULL, NULL, NULL),
(39, 25, 46, 6000.00, 'bank_transfer', '[PENDING] Target: Monthly Rent | Ref: 817491824', '2026-11-21', NULL, '2026-11-21 06:30:54', 'approved', NULL, NULL, NULL),
(40, 24, 2, 10000.00, 'bank_transfer', '[VERIFIED] Target: Monthly Rent | Ref: 13214214', '2026-11-21', 2, '2026-11-21 06:31:35', 'approved', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `phone_verifications`
--

CREATE TABLE `phone_verifications` (
  `phone` varchar(20) NOT NULL,
  `otp_code` varchar(6) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `phone_verifications`
--

INSERT INTO `phone_verifications` (`phone`, `otp_code`, `expires_at`, `created_at`) VALUES
('639459976047', '347975', '2026-10-27 15:18:26', '2026-10-27 15:08:26'),
('639481016790', '913732', '2026-10-15 00:50:39', '2026-10-15 00:40:39'),
('639606986671', '649981', '2026-11-20 16:49:41', '2026-11-20 16:39:41');

-- --------------------------------------------------------

--
-- Table structure for table `platform_settings`
--

CREATE TABLE `platform_settings` (
  `setting_key` varchar(100) NOT NULL,
  `setting_value` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `platform_settings`
--

INSERT INTO `platform_settings` (`setting_key`, `setting_value`) VALUES
('auto_generate_eviction', '0'),
('auto_renewal_offers', '1'),
('maintenance_mode', '0'),
('platform_fee_percent', '5'),
('qr_audit_required', '1');

-- --------------------------------------------------------

--
-- Table structure for table `properties`
--

CREATE TABLE `properties` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `type` varchar(60) NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `asking_rent` decimal(12,2) DEFAULT NULL,
  `floor_area` varchar(255) DEFAULT NULL,
  `lease_term` varchar(255) DEFAULT NULL,
  `escalation` varchar(255) DEFAULT NULL,
  `total_units` int(11) NOT NULL DEFAULT 1,
  `available_units` int(11) NOT NULL DEFAULT 1,
  `description` text DEFAULT NULL,
  `status` enum('pending','verified','rejected') NOT NULL DEFAULT 'pending',
  `title_doc_path` varchar(255) DEFAULT NULL,
  `tax_dec_path` varchar(255) DEFAULT NULL,
  `photos_path` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `occupancy_status` enum('available','occupied','reserved','under_maintenance') NOT NULL DEFAULT 'available',
  `landmark_name` varchar(150) DEFAULT NULL,
  `landmark_distance` varchar(60) DEFAULT NULL,
  `landmark_photo_path` varchar(255) DEFAULT NULL,
  `floor_level` varchar(60) DEFAULT NULL,
  `frontage` varchar(60) DEFAULT NULL,
  `parking_slots` int(11) DEFAULT NULL,
  `utilities` varchar(255) DEFAULT NULL,
  `amenities` text DEFAULT NULL,
  `permitted_use` varchar(255) DEFAULT NULL,
  `operating_hours` varchar(100) DEFAULT NULL,
  `deposit_terms` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `properties`
--

INSERT INTO `properties` (`id`, `lessor_id`, `name`, `type`, `address`, `latitude`, `longitude`, `asking_rent`, `floor_area`, `lease_term`, `escalation`, `total_units`, `available_units`, `description`, `status`, `title_doc_path`, `tax_dec_path`, `photos_path`, `created_at`, `occupancy_status`, `landmark_name`, `landmark_distance`, `landmark_photo_path`, `floor_level`, `frontage`, `parking_slots`, `utilities`, `amenities`, `permitted_use`, `operating_hours`, `deposit_terms`) VALUES
(1, 2, 'Atrium Commercial Plaza', 'Commercial Lot', 'Lacson Street, Bacolod City', 10.6812024, 122.9551428, 2000.00, '100 sqm', '1', '5', 25, 19, NULL, 'verified', 'uploads/properties/1/title_doc_97bf08ad.jpg', 'uploads/properties/1/tax_dec_253bc4b8.jpg', 'uploads/properties/1/photos_37ca3a94.jpg', '2026-08-21 02:59:19', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(4, 2, 'MS City Bacolod', 'Commercial Lot', 'MS City Bacolod, Bacolod, 6100 Negros Occidental', 10.6718045, 122.9443041, 5000.00, '500', '1', '2', 40, 37, NULL, 'verified', 'uploads/properties/4/title_doc_f73183f9.png', 'uploads/properties/4/tax_dec_1d65cb1f.png', NULL, '2026-09-23 13:25:34', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 2, 'The J&R Commercial Center', 'Retail', 'Vista Street, Brgy. Alijis, Bacolod City', 10.6451105, 122.9403127, 3000.00, '1 x 1', '1', '2', 15, 12, NULL, 'verified', 'uploads/properties/5/title_doc_d87ad8e1.jpg', 'uploads/properties/5/tax_dec_a844b423.jpg', NULL, '2026-09-23 13:35:54', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, 34, 'Mattel\'s Buidling', 'Office', '88 Locsin A. Palanca Avenue, Bacolod City, Western Visayas, Philippines', 10.6724620, 122.9426982, 100000.00, '1000', '1', '3%', 2, 0, NULL, 'verified', 'uploads/properties/7/title_doc_33a37df7.png', 'uploads/properties/7/tax_dec_0b60f19b.jpg', NULL, '2026-10-20 16:30:39', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(8, 34, 'BeeHive', 'Coworking Space', '108-C Locsin A. Palanca Ave, Bacolod City', 10.6785042, 122.9496882, 200000.00, NULL, NULL, NULL, 3, 0, NULL, 'verified', 'uploads/properties/8/title_doc_f9f31492.png', 'uploads/properties/8/tax_dec_5d986ee3.png', NULL, '2026-10-20 17:43:22', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(15, 34, 'Lacson Retail Strip', 'Retail', 'Lacson St., Bacolod City', 10.6773951, 122.9541565, 65000.00, '120 SQM (1 floor)', '2', '5', 1, 1, 'High-traffic ground floor retail space perfect for a boutique or showroom.', 'verified', 'uploads/properties/15/title_doc_f377ec92.png', 'uploads/properties/15/tax_dec_e2170025.png', NULL, '2026-10-27 18:13:10', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(16, 34, 'Bacolod Cyber Plaza', 'Office', 'BS Aquino Drive, Bacolod City', NULL, NULL, 180000.00, '450 SQM (2 floors)', '3', '4', 1, 1, 'Fully fitted office space with meeting rooms and pantry.', 'verified', 'uploads/properties/16/title_doc_a1f48a71.png', 'uploads/properties/16/tax_dec_bf30ef47.png', NULL, '2026-10-27 18:17:15', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(17, 34, 'Alijis Logistics Hub', 'Warehouse', 'Alijis Road, Bacolod City', NULL, NULL, 250000.00, '1,200 SQM', '5', '5', 1, 1, 'Spacious warehouse with high ceilings, gated security, and loading docks.', 'verified', 'uploads/properties/17/title_doc_5a356fe6.png', 'uploads/properties/17/tax_dec_80f0ebb7.png', NULL, '2026-10-27 18:20:49', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(18, 34, 'MedCare Clinic Suites', 'Medical/Clinic', 'Burgos St., Bacolod City', NULL, NULL, 45000.00, '85 SQM', '2', '4', 1, 1, 'Medical clinic with reception, patient waiting area, and private rooms.', 'verified', 'uploads/properties/18/title_doc_38c90e5e.png', 'uploads/properties/18/tax_dec_7e0b2c2d.png', NULL, '2026-10-27 18:26:03', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(19, 2, 'Loopwest', 'Retail', 'Burgos-Circumferential Road, Burgos, 6100, Bacolod, 610...', 10.6789040, 122.9617700, 15000.00, '2 Floors', '1', '3', 20, 18, 'The Loopwest complex is a vibrant, multi-level commercial center featuring a bold green, orange, and blue facade framed by tall ornamental columns and a large steel-truss canopy on top. Its ground floor accommodates retail shops, a supermarket, and sheltered walkways fronted by an open parking area facing a busy street.', 'verified', 'uploads/properties/19/title_doc_6304b82f.jpg', 'uploads/properties/19/tax_dec_3c1b0b80.jpg', NULL, '2026-10-28 01:07:47', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(20, 2, 'Robindoter Malls', 'Retail', 'Lacson St, Bacolod, 6100 Negros Occidental', 10.6912157, 122.9582626, 150000.00, '200 sqm', '3', '5', 30, 30, 'Robindoter Malls is a prominent, multi-level lifestyle shopping complex known for its signature red and green branding, sunlit glass atriums, and bustling community plazas. Functioning as both a commercial property manager and a major retailer, it anchors high-volume foot traffic through its own supermarkets, department stores, and curated specialty tenants. Beyond shopping, it serves as an accessible urban hub where commuters, families, and students gather for dining, leisure, and daily essential services.', 'verified', 'uploads/properties/20/title_doc_4728ce36.png', 'uploads/properties/20/tax_dec_ab7fa49e.png', NULL, '2026-11-11 15:46:46', 'available', NULL, NULL, 'uploads/properties/20/landmark_5235c35a.png', 'Ground Floor', '100', 100, NULL, 'Air-conditioning, Restroom, Pantry / Sink, CCTV, 24/7 Security, Fire Sprinklers, Generator Backup, Elevator, Loading Bay, Internet Ready, PWD Access, Signage Space', NULL, '9am - 9pm', NULL),
(21, 2, 'The Lounge Building', 'Retail', 'Brgy. Mansilingan, Bacolod City', 10.6311779, 122.9762475, 15000.00, '55-56 sqm', '1', '2', 9, 9, 'The Lounge Building is a three-story commercial structure situated on a corner lot along a main road in Mansilingan. Its design blends modern concrete finishes, warm wood accents, and wide glass storefronts with wraparound balconies and front parking.', 'verified', 'uploads/properties/21/title_doc_4ca370f2.png', 'uploads/properties/21/tax_dec_ed813934.jpg', NULL, '2026-11-13 16:05:30', 'available', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(26, 46, 'OVY Building', 'Food Stall', 'La Salle Avenue, Barangay Villamonte, Bacolod City, 6100 Negros Occidental (in front of University of St. La Salle Gate 2', 10.6803783, 122.9616667, 8000.00, '20 sqm', '1', '1.5', 10, 10, 'OVY Building is a multi-story commercial building located along La Salle Avenue in Barangay Villamonte, Bacolod City, directly across from Gate 2 of the University of St. La Salle. Formerly known as Main Strip Alley, the building serves as a bustling student hub housing various casual eateries, snack stalls, and lifestyle businesses such as Bernie\'s Halo Halo, Donburi Food Corner, Crib, and Eclipse Gym. Its prime street-level and upper-floor spaces cater heavily to the daily foot traffic of students, faculty, and commuters in the university belt.', 'verified', 'uploads/properties/26/title_doc_17313289.png', 'uploads/properties/26/tax_dec_72801bad.png', NULL, '2026-11-18 16:58:11', 'available', NULL, NULL, 'uploads/properties/26/landmark_cd92a38b.jpg', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `property_photos`
--

CREATE TABLE `property_photos` (
  `id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `photo_path` varchar(255) NOT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp(),
  `category` varchar(30) NOT NULL DEFAULT 'exterior',
  `caption` varchar(150) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `property_photos`
--

INSERT INTO `property_photos` (`id`, `property_id`, `photo_path`, `uploaded_at`, `category`, `caption`, `sort_order`) VALUES
(2, 1, 'uploads/properties/1/photo_3fa34348.jpg', '2026-09-14 12:52:31', 'exterior', NULL, 0),
(3, 4, 'uploads/properties/4/photo_16c39c8d.jpg', '2026-09-23 13:25:34', 'exterior', NULL, 0),
(4, 5, 'uploads/properties/5/photo_200efb27.jpg', '2026-09-23 13:35:54', 'exterior', NULL, 0),
(6, 7, 'uploads/properties/7/photo_20c334f6.webp', '2026-10-20 16:30:39', 'exterior', NULL, 0),
(7, 8, 'uploads/properties/8/photo_dffcd817.jpg', '2026-10-20 17:43:22', 'exterior', NULL, 0),
(14, 15, 'uploads/properties/15/photo_fc356a10.jpg', '2026-10-27 18:13:10', 'exterior', NULL, 0),
(15, 16, 'uploads/properties/16/photo_b9bcc07c.jpg', '2026-10-27 18:17:15', 'exterior', NULL, 0),
(18, 17, 'uploads/properties/17/photo_47d35256.jpg', '2026-10-27 18:22:07', 'exterior', NULL, 0),
(19, 18, 'uploads/properties/18/photo_a9df8a60.jpg', '2026-10-27 18:26:03', 'exterior', NULL, 0),
(21, 19, 'uploads/properties/19/photo_517b783e.jpg', '2026-10-28 01:10:41', 'exterior', NULL, 0),
(22, 19, 'uploads/properties/19/photo_176dbe2a.jpg', '2026-11-11 13:31:40', 'exterior', NULL, 0),
(23, 20, 'uploads/properties/20/photo_664318f6.jpg', '2026-11-11 15:46:46', 'exterior', NULL, 0),
(25, 20, 'uploads/properties/20/photo_e67a33e0.jpg', '2026-11-11 15:49:38', 'exterior', NULL, 1),
(26, 21, 'uploads/properties/21/photo_63040675.jpg', '2026-11-13 16:05:30', 'exterior', NULL, 0),
(27, 21, 'uploads/properties/21/photo_8e907f31.jpg', '2026-11-13 16:05:30', 'exterior', NULL, 1),
(28, 26, 'uploads/properties/26/photo_b89d82b4.jpg', '2026-11-18 16:58:11', 'exterior', NULL, 0),
(29, 26, 'uploads/properties/26/photo_6d03d788.jpg', '2026-11-18 16:58:11', 'interior', NULL, 1);

-- --------------------------------------------------------

--
-- Table structure for table `rate_limits`
--

CREATE TABLE `rate_limits` (
  `rl_key` char(64) NOT NULL,
  `hits` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `window_start` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `rate_limits`
--

INSERT INTO `rate_limits` (`rl_key`, `hits`, `window_start`) VALUES
('005493f9ab1e2b5e8bbd29de5814c44e007c2e624ed401e8bc2dfaa79f2b669e', 3, '2026-11-20 17:02:12'),
('07c9955a376dc0dd33fc94f64070fddf8fe4a1a3dae28d3cf3f2eda1cc2ed7a9', 3, '2026-11-20 16:11:35'),
('08ed7f17aaf31870a6e9c240e9c9b840ebc461f4d038fa6b09d833fec0c69188', 1, '2026-11-20 11:32:30'),
('0c8be7d3c95d74219c26a3399b4dc665ba20b58160dda7be2b7f88788581cdc7', 1, '2026-11-20 17:02:27'),
('101a5305f7756adfaa344e0563ea8f5eee068222887cb8c79e6a4b7d710731b2', 5, '2026-11-20 16:09:23'),
('1234d63033c884b0811f436471d4be03b1638df5e7136a90cd9b99eff8c8c35d', 3, '2026-11-20 09:19:20'),
('1361314c7e72aa9a7e4f65abe2862564301bf2fd3852e558a9346b209730688e', 1, '2026-11-20 16:46:50'),
('1ac869a73e25c340040ab2728b2122e10327629e0e4ac9f971ff3df804db7fa6', 1, '2026-11-21 09:24:50'),
('1d33303ff104643cb9ed4002fcd0f463e48cf31dee2af38685a79bb83d05d986', 1, '2026-11-18 07:20:32'),
('1e723dd76bd59e380d713310c60ac6be445ce66b75402c6a67e40122a4d48274', 1, '2026-11-18 16:42:18'),
('1fa28e171f3c04a05f114a6dc558b61397fa58589347ff23620cd98e23d1fb9b', 1, '2026-11-18 17:41:33'),
('2bbc3388859ea797aa7645573c2caa901c6c2f1b1c269767b1ebda26be8c68bf', 1, '2026-11-15 22:40:56'),
('2e449e54857682d3e6821eb3c3411c8db8070ca45e04ff97387b96369e407b37', 1, '2026-11-15 09:52:28'),
('39b45c6844371eb4b42eb7406367b1edcf4b21a43b2e25e2bd6235e305cb6c93', 1, '2026-11-20 11:33:25'),
('3b775430a0269f98bd2adb5c6bb9d57b106bcb2b42b6fa56300db6acfb30cb97', 2, '2026-11-09 00:45:28'),
('3bfdef6e21867ee91b67fce5f2c2b041cf9222456d41c5f8a62f67d30138dd2c', 3, '2026-11-20 14:13:11'),
('3ff41a92bc938bc3b744c30cca889f21b09fada14459b63267856f3af5efeb3e', 1, '2026-11-20 13:14:53'),
('404c99dda656c804f5e735fbba491add52a31f217de4db471b9583150d92903c', 2, '2026-11-20 11:32:30'),
('459639ce0ed4d7f114adb2e1038f0da866bed63fad059e8fc3a9ce561370cfa0', 1, '2026-11-18 17:40:20'),
('4e0b5f8bcdc44cbd6c9f1063f3146c45b75c68727d5cc5c18bd1c36cbb6ca4e6', 1, '2026-11-18 17:41:07'),
('4e690a397042c7e17a83ef30623731b10430153379cd9ba23328da9c2ca59a9b', 2, '2026-11-18 16:39:05'),
('4fe2ff04143f3642ac38a7b7eccf6526d2f988f670b8f9981a10d81cea152e52', 2, '2026-11-21 04:32:44'),
('5277d473d2923226aa4b8cb6d6ea37232d4384b2e73aea7631c02807f1ab9b92', 6, '2026-11-18 17:40:20'),
('573a515036d32322df0db44fe39ec6df3551ece4cc44394b367bebe514c01bba', 3, '2026-12-02 13:42:40'),
('5eb7e9211432586ae1abf32ebe7420f8660e88646415eccb0beb73c976a0dd4a', 1, '2026-11-18 19:10:42'),
('6067b7f9724eeb87a3076b960b496967b7482c02832f8b841533a425bbe437d6', 1, '2026-11-30 08:50:36'),
('62d9a1e38eba3e5e9722b6d47cd43f3bde2980564d9ecc6b2b0f6ef004619da6', 5, '2026-12-02 13:42:40'),
('6525232c9c12ea7a945e54694128107a8a985b0c8ba2cf9e444ea04e979cd753', 1, '2026-11-30 08:50:36'),
('69f0209bb643d81d224165b991095487e4d04540dd8e59f8616bace6f9c368c6', 1, '2026-11-15 14:12:37'),
('6a1b63310e17d5cd97f822091a59726f7964053aed7ee86a22c0c7e559d354da', 1, '2026-11-18 17:41:23'),
('7866760961c637dc89b70032128c4da4d7feb928e3229d324128c7d23ca69517', 2, '2026-11-20 17:00:38'),
('78f46635cb1c40f84c4df081c218ae88ae7931216f5b891b53d28a06d2aec752', 2, '2026-11-19 13:38:36'),
('7902706f5555823b6f0caabdffd129fbc00a3467a8fbfd22759691345dc3166b', 1, '2026-11-20 23:50:33'),
('84295658c501777fa2a6bb3ff36551227a8c35e2a69fb1e9664531dff82cde5e', 1, '2026-11-19 13:26:05'),
('8b394fc22c9171d5a8c05fad4ee00bf47c8472853e2a13f0192c7abc0d60238c', 1, '2026-11-08 14:48:14'),
('94b83195cbeab68581cbcff390f7720de497c56e01972cb06bf178d998a989d0', 3, '2026-11-20 16:09:43'),
('97a85ddb018b8ab3fd4fa0cf1810dcaafc69b48c1bf9ca38a6f8cbfeb61f5bc4', 2, '2026-11-20 17:00:51'),
('98e8c8de6f1a670e7c23c27decc747d7f9d902fefbe25361766b8a7883634b29', 1, '2026-11-16 03:27:47'),
('9cfc655afa73eebbb4b285d9f5164c4a06f59fb50738cb91929691ee3ad6d8ed', 1, '2026-11-19 13:26:05'),
('a08786989a10c4f425ef236737ef7bb3e0f7633d23e2414533b72db5a36d8988', 1, '2026-11-21 04:32:44'),
('a2d60af1b1d9839b1b3bf1a6fff34da4a347fdafc931327e22f469fcd1cd498a', 1, '2026-11-21 05:24:22'),
('a63cd811da2abe2343070595b8a5f83e51f15f033b5c4320f90ba86245e2c231', 1, '2026-11-27 05:15:50'),
('a65fff4561168c8698118042b177b1c20289c94d715145214494738a9905944e', 2, '2026-11-09 00:45:28'),
('a7696aa00c04e59c59bc3e4a98169d76f56d2b45be9492cb3d9cd3c127bde2c4', 1, '2026-11-20 11:34:31'),
('ade7134f5c1717027579319146feb89eb1225bbdc561d29dc6d946606bdb3834', 2, '2026-11-19 13:25:49'),
('aff1c79dda015fbe00fb458b8569631436cddde45a1fab8fe4ccfe0c01f43e90', 4, '2026-11-20 16:30:39'),
('b625f2428f9b27153aa3fefff84b5d4c6a6477ebd4f3b6e8fee6d69af0f2a714', 1, '2026-11-19 13:30:11'),
('b98c537ed0bddaf31cf18efb97925578fbe288d2773ca19e1474ddb14b42aed7', 1, '2026-11-16 03:30:32'),
('bd09b97e89d78e3d0261f6ed51e16cacc9b72af01a51bac38d20d64441b3db6d', 1, '2026-11-15 22:40:56'),
('be7de588597e3436d0fe1563f7689c98204eeb612baaae528c294f71e850466e', 1, '2026-11-18 17:40:44'),
('c30b3c8d4a33f4f0c95d40514f872d1d437cd4af30245f13cb5658d2ecf3ba2c', 1, '2026-11-18 10:55:00'),
('c89632085aed790bcde9fa4c7555bea515f64bafe277d203c4aed425e51e1e40', 5, '2026-11-20 16:30:39'),
('ca851568fe04addde608b66492c2f05df8f8645891bf9d3e4a2063101964e792', 1, '2026-11-08 14:48:14'),
('cb9b26c93e593f547bce2f6c41e1a93d69ad5e81c9dfcfe75e37d494d1d430e7', 1, '2026-11-20 16:31:48'),
('cc3506b4ccc32333527314ec0f0c7a734e652f17e224cb0cb9c5b6e0d84da64b', 2, '2026-11-18 17:37:21'),
('ccd5965a4c68eda2a9111c30ad46bdeb46647a577d4eb6d5b66d8080d9dced96', 2, '2026-11-19 13:38:36'),
('d132ce0148c8c19dcd1eb471ab0ca16d949036fde89ba8e6b45a148c07dc0852', 1, '2026-11-20 14:18:22'),
('db3c853d83712fc991064749946e4e0e90712f95da66942c086876cc3a486164', 1, '2026-11-20 14:33:45'),
('dd46e7ba428b05a166e103a52644efad5e47c50bbcc22a5d40abc95215c2da32', 3, '2026-11-15 09:58:03'),
('df031155aba3d3ff8a393a52dc09fdbfbcab277248ba62bfbf32fe88f7da26f5', 2, '2026-11-30 08:49:58'),
('e12c900641bd7d200edb1a31c1b063a797f0c293903dd9103f2c60e841eec76d', 4, '2026-11-20 17:00:38'),
('e263dc2e82aa0ad8a1c8c88bf24885b07084fdaf7451c33854a16b5bc58cf96f', 1, '2026-11-09 22:47:33'),
('e78c69a9cd838c5c28aec517c11f0e8097e148271ef1a658c91336b10eebac44', 1, '2026-11-09 22:27:49'),
('eb1843daf712b21a52f33ef3bd2016c6fc3191f60202b85d37e8f629e3ee57e5', 1, '2026-11-20 14:09:57'),
('ec5d584e45cdf7e984be1dde080cdf2d108e42c78726c0d1724866b215110356', 1, '2026-11-15 14:10:40'),
('ed58551e08b19ac8a8c55375be79efef98d6e2d183cd03bd88e396bf85f5d68e', 1, '2026-11-20 14:18:22'),
('f002a6267f391ff10b61834defbcd85e69eadb1227bbaf5ccf4af8aeaa974e31', 2, '2026-11-16 03:27:47'),
('f1a2cc99f9521cfa2b663067a67782a50e9fabde5eb053407dfba0593e2c9703', 1, '2026-11-20 17:04:04'),
('f1dc21f76a120738df4a45f5452820ac91ea276fa60ac266e4572d05a511db47', 1, '2026-11-20 13:14:26'),
('f1ef83c81ec91737287bc2f5315c7a5f783a0cca5aba6aea0e37587337a08282', 2, '2026-11-20 11:31:36'),
('f29b8572afc1033e02f9393f2831d5ac58fc5068c578aa22edbd985c633fc3a7', 2, '2026-11-15 09:52:21'),
('f557858dacbd51611d992ca8e7d77fca61f3be484d04155f9aaebc0ef80e58cc', 1, '2026-11-14 03:16:46'),
('f87a17c28a16af3214fe38972aefe7124518ce92359d3059bd24f97e7f0da9da', 1, '2026-12-02 13:43:42'),
('fbe067be2994233717ca317900aeb23e08b7a75ebd31b950d59a4b387434c931', 1, '2026-11-20 11:31:36'),
('fc03eae04aafb7edf36229e5b8ae7bb1447a2b85db397f58e76579143ac10847', 3, '2026-11-17 23:21:25'),
('ff5e9817a2a15a3768c3bb25cf456ec22363d66f3ca6c9869a2e27eaa1c8a0b9', 2, '2026-11-20 17:02:12');

-- --------------------------------------------------------

--
-- Table structure for table `saved_properties`
--

CREATE TABLE `saved_properties` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sms_reminder_logs`
--

CREATE TABLE `sms_reminder_logs` (
  `id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `lessee_id` int(11) DEFAULT NULL,
  `billing_month` varchar(7) NOT NULL,
  `reminder_type` enum('3_day_advance','overdue_grace','restructure_due') NOT NULL,
  `amount_due` decimal(12,2) NOT NULL DEFAULT 0.00,
  `sent_to` varchar(30) NOT NULL,
  `sms_message` text NOT NULL,
  `sent_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `tenants`
--

CREATE TABLE `tenants` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `property_id` int(11) NOT NULL,
  `application_id` int(11) DEFAULT NULL,
  `lessee_id` int(11) DEFAULT NULL,
  `tenant_name` varchar(150) NOT NULL,
  `business_name` varchar(150) DEFAULT NULL,
  `offline_email` varchar(150) DEFAULT NULL,
  `offline_phone` varchar(30) DEFAULT NULL,
  `unit_label` varchar(100) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `monthly_rent` decimal(12,2) NOT NULL DEFAULT 0.00,
  `due_day` tinyint(2) NOT NULL DEFAULT 30,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `security_deposit` decimal(12,2) NOT NULL DEFAULT 0.00,
  `advance_rent` decimal(12,2) NOT NULL DEFAULT 0.00,
  `contract_pdf` varchar(255) DEFAULT NULL,
  `status` enum('active','grace_period','overdue','expired','terminated') NOT NULL DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `tenants`
--

INSERT INTO `tenants` (`id`, `lessor_id`, `property_id`, `application_id`, `lessee_id`, `tenant_name`, `business_name`, `offline_email`, `offline_phone`, `unit_label`, `created_at`, `monthly_rent`, `due_day`, `start_date`, `end_date`, `security_deposit`, `advance_rent`, `contract_pdf`, `status`) VALUES
(1, 2, 1, NULL, NULL, 'jm', NULL, NULL, NULL, NULL, '2026-08-21 09:33:24', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(2, 2, 1, NULL, 3, 'jm', NULL, NULL, NULL, NULL, '2026-08-21 10:02:16', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(3, 2, 1, NULL, 7, 'glenn', NULL, NULL, NULL, NULL, '2026-08-27 01:04:28', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(4, 2, 1, 5, NULL, 'Daniel Pastor', NULL, NULL, NULL, NULL, '2026-09-06 15:01:51', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(5, 2, 1, 6, 12, 'Jake Peralta', 'Uncle Bro Cafe', NULL, NULL, NULL, '2026-09-07 10:03:01', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(6, 2, 1, 8, 17, 'Charmain Acot', NULL, NULL, NULL, NULL, '2026-09-14 12:32:28', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(7, 2, 5, 11, NULL, 'Jeremy Gonzales', NULL, NULL, NULL, NULL, '2026-09-28 10:48:16', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(8, 2, 4, 12, 30, 'Chris Acot', NULL, NULL, NULL, NULL, '2026-10-12 15:59:55', 0.00, 30, NULL, '2026-11-19', 0.00, 0.00, NULL, 'terminated'),
(9, 2, 5, 15, 32, 'Roger Intong', NULL, NULL, NULL, NULL, '2026-10-19 08:01:23', 3000.00, 30, '2026-10-19', '2026-11-19', 0.00, 0.00, NULL, 'terminated'),
(10, 2, 5, 13, 30, 'Chris Acot', NULL, NULL, NULL, NULL, '2026-10-19 14:36:46', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(11, 2, 4, 16, 12, 'Jake Peralta', NULL, NULL, NULL, NULL, '2026-10-20 15:27:23', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(12, 34, 7, 17, NULL, 'Barbie Demor', NULL, NULL, NULL, NULL, '2026-10-20 17:36:43', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(13, 34, 8, 23, NULL, 'Alice Hitch', NULL, NULL, NULL, NULL, '2026-10-20 18:56:08', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(17, 34, 7, 22, NULL, 'Anton Corrales', 'Nerva VA', 'antonluiscorrales360@gmail.com', '0912345678', NULL, '2026-10-21 19:03:35', 0.00, 30, '2026-10-26', '2026-11-22', 0.00, 0.00, NULL, 'active'),
(18, 34, 8, 25, NULL, 'Hemish Hems', NULL, NULL, NULL, NULL, '2026-10-21 19:03:42', 0.00, 30, NULL, '2026-10-26', 0.00, 0.00, NULL, 'active'),
(19, 34, 8, 29, 32, 'Roger Intong', NULL, NULL, NULL, NULL, '2026-10-22 00:20:41', 0.00, 30, NULL, '2026-11-19', 0.00, 0.00, NULL, 'terminated'),
(20, 2, 4, 30, 40, 'Sanji Santos', NULL, NULL, NULL, NULL, '2026-10-27 16:31:47', 0.00, 30, NULL, NULL, 0.00, 0.00, NULL, 'active'),
(21, 2, 19, 32, 41, 'Dave M', NULL, NULL, NULL, NULL, '2026-10-28 04:47:52', 0.00, 30, NULL, NULL, 10000.00, 0.00, NULL, 'active'),
(22, 2, 19, 33, 42, 'Zoro', NULL, NULL, NULL, NULL, '2026-10-28 07:02:55', 0.00, 30, NULL, NULL, 20000.00, 0.00, NULL, 'active'),
(23, 2, 21, 36, 18, 'James Bondey', 'Sole Society', NULL, NULL, NULL, '2026-11-15 10:22:37', 15000.00, 15, '2026-11-15', NULL, 0.00, 0.00, NULL, 'active'),
(24, 2, 21, 40, 45, 'Raymundo Sudo', 'Mahaw', NULL, NULL, NULL, '2026-11-17 17:21:37', 15000.00, 30, '2026-11-30', NULL, 0.00, 0.00, NULL, 'active'),
(25, 46, 26, 42, 45, 'Raymundo Sudo', 'StrawHot Shawarma', NULL, NULL, NULL, '2026-11-18 17:04:01', 8000.00, 30, '2026-11-30', '2027-11-29', 6000.00, 0.00, NULL, 'active'),
(26, 34, 17, 43, 31, 'Anton', 'DailyCafe', NULL, NULL, NULL, '2026-11-20 12:53:02', 250000.00, 30, '2026-11-30', '2031-11-29', 0.00, 0.00, NULL, 'active'),
(27, 46, 26, 44, 12, 'Jake Peralta', 'DIY', NULL, NULL, NULL, '2026-11-20 16:24:24', 8000.00, 17, '2026-12-17', NULL, 0.00, 0.00, NULL, 'active'),
(28, 46, 26, 45, 47, 'Glenn Sazon Jr.', 'THIS IS STORE', NULL, NULL, NULL, '2026-11-20 17:12:18', 1000.00, 31, '2026-12-31', NULL, 0.00, 0.00, NULL, 'active'),
(29, 2, 20, 47, 45, 'Raymundo Sudo', 'The comapnay', NULL, NULL, NULL, '2026-11-21 06:01:38', 150000.00, 28, '2026-12-28', '2026-11-21', 0.00, 0.00, NULL, 'terminated'),
(30, 46, 26, 48, 12, 'Jake Peralta', 'Aluakbar', NULL, NULL, NULL, '2026-12-02 13:48:03', 7000.00, 17, '2026-12-17', NULL, 0.00, 0.00, NULL, 'active');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `role` enum('lessor','superadmin','lessee') NOT NULL DEFAULT 'lessor',
  `status` enum('pending','active','suspended') NOT NULL DEFAULT 'pending',
  `company_name` varchar(150) DEFAULT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(150) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `api_token` varchar(64) DEFAULT NULL,
  `otp_code` varchar(6) DEFAULT NULL,
  `otp_expires_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `avatar_url` varchar(255) DEFAULT NULL,
  `fcm_token` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `role`, `status`, `company_name`, `full_name`, `email`, `phone`, `password_hash`, `api_token`, `otp_code`, `otp_expires_at`, `created_at`, `updated_at`, `avatar_url`, `fcm_token`) VALUES
(1, 'superadmin', 'active', NULL, 'John Michael Antinola', 'pwestora.unknownprogrammer@gmail.com', NULL, '$2y$10$A5DbzVabC1Ysu14JAMBJGeX/fzdO8a/iZzNsy8flypxo/4ETM2Mc2', NULL, NULL, NULL, '2026-08-21 02:22:51', '2026-08-23 08:50:49', NULL, NULL),
(2, 'lessor', 'active', 'JM Enterprise', 'glenn', 'jmantinola54@gmail.com', '092301994821', '$2y$10$iagBjtrkI66h6k0cDMg55eHLFcX4KFn4sfkj30vxjTTkmlH.wECde', NULL, NULL, NULL, '2026-08-21 02:32:16', '2026-11-30 08:51:19', NULL, NULL),
(3, 'lessee', 'active', NULL, 'jm', 'jm@gmail.com', '588558', '$2y$10$2CE9Oa3PYijMUq5uqdbqquZZrXBQfvIZ4UmWChFna43VN3.xUW22.', '529f64c6af45b83b98a6eeef6de9d037ae4741876177a771e3fa550ca4dee281', NULL, NULL, '2026-08-21 09:27:25', '2026-10-19 05:08:07', NULL, NULL),
(4, 'lessor', 'active', 'gwapo ako', 'gwaposiglenn?', 'glennxlord@gmail.com', '09646454545454', '$2y$10$6JQXg1fjpn0kZCXeSWdHBOeLtLnpBkJTEVy68Z45xocNcm1fDQmse', NULL, NULL, NULL, '2026-08-21 14:16:11', '2026-10-28 00:57:07', NULL, NULL),
(5, 'lessee', 'suspended', NULL, 'h', 'glenn@gmail.com', '39', '$2y$10$0r35W.kN81dvkhWSdBPn6eKxU0DekhtdAkzK0SClosxYxnqBEDK2.', '930ba507aa99e10f3a0ee2e9b3ad3883582f27bae87da55c6f9ce9ef81db758b', NULL, NULL, '2026-08-21 22:11:11', '2026-10-22 05:45:25', NULL, NULL),
(6, 'lessor', 'active', 'Sample', 'Bacolod', 'jmantinola58@gmail.com', '09323232', '$2y$10$JP1w8Cq6ZEggbYx8PNNlGeRzlTDN/AUXBj9KSjvd7xDIBArAOaAJC', NULL, NULL, NULL, '2026-08-23 07:20:22', '2026-10-28 00:55:54', NULL, NULL),
(7, 'lessee', 'active', NULL, 'glenn', 'witness.22.15@gmail.com', '123456789', '$2y$10$wRXV/KSPpzMW1DwdSqmLJu4AWxPDSbhUkqGprZQPQpKjGCrO7OCMa', '6b6d6103c433884bb22083a687d56f013b9ef800090b200c89e2f9f5bc42aebe', NULL, NULL, '2026-08-27 01:01:54', '2026-08-27 01:01:54', NULL, NULL),
(8, 'lessee', 'active', NULL, 'glenngwapo', 'paolopastorcot305@gmail.com', '09649454588', '$2y$10$S.HX8Fdw.foiE.P.UiM4vuZACi/o5X5m5V7O7CjhCocNfgcSf/KZS', '56cf9e21c7a26e381914ca2d070443b59fed3367c9b15916d2253f2a003517d7', NULL, NULL, '2026-08-27 01:36:11', '2026-08-27 01:36:11', NULL, NULL),
(11, 'lessee', 'active', NULL, 'jm', 'it.prolifemanagement@gmail.com', '688686', '$2y$10$RLnytSI9nOSeF6wGjN2pHuXyQv7loqcTDewbwjkIpyUVrCBFlEYEy', '7ff2e5cd78e6ce9c86fafcb37f4f0bab50fd6a3acc3ff3b28d9f5465f5c696da', NULL, NULL, '2026-09-07 05:34:38', '2026-09-07 05:34:38', NULL, NULL),
(12, 'lessee', 'active', NULL, 'Jake Peralta', 'jakeperalta@gmail.com', '09123141146', '$2y$10$bbfDBJyaOx6adVzjLmCxwe2kPEaWvg6vpVGj48xEqUeTZ6JYsS4jW', '3df3a5609a5b0f37f13112d5b58ad13b31e3d631a3256952cdbaff9f70297130', NULL, NULL, '2026-09-07 10:00:21', '2026-12-02 12:22:30', NULL, NULL),
(13, 'lessee', 'active', NULL, 'John Sazon', 'johnsazon@gmail.com', '09945884122', '$2y$10$42L/ToWnbwHocHQbFzcI6edodd3dt4CMnS/FyAPA.CppA6C1OyicC', '85425aead077c44f4aa287f70aca9d1794a9166646dbf52e51404bb05a94bbfd', NULL, NULL, '2026-09-07 13:48:40', '2026-09-08 00:44:53', NULL, NULL),
(14, 'lessee', 'active', NULL, 'Holt Raymund', 'holt@gmail.com', '09266982730', '$2y$10$PMnMN9NGUEkkrSCyqs5g1uBBmuwRQHqe.GyZNaCcqiLUrBVUEFM0C', '0604c2fffb69cfaa6c297c9566a16e4d519f8beea49c532f1f65a05b864f0948', NULL, NULL, '2026-09-12 04:33:22', '2026-09-12 04:33:22', NULL, NULL),
(17, 'lessee', 'active', NULL, 'Charmain Acot', 'charmaine@gmail.com', '09937481293', '$2y$10$t0AQW/DB63EKZBQVJj2QI.dcgzK9t2FjUAtzHkYmrQHiutqVMQX5S', '363147476a08922748fc2dab03f23a2eba9b9b6e5d64f60beb60cb06807e00df', NULL, NULL, '2026-09-14 11:12:40', '2026-09-14 13:44:14', NULL, NULL),
(18, 'lessee', 'active', NULL, 'James Bondey', 'james@gmail.com', '0994531876', '$2y$10$QGmDDX6G0YFC2V4sdafrWuqLUmzDuVj/bu58XjLR8JvDjJ3g/GJ4W', '7c302d196e3cd277c229310f017bf819f236e140d840cff04afb496aa67269af', NULL, NULL, '2026-09-14 13:05:28', '2026-11-17 23:23:37', NULL, NULL),
(19, 'lessee', 'active', NULL, 'Glenn Sazon Jr.', 'glennsazon@gmail.com', '09686867213', '$2y$10$0xEGPeSH1i3m2f3PlpubNui65x6E9I/jkKdvsUp1R5qJ0jnz8TG0e', '4b65c43977e184c87dc49674175b8089e1ffc68ae9f7fd326be6cd87c1f93355', NULL, NULL, '2026-09-21 15:24:54', '2026-09-21 15:24:54', NULL, NULL),
(23, 'lessee', 'active', NULL, 'Garry Patrick', 'garry@gmail.com', '094587613425', '$2y$10$fk4YDWYslexpNqotT5xjm.uL9RsX4p0IfAlSFrdZr/52akJha.CCS', 'df83fc685353a883d472c25639f68f7a43f0c49c4217384d1705279aa0d2c0da', NULL, NULL, '2026-09-22 15:34:44', '2026-09-22 15:36:40', NULL, NULL),
(24, 'lessee', 'active', NULL, 'gwapo ako', 'gwapoako@gmail.com', '09543453234', '$2y$10$k5me1/ZUoCXCPUssDqOz9.au8XfYdU84t19Anttok16AB3Qq.6vyu', 'a46c2d27cc8dbd9c17dd6cd039fe1d5ac43dbe4a7f1d9a11028fc756959724e4', NULL, NULL, '2026-09-28 05:04:12', '2026-10-22 06:45:54', NULL, NULL),
(25, 'lessee', 'suspended', NULL, 'Jason Yap', 'jason@gmail.com', '92664319734', '$2y$10$F8PtzAcLZkKYA0bjoD2II./SWu15qB16haAVZOeybSartuiY4f1Sm', 'aedbcd1058a386eff7b42f84ab5191e0acaec020d3a0f61a510c7139d4f868b3', NULL, NULL, '2026-09-29 00:56:06', '2026-10-23 05:15:36', NULL, NULL),
(30, 'lessee', 'suspended', NULL, 'Chris Acot', 'chrisdanielacot305@gmail.com', '09230140101', '$2y$10$dvTOlZBQm5H1KUekjkaIseSK3wV3JBaFUv.CicPEEfqbCMsU6bI8W', '97492c58f1781fff99698273c718f23cb6d29c0aac9deaff4fad89f99f588c08', NULL, NULL, '2026-10-12 14:45:54', '2026-11-20 16:54:22', NULL, NULL),
(31, 'lessee', 'active', NULL, 'Anton', 'anton@gmail.com', '09673254411', '$2y$10$MilyVd5Ez4G5boTEjpa1z.QquaqTGJzS3WNVXW4HlJPSf2xOOKYAW', 'f796ee1c57888b69cb08011f6b00650c43aa452c9097c86702cdadfa8ff11df9', NULL, NULL, '2026-10-19 05:09:01', '2026-11-20 12:47:03', NULL, NULL),
(32, 'lessee', 'active', NULL, 'Roger Intong', 'roger@gmail.com', '09770260508', '$2y$10$/76JrEkBCZHnwHtlcomV5eZPBAmR7hPd4zAZCJiLBei0QPrrdAQua', '1b8116a5728b576ff91752e8e7af3923b92e366cf7ed955276f0754853e98bd3', NULL, NULL, '2026-10-19 07:56:19', '2026-11-19 14:25:50', NULL, NULL),
(34, 'lessor', 'active', 'Mattel Cosmetic', 'Aireys Ann Ibugan', 'aireysanni@gmail.com', '09052119399', '$2y$10$Ifq..7xajgqQF3cJFtYtAeHy3jnwn20E52dAlIFhLhygBK2.NHWuG', NULL, NULL, NULL, '2026-10-20 15:56:43', '2026-11-20 13:15:14', NULL, NULL),
(35, 'lessor', 'active', 'Gether\'s Business', 'Gether Medel', 'g.medel@usls.edu.ph', '09457250735', '$2y$10$C0gYcyF5XgsD2pnQJKfYq.GNXpbbujREFkKDDCO7Q/tbidXMER6Hi', NULL, NULL, NULL, '2026-10-21 05:54:16', '2026-10-21 06:00:20', NULL, NULL),
(36, 'lessor', 'active', 'Barroness Tower', 'Dame Barroness', 'damebarroness@gmail.com', '09052119399', '$2y$10$2HPWzDvxsjCBWjOgzhlRz.tvMo9Pl4.NmFjiKs7EgM4cfYbhz24CS', NULL, NULL, NULL, '2026-10-22 19:14:30', '2026-10-22 23:05:17', NULL, NULL),
(37, 'lessor', 'active', 'Lux Tower', 'Aireys Ann', 'sirensaireys63@gmail.com', '09052119399', '$2y$10$6orxB4qW57JO1Tv/MmEqpOfYIMZmDisJkLHWPoJGzCVVdUC8XH9FK', NULL, NULL, NULL, '2026-10-22 23:18:20', '2026-10-22 23:29:40', NULL, NULL),
(38, 'lessor', 'active', 'Flower TOwer', 'Aireys Ann', 's2301268@usls.edu.ph', '09052119399', '$2y$10$Ak9l0aC1fxF.BdP1Y573NuEbFr4l4/5IgofK1uHK/746cHJTMfX36', NULL, NULL, NULL, '2026-10-22 23:43:50', '2026-10-22 23:44:19', NULL, NULL),
(40, 'lessee', 'active', NULL, 'Sanji Santos', 'sanji@gmail.com', '09668928490', '$2y$10$HVc7SexPv3Snnue5e07eT.ma/wjDOaYKB/2RNV0/0sl.eC0lTbyP2', 'd65fab4a8845c8b574b2ad097a4d9746f999dfdd7f8310c020e86f29535e0e82', NULL, NULL, '2026-10-27 15:18:06', '2026-10-28 03:41:31', NULL, NULL),
(41, 'lessee', 'active', NULL, 'Dave M', 'any@any.com', '09758743655', '$2y$10$9flKWURqDOSwV/cRkfdtbuizj8jWgpYuSTfagazawa9I5FQWWgoEy', '0ffe13c93cfbc17a7bb5a2dec2b59f1d341e4daef3ba2e908a7520732184107b', NULL, NULL, '2026-10-28 04:29:26', '2026-10-28 04:29:26', NULL, NULL),
(42, 'lessee', 'active', NULL, 'Zoro', 'zoro@gmail.com', '09277450985', '$2y$10$kxWEEIE150PakJVxNKytC.XgaD2PrvFG2urGboNE58fYpikTn2wMO', '5d5b514fff3c3d415689416b5c1fec12d052c0baf81fdeb27cd62c6af38d2beb', NULL, NULL, '2026-10-28 06:45:20', '2026-10-28 06:56:50', NULL, NULL),
(43, 'lessor', 'suspended', 'Lopues Build', 'Anton Luis Corrales', 's1010287@usls.edu.ph', '09673254411', '$2y$10$PHbsajntV77IsqQ56UAKbO.HPQw6L8zbUXAME1z1XrgycqO17I8IC', NULL, NULL, NULL, '2026-10-28 06:48:56', '2026-10-28 07:09:32', NULL, NULL),
(44, 'lessor', 'suspended', 'Ribbon Inc', 'Aireys Ann Ibugan', 'antonluiscorrales3601@gmail.com', '09052119399', '$2y$10$qvhoIjQOc4RaUPKBShkAq.cCfYVDDlrEIEdCytrayYMqSOp1qeDxO', NULL, NULL, NULL, '2026-11-09 17:20:15', '2026-11-20 14:21:23', NULL, NULL),
(45, 'lessee', 'active', NULL, 'Raymundo Sudo', 'raymundsudo@gmail.com', '092301994821', '$2y$10$qczXCP9GrA331FHQfuCX2Ok8az0F80iRopP/oZ0CachWq51Gt4dyu', 'f29312ce9ebc90ae7044a795d69368d2e05a5244c9fbb94b77bcc4fc4c43bf99', NULL, NULL, '2026-11-09 22:28:23', '2026-11-23 02:07:26', NULL, NULL),
(46, 'lessor', 'active', 'JYP Enterprise', 'Daniel Acot', 'paolopastoracot305@gmail.com', '092301994821', '$2y$10$O57VBT5o3quTAWmGNY/AFOjlaBfRowNM8glyIJ/.wGJYs8FuD2hpq', NULL, NULL, NULL, '2026-11-18 16:41:37', '2026-11-20 16:51:32', NULL, NULL),
(47, 'lessee', 'active', NULL, 'Glenn Sazon Jr.', 'glennsazonjr@gmail.com', '09945884126', '$2y$10$U3R91A4FnkKIp8fM.Jn5pejcPiwafu8VsQaBoCbWk/SU.GgKE8VS.', '640e39d792c48eb425865eb1085b5a1450dba750b80287a48124bf419bc80345', NULL, NULL, '2026-11-20 17:04:59', '2026-11-20 17:13:03', NULL, NULL),
(48, 'lessee', 'active', NULL, 'justin', 'justin@gmail.com', '09266931720', '$2y$10$88v6/Xf8mqxVpUb9SAT3keA.4EJ9srzr0Bzvh/ifWAC0DzQgc6HpO', '0adb79a79c89a4d63e50ef3f5ba2f52c75a3d5622cc147d47cfa28a3b4f1d7b7', NULL, NULL, '2026-11-21 05:24:44', '2026-11-21 05:24:44', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `violations`
--

CREATE TABLE `violations` (
  `id` int(11) NOT NULL,
  `lessor_id` int(11) NOT NULL,
  `tenant_id` int(11) NOT NULL,
  `category` varchar(100) NOT NULL,
  `strike` tinyint(4) NOT NULL DEFAULT 1,
  `acknowledged` tinyint(1) NOT NULL DEFAULT 0,
  `issued_at` datetime NOT NULL DEFAULT current_timestamp(),
  `description` text DEFAULT NULL,
  `evidence_photo` varchar(255) DEFAULT NULL,
  `fine_amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `acknowledged_at` datetime DEFAULT NULL,
  `is_paid` tinyint(1) NOT NULL DEFAULT 0,
  `clause_key` varchar(80) DEFAULT NULL,
  `contract_ref` varchar(60) DEFAULT NULL,
  `clause_text` text DEFAULT NULL,
  `clause_ref` varchar(300) DEFAULT NULL,
  `disputed` tinyint(1) NOT NULL DEFAULT 0,
  `dispute_reason` text DEFAULT NULL,
  `disputed_at` datetime DEFAULT NULL,
  `is_revoked` tinyint(1) NOT NULL DEFAULT 0,
  `revoked_at` datetime DEFAULT NULL,
  `revocation_reason` text DEFAULT NULL,
  `dispute_status` varchar(30) DEFAULT NULL,
  `dispute_resolved_at` datetime DEFAULT NULL,
  `dispute_resolution_note` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `violations`
--

INSERT INTO `violations` (`id`, `lessor_id`, `tenant_id`, `category`, `strike`, `acknowledged`, `issued_at`, `description`, `evidence_photo`, `fine_amount`, `acknowledged_at`, `is_paid`, `clause_key`, `contract_ref`, `clause_text`, `clause_ref`, `disputed`, `dispute_reason`, `disputed_at`, `is_revoked`, `revoked_at`, `revocation_reason`, `dispute_status`, `dispute_resolved_at`, `dispute_resolution_note`) VALUES
(1, 2, 2, 'Late Operating Hours', 1, 1, '2026-08-22 04:39:09', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(2, 2, 2, 'Late Operating Hours', 2, 1, '2026-08-22 05:06:46', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(3, 2, 8, 'Safety Violation', 1, 1, '2026-10-19 04:57:19', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(4, 34, 18, 'Noise Complaint', 1, 0, '2026-10-22 00:03:33', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(5, 34, 19, 'Noise Complaint', 1, 1, '2026-10-22 00:28:03', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(6, 34, 19, 'Lease Violation', 2, 1, '2026-10-22 06:41:20', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(7, 2, 8, 'Noise Complaint', 2, 1, '2026-10-23 05:12:41', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(8, 2, 8, 'Late Operating Hours', 3, 1, '2026-10-27 16:58:51', NULL, NULL, 1000.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(9, 2, 22, 'Unpaid Rent Default (Past Due)', 1, 1, '2026-10-28 07:07:22', NULL, NULL, 0.00, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(10, 34, 19, 'Unpaid Rent Default (Past Due)', 3, 1, '2026-11-11 17:19:49', 'Monthly rent for 2026-10 remained unpaid after the 5-day grace period. Strike 3 recorded.', NULL, 1000.00, NULL, 0, NULL, 'BILL-2026-10', NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(11, 2, 9, 'Unpaid Rent Default (Past Due)', 1, 1, '2026-11-11 17:19:49', 'Monthly rent for 2026-10 remained unpaid after the 5-day grace period. Strike 1 recorded.', NULL, 0.00, NULL, 0, NULL, 'BILL-2026-10', NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(12, 2, 11, 'Unpaid Rent Default (Past Due)', 1, 1, '2026-11-11 17:20:25', 'Monthly rent for 2026-10 remained unpaid after the 5-day grace period. Strike 1 recorded.', NULL, 0.00, NULL, 1, NULL, 'BILL-2026-10', NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(13, 2, 23, 'Noise & Odor Control', 1, 1, '2026-11-15 10:25:29', NULL, NULL, 0.00, NULL, 1, 'noise_odor_control', 'LC-0023-v1 · Clause 9', 'Loudspeakers, live music, or equipment producing excessive vibration must be kept within decibel limits so as not to disturb neighboring commercial units. Kitchens and workshops must install proper exhaust ducting directed away from adjacent balconies and upper-floor windows.', '', 0, 'hello daw indi mn to kami ang ga gahod sir, ang piyak to na tenant', '2026-11-15 10:27:57', 1, '2026-11-15 13:19:59', 'Dispute reviewed and approved by lessor. Strike cleared.', 'approved', '2026-11-15 13:19:59', NULL),
(14, 2, 23, 'Front Parking Allocation', 2, 1, '2026-11-15 12:42:40', NULL, NULL, 0.00, NULL, 1, 'front_parking_allocation', 'LC-0023-v1 · Clause 8', 'Front parking slots are shared on a first-come, first-served basis strictly for active customers and short-term loading/unloading. Overnight parking, vehicle repairs, or blocking the corner driveway and sidewalk access are not allowed.', '', 0, 'sino hmbal?', '2026-11-15 12:43:04', 1, '2026-11-15 13:19:57', 'Dispute reviewed and approved by lessor. Strike cleared.', 'approved', '2026-11-15 13:19:57', NULL),
(15, 2, 23, 'Maintenance Responsibility', 1, 1, '2026-11-15 13:35:38', NULL, NULL, 0.00, '2026-11-16 03:30:42', 0, 'maintenance_responsibility', 'LC-0023-v1 · Clause 4', 'Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.', 'Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)', 0, 'sino nag hmbal?', '2026-11-15 13:36:06', 0, NULL, NULL, 'rejected', '2026-11-15 13:36:43', 'Dispute explanation reviewed and rejected by lessor. Violation upheld.'),
(16, 46, 25, 'Maintenance Responsibility', 1, 1, '2026-11-18 17:04:44', NULL, NULL, 0.00, '2026-11-18 17:10:30', 0, 'maintenance_responsibility', 'LC-0025-v1 · Clause 4', 'Structural and major-system repairs are the lessor\'s responsibility. Interior fixtures, fittings, and day-to-day upkeep are the tenant\'s responsibility.', 'Civil Code Art. 1654(2) (lessor makes necessary repairs); Arts. 1657(2) & 1663 (lessee\'s diligent use; duty to report needed repairs)', 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(17, 2, 9, 'Non-payment of Rent', 2, 1, '2026-11-19 13:37:54', NULL, NULL, 0.00, '2026-11-19 13:38:03', 0, 'rent', 'LC-0009-v3 · Term & Rent', 'Monthly rent of PHP 3,000.00, due on or before day 30 of each month.', 'Civil Code Art. 1657(1) (lessee must pay the rent as stipulated); Art. 1673 (non-payment is a ground for judicial ejectment)', 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(18, 2, 9, 'Bawal Inadik', 3, 0, '2026-11-19 13:38:58', NULL, NULL, 1000.00, NULL, 0, 'custom_262d0661', 'LC-0009-v3 · Clause 9', 'nugay inadik di ha', 'Civil Code Art. 1306 (stipulation of the parties)', 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL),
(19, 34, 26, 'No Subleasing', 1, 1, '2026-11-20 13:02:19', NULL, NULL, 0.00, NULL, 1, 'no_sublease', 'LC-0026-v2 · Clause 5', 'The tenant will not sublease, assign, or transfer the lease to a third party without the lessor\'s prior written consent.', 'Civil Code Art. 1649 (assignment needs lessor\'s consent); Art. 1650 (subleasing is allowed unless expressly prohibited, hence this clause)', 0, 'Misunderstanding wrongful issue', '2026-11-20 13:03:50', 1, '2026-11-20 13:04:12', 'Dispute reviewed and approved by lessor. Strike cleared.', 'approved', '2026-11-20 13:04:12', NULL),
(20, 34, 26, 'Use of Premises', 1, 1, '2026-11-20 13:05:43', NULL, NULL, 0.00, NULL, 1, 'use_of_premises', 'LC-0026-v2 · Clause 3', 'The leased premises will be used solely for the business purpose stated in the tenant\'s application, and not for any illegal or unauthorized activity.', 'Civil Code Art. 1657(2) (use for the purpose stipulated); Art. 1673 (judicial ejectment for use not stipulated)', 0, 'It was not me', '2026-11-20 13:06:10', 1, '2026-11-20 13:35:44', 'Dispute reviewed and approved by lessor. Strike cleared.', 'approved', '2026-11-20 13:35:44', NULL),
(21, 34, 26, 'Non-payment of Rent', 1, 0, '2026-11-20 13:35:30', NULL, NULL, 0.00, NULL, 0, 'rent', 'LC-0026-v2 · Term & Rent', 'Monthly rent of PHP 250,000.00, due on or before day 30 of each month.', 'Civil Code Art. 1657(1) (lessee must pay the rent as stipulated); Art. 1673 (non-payment is a ground for judicial ejectment)', 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `applications`
--
ALTER TABLE `applications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `property_id` (`property_id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `fk_applications_lessee` (`lessee_id`);

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `actor_id` (`actor_id`);

--
-- Indexes for table `contract_templates`
--
ALTER TABLE `contract_templates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_lessor` (`lessor_id`);

--
-- Indexes for table `contract_template_properties`
--
ALTER TABLE `contract_template_properties`
  ADD PRIMARY KEY (`property_id`),
  ADD KEY `idx_template` (`template_id`),
  ADD KEY `idx_lessor` (`lessor_id`);

--
-- Indexes for table `deposits`
--
ALTER TABLE `deposits`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `tenant_id` (`tenant_id`);

--
-- Indexes for table `disputes`
--
ALTER TABLE `disputes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tenant_id` (`tenant_id`),
  ADD KEY `lessor_id` (`lessor_id`);

--
-- Indexes for table `installment_requests`
--
ALTER TABLE `installment_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `tenant_id` (`tenant_id`);

--
-- Indexes for table `lease_checklist_acknowledgments`
--
ALTER TABLE `lease_checklist_acknowledgments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_user_item` (`user_id`,`item_key`);

--
-- Indexes for table `lease_contracts`
--
ALTER TABLE `lease_contracts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_tenant` (`tenant_id`),
  ADD KEY `idx_lessor` (`lessor_id`);

--
-- Indexes for table `lease_contract_history`
--
ALTER TABLE `lease_contract_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_contract` (`contract_id`),
  ADD KEY `idx_tenant` (`tenant_id`);

--
-- Indexes for table `lessor_profiles`
--
ALTER TABLE `lessor_profiles`
  ADD PRIMARY KEY (`user_id`),
  ADD KEY `verified_by` (`verified_by`);

--
-- Indexes for table `maintenance_tickets`
--
ALTER TABLE `maintenance_tickets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `tenant_id` (`tenant_id`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `thread_id` (`thread_id`);

--
-- Indexes for table `message_threads`
--
ALTER TABLE `message_threads`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `tenant_id` (`tenant_id`);

--
-- Indexes for table `notice_types`
--
ALTER TABLE `notice_types`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_name` (`name`);

--
-- Indexes for table `notifications_log`
--
ALTER TABLE `notifications_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sender_id` (`sender_id`);

--
-- Indexes for table `notification_recipients`
--
ALTER TABLE `notification_recipients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notification_id` (`notification_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `password_resets`
--
ALTER TABLE `password_resets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_token` (`token_hash`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_expires` (`expires_at`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tenant_id` (`tenant_id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `logged_by` (`logged_by`);

--
-- Indexes for table `phone_verifications`
--
ALTER TABLE `phone_verifications`
  ADD PRIMARY KEY (`phone`);

--
-- Indexes for table `platform_settings`
--
ALTER TABLE `platform_settings`
  ADD PRIMARY KEY (`setting_key`);

--
-- Indexes for table `properties`
--
ALTER TABLE `properties`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`);

--
-- Indexes for table `property_photos`
--
ALTER TABLE `property_photos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `property_id` (`property_id`);

--
-- Indexes for table `rate_limits`
--
ALTER TABLE `rate_limits`
  ADD PRIMARY KEY (`rl_key`);

--
-- Indexes for table `saved_properties`
--
ALTER TABLE `saved_properties`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_user_property` (`user_id`,`property_id`),
  ADD KEY `idx_property` (`property_id`);

--
-- Indexes for table `sms_reminder_logs`
--
ALTER TABLE `sms_reminder_logs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_reminder` (`tenant_id`,`billing_month`,`reminder_type`),
  ADD KEY `idx_tenant_month` (`tenant_id`,`billing_month`);

--
-- Indexes for table `tenants`
--
ALTER TABLE `tenants`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `property_id` (`property_id`),
  ADD KEY `application_id` (`application_id`),
  ADD KEY `fk_tenants_lessee` (`lessee_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `api_token` (`api_token`);

--
-- Indexes for table `violations`
--
ALTER TABLE `violations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lessor_id` (`lessor_id`),
  ADD KEY `tenant_id` (`tenant_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `applications`
--
ALTER TABLE `applications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=830;

--
-- AUTO_INCREMENT for table `contract_templates`
--
ALTER TABLE `contract_templates`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `deposits`
--
ALTER TABLE `deposits`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `disputes`
--
ALTER TABLE `disputes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `installment_requests`
--
ALTER TABLE `installment_requests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `lease_checklist_acknowledgments`
--
ALTER TABLE `lease_checklist_acknowledgments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `lease_contracts`
--
ALTER TABLE `lease_contracts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `lease_contract_history`
--
ALTER TABLE `lease_contract_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `maintenance_tickets`
--
ALTER TABLE `maintenance_tickets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=187;

--
-- AUTO_INCREMENT for table `message_threads`
--
ALTER TABLE `message_threads`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT for table `notice_types`
--
ALTER TABLE `notice_types`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `notifications_log`
--
ALTER TABLE `notifications_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `notification_recipients`
--
ALTER TABLE `notification_recipients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- AUTO_INCREMENT for table `password_resets`
--
ALTER TABLE `password_resets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `properties`
--
ALTER TABLE `properties`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT for table `property_photos`
--
ALTER TABLE `property_photos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `saved_properties`
--
ALTER TABLE `saved_properties`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sms_reminder_logs`
--
ALTER TABLE `sms_reminder_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `tenants`
--
ALTER TABLE `tenants`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT for table `violations`
--
ALTER TABLE `violations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `applications`
--
ALTER TABLE `applications`
  ADD CONSTRAINT `applications_ibfk_1` FOREIGN KEY (`property_id`) REFERENCES `properties` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `applications_ibfk_2` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_applications_lessee` FOREIGN KEY (`lessee_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `audit_logs_ibfk_1` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `deposits`
--
ALTER TABLE `deposits`
  ADD CONSTRAINT `deposits_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `deposits_ibfk_2` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `disputes`
--
ALTER TABLE `disputes`
  ADD CONSTRAINT `disputes_ibfk_1` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `disputes_ibfk_2` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `installment_requests`
--
ALTER TABLE `installment_requests`
  ADD CONSTRAINT `installment_requests_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `installment_requests_ibfk_2` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lease_checklist_acknowledgments`
--
ALTER TABLE `lease_checklist_acknowledgments`
  ADD CONSTRAINT `lease_checklist_acknowledgments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lessor_profiles`
--
ALTER TABLE `lessor_profiles`
  ADD CONSTRAINT `lessor_profiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lessor_profiles_ibfk_2` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `maintenance_tickets`
--
ALTER TABLE `maintenance_tickets`
  ADD CONSTRAINT `maintenance_tickets_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `maintenance_tickets_ibfk_2` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`thread_id`) REFERENCES `message_threads` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `message_threads`
--
ALTER TABLE `message_threads`
  ADD CONSTRAINT `message_threads_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `message_threads_ibfk_2` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notifications_log`
--
ALTER TABLE `notifications_log`
  ADD CONSTRAINT `notifications_log_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notification_recipients`
--
ALTER TABLE `notification_recipients`
  ADD CONSTRAINT `notification_recipients_ibfk_1` FOREIGN KEY (`notification_id`) REFERENCES `notifications_log` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `notification_recipients_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_3` FOREIGN KEY (`logged_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `properties`
--
ALTER TABLE `properties`
  ADD CONSTRAINT `properties_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `property_photos`
--
ALTER TABLE `property_photos`
  ADD CONSTRAINT `property_photos_ibfk_1` FOREIGN KEY (`property_id`) REFERENCES `properties` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `tenants`
--
ALTER TABLE `tenants`
  ADD CONSTRAINT `fk_tenants_lessee` FOREIGN KEY (`lessee_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `tenants_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `tenants_ibfk_2` FOREIGN KEY (`property_id`) REFERENCES `properties` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `tenants_ibfk_3` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `violations`
--
ALTER TABLE `violations`
  ADD CONSTRAINT `violations_ibfk_1` FOREIGN KEY (`lessor_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `violations_ibfk_2` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
