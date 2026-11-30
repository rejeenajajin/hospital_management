-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: hospital_management
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admissions`
--

DROP TABLE IF EXISTS `admissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admissions` (
  `admission_id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `doctor_id` int NOT NULL,
  `room_number` varchar(20) DEFAULT NULL,
  `admission_date` date NOT NULL,
  `discharge_date` date DEFAULT NULL,
  `admission_reason` varchar(255) DEFAULT NULL,
  `status` varchar(20) DEFAULT 'Admitted',
  PRIMARY KEY (`admission_id`),
  KEY `patient_id` (`patient_id`),
  KEY `doctor_id` (`doctor_id`),
  KEY `fk_admissions_rooms` (`room_number`),
  CONSTRAINT `admissions_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `admissions_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`),
  CONSTRAINT `fk_admissions_rooms` FOREIGN KEY (`room_number`) REFERENCES `rooms` (`room_number`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admissions`
--

LOCK TABLES `admissions` WRITE;
/*!40000 ALTER TABLE `admissions` DISABLE KEYS */;
INSERT INTO `admissions` VALUES (1,1,1,'R101','2026-11-10','2026-11-13','Heart condition monitoring','Discharged'),(2,2,2,'R102','2026-11-12','2026-11-14','Skin allergy observation','Discharged'),(3,3,3,'R103','2026-11-15',NULL,'Severe migraine observation','Admitted'),(4,4,4,'R104','2026-11-16','2026-11-18','Fever and infection monitoring','Discharged'),(5,5,5,'R105','2026-11-17',NULL,'Knee treatment','Admitted'),(6,6,1,'R106','2026-11-18',NULL,'Cardiac evaluation','Admitted'),(7,7,2,'R107','2026-11-19',NULL,'Skin condition observation','Admitted'),(8,8,3,'R108','2026-11-10','2026-11-12','Neurological evaluation','Discharged'),(9,9,4,'R109','2026-11-20',NULL,'Allergy observation','Admitted'),(10,10,5,'R110','2026-11-11','2026-11-15','Back pain treatment','Discharged');
/*!40000 ALTER TABLE `admissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointments` (
  `appointment_id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `doctor_id` int NOT NULL,
  `appointment_date` date NOT NULL,
  `appointment_time` time NOT NULL,
  `reason` varchar(1000) DEFAULT NULL,
  `status` varchar(20) DEFAULT 'Scheduled',
  PRIMARY KEY (`appointment_id`),
  KEY `patient_id` (`patient_id`),
  KEY `doctor_id` (`doctor_id`),
  CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointments`
--

LOCK TABLES `appointments` WRITE;
/*!40000 ALTER TABLE `appointments` DISABLE KEYS */;
INSERT INTO `appointments` VALUES (1,1,1,'2026-11-22','09:00:00','Regular health checkup','Scheduled'),(2,2,2,'2026-11-22','10:00:00','Skin consultation','Scheduled'),(3,3,3,'2026-11-23','11:00:00','Headache consultation','Scheduled'),(4,4,4,'2026-11-23','12:00:00','Child health checkup','Scheduled'),(5,5,5,'2026-11-24','14:00:00','Knee pain consultation','Scheduled'),(6,6,1,'2026-11-25','09:30:00','General consultation','Scheduled'),(7,7,2,'2026-11-25','10:30:00','Skin checkup','Scheduled'),(8,8,3,'2026-11-26','11:30:00','Neurology consultation','Scheduled'),(9,9,4,'2026-11-26','12:30:00','Child health consultation','Scheduled'),(10,10,5,'2026-11-27','14:30:00','Bone health consultation','Scheduled');
/*!40000 ALTER TABLE `appointments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `billing`
--

DROP TABLE IF EXISTS `billing`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing` (
  `bill_id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `appointment_id` int NOT NULL,
  `bill_date` date NOT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `payment_status` varchar(20) DEFAULT 'Pending',
  `payment_method` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`bill_id`),
  KEY `patient_id` (`patient_id`),
  KEY `appointment_id` (`appointment_id`),
  CONSTRAINT `billing_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `billing_ibfk_2` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`appointment_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `billing`
--

LOCK TABLES `billing` WRITE;
/*!40000 ALTER TABLE `billing` DISABLE KEYS */;
INSERT INTO `billing` VALUES (1,1,1,'2026-11-22',1500.00,'Paid','UPI'),(2,2,2,'2026-11-22',800.00,'Pending',NULL),(3,3,3,'2026-11-23',1200.00,'Paid','Cash'),(4,4,4,'2026-11-23',600.00,'Paid','Card'),(5,5,5,'2026-11-24',1000.00,'Pending',NULL),(6,6,6,'2026-11-24',1800.00,'Paid','UPI'),(7,7,7,'2026-11-25',900.00,'Pending',NULL),(8,8,8,'2026-11-25',1100.00,'Paid','Cash'),(9,9,9,'2026-11-26',700.00,'Paid','UPI'),(10,10,10,'2026-11-26',1300.00,'Pending',NULL);
/*!40000 ALTER TABLE `billing` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `department_id` int NOT NULL AUTO_INCREMENT,
  `department_name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`department_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
INSERT INTO `departments` VALUES (1,'Cardiology','Heart and cardiovascular care'),(2,'Dermatology','Skin and hair treatment'),(3,'Neurology','Brain and nervous system care'),(4,'Pediatrics','Medical care for children'),(5,'Orthopedics','Bone and joint treatment'),(6,'General Medicine','General health and medical care');
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `doctors`
--

DROP TABLE IF EXISTS `doctors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `doctors` (
  `doctor_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `specialization` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `department_id` int DEFAULT NULL,
  PRIMARY KEY (`doctor_id`),
  KEY `fk_doctors_departments` (`department_id`),
  CONSTRAINT `fk_doctors_departments` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `doctors`
--

LOCK TABLES `doctors` WRITE;
/*!40000 ALTER TABLE `doctors` DISABLE KEYS */;
INSERT INTO `doctors` VALUES (1,'Anand','Menon','Cardiology','9123456780',1),(2,'Priya','Nair','Dermatology','9123456781',2),(3,'Suresh','Kumar','Neurology','9123456782',3),(4,'Divya','Raj','Pediatrics','9123456783',4),(5,'Manoj','Das','Orthopedics','9123456784',5);
/*!40000 ALTER TABLE `doctors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medical_records`
--

DROP TABLE IF EXISTS `medical_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `medical_records` (
  `record_id` int NOT NULL AUTO_INCREMENT,
  `patient_id` int NOT NULL,
  `doctor_id` int NOT NULL,
  `diagnosis` varchar(255) NOT NULL,
  `treatment` text,
  `visit_date` date NOT NULL,
  `notes` text,
  PRIMARY KEY (`record_id`),
  KEY `patient_id` (`patient_id`),
  KEY `doctor_id` (`doctor_id`),
  CONSTRAINT `medical_records_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `medical_records_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medical_records`
--

LOCK TABLES `medical_records` WRITE;
/*!40000 ALTER TABLE `medical_records` DISABLE KEYS */;
INSERT INTO `medical_records` VALUES (1,1,1,'High Blood Pressure','Regular monitoring and medication','2026-11-22','Follow-up recommended'),(2,2,2,'Skin Allergy','Antihistamine medication','2026-11-22','Avoid known allergens'),(3,3,3,'Migraine','Medication and lifestyle changes','2026-11-23','Review if symptoms continue'),(4,4,4,'Common Cold','Rest and supportive treatment','2026-11-23','Maintain hydration'),(5,5,5,'Knee Pain','Physiotherapy and medication','2026-11-24','Follow-up after one week'),(6,6,1,'Chest Discomfort','Cardiac evaluation and monitoring','2026-11-24','Further assessment recommended'),(7,7,2,'Eczema','Skin care and prescribed cream','2026-11-25','Monitor skin condition'),(8,8,3,'Headache','Clinical evaluation and medication','2026-11-25','Follow-up if persistent'),(9,9,4,'Seasonal Allergy','Allergy management','2026-11-26','Avoid identified triggers'),(10,10,5,'Back Pain','Physiotherapy assessment','2026-11-26','Review progress');
/*!40000 ALTER TABLE `medical_records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `patients`
--

DROP TABLE IF EXISTS `patients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `patients` (
  `patient_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`patient_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `patients`
--

LOCK TABLES `patients` WRITE;
/*!40000 ALTER TABLE `patients` DISABLE KEYS */;
INSERT INTO `patients` VALUES (1,'Arun','Kumar','1998-05-12','Male','9876543210','Kochi'),(2,'Anjali','Menon','2000-08-20','Female','9876543211','Trivandrum'),(3,'Rahul','Das','1995-02-15','Male','9876543212','Kollam'),(4,'Meera','Nair','2002-11-10','Female','9876543213','Alappuzha'),(5,'Vishnu','Raj','1990-07-25','Male','9876543214','Kottayam'),(6,'Nikhil','Varma','1997-03-18','Male','9876543215','Thrissur'),(7,'Sneha','Thomas','1999-06-25','Female','9876543216','Kottayam'),(8,'Adithya','Krishnan','1996-09-14','Male','9876543217','Palakkad'),(9,'Lakshmi','Suresh','2001-04-08','Female','9876543218','Kannur'),(10,'Akhil','Mohan','1994-12-30','Male','9876543219','Kozhikode');
/*!40000 ALTER TABLE `patients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `prescriptions`
--

DROP TABLE IF EXISTS `prescriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `prescriptions` (
  `prescription_id` int NOT NULL AUTO_INCREMENT,
  `record_id` int NOT NULL,
  `medicine_name` varchar(100) NOT NULL,
  `dosage` varchar(50) DEFAULT NULL,
  `frequency` varchar(100) DEFAULT NULL,
  `duration` varchar(50) DEFAULT NULL,
  `instructions` text,
  PRIMARY KEY (`prescription_id`),
  KEY `record_id` (`record_id`),
  CONSTRAINT `prescriptions_ibfk_1` FOREIGN KEY (`record_id`) REFERENCES `medical_records` (`record_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `prescriptions`
--

LOCK TABLES `prescriptions` WRITE;
/*!40000 ALTER TABLE `prescriptions` DISABLE KEYS */;
INSERT INTO `prescriptions` VALUES (1,1,'Amlodipine','5 mg','Once daily','30 days','As prescribed by doctor'),(2,2,'Cetirizine','10 mg','Once daily','5 days','As prescribed by doctor'),(3,3,'Paracetamol','500 mg','As prescribed','3 days','Follow doctor instructions'),(4,4,'Cough Syrup','5 ml','As prescribed','5 days','Follow doctor instructions'),(5,5,'Pain Relief Gel','Apply as directed','As prescribed','7 days','External use only'),(6,6,'Aspirin','As prescribed','As prescribed','As directed','Follow doctor instructions'),(7,7,'Moisturizing Cream','Apply as directed','Twice daily','14 days','External use only'),(8,8,'Ibuprofen','As prescribed','As prescribed','3 days','Follow doctor instructions'),(9,9,'Antihistamine','As prescribed','Once daily','5 days','Follow doctor instructions'),(10,10,'Pain Relief Medicine','As prescribed','As prescribed','5 days','Follow doctor instructions');
/*!40000 ALTER TABLE `prescriptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rooms`
--

DROP TABLE IF EXISTS `rooms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rooms` (
  `room_id` int NOT NULL AUTO_INCREMENT,
  `room_number` varchar(20) NOT NULL,
  `room_type` varchar(50) DEFAULT NULL,
  `floor_number` int DEFAULT NULL,
  `room_status` varchar(20) DEFAULT 'Available',
  PRIMARY KEY (`room_id`),
  UNIQUE KEY `room_number` (`room_number`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rooms`
--

LOCK TABLES `rooms` WRITE;
/*!40000 ALTER TABLE `rooms` DISABLE KEYS */;
INSERT INTO `rooms` VALUES (1,'R101','Private',1,'Available'),(2,'R102','General',1,'Available'),(3,'R103','ICU',1,'Occupied'),(4,'R104','General',2,'Available'),(5,'R105','Private',2,'Occupied'),(6,'R106','ICU',2,'Occupied'),(7,'R107','General',3,'Occupied'),(8,'R108','Private',3,'Available'),(9,'R109','General',3,'Occupied'),(10,'R110','Private',4,'Available'),(11,'R111','General',4,'Available'),(12,'R112','ICU',4,'Available'),(13,'R113','Private',5,'Available'),(14,'R114','General',5,'Available'),(15,'R115','Private',5,'Available');
/*!40000 ALTER TABLE `rooms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `staff`
--

DROP TABLE IF EXISTS `staff`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `staff` (
  `staff_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `role` varchar(100) NOT NULL,
  `department_id` int DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`staff_id`),
  KEY `department_id` (`department_id`),
  CONSTRAINT `staff_ibfk_1` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `staff`
--

LOCK TABLES `staff` WRITE;
/*!40000 ALTER TABLE `staff` DISABLE KEYS */;
INSERT INTO `staff` VALUES (1,'Arun','Thomas','Nurse',1,'9012345670','arun.thomas@hospital.com'),(2,'Meera','Joseph','Receptionist',6,'9012345671','meera.joseph@hospital.com'),(3,'Rahul','Nair','Lab Technician',3,'9012345672','rahul.nair@hospital.com'),(4,'Anjali','Das','Nurse',2,'9012345673','anjali.das@hospital.com'),(5,'Vishnu','Kumar','Pharmacist',6,'9012345674','vishnu.kumar@hospital.com'),(6,'Sneha','Raj','Nurse',4,'9012345675','sneha.raj@hospital.com'),(7,'Nikhil','Menon','Lab Technician',5,'9012345676','nikhil.menon@hospital.com'),(8,'Divya','Mohan','Receptionist',6,'9012345677','divya.mohan@hospital.com'),(9,'Akhil','Varma','Nurse',1,'9012345678','akhil.varma@hospital.com'),(10,'Lakshmi','Suresh','Pharmacist',2,'9012345679','lakshmi.suresh@hospital.com');
/*!40000 ALTER TABLE `staff` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-21 21:16:30
