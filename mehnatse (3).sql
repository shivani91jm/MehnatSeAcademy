-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 16, 2026 at 06:31 PM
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
-- Database: `mehnatse`
--

-- --------------------------------------------------------

--
-- Table structure for table `blogs`
--

CREATE TABLE `blogs` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `meta_title` varchar(255) DEFAULT NULL,
  `meta_keywords` text DEFAULT NULL,
  `meta_description` text DEFAULT NULL,
  `canonical_url` varchar(255) DEFAULT NULL,
  `meta_robots` varchar(50) DEFAULT 'index, follow',
  `author` varchar(100) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `banner_image` varchar(255) DEFAULT NULL,
  `badge` varchar(50) DEFAULT NULL,
  `short_description` text DEFAULT NULL,
  `full_description` longtext DEFAULT NULL,
  `published_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `blogs`
--

INSERT INTO `blogs` (`id`, `title`, `meta_title`, `meta_keywords`, `meta_description`, `canonical_url`, `meta_robots`, `author`, `image`, `banner_image`, `badge`, `short_description`, `full_description`, `published_date`, `created_at`) VALUES
(35, 'fgreh', 'gfdhdh', 'fgds', 'dffsgh', 'dfgdshg', 'index, follow', 'egerghtrh', 'uploads/1778997347_Screenshot (1).png', 'uploads/1778997347_Screenshot (1).png', 'Education', 'errrrrrrrrrrrrrrrrrrrr', '<p>errrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr</p>', '2026-02-12', '2026-05-17 05:55:47'),
(36, 'ggggggggggggggggg', 'cvvvva', 'sfffffffffffffd', 'sfddddddddddddddddddd', 'dfsssssssssssssssssg', 'index, follow', 'gdddddddddf', 'uploads/1779006815_Screenshot (1).png', 'uploads/1779006815_Screenshot (1).png', 'gggggggggggggg', 'ggggggggggggggggggggggggggggggggg', '<p>gztttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttttt</p>', '2025-02-13', '2026-05-17 08:33:35'),
(37, 'fdhds', 'gfhf', 'gf', 'fgnnnnnnnnn', 'fjjjjjjjjjjjjjjjg', 'index, follow', 'dhhhhh', 'uploads/1779009931_Screenshot (1).png', 'uploads/1779009931_Screenshot (1).png', 'dhffffffffffff', 'dhggggggggggggggggggggggggggg', '<p>dhgggggggggggggggggggggggggggggggggggg</p>', '3333-02-12', '2026-05-17 09:25:31'),
(38, 'dsd', 'fdf', 'fgfdgfdfgdfg', 'fffffffffffffffffffffffffffffffffffffgggggghhhhhhhhhhhhf', 'ffffffffffffffffff', 'index, follow', 'fd', 'uploads/1779010360_Screenshot (1).png', 'uploads/1779010360_Screenshot (1).png', 'fdsfdsf', 'fdsfsdfsdfsdfsdf', '<p>gdddddddddddddddddddddddddddddddddddddddddddddddddddddddd</p><p>fhdddddddddddddddddddddddddddddddddddddddddddddddddddddd</p><p>fhrrrrrrrrjhnfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfgfg</p>', '2023-02-12', '2026-05-17 09:32:40'),
(39, 'jkhjghj', NULL, NULL, NULL, NULL, 'index, follow', 'gjkghjkgh', 'uploads/1779030783_Screenshot (1).png', 'uploads/1779030783_Screenshot (1).png', 'khgfjghklj', 'kfghkfhkjj', '<p>hfhghjmgjmgjh</p>', '0025-02-26', '2026-05-17 15:13:03');

-- --------------------------------------------------------

--
-- Table structure for table `contact_messages`
--

CREATE TABLE `contact_messages` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `contact_messages`
--

INSERT INTO `contact_messages` (`id`, `name`, `email`, `phone`, `message`, `created_at`) VALUES
(13, 'shivani', 'shivi@gmail.com', '8887885055', 'dgfdfghdfd', '2026-04-18 18:15:31'),
(14, 'test', 'test@gmail.com', '8887885055', 'test', '2026-04-24 07:40:58'),
(15, 'shivi', 'shivi@gmail.com', '1234567890', 'jhkl', '2026-04-24 09:54:24');

-- --------------------------------------------------------

--
-- Table structure for table `courses`
--

CREATE TABLE `courses` (
  `id` int(11) NOT NULL,
  `category` varchar(100) NOT NULL,
  `title` varchar(150) NOT NULL,
  `short_description` varchar(255) DEFAULT NULL,
  `full_description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `teacher_name` varchar(50) DEFAULT NULL,
  `last_updated` varchar(50) DEFAULT NULL,
  `review_start` varchar(50) DEFAULT NULL,
  `price` varchar(50) DEFAULT NULL,
  `duration_days` int(10) UNSIGNED NOT NULL DEFAULT 365,
  `image` varchar(255) DEFAULT NULL,
  `meta_title` varchar(255) DEFAULT NULL,
  `meta_keywords` varchar(255) DEFAULT NULL,
  `meta_description` text DEFAULT NULL,
  `canonical_url` varchar(255) DEFAULT NULL,
  `meta_robots` varchar(50) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `courses`
--

INSERT INTO `courses` (`id`, `category`, `title`, `short_description`, `full_description`, `created_at`, `teacher_name`, `last_updated`, `review_start`, `price`, `duration_days`, `image`, `meta_title`, `meta_keywords`, `meta_description`, `canonical_url`, `meta_robots`, `status`) VALUES
(1, 'Physics', 'Arvind Bhadouria Physics', 'Arvind Bhadouria Physics', 'Arvind Bhadouria Physics', '2026-08-26 11:24:31', 'Arvind Bhadouria ', NULL, '7.......8', '400', 1, 'uploads/p.jpg', NULL, NULL, NULL, NULL, NULL, 'active');

-- --------------------------------------------------------

--
-- Table structure for table `course_enrollments`
--

CREATE TABLE `course_enrollments` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `course_id` int(10) UNSIGNED NOT NULL,
  `purchase_status` enum('pending','paid','failed','expired') NOT NULL DEFAULT 'pending',
  `purchased_at` datetime DEFAULT NULL,
  `start_at` datetime DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `course_enrollments`
--

INSERT INTO `course_enrollments` (`id`, `user_id`, `course_id`, `purchase_status`, `purchased_at`, `start_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(16, 3, 1, 'paid', '2026-09-18 12:34:05', '2026-09-18 09:04:05', '2027-09-18 09:04:05', '2026-09-18 07:04:05', '2026-12-11 11:30:12');

-- --------------------------------------------------------

--
-- Table structure for table `course_lectures`
--

CREATE TABLE `course_lectures` (
  `id` int(10) UNSIGNED NOT NULL,
  `section_id` int(10) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `lecture_type` enum('video','live') NOT NULL DEFAULT 'video',
  `video_url` varchar(1000) NOT NULL,
  `thumbnail_url` varchar(1000) DEFAULT NULL,
  `egress_id` varchar(100) DEFAULT NULL,
  `recording_status` enum('pending','complete','failed') NOT NULL DEFAULT 'pending',
  `duration` int(11) NOT NULL DEFAULT 0,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `course_lectures`
--

INSERT INTO `course_lectures` (`id`, `section_id`, `title`, `description`, `lecture_type`, `video_url`, `thumbnail_url`, `egress_id`, `recording_status`, `duration`, `sort_order`, `status`, `created_at`) VALUES
(17, 1, 'tertyerytry', 'ertyryrty', 'live', 'pending', 'uploads/lectures/e504a8c15c740ce56aa12c1ff40539fa.jpg', NULL, 'pending', 0, 0, 'active', '2026-12-11 18:38:05');

-- --------------------------------------------------------

--
-- Table structure for table `course_sections`
--

CREATE TABLE `course_sections` (
  `id` int(10) UNSIGNED NOT NULL,
  `course_id` int(10) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `course_sections`
--

INSERT INTO `course_sections` (`id`, `course_id`, `title`, `sort_order`, `created_at`) VALUES
(1, 1, 'Introduction', 0, '2026-09-12 19:50:46');

-- --------------------------------------------------------

--
-- Table structure for table `lecture_progress`
--

CREATE TABLE `lecture_progress` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `lecture_id` int(10) UNSIGNED NOT NULL,
  `completed` tinyint(1) NOT NULL DEFAULT 0,
  `watched_seconds` int(11) NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `live_recordings`
--

CREATE TABLE `live_recordings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `course_id` int(11) NOT NULL,
  `section_id` int(11) NOT NULL,
  `lecture_id` int(11) NOT NULL,
  `egress_id` varchar(150) DEFAULT NULL,
  `room_name` varchar(150) NOT NULL,
  `title` varchar(255) NOT NULL,
  `video_url` text DEFAULT NULL,
  `object_key` text DEFAULT NULL,
  `duration_seconds` int(11) DEFAULT 0,
  `file_size_bytes` bigint(20) UNSIGNED DEFAULT 0,
  `status` enum('recording','processing','ready','failed') DEFAULT 'recording',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `hls_live_url` text DEFAULT NULL,
  `hls_archive_url` text DEFAULT NULL,
  `started_at` datetime DEFAULT NULL,
  `ended_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `live_recordings`
--

INSERT INTO `live_recordings` (`id`, `course_id`, `section_id`, `lecture_id`, `egress_id`, `room_name`, `title`, `video_url`, `object_key`, `duration_seconds`, `file_size_bytes`, `status`, `created_at`, `updated_at`, `hls_live_url`, `hls_archive_url`, `started_at`, `ended_at`) VALUES
(1, 1, 1, 16, 'EG_YoZQL3UvH5Hq', 'course_1_lecture_16', 'tertyerytry', NULL, 'recordings/course_1_lecture_16/course_1_lecture_16-{time}.mp4', 0, 0, 'recording', '2026-12-11 12:44:31', '2026-12-11 12:44:31', 'https://pub-d5f78650191247018c388a26f484786c.r2.dev/recordings/course_1_lecture_16/hls/course_1_lecture_16-live.m3u8', 'https://pub-d5f78650191247018c388a26f484786c.r2.dev/recordings/course_1_lecture_16/hls/course_1_lecture_16.m3u8', '2026-12-11 18:14:31', NULL),
(2, 1, 1, 17, 'EG_7opfAASDYZMX', 'course_1_lecture_17', 'tertyerytry', NULL, 'recordings/course_1_lecture_17/course_1_lecture_17-{time}.mp4', 0, 0, 'recording', '2026-12-11 13:08:15', '2026-12-11 13:08:15', 'https://pub-d5f78650191247018c388a26f484786c.r2.dev/recordings/course_1_lecture_17/hls/course_1_lecture_17-live.m3u8', 'https://pub-d5f78650191247018c388a26f484786c.r2.dev/recordings/course_1_lecture_17/hls/course_1_lecture_17.m3u8', '2026-12-11 18:38:15', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `login`
--

CREATE TABLE `login` (
  `id` int(1) NOT NULL,
  `email` varchar(40) DEFAULT NULL,
  `password` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `login`
--

INSERT INTO `login` (`id`, `email`, `password`) VALUES
(1, 'shivani91jm@gmail.com', '123456');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `course_id` int(10) UNSIGNED NOT NULL,
  `order_id` varchar(100) NOT NULL,
  `payment_id` varchar(100) DEFAULT NULL,
  `payment_status` enum('pending','paid','failed') NOT NULL DEFAULT 'pending',
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `user_id`, `course_id`, `order_id`, `payment_id`, `payment_status`, `created_at`) VALUES
(3, 3, 1, 'order_Tb94B0aCoZ0xG1', 'pay_Tb94UMAKMwW7ip', 'paid', '2026-09-12 19:11:01');

-- --------------------------------------------------------

--
-- Table structure for table `services`
--

CREATE TABLE `services` (
  `id` int(11) NOT NULL,
  `category` varchar(100) NOT NULL,
  `title` varchar(150) NOT NULL,
  `meta_title` varchar(255) DEFAULT NULL,
  `meta_keywords` text DEFAULT NULL,
  `meta_description` text DEFAULT NULL,
  `canonical_url` varchar(255) DEFAULT NULL,
  `meta_robots` varchar(50) DEFAULT 'index, follow',
  `short_description` varchar(255) DEFAULT NULL,
  `full_description` text DEFAULT NULL,
  `image` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `userregister`
--

CREATE TABLE `userregister` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `mobile` varchar(15) NOT NULL,
  `password` varchar(255) NOT NULL,
  `status` tinyint(1) NOT NULL DEFAULT 1,
  `session_version` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `user_type` varchar(50) NOT NULL DEFAULT 'student'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `userregister`
--

INSERT INTO `userregister` (`id`, `name`, `email`, `mobile`, `password`, `status`, `session_version`, `created_at`, `updated_at`, `user_type`) VALUES
(1, 'dev', 'd@gmail.com', '9876543210', '$2y$10$WpKskJ9F3joWRQnNZsbJb.AkxEb7ujZnSqY3DglaA5tmGvUbLCuEy', 1, 31, '2026-08-31 15:45:17', '2026-12-11 13:28:44', 'teacher'),
(3, 'shivi', 's@gmail.com', '8887885055', '$2y$10$.IS7f6nXQLcYNVq2YimqG.A5IOgBRnc7deNfjelUUi.Sc6rsamxp.', 1, 93, '2026-09-03 09:19:04', '2026-12-12 11:24:25', 'student');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `blogs`
--
ALTER TABLE `blogs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `contact_messages`
--
ALTER TABLE `contact_messages`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `courses`
--
ALTER TABLE `courses`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `course_enrollments`
--
ALTER TABLE `course_enrollments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_course_id` (`course_id`),
  ADD KEY `idx_expires_at` (`expires_at`);

--
-- Indexes for table `course_lectures`
--
ALTER TABLE `course_lectures`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_course_lectures_egress_id` (`egress_id`),
  ADD KEY `section_id` (`section_id`);

--
-- Indexes for table `course_sections`
--
ALTER TABLE `course_sections`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`);

--
-- Indexes for table `lecture_progress`
--
ALTER TABLE `lecture_progress`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_lecture` (`user_id`,`lecture_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `lecture_id` (`lecture_id`);

--
-- Indexes for table `live_recordings`
--
ALTER TABLE `live_recordings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_egress` (`egress_id`),
  ADD KEY `idx_lecture` (`lecture_id`),
  ADD KEY `idx_course` (`course_id`);

--
-- Indexes for table `login`
--
ALTER TABLE `login`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `payment_id` (`payment_id`);

--
-- Indexes for table `services`
--
ALTER TABLE `services`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `userregister`
--
ALTER TABLE `userregister`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `mobile` (`mobile`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `blogs`
--
ALTER TABLE `blogs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT for table `contact_messages`
--
ALTER TABLE `contact_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `courses`
--
ALTER TABLE `courses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `course_enrollments`
--
ALTER TABLE `course_enrollments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `course_lectures`
--
ALTER TABLE `course_lectures`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `course_sections`
--
ALTER TABLE `course_sections`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `lecture_progress`
--
ALTER TABLE `lecture_progress`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `live_recordings`
--
ALTER TABLE `live_recordings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `services`
--
ALTER TABLE `services`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `userregister`
--
ALTER TABLE `userregister`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
