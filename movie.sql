-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 16, 2024 at 07:40 PM
-- Server version: 10.4.27-MariaDB
-- PHP Version: 7.4.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `movie`
--

-- --------------------------------------------------------

--
-- Table structure for table `acted_on`
--

CREATE TABLE `acted_on` (
  `a_id` varchar(6) DEFAULT NULL,
  `m_id` varchar(6) DEFAULT NULL,
  `role` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `actor`
--

CREATE TABLE `actor` (
  `a_id` varchar(6) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `dob` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `directed`
--

CREATE TABLE `directed` (
  `d_id` varchar(6) DEFAULT NULL,
  `m_id` varchar(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `director`
--

CREATE TABLE `director` (
  `d_id` varchar(6) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `dob` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `director_acted`
--

CREATE TABLE `director_acted` (
  `d_id` varchar(6) DEFAULT NULL,
  `m_id` varchar(6) DEFAULT NULL,
  `role` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `movie`
--

CREATE TABLE `movie` (
  `m_id` varchar(6) NOT NULL,
  `title` varchar(50) DEFAULT NULL,
  `year_of_release` year(4) DEFAULT NULL,
  `length` time DEFAULT NULL,
  `genre` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `owned_by`
--

CREATE TABLE `owned_by` (
  `p_id` varchar(100) DEFAULT NULL,
  `m_id` varchar(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `production`
--

CREATE TABLE `production` (
  `p_id` varchar(6) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `address` varchar(100) DEFAULT NULL,
  `owner` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `quote`
--

CREATE TABLE `quote` (
  `a_id` varchar(6) DEFAULT NULL,
  `m_id` varchar(6) DEFAULT NULL,
  `quote` varchar(250) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `acted_on`
--
ALTER TABLE `acted_on`
  ADD KEY `a_id` (`a_id`),
  ADD KEY `m_id` (`m_id`);

--
-- Indexes for table `actor`
--
ALTER TABLE `actor`
  ADD PRIMARY KEY (`a_id`);

--
-- Indexes for table `directed`
--
ALTER TABLE `directed`
  ADD KEY `d_id` (`d_id`),
  ADD KEY `m_id` (`m_id`);

--
-- Indexes for table `director`
--
ALTER TABLE `director`
  ADD PRIMARY KEY (`d_id`);

--
-- Indexes for table `director_acted`
--
ALTER TABLE `director_acted`
  ADD KEY `d_id` (`d_id`),
  ADD KEY `m_id` (`m_id`);

--
-- Indexes for table `movie`
--
ALTER TABLE `movie`
  ADD PRIMARY KEY (`m_id`);

--
-- Indexes for table `owned_by`
--
ALTER TABLE `owned_by`
  ADD KEY `p_id` (`p_id`),
  ADD KEY `m_id` (`m_id`);

--
-- Indexes for table `production`
--
ALTER TABLE `production`
  ADD PRIMARY KEY (`p_id`);

--
-- Indexes for table `quote`
--
ALTER TABLE `quote`
  ADD KEY `a_id` (`a_id`),
  ADD KEY `m_id` (`m_id`);

--
-- Constraints for dumped tables
--

--
-- Constraints for table `acted_on`
--
ALTER TABLE `acted_on`
  ADD CONSTRAINT `acted_on_ibfk_1` FOREIGN KEY (`a_id`) REFERENCES `actor` (`a_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `acted_on_ibfk_2` FOREIGN KEY (`m_id`) REFERENCES `movie` (`m_id`) ON DELETE CASCADE;

--
-- Constraints for table `directed`
--
ALTER TABLE `directed`
  ADD CONSTRAINT `directed_ibfk_1` FOREIGN KEY (`d_id`) REFERENCES `director` (`d_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `directed_ibfk_2` FOREIGN KEY (`m_id`) REFERENCES `movie` (`m_id`) ON DELETE CASCADE;

--
-- Constraints for table `director_acted`
--
ALTER TABLE `director_acted`
  ADD CONSTRAINT `director_acted_ibfk_1` FOREIGN KEY (`d_id`) REFERENCES `director` (`d_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `director_acted_ibfk_2` FOREIGN KEY (`m_id`) REFERENCES `movie` (`m_id`) ON DELETE CASCADE;

--
-- Constraints for table `owned_by`
--
ALTER TABLE `owned_by`
  ADD CONSTRAINT `owned_by_ibfk_1` FOREIGN KEY (`p_id`) REFERENCES `production` (`p_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `owned_by_ibfk_2` FOREIGN KEY (`m_id`) REFERENCES `movie` (`m_id`) ON DELETE CASCADE;

--
-- Constraints for table `quote`
--
ALTER TABLE `quote`
  ADD CONSTRAINT `quote_ibfk_1` FOREIGN KEY (`a_id`) REFERENCES `actor` (`a_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `quote_ibfk_2` FOREIGN KEY (`m_id`) REFERENCES `movie` (`m_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
