SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

;WITH Numbers
AS (SELECT TOP (200)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects),
      employee_fix_list
AS (SELECT DISTINCT
           C.First_Name,
           CapsPay.ufn_replace_unicode_ascii(C.First_Name) AS modified_First_Name,
           C.Last_Name,
           CapsPay.ufn_replace_unicode_ascii(C.Last_Name) AS modified_Last_Name,
           C.Middle_Initial,
           CapsPay.ufn_replace_unicode_ascii(C.Middle_Initial) AS modified_middle_initial,
           C.Eor_Employee_Master_Id
    FROM CapsPay.Eo_Eor_Employee_Master C
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Master_Id = C.Eor_Employee_Master_Id
               AND emp.Is_Deleted = 0
        JOIN Numbers n
            ON n.n <= LEN(C.First_Name)
               OR n.n <= LEN(C.Last_Name)
    WHERE (
              UNICODE(SUBSTRING(C.First_Name, n.n, 1)) > 127
              AND UNICODE(SUBSTRING(C.First_Name, n.n, 1)) NOT IN ( 160 ) -- NBSP
          )
          OR
          (
              UNICODE(SUBSTRING(C.Last_Name, n.n, 1)) > 127
              AND UNICODE(SUBSTRING(C.Last_Name, n.n, 1)) NOT IN ( 160, 8217 )
          ))
UPDATE empm
SET empm.first_name = empfl.modified_First_Name,
    empm.last_name = empfl.modified_Last_Name,
    empm.middle_initial = empfl.modified_middle_initial,
    empm.updated_on = GETDATE(),
    empm.updated_by = 37600
FROM CapsPay.eo_eor_employee_master empm
    JOIN employee_fix_list empfl
        ON empm.Eor_Employee_Master_Id = empfl.Eor_Employee_Master_Id;
WITH Numbers
AS (SELECT TOP (200)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects),
     employee_fix_list
AS (SELECT DISTINCT
           C.First_Name,
           CapsPay.ufn_replace_unicode_ascii(C.First_Name) AS modified_First_Name,
           C.Last_Name,
           CapsPay.ufn_replace_unicode_ascii(C.Last_Name) AS modified_Last_Name,
           C.Middle_Initial,
           CapsPay.ufn_replace_unicode_ascii(C.Middle_Initial) AS modified_middle_initial,
           CapsPay.ufn_replace_unicode_ascii(C.Payee) AS modified_Payee,
           C.pay_sheet_id
    FROM CapsPay.ps_pay_sheet C
        JOIN Numbers n
            ON n.n <= LEN(C.First_Name)
               OR n.n <= LEN(C.Last_Name)
    WHERE (
              UNICODE(SUBSTRING(C.First_Name, n.n, 1)) > 127
              AND UNICODE(SUBSTRING(C.First_Name, n.n, 1)) NOT IN ( 160 ) -- NBSP
          )
          OR
          (
              UNICODE(SUBSTRING(C.Last_Name, n.n, 1)) > 127
              AND UNICODE(SUBSTRING(C.Last_Name, n.n, 1)) NOT IN ( 160, 8217 )
          )
          OR
          (
              UNICODE(SUBSTRING(C.Middle_Initial, n.n, 1)) > 127
              AND UNICODE(SUBSTRING(C.Middle_Initial, n.n, 1)) NOT IN ( 160, 8217 )
          )
          OR (
                 UNICODE(SUBSTRING(C.Payee, n.n, 1)) > 127
                 AND UNICODE(SUBSTRING(C.Payee, n.n, 1)) NOT IN ( 160, 8217 )
             )
             AND ISNULL(C.updated_on, C.created_on) >= DATEADD(MONTH, -1, GETDATE()))
UPDATE empm
SET empm.first_name = empfl.modified_First_Name,
    empm.last_name = empfl.modified_Last_Name,
    empm.middle_initial = empfl.modified_middle_initial,
    empm.payee = empfl.modified_Payee,
    empm.updated_on = GETDATE(),
    empm.updated_by = 37600
FROM CapsPay.ps_pay_sheet empm
    JOIN employee_fix_list empfl
        ON empm.pay_sheet_id = empfl.pay_sheet_id;