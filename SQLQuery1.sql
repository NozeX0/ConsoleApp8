USE master;
GO

IF DB_ID('Academy') IS NOT NULL
    DROP DATABASE Academy;
GO

CREATE DATABASE Academy;
GO

USE Academy;
GO

CREATE TABLE Faculties
(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE Departments
(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE,
    Financing MONEY NOT NULL DEFAULT 0 CHECK (Financing >= 0),
    FacultyId INT NOT NULL,
    FOREIGN KEY (FacultyId) REFERENCES Faculties(Id)
);

CREATE TABLE Subjects
(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE,
    DepartmentId INT NOT NULL,
    FOREIGN KEY (DepartmentId) REFERENCES Departments(Id)
);

CREATE TABLE Teachers
(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Surname NVARCHAR(100) NOT NULL,
    Salary MONEY NOT NULL CHECK (Salary > 0)
);

CREATE TABLE Groups
(
    Id INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(10) NOT NULL UNIQUE,
    Year INT NOT NULL CHECK (Year BETWEEN 1 AND 5),
    DepartmentId INT NOT NULL,
    FOREIGN KEY (DepartmentId) REFERENCES Departments(Id)
);

CREATE TABLE Lectures
(
    Id INT IDENTITY PRIMARY KEY,
    DayOfWeek INT NOT NULL CHECK (DayOfWeek BETWEEN 1 AND 7),
    LectureRoom NVARCHAR(50) NOT NULL,
    SubjectId INT NOT NULL,
    TeacherId INT NOT NULL,
    FOREIGN KEY (SubjectId) REFERENCES Subjects(Id),
    FOREIGN KEY (TeacherId) REFERENCES Teachers(Id)
);

CREATE TABLE GroupsLectures
(
    Id INT IDENTITY PRIMARY KEY,
    GroupId INT NOT NULL,
    LectureId INT NOT NULL,
    FOREIGN KEY (GroupId) REFERENCES Groups(Id),
    FOREIGN KEY (LectureId) REFERENCES Lectures(Id)
);

INSERT INTO Faculties (Name)
VALUES ('Computer Science'), ('Mathematics');

INSERT INTO Departments (Name, Financing, FacultyId)
VALUES 
('Software Development', 50000, 1),
('Applied Mathematics', 30000, 2);

INSERT INTO Subjects (Name, DepartmentId)
VALUES 
('C#', 1),
('Databases', 1),
('Algebra', 2);

INSERT INTO Teachers (Name, Surname, Salary)
VALUES 
('Dave', 'McQueen', 3000),
('Jack', 'Underhill', 3500),
('Anna', 'Smith', 2800);

INSERT INTO Groups (Name, Year, DepartmentId)
VALUES 
('CS-101', 1, 1),
('CS-102', 2, 1),
('MATH-201', 1, 2);

INSERT INTO Lectures (DayOfWeek, LectureRoom, SubjectId, TeacherId)
VALUES
(1, 'D201', 1, 1),
(2, 'D202', 2, 1),
(3, 'D201', 2, 2),
(4, 'A101', 3, 3);

INSERT INTO GroupsLectures (GroupId, LectureId)
VALUES
(1,1),(2,1),
(1,2),
(2,3),
(3,4);


SELECT COUNT(DISTINCT t.Id) AS TeachersCount
FROM Teachers t
JOIN Lectures l ON l.TeacherId = t.Id
JOIN Subjects s ON s.Id = l.SubjectId
JOIN Departments d ON d.Id = s.DepartmentId
WHERE d.Name = 'Software Development';

SELECT COUNT(*) AS LecturesCount
FROM Lectures l
JOIN Teachers t ON t.Id = l.TeacherId
WHERE t.Name = 'Dave' AND t.Surname = 'McQueen';

SELECT COUNT(*) AS LecturesCount
FROM Lectures
WHERE LectureRoom = 'D201';

SELECT LectureRoom, COUNT(*) AS LecturesCount
FROM Lectures
GROUP BY LectureRoom;

SELECT COUNT(DISTINCT g.Id) AS GroupsCount
FROM Groups g
JOIN GroupsLectures gl ON gl.GroupId = g.Id
JOIN Lectures l ON l.Id = gl.LectureId
JOIN Teachers t ON t.Id = l.TeacherId
WHERE t.Name = 'Jack' AND t.Surname = 'Underhill';

SELECT AVG(t.Salary) AS AvgSalary
FROM Teachers t
JOIN Lectures l ON l.TeacherId = t.Id
JOIN Subjects s ON s.Id = l.SubjectId
JOIN Departments d ON d.Id = s.DepartmentId
JOIN Faculties f ON f.Id = d.FacultyId
WHERE f.Name = 'Computer Science';

SELECT MIN(cnt) AS MinGroups,
       MAX(cnt) AS MaxGroups
FROM (
    SELECT COUNT(gl.GroupId) AS cnt
    FROM Groups g
    LEFT JOIN GroupsLectures gl ON gl.GroupId = g.Id
    GROUP BY g.Id
) x;

SELECT AVG(Financing) AS AvgFinancing
FROM Departments;

SELECT t.Name + ' ' + t.Surname AS FullName,
       COUNT(DISTINCT l.SubjectId) AS SubjectsCount
FROM Teachers t
LEFT JOIN Lectures l ON l.TeacherId = t.Id
GROUP BY t.Name, t.Surname;

SELECT DayOfWeek, COUNT(*) AS LecturesCount
FROM Lectures
GROUP BY DayOfWeek
ORDER BY DayOfWeek;

SELECT l.LectureRoom,
       COUNT(DISTINCT d.Id) AS DepartmentsCount
FROM Lectures l
JOIN Subjects s ON s.Id = l.SubjectId
JOIN Departments d ON d.Id = s.DepartmentId
GROUP BY l.LectureRoom;

SELECT f.Name,
       COUNT(DISTINCT s.Id) AS SubjectsCount
FROM Faculties f
JOIN Departments d ON d.FacultyId = f.Id
JOIN Subjects s ON s.DepartmentId = d.Id
GROUP BY f.Name;

SELECT t.Name + ' ' + t.Surname AS Teacher,
       l.LectureRoom,
       COUNT(*) AS LecturesCount
FROM Lectures l
JOIN Teachers t ON t.Id = l.TeacherId
GROUP BY t.Name, t.Surname, l.LectureRoom;
