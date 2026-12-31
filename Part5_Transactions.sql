-- LAB 16 Part 5: Transactions (fee payment). Test data only.
USE UAMS_Final;
GO
-- Reset so the script is repeatable
UPDATE Academic.Fee SET PaidAmount = 40000 WHERE StudentID = 'S002';
UPDATE Academic.Fee SET PaidAmount = 0 WHERE StudentID = 'S003';

SELECT '1. Before' AS Step, StudentID, PaidAmount FROM Academic.Fee;

-- Demo 1: savepoint, partial rollback, commit
BEGIN TRANSACTION;
    UPDATE Academic.Fee SET PaidAmount = PaidAmount + 10000 WHERE StudentID = 'S002';
    SELECT '2. After first payment' AS Step, PaidAmount FROM Academic.Fee WHERE StudentID = 'S002';

    SAVE TRANSACTION AfterFirstPayment;
    UPDATE Academic.Fee SET PaidAmount = PaidAmount + 20000 WHERE StudentID = 'S002';
    SELECT '3. After second payment' AS Step, PaidAmount FROM Academic.Fee WHERE StudentID = 'S002';

    ROLLBACK TRANSACTION AfterFirstPayment;
    SELECT '4. After rollback to savepoint' AS Step, PaidAmount FROM Academic.Fee WHERE StudentID = 'S002';
COMMIT TRANSACTION;
SELECT '5. After commit' AS Step, PaidAmount FROM Academic.Fee WHERE StudentID = 'S002';

-- Demo 2: complete rollback
BEGIN TRANSACTION;
    UPDATE Academic.Fee SET PaidAmount = 75000 WHERE StudentID = 'S003';
    SELECT '6. Inside transaction' AS Step, PaidAmount FROM Academic.Fee WHERE StudentID = 'S003';
ROLLBACK TRANSACTION;
SELECT '7. After full rollback' AS Step, PaidAmount FROM Academic.Fee WHERE StudentID = 'S003';
GO

/* ACID in this scenario
Atomicity:   a fee payment transaction is saved completely or not at all (Demo 2).
Consistency: CK_Fee_Paid stops PaidAmount from going below 0 or above Amount.
Isolation:   under the default READ COMMITTED level, other sessions cannot read
             an uncommitted payment as committed data; writers lock the row.
Durability:  after COMMIT the payment remains even if the server restarts,
             because it is recorded in the transaction log.
*/
