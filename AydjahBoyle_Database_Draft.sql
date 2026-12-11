
-- =============================================
-- Aydjah Boyle
-- Fitness Studio Database Draft
-- =============================================

-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS fitness_studio;
USE fitness_studio;

-- 2. Remove existing objects so the script can be rerun
DROP PROCEDURE IF EXISTS AddNewMember;
DROP PROCEDURE IF EXISTS SignUpForClass;

DROP FUNCTION IF EXISTS MemberYearsActive;
DROP FUNCTION IF EXISTS ClassDiscount;
DROP FUNCTION IF EXISTS MemberTier;

DROP TABLE IF EXISTS Class;
DROP TABLE IF EXISTS Member;

-- 3. Create the Member table
CREATE TABLE Member (
    MemberID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    JoinDate DATE,
    ClassesAttended INT
);

-- 4. Create the Class table
CREATE TABLE Class (
    ClassID INT AUTO_INCREMENT PRIMARY KEY,
    ClassName VARCHAR(100),
    Instructor VARCHAR(100)
);

-- 5. Insert sample members
INSERT INTO Member
(FirstName, LastName, JoinDate, ClassesAttended)
VALUES
('Kayla', 'Ortiz', '2023-01-15', 32),
('Dana', 'Petrov', '2024-06-01', 8),
('Miguel', 'Alvarez', '2025-03-10', 2);

-- 6. Insert sample classes
INSERT INTO Class (ClassName, Instructor)
VALUES
('Yoga Flow', 'Coach Reyes'),
('Power Cycling', 'Coach Whitfield'),
('Strength Circuit', 'Coach Nguyen');

-- 7. Create MemberYearsActive function
DELIMITER $$

CREATE FUNCTION MemberYearsActive(JoinDate DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, JoinDate, CURDATE());
END$$

-- 8. Create ClassDiscount function
CREATE FUNCTION ClassDiscount(Tier VARCHAR(10))
RETURNS DECIMAL(3,2)
DETERMINISTIC
BEGIN
    IF Tier = 'Gold' THEN
        RETURN 0.20;
    ELSEIF Tier = 'Silver' THEN
        RETURN 0.10;
    ELSE
        RETURN 0.00;
    END IF;
END$$

-- 9. Create MemberTier function
CREATE FUNCTION MemberTier(Attended INT)
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    DECLARE Tier VARCHAR(10);

    IF Attended >= 30 THEN
        SET Tier = 'Gold';
    ELSEIF Attended >= 10 THEN
        SET Tier = 'Silver';
    ELSE
        SET Tier = 'Bronze';
    END IF;

    RETURN Tier;
END$$

-- 10. Create AddNewMember procedure
CREATE PROCEDURE AddNewMember(
    IN p_FirstName VARCHAR(50),
    IN p_LastName VARCHAR(50),
    IN p_JoinDate DATE
)
BEGIN
    INSERT INTO Member
    (FirstName, LastName, JoinDate, ClassesAttended)
    VALUES
    (p_FirstName, p_LastName, p_JoinDate, 0);

    SELECT *
    FROM Member
    WHERE MemberID = LAST_INSERT_ID();
END$$

-- 11. Create SignUpForClass procedure
CREATE PROCEDURE SignUpForClass(
    IN p_MemberID INT,
    IN p_ClassID INT
)
BEGIN
    UPDATE Member
    SET ClassesAttended = ClassesAttended + 1
    WHERE MemberID = p_MemberID;

    SELECT CONCAT(
        FirstName, ' ', LastName,
        ' signed up for class ID ', p_ClassID
    ) AS Confirmation
    FROM Member
    WHERE MemberID = p_MemberID;
END$$

DELIMITER ;

-- 12. Practice SELECT 1: Display years active
SELECT FirstName, LastName,
       MemberYearsActive(JoinDate) AS YearsActive
FROM Member;

-- 13. Practice SELECT 2: Display member discounts
SELECT FirstName, LastName,
       ClassDiscount(MemberTier(ClassesAttended)) AS Discount
FROM Member;

-- 14. Practice SELECT 3: Display membership tiers
SELECT FirstName, LastName, ClassesAttended,
       MemberTier(ClassesAttended) AS Tier
FROM Member;
