-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 18, 2025 at 05:02 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `gym_membership`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `auto_update_subscription_statuses` ()   BEGIN
    DECLARE today_date DATE;
    
    -- Set timezone to Philippines (Asia/Manila) - UTC+8
    SET time_zone = '+08:00';
    SET today_date = CURDATE();
    
    -- Update all subscriptions that are not 'pending' or 'cancelled'
    -- This procedure matches the application's checkExpiredSubscriptions() logic
    UPDATE user_subscriptions
    SET status = CASE
        -- Priority 1: End date has passed
        WHEN end_date < today_date THEN 'expired'
        -- Priority 2: Start date is in the future (keep as pending)
        WHEN start_date > today_date THEN 'pending'
        -- Priority 3: Subscription period exceeds 30 days
        WHEN DATEDIFF(end_date, start_date) > 30 THEN 'expired'
        -- Priority 4: Preserve pending status
        WHEN status = 'pending' THEN 'pending'
        -- Priority 5: Preserve cancelled status
        WHEN status = 'cancelled' THEN 'cancelled'
        -- Priority 6: Otherwise, subscription is active
        ELSE 'active'
    END,
    updated_at = NOW()
    WHERE status NOT IN ('pending', 'cancelled')
       OR (
           -- Also update if status doesn't match what it should be
           (status = 'pending' AND start_date <= today_date AND end_date >= today_date AND DATEDIFF(end_date, start_date) <= 30) OR
           (status = 'expired' AND end_date >= today_date AND DATEDIFF(end_date, start_date) <= 30 AND start_date <= today_date) OR
           (status = 'active' AND (end_date < today_date OR DATEDIFF(end_date, start_date) > 30 OR start_date > today_date))
       );
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `coaches`
--

CREATE TABLE `coaches` (
  `id` int(11) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `specialization` varchar(100) NOT NULL,
  `distinction` text NOT NULL,
  `bio` text DEFAULT NULL,
  `experience_years` int(11) DEFAULT 0,
  `certifications` text DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `coaches`
--

INSERT INTO `coaches` (`id`, `first_name`, `last_name`, `email`, `phone`, `specialization`, `distinction`, `bio`, `experience_years`, `certifications`, `photo`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Michael', 'Johnson', 'michael.johnson@gym.com', '+63 912 345 6789', 'Strength Training', 'Olympic Weightlifting Specialist', 'Certified strength and conditioning coach with 10+ years of experience. Specializes in Olympic weightlifting, powerlifting, and functional strength training. Has trained multiple national-level athletes.', 10, 'NSCA-CSCS, USA Weightlifting Level 2', NULL, 'active', '2025-12-14 12:32:31', '2025-12-14 12:32:31'),
(2, 'Sarah', 'Martinez', 'sarah.martinez@gym.com', '+63 912 345 6790', 'Bodybuilding', 'IFBB Pro Bodybuilder', 'Professional bodybuilder and nutrition expert. Specializes in physique transformation, contest preparation, and advanced training techniques. Multiple competition wins.', 8, 'IFBB Pro, NASM-CPT, Nutrition Specialist', NULL, 'active', '2025-12-14 12:32:31', '2025-12-14 12:32:31'),
(3, 'David', 'Chen', 'david.chen@gym.com', '+63 912 345 6791', 'Cardio &amp; Endurance', 'Marathon &amp; Triathlon Coach', 'Endurance training specialist with expertise in marathon, triathlon, and ultra-distance events. Helps athletes achieve peak cardiovascular performance.', 12, 'USAT Level 2, RRCA Certified, ACSM-CEP', '6943cbfb32ef5_1766050811.jpg', 'active', '2025-12-14 12:32:31', '2025-12-18 09:40:11'),
(4, 'Emily', 'Rodriguez', 'emily.rodriguez@gym.com', '+63 912 345 6792', 'Functional Fitness', 'CrossFit Level 3 Trainer', 'Functional movement and CrossFit specialist. Focuses on improving daily life movements, injury prevention, and athletic performance through functional training.', 7, 'CrossFit Level 3, FMS Certified, Mobility Specialist', NULL, 'active', '2025-12-14 12:32:31', '2025-12-14 12:32:31'),
(5, 'James', 'Anderson', 'james.anderson@gym.com', '+63 912 345 6793', 'Rehabilitation', 'Physical Therapy &amp; Injury Recovery', 'Expert in post-injury rehabilitation and corrective exercise. Specializes in helping clients recover from injuries and prevent future problems.', 15, 'DPT, CSCS, Corrective Exercise Specialist', '693ec84fd125e_1765722191.jpg', 'active', '2025-12-14 12:32:31', '2025-12-14 14:31:31'),
(6, 'Lisa', 'Thompson', 'lisa.thompson@gym.com', '+63 912 345 6794', 'Yoga & Flexibility', 'Yoga Master & Flexibility Expert', 'Yoga instructor and flexibility specialist. Combines traditional yoga practices with modern flexibility training for improved mobility and stress relief.', 9, 'RYT-500, Flexibility & Mobility Specialist', NULL, 'active', '2025-12-14 12:32:31', '2025-12-14 12:32:31'),
(7, 'Robert', 'Williams', 'robert.williams@gym.com', '+63 912 345 6795', 'Nutrition', 'Sports Nutritionist & Meal Planning', 'Registered dietitian specializing in sports nutrition and meal planning. Creates personalized nutrition plans to support fitness goals and optimal performance.', 11, 'RD, CSSD, Sports Nutrition Specialist', NULL, 'active', '2025-12-14 12:32:31', '2025-12-14 12:32:31'),
(8, 'Jennifer', 'Garcia', 'jennifer.garcia@gym.com', '+63 912 345 6796', 'Women\'s Fitness', 'Women\'s Health & Postnatal Specialist', 'Specializes in women\'s fitness, prenatal and postnatal training, and hormonal health. Empowers women to achieve their fitness goals safely and effectively.', 6, 'Pre/Postnatal Certified, Women\'s Health Specialist', NULL, 'active', '2025-12-14 12:32:31', '2025-12-14 12:32:31'),
(9, 'Gahi', 'Ulo', 'gahi.ulo@gmail.com', '095612415', 'Weightlifting', 'Senior Coach', '', 21, 'fdsfsdf, fsdfsf', '693ecb4898546_1765722952.jpg', 'active', '2025-12-14 12:33:11', '2025-12-14 14:35:52');

-- --------------------------------------------------------

--
-- Table structure for table `coach_bookings`
--

CREATE TABLE `coach_bookings` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `coach_id` int(11) NOT NULL,
  `booking_date` date NOT NULL,
  `time_slot` varchar(50) NOT NULL,
  `status` enum('pending','confirmed','cancelled','completed','declined') DEFAULT 'pending',
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `contact_messages`
--

CREATE TABLE `contact_messages` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `subject` varchar(200) DEFAULT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `machines`
--

CREATE TABLE `machines` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `status` enum('active','maintenance','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `machines`
--

INSERT INTO `machines` (`id`, `name`, `description`, `photo`, `status`, `created_at`, `updated_at`) VALUES
(2, 'Treadmill X1', 'High-end cardio treadmill with incline', '6943696fd995d_1766025583.jpg', 'active', '2025-12-14 14:09:25', '2025-12-18 02:39:43'),
(3, 'Smith Machine', 'Guided barbell system for squats and presses', '6943695a23cc6_1766025562.jpg', 'active', '2025-12-14 14:09:25', '2025-12-18 02:39:22'),
(4, 'Cable Crossover', 'Multi-functional cable machine', '694365cfe685c_1766024655.jpg', 'active', '2025-12-14 14:09:25', '2025-12-18 02:24:15'),
(5, 'Leg Press 3000', 'Heavy duty leg press machine', '694366b406e65_1766024884.jpg', 'active', '2025-12-14 14:09:25', '2025-12-18 02:40:51'),
(6, 'Dumbbell Rack', 'Set of dumbbells from 5lbs to 100lbs', '69436655dc553_1766024789.jpg', 'active', '2025-12-14 14:09:25', '2025-12-18 02:26:29'),
(7, 'Rowing Machine', 'Concept2 rower for full body cardio', '6943692867474_1766025512.jpg', 'active', '2025-12-14 14:09:25', '2025-12-18 02:38:32');

-- --------------------------------------------------------

--
-- Table structure for table `machine_usage`
--

CREATE TABLE `machine_usage` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `machine_id` int(11) NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime DEFAULT NULL,
  `duration_minutes` int(11) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` int(11) NOT NULL,
  `subscription_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `payment_status` enum('pending','completed','failed','refunded') DEFAULT 'pending',
  `transaction_id` varchar(100) DEFAULT NULL,
  `payment_date` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subscription_plans`
--

CREATE TABLE `subscription_plans` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `duration_days` int(11) NOT NULL,
  `features` text DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subscription_plans`
--

INSERT INTO `subscription_plans` (`id`, `name`, `description`, `price`, `duration_days`, `features`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Basic Plan', 'Basic gym access', 599.00, 30, 'Gym access, Basic equipment', 'active', '2025-10-28 03:38:17', '2025-10-28 08:32:03'),
(2, 'Premium Plan', 'Premium gym access with classes', 999.00, 30, 'Gym access, All equipment, Group classes', 'active', '2025-10-28 03:38:17', '2025-10-28 08:32:03'),
(3, 'VIP Plan', 'VIP access with personal trainer', 1999.00, 30, 'Gym access, All equipment, Personal trainer, Nutrition consultation', 'active', '2025-10-28 03:38:17', '2025-10-28 08:32:03');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `profile_photo` varchar(255) DEFAULT NULL,
  `role` enum('admin','staff','user') DEFAULT 'user',
  `status` enum('active','inactive','suspended') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`, `first_name`, `last_name`, `phone`, `address`, `profile_photo`, `role`, `status`, `created_at`, `updated_at`) VALUES
(1, 'admin', 'admin@gym.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Mr', 'Pogi', '', '', '693d495d3f8d7_1765624157.png', 'admin', 'active', '2025-10-28 03:38:17', '2025-12-13 11:09:17'),
(7, 'jd123', 'jd@gmail.com', '$2y$10$/GEOKkAETmcFeeJiw.Zr3uYZbtHLYOdHapkZaJUYg6wgoaSRxUzGW', 'Jaydee', 'Ballaho', '', '', NULL, 'user', 'active', '2025-10-28 09:47:52', '2025-10-28 09:47:52'),
(8, 'josh.g', 'josh.g@gmail.com', '$2y$10$TXa.R8oIj61kwhbZ0l78..eZ4sL3ce7QIFPqYNDxpiP3SZmAbhEy.', 'Joshua', 'Garcia', '', '', '693d737cda30a_1765634940.jpg', 'staff', 'active', '2025-12-13 11:12:33', '2025-12-13 14:09:00'),
(9, 'kbrown', 'kb21@gmail.com', '$2y$10$cgGdzpF758FibBhSbczsDeWFq4ax48Ao/m4NrixN.LYKHKnPgXy/2', 'kris', 'brown', '', '', NULL, 'user', 'active', '2025-12-13 11:57:21', '2025-12-14 12:44:47'),
(10, 'yg12', 'yg123@gmail.com', '$2y$10$QI7zshLC0KZdQOcME6l7bOKjEP2tm4WZ6pZnJXFH3kVFtkru.ytHq', 'young', 'stunna', '', '', NULL, 'user', 'active', '2025-12-13 14:10:11', '2025-12-14 14:16:02');

-- --------------------------------------------------------

--
-- Table structure for table `user_attendance`
--

CREATE TABLE `user_attendance` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `workout_plan_id` int(11) NOT NULL,
  `attendance_date` date NOT NULL,
  `check_in_time` time DEFAULT NULL,
  `check_out_time` time DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `marked_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user_attendance`
--

INSERT INTO `user_attendance` (`id`, `user_id`, `workout_plan_id`, `attendance_date`, `check_in_time`, `check_out_time`, `notes`, `marked_by`, `created_at`, `updated_at`) VALUES
(2, 7, 1, '2025-10-28', '10:52:11', '10:53:09', '', 1, '2025-10-28 09:52:11', '2025-10-28 09:53:09'),
(3, 7, 2, '2025-10-28', '10:53:23', '10:53:43', '', 7, '2025-10-28 09:53:23', '2025-10-28 09:53:43'),
(4, 7, 1, '2025-11-03', '13:14:37', '13:14:57', '', 7, '2025-11-03 05:14:37', '2025-11-03 05:14:57'),
(5, 10, 2, '2025-12-13', '22:15:07', '22:15:12', '', 10, '2025-12-13 14:15:07', '2025-12-13 14:15:12'),
(6, 9, 1, '2025-12-13', '22:22:10', '22:22:49', '', 1, '2025-12-13 14:22:10', '2025-12-13 14:22:49'),
(7, 10, 1, '2025-12-14', '20:19:25', '20:19:36', '', 10, '2025-12-14 12:19:25', '2025-12-14 12:19:36'),
(8, 10, 2, '2025-12-14', '20:50:20', NULL, '', 1, '2025-12-14 12:50:20', '2025-12-14 12:50:20'),
(9, 7, 2, '2025-12-14', '20:50:20', '22:17:08', '', 1, '2025-12-14 12:50:20', '2025-12-14 14:17:08'),
(10, 9, 3, '2025-12-14', '22:40:54', NULL, '', 8, '2025-12-14 14:40:54', '2025-12-14 14:40:54');

-- --------------------------------------------------------

--
-- Table structure for table `user_details`
--

CREATE TABLE `user_details` (
  `ID` int(20) NOT NULL,
  `firstName` varchar(50) NOT NULL,
  `lastName` varchar(50) NOT NULL,
  `email` varchar(50) NOT NULL,
  `password` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_progress`
--

CREATE TABLE `user_progress` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `weight` decimal(5,2) NOT NULL COMMENT 'Weight in kg',
  `body_fat_percent` decimal(5,2) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `recorded_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_subscriptions`
--

CREATE TABLE `user_subscriptions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `plan_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `status` enum('pending','active','expired','cancelled') DEFAULT 'pending',
  `status_updated_at` datetime DEFAULT NULL,
  `payment_status` enum('pending','paid','failed') DEFAULT 'pending',
  `approved_by` int(11) DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user_subscriptions`
--

INSERT INTO `user_subscriptions` (`id`, `user_id`, `plan_id`, `start_date`, `end_date`, `status`, `status_updated_at`, `payment_status`, `approved_by`, `approved_at`, `created_at`, `updated_at`) VALUES
(5, 7, 3, '2025-10-28', '2026-10-27', 'expired', NULL, 'paid', 1, '2025-10-28 09:50:56', '2025-10-28 09:48:38', '2025-11-03 02:53:41'),
(7, 7, 3, '2025-11-03', '2025-11-02', 'expired', NULL, 'paid', 1, '2025-11-03 05:12:33', '2025-11-03 05:12:21', '2025-11-03 05:13:29'),
(8, 7, 2, '2025-12-13', '2026-01-12', 'active', NULL, 'paid', NULL, NULL, '2025-12-13 11:46:59', '2025-12-13 12:08:37'),
(9, 9, 1, '2025-12-13', '2026-01-12', 'active', NULL, 'paid', 1, '2025-12-13 11:58:02', '2025-12-13 11:57:53', '2025-12-14 12:44:47'),
(10, 10, 3, '2025-12-13', '2026-01-12', 'active', NULL, 'paid', 1, '2025-12-13 14:10:48', '2025-12-13 14:10:39', '2025-12-14 14:16:02');

--
-- Triggers `user_subscriptions`
--
DELIMITER $$
CREATE TRIGGER `update_subscription_status_on_date_change` BEFORE UPDATE ON `user_subscriptions` FOR EACH ROW BEGIN
    DECLARE days_diff INT;
    DECLARE today_date DATE;
    DECLARE other_active_count INT;
    
    -- Set timezone to Philippines (Asia/Manila)
    SET time_zone = '+08:00';
    SET today_date = CURDATE();
    
    -- Always respect 'cancelled' status - never auto-update it
    IF NEW.status = 'cancelled' THEN
        SET NEW.status = 'cancelled';
    -- If dates have changed, recalculate status (unless explicitly cancelled)
    ELSEIF (NEW.start_date != OLD.start_date OR NEW.end_date != OLD.end_date) THEN
        -- Calculate days difference
        SET days_diff = DATEDIFF(NEW.end_date, NEW.start_date);
        
        -- Update status based on dates (priority order matters)
        -- Rule 1: If end_date has passed, mark as expired
        IF NEW.end_date < today_date THEN
            SET NEW.status = 'expired';
        -- Rule 2: If subscription period exceeds 30 days, mark as expired
        ELSEIF days_diff > 30 THEN
            SET NEW.status = 'expired';
        -- Rule 3: If start_date is in the future, set to pending (hasn't started yet)
        ELSEIF NEW.start_date > today_date THEN
            SET NEW.status = 'pending';
        -- Rule 4: Otherwise, subscription is active
        ELSE
            SET NEW.status = 'active';
        END IF;
    -- If status was explicitly changed but dates didn't change, validate the status
    ELSEIF NEW.status != OLD.status AND NEW.status != 'cancelled' AND NEW.status != 'pending' THEN
        -- Recalculate to ensure status matches dates
        SET days_diff = DATEDIFF(NEW.end_date, NEW.start_date);
        
        IF NEW.end_date < today_date THEN
            SET NEW.status = 'expired';
        ELSEIF days_diff > 30 THEN
            SET NEW.status = 'expired';
        ELSEIF NEW.start_date > today_date THEN
            SET NEW.status = 'pending';
        ELSE
            SET NEW.status = 'active';
        END IF;
    -- If nothing changed but status is not pending/cancelled, re-validate (handles time-based expiration)
    ELSEIF NEW.status NOT IN ('pending', 'cancelled') THEN
        SET days_diff = DATEDIFF(NEW.end_date, NEW.start_date);
        
        IF NEW.end_date < today_date THEN
            SET NEW.status = 'expired';
        ELSEIF days_diff > 30 THEN
            SET NEW.status = 'expired';
        ELSEIF NEW.start_date > today_date THEN
            SET NEW.status = 'pending';
        ELSE
            SET NEW.status = 'active';
        END IF;
    END IF;

    -- Sync user status logic
    IF NEW.status = 'active' THEN
        UPDATE users SET status = 'active' WHERE id = NEW.user_id;
    ELSE
        -- If subscription is NOT active (expired, cancelled, pending), check if user has ANY other active subscription
        SELECT COUNT(*) INTO other_active_count 
        FROM user_subscriptions 
        WHERE user_id = NEW.user_id 
        AND status = 'active' 
        AND id != NEW.id;
        
        IF other_active_count = 0 THEN
            UPDATE users SET status = 'inactive' WHERE id = NEW.user_id;
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_subscription_status_on_insert` BEFORE INSERT ON `user_subscriptions` FOR EACH ROW BEGIN
    DECLARE days_diff INT;
    DECLARE today_date DATE;
    DECLARE active_subs_count INT;
    
    -- Set timezone to Philippines (Asia/Manila)
    SET time_zone = '+08:00';
    SET today_date = CURDATE();
    
    -- If status is NULL or empty, default to 'pending' first
    IF NEW.status IS NULL OR NEW.status = '' THEN
        SET NEW.status = 'pending';
    END IF;
    
    -- Only auto-update status if it's not explicitly set to 'pending' or 'cancelled'
    IF NEW.status NOT IN ('pending', 'cancelled') THEN
        -- Calculate days difference
        SET days_diff = DATEDIFF(NEW.end_date, NEW.start_date);
        
        -- Update status based on dates (priority order matters)
        -- Rule 1: If end_date has passed, mark as expired
        IF NEW.end_date < today_date THEN
            SET NEW.status = 'expired';
        -- Rule 2: If subscription period exceeds 30 days, mark as expired
        ELSEIF days_diff > 30 THEN
            SET NEW.status = 'expired';
        -- Rule 3: If start_date is in the future, keep as pending (hasn't started yet)
        ELSEIF NEW.start_date > today_date THEN
            SET NEW.status = 'pending';
        -- Rule 4: Otherwise, subscription is active
        ELSE
            SET NEW.status = 'active';
        END IF;
    -- If status is 'pending' but start_date is in the past, evaluate if it should be active
    ELSEIF NEW.status = 'pending' AND NEW.start_date <= today_date THEN
        SET days_diff = DATEDIFF(NEW.end_date, NEW.start_date);
        IF NEW.end_date < today_date THEN
            SET NEW.status = 'expired';
        ELSEIF days_diff > 30 THEN
            SET NEW.status = 'expired';
        ELSE
            SET NEW.status = 'active';
        END IF;
    END IF;

    -- Sync user status based on subscription status
    IF NEW.status = 'active' THEN
        UPDATE users SET status = 'active' WHERE id = NEW.user_id;
    END IF;
    -- Note: For INSERT, we don't set to inactive because the user might have other active subscriptions
    -- and check active_subs_count here for "other" subs is complex locally, but let's trust default user status?
    -- Actually, if a user has NO active subscriptions, they should be inactive.
    -- But NEW record is not in DB yet.
    -- So we check existing records.
    -- IF (SELECT COUNT(*) FROM user_subscriptions WHERE user_id = NEW.user_id AND status = 'active') = 0 AND NEW.status != 'active' THEN
    --    UPDATE users SET status = 'inactive' WHERE id = NEW.user_id;
    -- END IF;
    -- But safer to only upgrade to active on insert.
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `workout_plans`
--

CREATE TABLE `workout_plans` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `exercises` text NOT NULL,
  `duration_minutes` int(11) DEFAULT NULL,
  `difficulty_level` enum('beginner','intermediate','advanced') DEFAULT 'beginner',
  `created_by` int(11) NOT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `workout_plans`
--

INSERT INTO `workout_plans` (`id`, `name`, `description`, `exercises`, `duration_minutes`, `difficulty_level`, `created_by`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Morning Cardio', 'High-intensity cardio workout', 'Running, Jumping jacks, Burpees, Mountain climbers', 45, 'intermediate', 1, 'active', '2025-10-28 03:38:17', '2025-10-28 03:38:17'),
(2, 'Strength Training', 'Full body strength workout', 'Squats, Push-ups, Deadlifts, Bench press', 60, 'advanced', 1, 'active', '2025-10-28 03:38:17', '2025-10-28 03:38:17'),
(3, 'Beginner Workout', 'Easy workout for beginners', 'Walking, Light stretching, Basic movements', 30, 'beginner', 1, 'active', '2025-10-28 03:38:17', '2025-10-28 03:38:17');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `coaches`
--
ALTER TABLE `coaches`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `coach_bookings`
--
ALTER TABLE `coach_bookings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_booking` (`coach_id`,`booking_date`,`time_slot`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `contact_messages`
--
ALTER TABLE `contact_messages`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `machines`
--
ALTER TABLE `machines`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `machine_usage`
--
ALTER TABLE `machine_usage`
  ADD PRIMARY KEY (`id`),
  ADD KEY `machine_id` (`machine_id`),
  ADD KEY `idx_user_day` (`user_id`,`start_time`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `subscription_id` (`subscription_id`);

--
-- Indexes for table `subscription_plans`
--
ALTER TABLE `subscription_plans`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `user_attendance`
--
ALTER TABLE `user_attendance`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_attendance` (`user_id`,`workout_plan_id`,`attendance_date`),
  ADD KEY `workout_plan_id` (`workout_plan_id`),
  ADD KEY `marked_by` (`marked_by`);

--
-- Indexes for table `user_details`
--
ALTER TABLE `user_details`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `user_progress`
--
ALTER TABLE `user_progress`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_date` (`user_id`,`recorded_date`);

--
-- Indexes for table `user_subscriptions`
--
ALTER TABLE `user_subscriptions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `plan_id` (`plan_id`),
  ADD KEY `approved_by` (`approved_by`);

--
-- Indexes for table `workout_plans`
--
ALTER TABLE `workout_plans`
  ADD PRIMARY KEY (`id`),
  ADD KEY `created_by` (`created_by`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `coaches`
--
ALTER TABLE `coaches`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `coach_bookings`
--
ALTER TABLE `coach_bookings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `contact_messages`
--
ALTER TABLE `contact_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `machines`
--
ALTER TABLE `machines`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `machine_usage`
--
ALTER TABLE `machine_usage`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `subscription_plans`
--
ALTER TABLE `subscription_plans`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `user_attendance`
--
ALTER TABLE `user_attendance`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `user_details`
--
ALTER TABLE `user_details`
  MODIFY `ID` int(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `user_progress`
--
ALTER TABLE `user_progress`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `user_subscriptions`
--
ALTER TABLE `user_subscriptions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `workout_plans`
--
ALTER TABLE `workout_plans`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `coach_bookings`
--
ALTER TABLE `coach_bookings`
  ADD CONSTRAINT `coach_bookings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `coach_bookings_ibfk_2` FOREIGN KEY (`coach_id`) REFERENCES `coaches` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `machine_usage`
--
ALTER TABLE `machine_usage`
  ADD CONSTRAINT `machine_usage_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `machine_usage_ibfk_2` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`subscription_id`) REFERENCES `user_subscriptions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_attendance`
--
ALTER TABLE `user_attendance`
  ADD CONSTRAINT `user_attendance_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_attendance_ibfk_2` FOREIGN KEY (`workout_plan_id`) REFERENCES `workout_plans` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_attendance_ibfk_3` FOREIGN KEY (`marked_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_progress`
--
ALTER TABLE `user_progress`
  ADD CONSTRAINT `user_progress_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_subscriptions`
--
ALTER TABLE `user_subscriptions`
  ADD CONSTRAINT `user_subscriptions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_subscriptions_ibfk_2` FOREIGN KEY (`plan_id`) REFERENCES `subscription_plans` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_subscriptions_ibfk_3` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `workout_plans`
--
ALTER TABLE `workout_plans`
  ADD CONSTRAINT `workout_plans_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
