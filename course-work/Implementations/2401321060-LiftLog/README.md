# LiftLog

**Факултетен номер:** 2401321060
**Име на проекта:** LiftLog (по модела на Hevy)

## Описание

LiftLog е собствена версия на приложението Hevy за записване на силови тренировки. Потребителите
създават тренировъчни програми от упражнения, записват тренировките си серия по серия (тежест и
повторения) и следят обема и прогреса си.

Съдържание:

* `diagrams/` – концептуален модел (Chen), логически модел (Crow's Foot) и Data Warehouse модел (UML), направени в draw.io
* `database/` – база данни в MS SQL Server: 7 таблици, функция `fn_SetVolume`, съхранена процедура
  `usp_GetExerciseProgress`, тригер `trg_WorkoutSets_UpdateVolume` и тестови данни
* `power-bi/` – Power BI доклад върху отделна база `LiftLogBI`, изградена по Data Warehouse модела
  (6 таблици измерения, 3 таблици факти) с примерни данни

## Инсталация и стартиране

Необходими са MS SQL Server, SQL Server Management Studio и Power BI Desktop.

1. В SSMS изпълнете скриптовете от папка `database` по ред:
   `01_create_tables.sql`, `02_function_procedure_trigger.sql`, `03_insert_data.sql`,
   `04_powerbi_database.sql` (отделна база `LiftLogBI` за Power BI).
2. Пример за процедурата: `EXEC usp_GetExerciseProgress @UserId = 1, @ExerciseId = 1;`
3. Отворете `power-bi/LiftLog.pbip` с Power BI Desktop и натиснете **Refresh**.
   Ако сървърът не е `localhost`, сменете го от **Transform data → Edit parameters**.
