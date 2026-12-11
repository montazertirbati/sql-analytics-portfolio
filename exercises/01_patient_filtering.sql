-- Exercise 1: filtering, NULLs, text, dates, and a reversible update.
-- Adapted from the author's Hospital homework. Uses synthetic data only.
USE SQLPortfolioDemo;
GO
SET NOCOUNT ON;
SELECT first_name, last_name, gender FROM dbo.Patients WHERE gender = 'M' ORDER BY patient_id;
SELECT first_name, last_name FROM dbo.Patients WHERE allergies IS NULL ORDER BY patient_id;
SELECT first_name FROM dbo.Patients WHERE first_name LIKE N'C%' ORDER BY patient_id;
-- Prompt asks NKA -> NULL; the original homework performed the reverse update.
-- Roll back so later exercises see the same fixture.
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Patients SET allergies = NULL WHERE allergies = N'NKA';
    SELECT patient_id, allergies FROM dbo.Patients WHERE allergies IS NULL ORDER BY patient_id;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
SELECT first_name, last_name FROM dbo.Patients WHERE weight BETWEEN 100 AND 120 ORDER BY patient_id;
SELECT CONCAT(first_name, N' ', last_name) AS FullName FROM dbo.Patients ORDER BY patient_id;
-- Half-open date range retains potential index use on birth_date.
SELECT COUNT(*) AS BornIn2010 FROM dbo.Patients WHERE birth_date >= '20100101' AND birth_date < '20110101';
SELECT * FROM dbo.Patients WHERE patient_id IN (1,45,534,879,1000) ORDER BY patient_id;
SELECT first_name, last_name, birth_date FROM dbo.Patients WHERE height > 160 AND weight > 70 ORDER BY patient_id;
