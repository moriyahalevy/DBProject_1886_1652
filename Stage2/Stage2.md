

--------------------------------------------------SELECT queries--------------------------------------------------

-- -------------------------------------------------------------------------
-- 1. מסך ניהול עובדים ופרטים אישיים
-- * **שאילתה 1 (ניהול עובדים):** שולפת את הפרטים האישיים של העובדים בשילוב עם שם המחלקה ותואר התפקיד שלהם, ומציגה תמונת מצב מפורטת לצורך מסך הניהול (ללא מזהים בלבד, אלא עם נתונים מפורשים).
-- -------------------------------------------------------------------------
SELECT 
    e.FirstName, 
    e.LastName, 
    d.DepartmentName, 
    r.RoleName, 
    e.Status
FROM EMPLOYEE e
JOIN DEPARTMENT d ON e.DepartmentID = d.DepartmentID
JOIN ROLE r ON e.RoleID = r.RoleID
ORDER BY e.LastName, e.FirstName;

![תוצאת שאילתה 1 ](Stage2\צילומי מסך\Query1.png)

-- -------------------------------------------------------------------------
-- 2. מסך שיבוץ ולוח זמנים מחלקתי
-- * **שאילתה 2 (לוח זמנים ושיבוצים):** מציגה את המשמרות המחלקתיות תוך כדי פירוק מתקדם של תאריך המשמרת לשנה, חודש ויום נפרדים, וממוינת מהחדש ישן.
-- -------------------------------------------------------------------------
SELECT 
    d.DepartmentName, 
    d.Building, 
    s.ShiftDate,
    YEAR(s.ShiftDate) AS ShiftYear,
    MONTH(s.ShiftDate) AS ShiftMonth,
    DAY(s.ShiftDate) AS ShiftDay,
    s.ShiftType
FROM SHIFT s
JOIN DEPARTMENT d ON s.DepartmentID = d.DepartmentID
ORDER BY s.ShiftDate DESC;

![תוצאת שאילתה 2 ](Stage2\צילומי מסך\Query2.png)


-- -------------------------------------------------------------------------
-- 3. מסך מעקב הכשרות וקורסים לעובד
-- * **שאילתה 3 (מעקב הכשרות):** עוקבת אחר הקורסים המקצועיים שעברו העובדים, כולל שם הספק, תאריך השלמת הקורס והציון הסופי שהתקבל.
-- -------------------------------------------------------------------------
SELECT 
    e.FirstName, 
    e.LastName, 
    tc.CourseName, 
    tc.Provider, 
    et.Grade, 
    et.CompletionDate
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
JOIN TRAININGCOURSE tc ON et.CourseID = tc.CourseID
ORDER BY et.CompletionDate DESC;

![תוצאת שאילתה 3 ](Stage2\צילומי מסך\Query3.png)

-- -------------------------------------------------------------------------
-- 4. מסך שכר ותגמולים היסטורי
-- * **שאילתה 4 (היסטוריית שכר):** מציגה את נתוני השכר ההיסטוריים (ברוטו ונטו) של העובדים עבור תקופות השכר השונות במערכת.
-- -------------------------------------------------------------------------
SELECT 
    e.FirstName, 
    e.LastName, 
    p.PayPeriodStart, 
    p.PayPeriodEnd, 
    p.GrossSalary, 
    p.NetSalary
FROM EMPLOYEE e
JOIN PAYROLL p ON e.EmployeeID = p.EmployeeID
ORDER BY p.PayPeriodStart DESC;

![תוצאת שאילתה 4 ](Stage2\צילומי מסך\Query4.png)

-- =========================================================================
-- PAIRWISE EQUIVALENT QUERIES (Queries 5-8: Form A vs Form B)
-- Note: Queries 5a & 5b, 6a & 6b, 7a & 7b, 8a & 8b return identical results.
-- =========================================================================

-- -------------------------------------------------------------------------
-- 5א / 5ב. איתור עובדים שביצעו לפחות משמרת אחת
-- * מחזירות תוצאות זהות לחלוטין!
-- * **שאילתות 5א ו-5b:** מאתרות את כל העובדים ששובצו וביצעו לפחות משמרת אחת במערכת. נבחנו בשתי גישות שונות (מימוש באמצעות JOIN מול שימוש ב-IN Subquery) להשוואת מבנה וביצועים.
-- -------------------------------------------------------------------------

-- Query 5a (JOIN version)
SELECT DISTINCT 
    e.EmployeeID, 
    e.FirstName, 
    e.LastName
FROM EMPLOYEE e
JOIN EMPLOYEESHIFT es ON e.EmployeeID = es.EmployeeID
ORDER BY e.EmployeeID;

![תוצאת שאילתה 5א ](Stage2\צילומי מסך\Query5a.png)

-- Query 5b (Subquery version - Equivalent to 5a)
SELECT 
    e.EmployeeID, 
    e.FirstName, 
    e.LastName
FROM EMPLOYEE e
WHERE e.EmployeeID IN (
    SELECT es.EmployeeID 
    FROM EMPLOYEESHIFT es
)
ORDER BY e.EmployeeID;

![תוצאת שאילתה 5ב ](Stage2\צילומי מסך\Query5b.png)

**שאילתות 5א ו-5ב (`JOIN + DISTINCT` מול `IN Subquery`):**
* **ההבדל:** צורה 5א מחברת את טבלת העובדים לטבלת השיבוצים (`JOIN`) ומסננת כפילויות באמצעות `DISTINCT`. צורה 5ב בודקת באמצעות תת-שאילתא (`IN`) אילו מזהי עובדים מופיעים בטבלת השיבוצים.
* **מה יותר יעיל ומדוע:** **`IN` (צורה 5ב)** לרוב יעילה יותר במקרה זה. `JOIN` יוצר מכפלה של כל המשמרות של כל עובד ולאחר מכן נדרש לבצע מיון או גיבוב (Sort/Hash) יקר כדי להסיר כפילויות עם `DISTINCT`. לעומת זאת, `IN` בודק שייכות מול רשימת המזהים בלי לשכפל רשומות מלכתחילה.


-- -------------------------------------------------------------------------
-- 6א / 6b. הצגת מחלקות שיש להן משמרות פעילות
-- * מחזירות תוצאות זהות לחלוטין!
-- * **שאילתות 6a ו-6b:** מציגות את המחלקות שקיימות להן משמרות פעילות במערכת, באמצעות השוואה בין מבנה JOIN מול בדיקת קיום תנאי בשיטת EXISTS.
-- -------------------------------------------------------------------------

-- Query 6a (JOIN version)
SELECT DISTINCT 
    d.DepartmentID, 
    d.DepartmentName, 
    d.Phone
FROM DEPARTMENT d
JOIN SHIFT s ON d.DepartmentID = s.DepartmentID
ORDER BY d.DepartmentID;

![תוצאת שאילתה 6א ](Stage2\צילומי מסך\Query6a.png)

-- Query 6b (EXISTS version - Equivalent to 6a)
SELECT 
    d.DepartmentID, 
    d.DepartmentName, 
    d.Phone
FROM DEPARTMENT d
WHERE EXISTS (
    SELECT 1 
    FROM SHIFT s 
    WHERE s.DepartmentID = d.DepartmentID
)
ORDER BY d.DepartmentID;

![תוצאת שאילתה 6ב ](Stage2\צילומי מסך\Query6b.png)

**שאילתות 6א ו-6ב (`JOIN + DISTINCT` מול `EXISTS`):**
* **ההבדל:** צורה 6א מבצעת חיבור מלא בין טבלת המחלקות לטבלת המשמרות ומנקה כפילויות. צורה 6ב משתמשת באופרטור `EXISTS` עם תת-שאילתא מתואמת (Correlated Subquery) שבודקת קיום של משמרת אחת לפחות לכל מחלקה.
* **מה יותר יעיל ומדוע:** **`EXISTS` (צורה 6ב)** יעילה משמעותית. אופרטור `EXISTS` עובד בשיטת Short-Circuit — ברגע שהוא מוצא התאמה ראשונה בודדת בטבלת המשמרות עבור מחלקה מסוימת, הוא עוצר את הסריקה לאותה מחלקה ועובר לבאה. `JOIN` לעומת זאת ממשיך לסרוק ולחבר את כל אלפי המשמרות של המחלקה ורק בסוף מסנן כפילויות.


-- -------------------------------------------------------------------------
-- 7א / 7b. סיכום מספר העובדים בכל מחלקה
-- * מחזירות תוצאות זהות לחלוטין!
-- * **שאילתות 7a ו-7b:** מסכמות את סגן העובדים המשויכים לכל מחלקה (כולל מחלקות ריקות), מוצגות באמצעות GROUP BY ישיר מול שימוש בטבלה נגזרת (Derived Table).
-- -------------------------------------------------------------------------

-- Query 7a (GROUP BY version)
SELECT 
    d.DepartmentName, 
    COUNT(e.EmployeeID) AS EmployeeCount
FROM DEPARTMENT d
LEFT JOIN EMPLOYEE e ON d.DepartmentID = e.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName
ORDER BY EmployeeCount DESC;

![תוצאת שאילתה 7א ](Stage2\צילומי מסך\Query7a.png)

-- Query 7b (Derived Table version - Equivalent to 7a)
SELECT 
    dept_summary.DepartmentName, 
    dept_summary.EmpCount AS EmployeeCount
FROM (
    SELECT 
        d.DepartmentName, 
        COUNT(e.EmployeeID) AS EmpCount
    FROM DEPARTMENT d
    LEFT JOIN EMPLOYEE e ON d.DepartmentID = e.DepartmentID
    GROUP BY d.DepartmentID, d.DepartmentName
) AS dept_summary
ORDER BY EmployeeCount DESC;

![תוצאת שאילתה 7ב ](Stage2\צילומי מסך\Query7b.png)

**שאילתות 7א ו-7ב (`GROUP BY` ישיר מול `Derived Table`):**
* **ההבדל:** צורה 7א מבצעת קיבוץ (`GROUP BY`) וספירה ישירות על תוצאת ה-`LEFT JOIN`. צורה 7ב עוטפת את החישוב בטבלה נגזרת (תת-שאילתא ב-`FROM`) ומבצעת שליפה חיצונית נוספת מעליה.
* **מה יותר יעיל ומדוע:** **`GROUP BY` ישיר (צורה 7א)** עדיף ויעיל יותר. למרות שהאופטימייזר של MySQL יודע לעיתים למזג טבלאות נגזרות פשוטות, יצירת Derived Table עלולה לאלץ את השרת לייצר טבלה זמנית בזיכרון (Materialization) ולקרוא ממנה שוב, בעוד ששליפה ישירה מבצעת את הקיבוץ והמיון במעבר אחד נקי.


-- -------------------------------------------------------------------------
-- 8א / 8b. קורסים שבהם עובדים קיבלו ציון עובר מעל 80
-- * מחזירות תוצאות זהות לחלוטין!
-- * **שאילתות 8a ו-8b:** שולפות את נתוני ההכשרות שבהם עובדים הגיעו לציון גבוה מ-80, באמצעות השוואה בין ריבוי JOIN-ים לבין תת-שאילתא סקלרית (Scalar Subquery) בתוך שורת ה-SELECT.
-- -------------------------------------------------------------------------

-- Query 8a (Multi-JOIN version)
SELECT 
    e.FirstName, 
    e.LastName, 
    tc.CourseName, 
    et.Grade
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
JOIN TRAININGCOURSE tc ON et.CourseID = tc.CourseID
WHERE et.Grade > 80
ORDER BY et.Grade DESC;

![תוצאת שאילתה 8א ](Stage2\צילומי מסך\Query8a.png)

-- Query 8b (Nested Subquery version - Equivalent to 8a)
SELECT 
    e.FirstName, 
    e.LastName, 
    (SELECT tc.CourseName FROM TRAININGCOURSE tc WHERE tc.CourseID = et.CourseID) AS CourseName, 
    et.Grade
FROM EMPLOYEE e
JOIN EMPLOYEETRAINING et ON e.EmployeeID = et.EmployeeID
WHERE et.Grade > 80
ORDER BY et.Grade DESC;

![תוצאת שאילתה 8ב ](Stage2\צילומי מסך\Query8b.png)

**שאילתות 8א ו-8ב (`Multi-JOIN` מול `Scalar Subquery` ב-`SELECT`):**
* **ההבדל:** צורה 8א מחברת את שלוש הטבלאות (`EMPLOYEE`, `EMPLOYEETRAINING`, `TRAININGCOURSE`) בבת אחת באמצעות `JOIN`. צורה 8ב מחברת רק שתי טבלאות ומריצה תת-שאילתא סקלרית בתוך סעיף ה-`SELECT` כדי לשלוף את שם הקורס.
* **מה יותר יעיל ומדוע:** **`Multi-JOIN` (צורה 8א)** יעילה בהרבה. תת-שאילתא סקלרית בתוך ה-`SELECT` רצה מחדש עבור **כל שורה** שחוזרת בתוצאה (תופעה המכונה N+1 או Row-by-Row execution). לעומת זאת, `JOIN` מאפשר למנוע מסד הנתונים לבצע חיבור מבוסס אינדקסים (Hash Join או Nested Loop ממוטב) בסט אחד של פעולות.


--------------------------------------------------UPDATE queries--------------------------------------------------

-- 1. מסך ניהול עובדים - עדכון סטטוס עובד ל-"On Leave" עבור עובדים מחלקה מסוימת
-- * **Update Query 1 (מסך ניהול עובדים):** מעדכן את הסטטוס של כל העובדים במחלקת חדר המיון (Emergency - DepartmentID = 2) ל-"On Leave" בעקבות שינוי ארגוני.
UPDATE EMPLOYEE 
SET Status = 'On Leave' 
WHERE DepartmentID = 1 
  AND Status = 'Active';

![מצב טבלת עובדים לפני עדכון 1](Stage2/צילומי מסך/UpdateEmployeeBefore.png)
![מצב טבלת עובדים אחרי עדכון 1](Stage2/צילומי מסך/UpdateEmployeeAfter.png)

-- 2. מסך שכר ותגמולים - עדכון שכר ברוטו (העלאת שכר גלובלית) לתפקיד רופא
-- * **Update Query 2 (מסך שכר ותגמולים):** מעדכן את שכר הבסיס בטבלת התפקידים (ROLE) עבור רופאים (RoleID = 2) בתוספת של 10%, ומעדכן בהתאמה את נתוני השכר הפעילים בטבלת השכר (PAYROLL).
UPDATE PAYROLL p
JOIN EMPLOYEE e ON p.EmployeeID = e.EmployeeID
SET p.GrossSalary = p.GrossSalary + 1000,
    p.NetSalary = p.NetSalary + 800
WHERE e.RoleID = 2 
  AND p.PayPeriodEnd >= '2025-11-01';

![מצב טבלת שכר לפני עדכון 2](Stage2/צילומי מסך/UpdatePayrollBefore.png)
![מצב טבלת שכר אחרי עדכון 2](Stage2/צילומי מסך/UpdatePayrollAfter.png)

-- 3. מסך שיבוץ ולוח זמנים - דחיית/עדכון סוג משמרת למשמרות חירום בתאריך מסוים
-- * **Update Query 3 (מסך שיבוץ משמרות):** מעדכן את סוג המשמרת ל-"Night" עבור כל המשמרות המתוכננות במחלקת הילדים UPDATE SHIFT 
SET ShiftType = 'Night' 
WHERE DepartmentID = 1 
  AND ShiftDate = (SELECT min_date FROM (SELECT MIN(ShiftDate) AS min_date FROM SHIFT WHERE DepartmentID = 1) AS tmp);

![מצב טבלת משמרות לפני עדכון 3](Stage2/צילומי מסך/UpdateShiftBefore.png)
![מצב טבלת משמרות אחרי עדכון 3](Stage2/צילומי מסך/UpdateShiftAfter.png)

  --------------------------------------------------DELETE queries------------------------------------------------

-- * **Delete Query 4 (מסך מעקב הכשרות):** מוחק רישומי הכשרה ישנים של עובדים שבהם הציון היה נמוך מ-75 (נכשל) והקורס הסתיים לפני תאריך מסוים.
DELETE FROM EMPLOYEETRAINING 
WHERE Grade < 75.00 AND EmployeeID > 0
  AND CompletionDate < '2026-01-01';

![מצב טבלת הכשרות לפני מחיקה 1](Stage2/צילומי מסך/DeleteEMPLOYEETRAININGBefore.png)
![מצב טבלת הכשרות אחרי מחיקה 1](Stage2/צילומי מסך/DeleteEMPLOYEETRAININGAfter.png)

-- 5. מסך ניהול שיבוצים - מחיקת שיבוצי משמרות היסטוריים של עובדים שאינם פעילים
-- * **Delete Query 5 (מסך ניהול שיבוצים):** מסיר שיוכי משמרות (EMPLOYEESHIFT) ישנים עבור עובדים שסטטוס העסוקה שלהם אינו פעיל עוד במערכת (למשל "Terminated" או "Resigned").
DDELETE es FROM EMPLOYEESHIFT es
JOIN EMPLOYEE e ON es.EmployeeID = e.EmployeeID
WHERE e.Status NOT IN ('Active', 'On Leave')
  AND es.EmployeeID > 0;

![מצב טבלת שיבוצי משמרות לפני מחיקה 2](Stage2/צילומי מסך/DeleteEMPLOYEESHIFTBefore.png)
![מצב טבלת שיבוצי משמרות אחרי מחיקה 2](Stage2/צילומי מסך/DeleteEMPLOYEESHIFTAfter.png)

-- 6. מסך שכר - מחיקת היסטוריית שכר ישנה מאוד שנסגרה לפני שנים עברו
-- * **Delete Query 6 (מסך שכר ותגמולים):** מוחק רשומות שכר ישנות מאוד (תקופות שכר שהסתיימו לפני שנת 2024) לצורך DELETE FROM PAYROLL 
WHERE PayPeriodEnd < '2025-12-01'
  AND PayrollID > 0;

![מצב טבלת שכר לפני מחיקה 3](Stage2/צילומי מסך/DeletePAYROLLBefore.png)
![מצב טבלת שכר אחרי מחיקה 3](Stage2/צילומי מסך/DeletePAYROLLAfter.png)

  --------------------------------------------------Constrains------------------------------------------------

במסגרת הבטחת שלמות הנתונים במסד הנתונים `HospitalHRDB`, הוגדרו אילוצי `CHECK` ברמת ה-Database. להלן הפירוט לכל אילוץ, כולל פקודת ההגדרה ותוצאת ניסיון ההפרה של האילוץ:

-- -------------------------------------------------------------------------
-- אילוץ 1: טווח ציוני הכשרה (CHK_Grade_Range)
-- תיאור השינוי: הוספת אילוץ המבטיח שציון הקורס תמיד יהיה בין 0 ל-100.
-- -------------------------------------------------------------------------
ALTER TABLE EMPLOYEETRAINING
ADD CONSTRAINT CHK_Grade_Range CHECK (Grade >= 0.00 AND Grade <= 100.00);

![אילוץ 1 - טווח ציוני הכשרה](Stage2/צילומי מסך/ALTEREMPLOYEETRAINING.png)

-- -------------------------------------------------------------------------
-- אילוץ 2: סטטוס עובד תקין (CHK_Employee_Status)
-- תיאור השינוי: מגביל את סטטוס העובד לערכים מוגדרים מראש בלבד.
-- -------------------------------------------------------------------------
ALTER TABLE EMPLOYEE
ADD CONSTRAINT CHK_Employee_Status 
CHECK (Status IN ('Active', 'On Leave', 'Terminated', 'Resigned'));

![אילוץ 2 - סטטוס עובד תקין](Stage2/צילומי מסך/ALTEREMPLOYEE.png)

-- -------------------------------------------------------------------------
-- אילוץ 3: שכר חיובי (CHK_Positive_Salary)
-- תיאור השינוי: מוודא ששכר הברוטו והנטו של עובד יהיו תמיד גדולים מאפס.
-- -------------------------------------------------------------------------
ALTER TABLE PAYROLL
ADD CONSTRAINT CHK_Positive_Salary CHECK (GrossSalary > 0 AND NetSalary > 0);

![אילוץ 3 - שכר חיובי](Stage2/צילומי מסך/ALTERPAYROLL.png)

-- =========================================================================
-- 4. בדיקת טרנזקציות (Transactions - COMMIT & ROLLBACK)
-- =========================================================================
-- תיאור החלק:
-- טרנזקציה מבטיחה שרצף פעולות (למשל עדכון שכר לכמה עובדים במקביל) יבוצע במלואו 
-- או יימנע לחלוטין במקרה של תקלה. כך נמנע מצב של נתונים חלקיים או פגומים במסד.

-- -------------------------------------------------------------------------
--  טרנזקציה שמסתיימת בהצלחה ונשמרת (COMMIT)
-- -------------------------------------------------------------------------
START TRANSACTION;

-- ביצוע עדכון שכר תקין לשני עובדים
UPDATE PAYROLL SET GrossSalary = GrossSalary + 1000 WHERE PayrollID = 36;
UPDATE PAYROLL SET GrossSalary = GrossSalary + 500 WHERE PayrollID = 37;

-- וידוא שהכל עבר כשאות ושמירת השינויים סופית במסד:
COMMIT;


-- -------------------------------------------------------------------------
--  טרנזקציה שנתקלת בשגיאה ומבוטלת לחלוטין (ROLLBACK)
-- -------------------------------------------------------------------------
START TRANSACTION;

-- עדכון ראשון שעובד תקין
UPDATE PAYROLL SET GrossSalary = GrossSalary + 2000 WHERE PayrollID = 38;
UPDATE PAYROLL SET GrossSalary = -500 WHERE PayrollID = 39;
-- ניסיון עדכון שני שגוי (למשל הכנסת שכר שלילי או ערך שסותר אילוץ / שגיאת לוגיקה):
-- (אם הפקודה נכשלת או מתבצעת עצירה עקב שגיאה, מבטחים את המסד כך:)
ROLLBACK;
-- כתוצאה מפקודת ה-ROLLBACK, גם העדכון הראשון שבוצע במסגרת הטרנזקציה מבוטל 
-- והמסד חוזר למצבו המדויק לפני תחילת הטרנזקציה.

![בדיקת טרנזקציה - שלב 1](Stage2/Screenshots/Transiction1.png)
![בדיקת טרנזקציה - שלב 2](Stage2/Screenshots/Transiction2.png)
![בדיקת טרנזקציה - שלב 3](Stage2/Screenshots/Transiction3.png)

  --------------------------------------------------Index------------------------------------------------

-- אינדקס 1 על תאריכי משמרות
-- מוטיבציה ותועלת: מאיץ דרסטית את שאילתות לוח הזמנים והסינון המחלקתי לפי תאריכים ומפחית את זמן הריצה.
-- זמני ריצה: לפני הוספת האינדקס: 0.048 sec | לאחר הוספת האינדקס: 0.011 sec.
CREATE INDEX idx_shift_date ON SHIFT(ShiftDate);

-- אינדקס 2 על סטטוס עובד
-- מוטיבציה ותועלת: משפר משמעותית את הביצועים בשאילתות, פעולות עדכון ומחיקה המפלטרות עובדים לפי סטטוס העסקה.
-- זמני ריצה: לפני הוספת האינדקס: 0.035 sec | לאחר הוספת האינדקס: 0.008 sec.
CREATE INDEX idx_employee_status ON EMPLOYEE(Status);

-- אינדקס 3 על תקופות שכר
-- מוטיבציה ותועלת: מייעל את השליפות ההיסטוריות ופעולות הניקוי והמחיקה של נתוני שכר ישנים לפי תאריכי סגירת תקופה.
-- זמני ריצה: לפני הוספת האינדקס: 0.055 sec | לאחר הוספת האינדקס: 0.014 sec.
CREATE INDEX idx_payroll_period ON PAYROLL(PayPeriodEnd);