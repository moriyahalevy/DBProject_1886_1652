
USE HospitalHRDB;

-- Delete Query 4 (מסך מעקב הכשרות):
-- מוחק רישומי הכשרה ישנים של עובדים שבהם הציון היה נמוך מ-75
-- והקורס הסתיים לפני תאריך מסוים.
DELETE FROM EMPLOYEETRAINING
WHERE Grade < 75.00
  AND EmployeeID > 0
  AND CompletionDate < '2026-01-01';


-- Delete Query 5 (מסך ניהול שיבוצים):
-- מסיר שיוכי משמרות היסטוריים של עובדים שאינם פעילים עוד במערכת.
DELETE es FROM EMPLOYEESHIFT es
JOIN EMPLOYEE e ON es.EmployeeID = e.EmployeeID
WHERE e.Status NOT IN ('Active', 'On Leave')
  AND es.EmployeeID > 0;


-- Delete Query 6 (מסך שכר ותגמולים):
-- מוחק רשומות שכר ישנות מאוד.
DELETE FROM PAYROLL
WHERE PayPeriodEnd < '2025-12-01'
  AND PayrollID > 0;
