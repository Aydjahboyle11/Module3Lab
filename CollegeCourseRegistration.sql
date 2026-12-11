CREATE DATABASE CollegeCourseRegistration;

USE CollegeCourseRegistration;

CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY AUTO_INCREMENT,
    DepartmentName VARCHAR(100) NOT NULL,
    OfficeLocation VARCHAR(100)
);
DROP DATABASE IF EXISTS CollegeCourseRegistration;
CREATE DATABASE CollegeCourseRegistration;
USE CollegeCourseRegistration;

-- 1. Create Departments table
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY AUTO_INCREMENT,
    DepartmentName VARCHAR(100) NOT NULL,
    OfficeLocation VARCHAR(100)
);

-- 2. Create Instructors table
CREATE TABLE Instructors (
    InstructorID INT PRIMARY KEY AUTO_INCREMENT,
    InstructorFirst VARCHAR(50) NOT NULL,
    InstructorLast VARCHAR(50) NOT NULL,
    InstructorEmail VARCHAR(100),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- 3. Create Courses table
CREATE TABLE Courses (
    CourseID INT PRIMARY KEY AUTO_INCREMENT,
    CourseName VARCHAR(100) NOT NULL,
    Credits INT,
    DepartmentID INT,
    InstructorID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID),
    FOREIGN KEY (InstructorID) REFERENCES Instructors(InstructorID)
);

-- 4. Create Students table
CREATE TABLE Students (
    StudentID INT PRIMARY KEY AUTO_INCREMENT,
    StudentFirst VARCHAR(50) NOT NULL,
    StudentLast VARCHAR(50) NOT NULL,
    StudentEmail VARCHAR(100)
);

-- 5. Create Enrollments table
CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID INT,
    CourseID INT,
    EnrollmentDate DATE,
    Grade VARCHAR(2),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
);

-- Insert sample departments
INSERT INTO Departments (DepartmentName, OfficeLocation) VALUES
('Computer Science', 'Building A'),
('Mathematics', 'Building B'),
('Business', 'Building C');

-- Insert sample instructors
INSERT INTO Instructors (InstructorFirst, InstructorLast, InstructorEmail, DepartmentID) VALUES
('Mary', 'Johnson', 'mary.johnson@college.edu', 1),
('James', 'Smith', 'james.smith@college.edu', 2),
('Sarah', 'Brown', 'sarah.brown@college.edu', 3);

-- Insert sample courses
INSERT INTO Courses (CourseName, Credits, DepartmentID, InstructorID) VALUES
('Introduction to Programming', 3, 1, 1),
('Database Management', 4, 1, 1),
('College Algebra', 3, 2, 2),
('Business Management', 3, 3, 3);

-- Insert sample students
INSERT INTO Students (StudentFirst, StudentLast, StudentEmail) VALUES
('Alex', 'Williams', 'alex@email.com'),
('Taylor', 'Davis', 'taylor@email.com'),
('Jordan', 'Miller', 'jordan@email.com'),
('Morgan', 'Wilson', 'morgan@email.com');

-- Insert sample enrollments
INSERT INTO Enrollments (StudentID, CourseID, EnrollmentDate, Grade) VALUES
(1, 1, '2026-12-01', 'A'),
(1, 2, '2026-12-01', 'B'),
(2, 2, '2026-12-02', 'A'),
(3, 3, '2026-12-02', 'B'),
(4, 4, '2026-12-03', 'A');

-- SELECT QUERY 1: Display all students
SELECT * FROM Students;

-- SELECT QUERY 2: Display courses with departments and instructors
SELECT
    Courses.CourseName,
    Courses.Credits,
    Departments.DepartmentName,
    Instructors.InstructorFirst,
    Instructors.InstructorLast
FROM Courses
JOIN Departments
    ON Courses.DepartmentID = Departments.DepartmentID
JOIN Instructors
    ON Courses.InstructorID = Instructors.InstructorID;

-- SELECT QUERY 3: Display student enrollments and grades
SELECT
    Students.StudentFirst,
    Students.StudentLast,
    Courses.CourseName,
    Enrollments.EnrollmentDate,
    Enrollments.Grade
FROM Enrollments
JOIN Students
    ON Enrollments.StudentID = Students.StudentID
JOIN Courses
    ON Enrollments.CourseID = Courses.CourseID;

-- STORED PROCEDURE: Get courses by department
DELIMITER //

CREATE PROCEDURE GetCoursesByDepartment(IN deptID INT)
BEGIN
    SELECT
        CourseID,
        CourseName,
        Credits,
        DepartmentID
    FROM Courses
    WHERE DepartmentID = deptID;
END //

-- FUNCTION: Count a student's enrollments
CREATE FUNCTION GetStudentEnrollmentCount(p_studentID INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE totalCourses INT;

    SELECT COUNT(*)
    INTO totalCourses
    FROM Enrollments
    WHERE StudentID = p_studentID;

    RETURN totalCourses;
END //

DELIMITER ;

-- Test the stored procedure
CALL GetCoursesByDepartment(1);

-- Test the function (Alex has 2 enrollments)
SELECT GetStudentEnrollmentCount(1);
