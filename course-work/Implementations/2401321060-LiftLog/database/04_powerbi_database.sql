-- LiftLogBI: отделна база за Power BI доклада, с примерни (stub) данни
USE master;
GO
IF DB_ID('LiftLogBI') IS NOT NULL
BEGIN
    ALTER DATABASE LiftLogBI SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LiftLogBI;
END
GO
CREATE DATABASE LiftLogBI;
GO
USE LiftLogBI;
GO

-- само колоните, които докладът използва
CREATE TABLE Users (
    UserId   INT PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL,
    Country  NVARCHAR(50) NULL
);

CREATE TABLE MuscleGroups (
    MuscleGroupId INT PRIMARY KEY,
    Name          NVARCHAR(50) NOT NULL
);

CREATE TABLE Exercises (
    ExerciseId    INT PRIMARY KEY,
    Name          NVARCHAR(100) NOT NULL,
    MuscleGroupId INT NOT NULL REFERENCES MuscleGroups(MuscleGroupId)
);

CREATE TABLE Workouts (
    WorkoutId   INT PRIMARY KEY,
    UserId      INT NOT NULL REFERENCES Users(UserId),
    StartTime   DATETIME2 NOT NULL,
    TotalVolume DECIMAL(10,2) NOT NULL DEFAULT 0
);

CREATE TABLE WorkoutSets (
    SetId      INT IDENTITY(1,1) PRIMARY KEY,
    WorkoutId  INT NOT NULL REFERENCES Workouts(WorkoutId),
    ExerciseId INT NOT NULL REFERENCES Exercises(ExerciseId),
    WeightKg   DECIMAL(6,2) NOT NULL,
    Reps       INT NOT NULL
);
GO

INSERT INTO Users (UserId, Username, Country) VALUES
(1, N'stub_user_1', N'България'),
(2, N'stub_user_2', N'България'),
(3, N'stub_user_3', N'Германия'),
(4, N'stub_user_4', N'Великобритания'),
(5, N'stub_user_5', N'Гърция');

INSERT INTO MuscleGroups (MuscleGroupId, Name) VALUES
(1, N'Гърди'), (2, N'Гръб'), (3, N'Крака'), (4, N'Рамене'), (5, N'Ръце'), (6, N'Корем');

INSERT INTO Exercises (ExerciseId, Name, MuscleGroupId) VALUES
(1, N'Bench Press', 1),
(2, N'Pull Up', 2),
(3, N'Squat', 3),
(4, N'Overhead Press', 4),
(5, N'Biceps Curl', 5),
(6, N'Plank', 6);

-- 50 тренировки (юли – ноември 2026), разпределени между потребителите
WITH N AS (SELECT TOP (50) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects)
INSERT INTO Workouts (WorkoutId, UserId, StartTime)
SELECT n,
       (n * 7) % 5 + 1,
       DATEADD(HOUR, 8 + (n % 12), DATEADD(DAY, n * 3, CAST('2026-07-01' AS DATETIME2)))
FROM N;

-- 4 серии на тренировка с примерни тежести и повторения
WITH S AS (SELECT TOP (4) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS s FROM sys.all_objects)
INSERT INTO WorkoutSets (WorkoutId, ExerciseId, WeightKg, Reps)
SELECT w.WorkoutId,
       (w.WorkoutId + S.s) % 6 + 1,
       20 + ((w.WorkoutId * 13 + S.s * 7) % 9) * 10,
       5 + (w.WorkoutId + S.s) % 8
FROM Workouts w CROSS JOIN S;

UPDATE w SET TotalVolume = x.Volume
FROM Workouts w
JOIN (SELECT WorkoutId, SUM(WeightKg * Reps) AS Volume FROM WorkoutSets GROUP BY WorkoutId) x
  ON x.WorkoutId = w.WorkoutId;
GO
