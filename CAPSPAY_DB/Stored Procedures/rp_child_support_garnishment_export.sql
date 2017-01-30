CREATE PROCEDURE Capspay.rp_child_support_garnishment_export (@P_Client_Id         INT,
                                                              @P_Invoice_Date_From DATE,
                                                              @P_Invoice_Date_To   DATE,
                                                              @P_Rpt_Format        VARCHAR(10),
                                                              @P_User_Id           INT,
                                                              @P_Eor_Id            TINYINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Delimiter VARCHAR(10)= ','

      IF OBJECT_ID('tempdb..#tmp_garnishment') IS NOT NULL
        DROP TABLE #tmp_garnishment

      CREATE TABLE #tmp_garnishment
        (
           record_type                VARCHAR(1),
           state_code                 VARCHAR(50),
           case_identifier            VARCHAR(60),
           fips_code                  VARCHAR(5),
           ssn                        VARCHAR(12),
           first_name                 VARCHAR(50),
           last_name                  VARCHAR(50),
           garn_amount                BIGINT,
           medical_coverage_indicator BIT,
           employment_indicator       BIT
        )

      INSERT INTO #tmp_garnishment
      SELECT     'D',
                 garn.state,
                 garn.case_identifier,
                 iif(garn.state = 'CA', '06000', '0') AS fips_code,
                 ps.ssn,
                 ps.first_name,
                 ps.last_name,
                 CONVERT(BIGINT, ROUND(pd.amount, 2) * 100) AS amount,
                 0 AS Medical_Indicator,
                 iif(emp.status = 'A', 1, 0) AS employment_indicator
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pd.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment garn ON garn.eor_employee_garnishment_id = pd.eor_employee_garnishment_id
                                                             AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      pd.is_deleted = 0
                 AND ig.eor_id = @P_Eor_Id
                 AND garn.employee_ganishment_description LIKE '%CHILD_SUPPORT%'
                 AND garn.garnishment_type_id = 5
                 AND ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To
                 AND (@P_Client_Id IS NULL
                       OR ig.client_id = @P_Client_Id)

      SELECT record_type,
             data_record
      FROM  (SELECT 'H' AS Record_Type,
                    concat('CAPS_Apr03_Apr09', @V_Delimiter, 'CSV') AS data_record
             UNION ALL
             SELECT record_type,
                    concat(state_code, @V_Delimiter, case_identifier, @V_Delimiter, fips_code, @V_Delimiter, ssn, @V_Delimiter, first_name, @V_Delimiter, last_name, @V_Delimiter,
                    CONVERT(VARCHAR(100), garn_amount)
                    ,
                    @V_Delimiter, CONVERT(VARCHAR, medical_coverage_indicator), @V_Delimiter, CONVERT(VARCHAR, employment_indicator))
             FROM   #tmp_garnishment
             UNION ALL
             SELECT 'T' AS record_type,
                    concat(CONVERT(VARCHAR, COUNT(*)), @V_Delimiter, CONVERT(VARCHAR, SUM(garn_amount)))
             FROM   #tmp_garnishment) AS a

      IF OBJECT_ID('tempdb..#tmp_garnishment') IS NOT NULL
        DROP TABLE #tmp_garnishment
  END 
