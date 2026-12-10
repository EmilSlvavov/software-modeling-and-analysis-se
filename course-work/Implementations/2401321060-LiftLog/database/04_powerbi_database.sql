-- LiftLogBI: отделна база за Power BI по Data Warehouse модела (03_data_warehouse_uml)
-- 6 таблици измерения, 3 таблици факти, примерни (stub) данни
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

-- Измерения
CREATE TABLE DimDate (
    DateKey   INT PRIMARY KEY,          -- ГГГГММДД
    FullDate  DATE         NOT NULL,
    [Year]    INT          NOT NULL,
    [Month]   INT          NOT NULL,
    DayOfWeek NVARCHAR(20) NOT NULL
);

CREATE TABLE DimTime (
    TimeKey INT PRIMARY KEY,
    [Hour]  INT          NOT NULL,
    DayPart NVARCHAR(20) NOT NULL
);

CREATE TABLE DimUser (
    UserKey  INT PRIMARY KEY,
    UserId   INT          NOT NULL,
    Username NVARCHAR(50) NOT NULL,
    Country  NVARCHAR(50) NULL,
    AgeGroup NVARCHAR(20) NULL
);

CREATE TABLE DimRoutine (
    RoutineKey INT PRIMARY KEY,
    RoutineId  INT           NOT NULL,
    Name       NVARCHAR(100) NOT NULL
);

CREATE TABLE DimExercise (
    ExerciseKey INT PRIMARY KEY,
    ExerciseId  INT           NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    Equipment   NVARCHAR(50)  NULL
);

CREATE TABLE DimMuscleGroup (
    MuscleGroupKey INT PRIMARY KEY,
    Name           NVARCHAR(50) NOT NULL
);

-- Факти
CREATE TABLE FactWorkout (
    WorkoutKey      INT PRIMARY KEY,
    DateKey         INT NOT NULL REFERENCES DimDate(DateKey),
    TimeKey         INT NOT NULL REFERENCES DimTime(TimeKey),
    UserKey         INT NOT NULL REFERENCES DimUser(UserKey),
    RoutineKey      INT NULL     REFERENCES DimRoutine(RoutineKey),
    DurationMinutes INT NOT NULL,
    TotalVolume     DECIMAL(10,2) NOT NULL DEFAULT 0,
    SetCount        INT NOT NULL DEFAULT 0
);

CREATE TABLE FactExerciseSet (
    SetKey         INT IDENTITY(1,1) PRIMARY KEY,
    DateKey        INT NOT NULL REFERENCES DimDate(DateKey),
    UserKey        INT NOT NULL REFERENCES DimUser(UserKey),
    ExerciseKey    INT NOT NULL REFERENCES DimExercise(ExerciseKey),
    MuscleGroupKey INT NOT NULL REFERENCES DimMuscleGroup(MuscleGroupKey),
    WeightKg       DECIMAL(6,2)  NOT NULL,
    Reps           INT           NOT NULL,
    Volume         DECIMAL(10,2) NOT NULL
);

CREATE TABLE FactRoutineExercise (
    RoutineExerciseKey INT IDENTITY(1,1) PRIMARY KEY,
    DateKey     INT NOT NULL REFERENCES DimDate(DateKey),
    UserKey     INT NOT NULL REFERENCES DimUser(UserKey),
    RoutineKey  INT NOT NULL REFERENCES DimRoutine(RoutineKey),
    ExerciseKey INT NOT NULL REFERENCES DimExercise(ExerciseKey),
    TargetSets  INT NOT NULL
);
GO

-- Данни за измеренията
WITH N AS (SELECT TOP (153) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n FROM sys.all_objects),
D AS (SELECT DATEADD(DAY, n, CAST('2026-07-01' AS DATE)) AS d FROM N)
INSERT INTO DimDate (DateKey, FullDate, [Year], [Month], DayOfWeek)
SELECT YEAR(d) * 10000 + MONTH(d) * 100 + DAY(d), d, YEAR(d), MONTH(d),
       CHOOSE(DATEDIFF(DAY, '19000101', d) % 7 + 1,
              N'Понеделник', N'Вторник', N'Сряда', N'Четвъртък', N'Петък', N'Събота', N'Неделя')
FROM D;

WITH H AS (SELECT TOP (24) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS h FROM sys.all_objects)
INSERT INTO DimTime (TimeKey, [Hour], DayPart)
SELECT h, h, CASE WHEN h BETWEEN 5 AND 11 THEN N'Сутрин'
                  WHEN h BETWEEN 12 AND 17 THEN N'Следобед'
                  WHEN h BETWEEN 18 AND 22 THEN N'Вечер'
                  ELSE N'Нощ' END
FROM H;

INSERT INTO DimUser (UserKey, UserId, Username, Country, AgeGroup) VALUES
(1, 1, N'stub_user_1', N'България',       N'25-34'),
(2, 2, N'stub_user_2', N'България',       N'18-24'),
(3, 3, N'stub_user_3', N'Германия',       N'25-34'),
(4, 4, N'stub_user_4', N'Великобритания', N'35-44'),
(5, 5, N'stub_user_5', N'Гърция',         N'18-24');

INSERT INTO DimRoutine (RoutineKey, RoutineId, Name) VALUES
(1, 1, N'Push'), (2, 2, N'Pull'), (3, 3, N'Full Body'), (4, 4, N'Legs'), (5, 5, N'Upper Body');

INSERT INTO DimMuscleGroup (MuscleGroupKey, Name) VALUES
(1, N'Гърди'), (2, N'Гръб'), (3, N'Крака'), (4, N'Рамене'), (5, N'Ръце'), (6, N'Корем');

INSERT INTO DimExercise (ExerciseKey, ExerciseId, Name, Equipment) VALUES
(1,  1,  N'Bench Press',            N'Щанга'),
(2,  2,  N'Incline Dumbbell Press', N'Дъмбели'),
(3,  3,  N'Pull Up',                N'Лост'),
(4,  4,  N'Barbell Row',            N'Щанга'),
(5,  5,  N'Squat',                  N'Щанга'),
(6,  6,  N'Deadlift',               N'Щанга'),
(7,  7,  N'Overhead Press',         N'Щанга'),
(8,  8,  N'Lateral Raise',          N'Дъмбели'),
(9,  9,  N'Biceps Curl',            N'Дъмбели'),
(10, 10, N'Plank',                  N'Собствено тегло');

-- Програми и упражненията в тях (собственик и дата на създаване)
INSERT INTO FactRoutineExercise (DateKey, UserKey, RoutineKey, ExerciseKey, TargetSets) VALUES
(20260701, 1, 1, 1, 4), (20260701, 1, 1, 2, 3), (20260701, 1, 1, 7, 3), (20260701, 1, 1, 8, 3),
(20260701, 1, 2, 3, 4), (20260701, 1, 2, 4, 3), (20260701, 1, 2, 9, 3),
(20260712, 2, 3, 5, 3), (20260712, 2, 3, 1, 3), (20260712, 2, 3, 4, 3),
(20260805, 3, 4, 5, 4), (20260805, 3, 4, 6, 3), (20260805, 3, 4, 10, 3),
(20260901, 4, 5, 1, 3), (20260901, 4, 5, 3, 3), (20260901, 4, 5, 7, 3), (20260901, 4, 5, 9, 3);
GO

-- Тренировки: потребителите се присъединяват постепенно и тренират с различна честота
CREATE TABLE #U (UserKey INT, StartDate DATE, StepDays INT, BaseHour INT);
INSERT INTO #U VALUES
(1, '2026-07-01', 3, 18), (2, '2026-07-12', 4, 7), (3, '2026-08-05', 4, 12),
(4, '2026-09-01', 5, 19), (5, '2026-10-01', 3, 17);

WITH N AS (SELECT TOP (153) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n FROM sys.all_objects),
W AS (
    SELECT u.UserKey, n.n, DATEADD(DAY, n.n, u.StartDate) AS d, u.BaseHour + n.n % 3 - 1 AS h
    FROM #U u JOIN N n ON n.n % u.StepDays = 0
    WHERE DATEADD(DAY, n.n, u.StartDate) <= '2026-11-30'
)
INSERT INTO FactWorkout (WorkoutKey, DateKey, TimeKey, UserKey, RoutineKey, DurationMinutes)
SELECT ROW_NUMBER() OVER (ORDER BY d, UserKey),
       YEAR(d) * 10000 + MONTH(d) * 100 + DAY(d),
       h,
       UserKey,
       CASE UserKey WHEN 1 THEN 1 + (n / 3) % 2 WHEN 2 THEN 3 WHEN 3 THEN 4 WHEN 4 THEN 5 ELSE 3 END,
       45 + (n * 7 + UserKey * 11) % 35
FROM W;

-- Серии: 3 серии на всяко упражнение от програмата, с постепенно увеличаване на тежестта
CREATE TABLE #E (ExerciseKey INT, MuscleGroupKey INT, BaseKg DECIMAL(6,2));
INSERT INTO #E VALUES
(1, 1, 60), (2, 1, 24), (3, 2, 75), (4, 2, 55), (5, 3, 80),
(6, 3, 100), (7, 4, 40), (8, 4, 10), (9, 5, 14), (10, 6, 20);

WITH S AS (SELECT TOP (3) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS s FROM sys.all_objects),
X AS (
    SELECT w.WorkoutKey, w.DateKey, w.UserKey, e.ExerciseKey, e.MuscleGroupKey, S.s,
           CAST(ROUND(e.BaseKg * (1 + 0.05 * DATEDIFF(DAY, u.StartDate, d.FullDate) / 30.0)
                      * (0.85 + 0.1 * (w.UserKey % 3)) / 2.5, 0) * 2.5 AS DECIMAL(6,2)) AS WeightKg,
           6 + (w.WorkoutKey + e.ExerciseKey * 3 + S.s) % 7 AS Reps
    FROM FactWorkout w
    JOIN #U u ON u.UserKey = w.UserKey
    JOIN DimDate d ON d.DateKey = w.DateKey
    JOIN FactRoutineExercise re ON re.RoutineKey = w.RoutineKey
    JOIN #E e ON e.ExerciseKey = re.ExerciseKey
    CROSS JOIN S
)
SELECT * INTO #S FROM X;

INSERT INTO FactExerciseSet (DateKey, UserKey, ExerciseKey, MuscleGroupKey, WeightKg, Reps, Volume)
SELECT DateKey, UserKey, ExerciseKey, MuscleGroupKey, WeightKg, Reps, WeightKg * Reps
FROM #S ORDER BY WorkoutKey, ExerciseKey, s;

UPDATE w SET TotalVolume = x.Volume, SetCount = x.Sets
FROM FactWorkout w
JOIN (SELECT WorkoutKey, SUM(WeightKg * Reps) AS Volume, COUNT(*) AS Sets FROM #S GROUP BY WorkoutKey) x
  ON x.WorkoutKey = w.WorkoutKey;

DROP TABLE #S, #E, #U;
GO
