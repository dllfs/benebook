-- MySQL dump 10.13  Distrib 9.3.0, for macos15.2 (arm64)
--
-- Host: localhost    Database: benebook
-- ------------------------------------------------------
-- Server version	8.0.32

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `Book`
--

DROP TABLE IF EXISTS `Book`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Book` (
  `book_id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `author` varchar(100) DEFAULT NULL,
  `publisher` varchar(100) DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `location` varchar(50) DEFAULT NULL,
  `original_price` decimal(10,2) NOT NULL,
  `condition_ratio` decimal(3,2) DEFAULT '1.00',
  `unsold_count` int DEFAULT '0',
  PRIMARY KEY (`book_id`),
  KEY `idx_book_location` (`location`),
  KEY `idx_book_unsold` (`unsold_count`),
  KEY `idx_book_title_prefix` (`title`(20)),
  KEY `idx_book_author_prefix` (`author`(15)),
  KEY `idx_book_category` (`category`),
  CONSTRAINT `book_chk_1` CHECK ((`condition_ratio` between 0.00 and 1.00))
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Book`
--

LOCK TABLES `Book` WRITE;
/*!40000 ALTER TABLE `Book` DISABLE KEYS */;

/*!40000 ALTER TABLE `Book` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Donation`
--

DROP TABLE IF EXISTS `Donation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Donation` (
  `donation_id` int NOT NULL AUTO_INCREMENT,
  `donor_phone` varchar(20) NOT NULL,
  `book_id` int NOT NULL,
  `donation_quantity` int NOT NULL,
  `donation_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`donation_id`),
  KEY `idx_donation_book` (`book_id`),
  KEY `idx_donation_time` (`donation_time`),
  KEY `idx_donation_book_donor_qty` (`book_id`,`donor_phone`,`donation_quantity`),
  KEY `idx_donation_donor` (`donor_phone`),
  KEY `idx_donor_phone_time` (`donor_phone`,`donation_time`),
  CONSTRAINT `donation_ibfk_1` FOREIGN KEY (`donor_phone`) REFERENCES `Donor` (`donor_phone`),
  CONSTRAINT `donation_ibfk_2` FOREIGN KEY (`book_id`) REFERENCES `Book` (`book_id`),
  CONSTRAINT `donation_chk_1` CHECK ((`donation_quantity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Donation`
--

LOCK TABLES `Donation` WRITE;
/*!40000 ALTER TABLE `Donation` DISABLE KEYS */;

/*!40000 ALTER TABLE `Donation` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `UpdatePointsAfterDonation` AFTER INSERT ON `donation` FOR EACH ROW BEGIN
  DECLARE points_per_book INT;
  SELECT config_value INTO points_per_book 
  FROM SystemConfig WHERE config_key = 'POINTS_PER_BOOK';
  
  UPDATE Donor
  SET total_points = total_points + (NEW.donation_quantity * points_per_book)
  WHERE donor_phone = NEW.donor_phone;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `Donor`
--

DROP TABLE IF EXISTS `Donor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Donor` (
  `donor_phone` varchar(20) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `nickname` varchar(50) NOT NULL,
  `wechat_id` varchar(50) DEFAULT NULL,
  `payment_qr` varchar(255) DEFAULT NULL,
  `total_points` int DEFAULT '0',
  PRIMARY KEY (`donor_phone`),
  UNIQUE KEY `idx_unique_email` (`email`),
  UNIQUE KEY `idx_unique_wechat` (`wechat_id`),
  KEY `idx_donor_nickname` (`nickname`),
  KEY `idx_donor_points` (`total_points`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Donor`
--

LOCK TABLES `Donor` WRITE;
/*!40000 ALTER TABLE `Donor` DISABLE KEYS */;

/*!40000 ALTER TABLE `Donor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Redemption`
--

DROP TABLE IF EXISTS `Redemption`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Redemption` (
  `redemption_id` int NOT NULL AUTO_INCREMENT,
  `donor_phone` varchar(20) NOT NULL,
  `item_id` int NOT NULL,
  `redeem_quantity` int NOT NULL,
  `redeem_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`redemption_id`),
  KEY `idx_redemption_time` (`redeem_time`),
  KEY `idx_redemption_item` (`item_id`),
  KEY `donor_phone` (`donor_phone`),
  CONSTRAINT `redemption_ibfk_1` FOREIGN KEY (`donor_phone`) REFERENCES `Donor` (`donor_phone`),
  CONSTRAINT `redemption_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `RewardItem` (`item_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Redemption`
--

LOCK TABLES `Redemption` WRITE;
/*!40000 ALTER TABLE `Redemption` DISABLE KEYS */;

/*!40000 ALTER TABLE `Redemption` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `RewardItem`
--

DROP TABLE IF EXISTS `RewardItem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `RewardItem` (
  `item_id` int NOT NULL AUTO_INCREMENT,
  `item_name` varchar(255) NOT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `required_points` int NOT NULL,
  `stock` int DEFAULT '0',
  `redeemed_count` int DEFAULT '0',
  PRIMARY KEY (`item_id`),
  KEY `idx_reward_points` (`required_points`,`stock`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `RewardItem`
--

LOCK TABLES `RewardItem` WRITE;
/*!40000 ALTER TABLE `RewardItem` DISABLE KEYS */;

/*!40000 ALTER TABLE `RewardItem` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `SystemConfig`
--

DROP TABLE IF EXISTS `SystemConfig`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `SystemConfig` (
  `config_key` varchar(50) NOT NULL,
  `config_value` decimal(10,2) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `SystemConfig`
--

LOCK TABLES `SystemConfig` WRITE;
/*!40000 ALTER TABLE `SystemConfig` DISABLE KEYS */;
INSERT INTO `SystemConfig` VALUES ('CO2_PER_BOOK',5.00,'每本书节省的碳排放（kg）'),('FUND_RATIO',0.05,'捐赠价值转换为公益基金的比例'),('LIFECYCLE_PER_BOOK',1.00,'每本书延长生命周期（年）'),('POINTS_PER_BOOK',10.00,'每捐赠1本书获得的积分'),('PRICE_DEPRECIATION_RATE',0.05,'滞销次数对定价的衰减系数（每次滞销衰减5%）'),('TREES_PER_BOOK',0.10,'每本书少砍伐的树木（棵）');
/*!40000 ALTER TABLE `SystemConfig` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ThankYouLetter`
--

DROP TABLE IF EXISTS `ThankYouLetter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ThankYouLetter` (
  `letter_id` int NOT NULL AUTO_INCREMENT,
  `donation_id` int NOT NULL,
  `extended_lifecycle` decimal(10,2) DEFAULT NULL,
  `saved_co2` decimal(10,2) DEFAULT NULL,
  `saved_trees` decimal(10,2) DEFAULT NULL,
  `public_fund` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`letter_id`),
  KEY `donation_id` (`donation_id`),
  CONSTRAINT `thankyouletter_ibfk_1` FOREIGN KEY (`donation_id`) REFERENCES `Donation` (`donation_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ThankYouLetter`
--

LOCK TABLES `ThankYouLetter` WRITE;
/*!40000 ALTER TABLE `ThankYouLetter` DISABLE KEYS */;

/*!40000 ALTER TABLE `ThankYouLetter` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-05-07 21:36:25
