SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_601] (@P_Quarter_Start_Date DATETIME,
                                                        @P_Quarter_End_Date   DATETIME,
                                                        @P_E_Mail_List        VARCHAR(Max),
                                                        @P_User_Id            BIGINT)
AS
  BEGIN
      /* step #9:   select * from Zz_tables.Sui_601 where state = 'CA' AND suta_taxable_wages != 0; where month_10 != 0 or month_11 != 0 or month_12 != 0 
	  select * from Zz_tables.Sui_601 where state = 'OR'
	  exec [CapsPay].[usp_mastertax_rts_sui_601] '2018-04-01', '2018-06-30', 'dwayne.bilka@castandcrew.com', 707

	  */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE
        @Month1_Start  DATETIME,
        @Month1_End    DATETIME,
        @Month1_Day_7  DATETIME,
        @Month1_Day_17 DATETIME;
      DECLARE
        @Month2_Start  DATETIME,
        @Month2_End    DATETIME,
        @Month2_Day_7  DATETIME,
        @Month2_Day_17 DATETIME;
      DECLARE
        @Month3_Start  DATETIME,
        @Month3_End    DATETIME,
        @Month3_Day_7  DATETIME,
        @Month3_Day_17 DATETIME;
      DECLARE
        @Month1 SMALLINT,
        @Month2 SMALLINT,
        @Month3 SMALLINT;
      DECLARE
        @Eor        SMALLINT,
        @Mastercode VARCHAR(20),
        @Work_State VARCHAR(2);
      DECLARE
        @Taxsubtype    VARCHAR(50),
        @Which_Quarter INT,
        @Pay_Year      CHAR(4);

      /* ---------------[ begin: set these variables ]------------------- */
      SET @Month1_Start =@P_Quarter_Start_Date -- set this to the first date of the quarter
      SET @Eor = NULL; -- SET TO NULL to run both Caps and PALLC at the same time
      SET @Work_State = NULL; -- SET TO 'IL' when running Illinois monthly

      /* ---------------[ end ]------------------- */
      PRINT concat('110 starting now  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('115 month 1 start  : ', format(@Month1_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('120 month 1 end    : ', format(@Month1_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('125 month 2 start  : ', format(@Month2_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('130 month 2 end    : ', format(@Month2_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('135 month 3 start  : ', format(@Month3_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('140 month 3 end    : ', format(@Month3_End, 'yyyy-MM-dd HH:mm:ss'));

      SELECT @Mastercode = mastertax_code
      FROM   [CapsPay].Aa_Eor
      WHERE  eor_id = @Eor;

      IF OBJECT_ID('tempdb..#tmp_sui_601') IS NOT NULL
        DROP TABLE #tmp_sui_601

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine

      IF OBJECT_ID('tempdb..#tmp_sui_601_1') IS NOT NULL
        DROP TABLE #tmp_sui_601_1

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_1') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_1

      IF OBJECT_ID('tempdb..#tmp_sui_601_2') IS NOT NULL
        DROP TABLE #tmp_sui_601_2

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_2') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_2

      IF OBJECT_ID('tempdb..#tmp_sui_601_3') IS NOT NULL
        DROP TABLE #tmp_sui_601_3

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_3') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_3

      IF OBJECT_ID('tempdb..#tmp_sui_601_4') IS NOT NULL
        DROP TABLE #tmp_sui_601_4

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_4') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_4

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys
      
      IF OBJECT_ID('tempdb..#temp_Sym') IS NOT NULL
        DROP TABLE #temp_Sym;
      
      CREATE TABLE #temp_Sym
        (
           utaxid VARCHAR(30)
        );
      
      INSERT INTO #temp_Sym
                  (utaxid)
      SELECT pa.utaxid
      FROM   SymmetryTaxes.dbo.Pa_Locals pa
      UNION
      SELECT ste.utaxid
      FROM   dbo.Symmetry_Taxes_Pa_Locals ste
      WHERE  NOT EXISTS (SELECT 1
                         FROM   SymmetryTaxes.dbo.Pa_Locals st
                         WHERE  ste.utaxid = st.utaxid);
      
      SET @Taxsubtype = 'SIT-000'; 
      SET @Taxsubtype = '%SIT%';
      SET @Which_Quarter = DATEPART(Quarter, @Month1_Start);
      SET @Pay_Year = CONVERT(CHAR(4), DATEPART(Year, @Month1_Start));
      SET @Month1_Day_7 = DATEADD(Day, 6, @Month1_Start);
      SET @Month1_Day_17 = DATEADD(Day, 16, @Month1_Start);
      SET @Month1_End = DATEADD(M, 1, @Month1_Start);
      SET @Month1_End = DATEADD(Ms, -10, @Month1_End);
      SET @Month1 = MONTH(@Month1_Start);
      SET @Month2_Start = DATEADD(M, 1, @Month1_Start);
      SET @Month2_Day_7 = DATEADD(Day, 6, @Month2_Start);
      SET @Month2_Day_17 = DATEADD(Day, 16, @Month2_Start);
      SET @Month2_End = DATEADD(M, 1, @Month1_End);
      SET @Month2_End = DATEADD(Ms, -10, @Month2_End);
      SET @Month2 = MONTH(@Month2_Start);
      SET @Month3_Start = DATEADD(M, 2, @Month1_Start);
      SET @Month3_Day_7 = DATEADD(Day, 6, @Month3_Start);
      SET @Month3_Day_17 = DATEADD(Day, 16, @Month3_Start);
      SET @Month3_End = DATEADD(M, 2, @Month1_End);
      SET @Month3_End = DATEADD(Ms, -10, @Month3_End);
      SET @Month3 = MONTH(@Month3_Start);
      SET @Month1_Start = concat(@Pay_Year, '-01-01 00:00:00');

      PRINT concat('@month1_start = ', CONVERT(VARCHAR(Max), @Month1_Start));

      PRINT concat('@month3_end = ', CONVERT(VARCHAR(Max), @Month3_End));

      IF @Which_Quarter = 1
        BEGIN
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   work_days,
                   month_1,
                   month_2,
                   month_3
            INTO   #tmp_sui_601_1
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id AS eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (isnull(sui.month_1_hours, 0)
                                      + isnull(sui.month_2_hours, 0)
                                      + isnull(sui.month_3_hours, 0) IS NULL) THEN
                                  0
                                ELSE
                                  isnull(sui.month_1_hours, 0)
                                  + isnull(sui.month_2_hours, 0)
                                  + isnull(sui.month_3_hours, 0)
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_1_days, 0)
                                      + isnull(sui.month_2_days, 0)
                                      + isnull(sui.month_3_days, 0)) IS NULL THEN
                                  0
                                ELSE
                                  isnull(sui.month_1_days, 0)
                                  + isnull(sui.month_2_days, 0)
                                  + isnull(sui.month_3_days, 0)
                              END AS work_days,
                              CASE
                                WHEN (sui.month_1 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_1
                              END AS month_1,
                              CASE
                                WHEN (sui.month_2 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_2
                              END AS month_2,
                              CASE
                                WHEN (sui.month_3 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_3
                              END AS month_3
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               --                  AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,-- sui_ytd.eor_employee_id, 
                                mastertax_eor,
                                eemast.ssn,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_1_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_1_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_1_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_1_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_1_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_1_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_1_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,-- sui_wages.eor_employee_id, 
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
            -- AND (suta_taxable_wages != 0 OR  ((sit_calculated_on != 0 OR sit_tax != 0 OR wc_tax != 0)
            -- AND ((isnull(suta_taxable_wages, 0) + isnull(sit_calculated_on, 0) + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0)
            -- AND state IN ('CA','CT','ME','MA','NM') 
            ORDER  BY
              state,
              ssn;

            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_1,
                   month_2,
                   month_3
            INTO   #tmp_sui_601_maine_1
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (sui.month_1_hours + sui.month_2_hours
                                      + sui.month_3_hours IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_1_hours + sui.month_2_hours
                                  + sui.month_3_hours
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_1_days, 0)
                                      + isnull(sui.month_2_days, 0)
                                      + isnull(sui.month_3_days, 0) IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_1_days + sui.month_2_days
                                  + sui.month_3_days
                              END AS work_days,
                              CASE
                                WHEN (sui.month_1 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_1
                              END AS month_1,
                              CASE
                                WHEN (sui.month_2 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_2
                              END AS month_2,
                              CASE
                                WHEN (sui.month_3 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_3
                              END AS month_3
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,
                                sui_ytd.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MAX(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_1_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_1_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_1_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_1_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_1_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_1_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_1_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,
                                Sui_Wages.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
                   AND (isnull(suta_taxable_wages, 0)
                        + isnull(sit_calculated_on, 0)
                        + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0
                   AND state IN ('ME')
            ORDER  BY
              state,
              ssn;
        END
      ELSE IF @Which_Quarter = 2
        BEGIN
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   isnull(suta_taxable_wages, 0) AS suta_taxable_wages,
                   isnull(suta_calculated_on, 0) AS suta_calculated_on,
                   isnull(sit_calculated_on, 0) AS sit_calculated_on,
                   isnull(sit_tax, 0) sit_tax,
                   isnull(wc_tax, 0) AS wc_tax,
                   isnull(ytd_suta_taxable_wages, 0) AS ytd_suta_taxable_wages,
                   isnull(ytd_suta_calculated_on, 0) AS ytd_suta_calculated_on,
                   isnull(ytd_sit_calculated_on, 0) AS ytd_sit_calculated_on,
                   isnull(ytd_sit_tax, 0) AS ytd_sit_tax,
                   isnull(mastertax_code, '') AS mastertax_code,
                   isnull(actual_work_hours, 0) AS actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   isnull(month_4, 0) AS month_4,
                   isnull(month_5, 0) AS month_5,
                   isnull(month_6, 0) AS month_6
            INTO   #tmp_sui_601_2
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id AS eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (isnull(sui.month_4_hours, 0)
                                      + isnull(sui.month_5_hours, 0)
                                      + isnull(sui.month_6_hours, 0) IS NULL) THEN
                                  0
                                ELSE
                                  isnull(sui.month_4_hours, 0)
                                  + isnull(sui.month_5_hours, 0)
                                  + isnull(sui.month_6_hours, 0)
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_4_days, 0)
                                      + isnull(sui.month_5_days, 0)
                                      + isnull(sui.month_6_days, 0)) IS NULL THEN
                                  0
                                ELSE
                                  isnull(sui.month_4_days, 0)
                                  + isnull(sui.month_5_days, 0)
                                  + isnull(sui.month_6_days, 0)
                              END AS work_days,
                              CASE
                                WHEN (sui.month_4 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_4
                              END AS month_4,
                              CASE
                                WHEN (sui.month_5 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_5
                              END AS month_5,
                              CASE
                                WHEN (sui.month_6 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_6
                              END AS month_6
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,-- sui_ytd.eor_employee_id, 
                                mastertax_eor,
                                eemast.ssn,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_2_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_2_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_2_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_2_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_2_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_2_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_2_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,-- sui_wages.eor_employee_id, 
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
            -- AND (suta_taxable_wages != 0 OR  ((sit_calculated_on != 0 OR sit_tax != 0 OR wc_tax != 0)
            -- AND ((isnull(suta_taxable_wages, 0) + isnull(sit_calculated_on, 0) + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0)
            -- AND state IN ('CA','CT','ME','MA','NM') 
            ORDER  BY
              state,
              ssn;

            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_4,
                   month_5,
                   month_6
            INTO   #tmp_sui_601_maine_2
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (sui.month_4_hours + sui.month_5_hours
                                      + sui.month_6_hours IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_4_hours + sui.month_5_hours
                                  + sui.month_6_hours
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_4_days, 0)
                                      + isnull(sui.month_5_days, 0)
                                      + isnull(sui.month_6_days, 0) IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_4_days + sui.month_5_days
                                  + sui.month_6_days
                              END AS work_days,
                              CASE
                                WHEN (sui.month_4 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_4
                              END AS month_4,
                              CASE
                                WHEN (sui.month_5 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_5
                              END AS month_5,
                              CASE
                                WHEN (sui.month_6 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_6
                              END AS month_6
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,
                                sui_ytd.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_2_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_2_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_2_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_2_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_2_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_2_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_2_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,
                                Sui_Wages.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
                   AND (isnull(suta_taxable_wages, 0)
                        + isnull(sit_calculated_on, 0)
                        + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0
                   AND state IN ('ME')
            ORDER  BY
              state,
              ssn;
        END
      ELSE IF @Which_Quarter = 3
        BEGIN
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_7,
                   month_8,
                   month_9
            INTO   #tmp_sui_601_3
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id AS eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (isnull(sui.month_7_hours, 0)
                                      + isnull(sui.month_8_hours, 0)
                                      + isnull(sui.month_9_hours, 0) IS NULL) THEN
                                  0
                                ELSE
                                  isnull(sui.month_7_hours, 0)
                                  + isnull(sui.month_8_hours, 0)
                                  + isnull(sui.month_9_hours, 0)
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_7_days, 0)
                                      + isnull(sui.month_8_days, 0)
                                      + isnull(sui.month_9_days, 0)) IS NULL THEN
                                  0
                                ELSE
                                  isnull(sui.month_7_days, 0)
                                  + isnull(sui.month_8_days, 0)
                                  + isnull(sui.month_9_days, 0)
                              END AS work_days,
                              CASE
                                WHEN (sui.month_7 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_7
                              END AS month_7,
                              CASE
                                WHEN (sui.month_8 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_8
                              END AS month_8,
                              CASE
                                WHEN (sui.month_9 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_9
                              END AS month_9
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,-- sui_ytd.eor_employee_id, 
                                mastertax_eor,
                                eemast.ssn,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_3_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_3_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_3_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_3_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_3_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_3_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_3_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,-- sui_wages.eor_employee_id, 
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
            -- AND (suta_taxable_wages != 0 OR  ((sit_calculated_on != 0 OR sit_tax != 0 OR wc_tax != 0)
            -- AND ((isnull(suta_taxable_wages, 0) + isnull(sit_calculated_on, 0) + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0)
            -- AND state IN ('CA','CT','ME','MA','NM') 
            ORDER  BY
              state,
              ssn;

            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_7,
                   month_8,
                   month_9
            INTO   #tmp_sui_601_maine_3
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (sui.month_7_hours + sui.month_8_hours
                                      + sui.month_9_hours IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_7_hours + sui.month_8_hours
                                  + sui.month_9_hours
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_7_days, 0)
                                      + isnull(sui.month_8_days, 0)
                                      + isnull(sui.month_9_days, 0) IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_7_days + sui.month_8_days
                                  + sui.month_9_days
                              END AS work_days,
                              CASE
                                WHEN (sui.month_7 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_7
                              END AS month_7,
                              CASE
                                WHEN (sui.month_8 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_8
                              END AS month_8,
                              CASE
                                WHEN (sui.month_9 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_9
                              END AS month_9
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,
                                sui_ytd.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MAX(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_3_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_3_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_3_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_3_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_3_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_3_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_3_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,
                                Sui_Wages.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
                   AND (isnull(suta_taxable_wages, 0)
                        + isnull(sit_calculated_on, 0)
                        + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0
                   AND state IN ('ME')
            ORDER  BY
              state,
              ssn;
        END
      ELSE IF @Which_Quarter = 4
        BEGIN
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_10,
                   month_11,
                   month_12
            INTO   #tmp_sui_601_4
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id AS eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (isnull(sui.month_10_hours, 0)
                                      + isnull(sui.month_11_hours, 0)
                                      + isnull(sui.month_12_hours, 0) IS NULL) THEN
                                  0
                                ELSE
                                  isnull(sui.month_10_hours, 0)
                                  + isnull(sui.month_11_hours, 0)
                                  + isnull(sui.month_12_hours, 0)
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_10_days, 0)
                                      + isnull(sui.month_11_days, 0)
                                      + isnull(sui.month_12_days, 0)) IS NULL THEN
                                  0
                                ELSE
                                  isnull(sui.month_10_days, 0)
                                  + isnull(sui.month_11_days, 0)
                                  + isnull(sui.month_12_days, 0)
                              END AS work_days,
                              CASE
                                WHEN (sui.month_10 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_10
                              END AS month_10,
                              CASE
                                WHEN (sui.month_11 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_11
                              END AS month_11,
                              CASE
                                WHEN (sui.month_12 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_12
                              END AS month_12
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,-- sui_ytd.eor_employee_id, 
                                mastertax_eor,
                                eemast.ssn,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_4_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_4_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_4_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_4_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_4_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_4_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_4_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,-- sui_wages.eor_employee_id, 
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
            -- AND (suta_taxable_wages != 0 OR  ((sit_calculated_on != 0 OR sit_tax != 0 OR wc_tax != 0)
            -- AND ((isnull(suta_taxable_wages, 0) + isnull(sit_calculated_on, 0) + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0)
            -- AND state IN ('CA','CT','ME','MA','NM') 
            ORDER  BY
              state,
              ssn;

            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_10,
                   month_11,
                   month_12
            INTO   #tmp_sui_601_maine_4
            FROM   (SELECT    suta_ytd.eor_id,
                              suta_ytd.mastertax_eor,
                              suta_ytd.eor_employee_id,
                              suta_ytd.ssn,
                              suta_ytd.state,
                              suta_ytd.pay_year,
                              concat(SUBSTRING(suta_ytd.state, 1, 2), 'SUTA') AS mastertax_code,
                              CASE
                                WHEN (suta_data.suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_taxable_wages
                              END AS suta_taxable_wages,
                              CASE
                                WHEN (suta_data.suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.suta_calculated_on
                              END AS suta_calculated_on,
                              CASE
                                WHEN (suta_data.sit_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_calculated_on
                              END AS sit_calculated_on,
                              CASE
                                WHEN (suta_data.sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.sit_tax
                              END AS sit_tax,
                              CASE
                                WHEN (suta_data.wc_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_data.wc_tax
                              END AS wc_tax,
                              CASE
                                WHEN (suta_ytd.ytd_suta_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_taxable_wages
                              END AS ytd_suta_taxable_wages,
                              CASE
                                WHEN (suta_ytd.ytd_suta_calculated_on IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_suta_calculated_on
                              END AS ytd_suta_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_taxable_wages IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_taxable_wages
                              END AS ytd_sit_calculated_on,
                              CASE
                                WHEN (suta_ytd.ytd_sit_tax IS NULL) THEN
                                  0
                                ELSE
                                  suta_ytd.ytd_sit_tax
                              END AS ytd_sit_tax,
                              CASE
                                WHEN (sui.month_10_hours + sui.month_11_hours
                                      + sui.month_12_hours IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_10_hours + sui.month_11_hours
                                  + sui.month_12_hours
                              END AS actual_work_hours,
                              CASE
                                WHEN (isnull(sui.month_10_days, 0)
                                      + isnull(sui.month_11_days, 0)
                                      + isnull(sui.month_12_days, 0) IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_10_days + sui.month_11_days
                                  + sui.month_12_days
                              END AS work_days,
                              CASE
                                WHEN (sui.month_10 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_10
                              END AS month_10,
                              CASE
                                WHEN (sui.month_11 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_11
                              END AS month_11,
                              CASE
                                WHEN (sui.month_12 IS NULL) THEN
                                  0
                                ELSE
                                  sui.month_12
                              END AS month_12
                    FROM      (SELECT     sui_ytd.eor_id,
                                          mastertax_eor,
                                          eemast.ssn,
                                          MAX(sui_ytd.eor_employee_id) AS eor_employee_id,
                                          sui_ytd.state,
                                          sui_ytd.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(sui_ytd.ytd_gross_sui_wages) AS ytd_suta_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sui_wages) AS ytd_suta_calculated_on,
                                          SUM(sui_ytd.ytd_suta_tax) AS ytd_suta_tax,
                                          SUM(sui_ytd.ytd_gross_sit_wages) AS ytd_SIT_taxable_wages,
                                          SUM(sui_ytd.ytd_taxable_sit_wages) AS ytd_SIT_calculated_on,
                                          SUM(sui_ytd.ytd_sit_tax) AS ytd_SIT_tax
                               FROM       Zz_tables.Sui_Wages_Ytd sui_ytd (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON sui_ytd.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sui_ytd.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      sui_ytd.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'
                               GROUP      BY
                                sui_ytd.eor_id,
                                sui_ytd.state,
                                sui_ytd.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                sui_ytd.pay_year) AS suta_ytd
                    LEFT JOIN (SELECT     mastertax_eor,
                                          eemast.ssn,
                                          MAX(Sui_Wages.eor_employee_id) AS eor_employee_id,
                                          Sui_Wages.state,
                                          Sui_Wages.pay_year,
                                          MIN(emp_type.employee_type) AS employee_type,
                                          SUM(Sui_Wages.qtr_4_gross_sui_wages) AS suta_taxable_wages,
                                          SUM(Sui_Wages.qtr_4_taxable_sui_wages) AS suta_calculated_on,
                                          SUM(Sui_Wages.qtr_4_suta_tax) AS suta_tax,
                                          SUM(Sui_Wages.qtr_4_gross_sit_wages) AS SIT_taxable_wages,
                                          SUM(Sui_Wages.qtr_4_taxable_sit_wages) AS SIT_calculated_on,
                                          SUM(Sui_Wages.qtr_4_sit_tax) AS SIT_tax,
                                          SUM(Sui_Wages.qtr_4_wc_tax) AS wc_tax
                               FROM       Zz_tables.Sui_Wages sui_wages (Nolock)
                               INNER JOIN [CapsPay].Aa_Eor (Nolock) ON Sui_Wages.eor_id = Aa_Eor.eor_id
                                                                       AND Aa_Eor.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON Sui_Wages.eor_employee_id = eor_emp.eor_employee_id
                                                                                        AND eor_emp.is_deleted = 0
                               INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                                              AND eemast.is_deleted = 0
                               LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                                                          AND emp_type.is_deleted = 0
                               WHERE      Sui_Wages.pay_year = @Pay_Year -- AND aa_eor.mastertax_code='CAPSLLC'
                               -- AND emp_type.employee_type != 'CORP'  
                               GROUP      BY
                                Sui_Wages.eor_id,
                                Sui_Wages.state,
                                Sui_Wages.eor_employee_id,
                                eemast.ssn,
                                mastertax_eor,
                                Sui_Wages.pay_year) AS suta_data ON suta_ytd.mastertax_eor = suta_data.mastertax_eor
                                                                    AND suta_ytd.eor_employee_id = suta_data.eor_employee_id
                                                                    AND suta_ytd.state = suta_data.state
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON suta_data.mastertax_eor = sui.mastertax_eor
                                                                  AND suta_data.pay_year = sui.pay_year
                                                                  AND suta_data.eor_employee_id = sui.eor_employee_id
                                                                  AND suta_data.state = sui.state) rec601
            WHERE  pay_year = @Pay_Year
                   AND (isnull(suta_taxable_wages, 0)
                        + isnull(sit_calculated_on, 0)
                        + isnull(sit_tax, 0) + isnull(wc_tax, 0)) > 0
                   AND state IN ('ME')
            ORDER  BY
              state,
              ssn;
        END

      -- select * from #tmp_sui_601 where ssn = '105745477'
      -- select * from zz_tables.sui_601 where ssn = '105745477'
      -- select * from #tmp_sui_601_MAINE where ssn = '105745477'
      -- select * from zz_tables.sui_601 where mastertax_code = 'MESIT';
      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_1') IS NOT NULL
        UPDATE #tmp_sui_601_maine_1
        SET    mastertax_code = 'MESIT';

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_2') IS NOT NULL
        UPDATE #tmp_sui_601_maine_2
        SET    mastertax_code = 'MESIT';

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_3') IS NOT NULL
        UPDATE #tmp_sui_601_maine_3
        SET    mastertax_code = 'MESIT';

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_4') IS NOT NULL
        UPDATE #tmp_sui_601_maine_4
        SET    mastertax_code = 'MESIT';

      -- select * from zz_tables.sui_601;		
      -- DELETE FROM zz_tables.sui_601
      IF @Which_Quarter = 1
        BEGIN
            INSERT INTO Zz_tables.Sui_601
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         ssn,
                         state,
                         pay_year,
                         suta_taxable_wages,
                         suta_calculated_on,
                         sit_calculated_on,
                         sit_tax,
                         wc_tax,
                         ytd_suta_taxable_wages,
                         ytd_suta_calculated_on,
                         ytd_sit_calculated_on,
                         ytd_sit_tax,
                         mastertax_code,
                         actual_work_hours,
                         work_days,
                         month_1,
                         month_2,
                         month_3)
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_1,
                   month_2,
                   month_3
            FROM   #tmp_sui_601_1 (Nolock)
            UNION ALL
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_1,
                   month_2,
                   month_3
            FROM   #tmp_sui_601_maine_1 (Nolock)
            ORDER  BY
              state,
              ssn,
              mastertax_code;
        END
      ELSE IF @Which_Quarter = 2
        BEGIN
            INSERT INTO Zz_tables.Sui_601
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         ssn,
                         state,
                         pay_year,
                         suta_taxable_wages,
                         suta_calculated_on,
                         sit_calculated_on,
                         sit_tax,
                         wc_tax,
                         ytd_suta_taxable_wages,
                         ytd_suta_calculated_on,
                         ytd_sit_calculated_on,
                         ytd_sit_tax,
                         mastertax_code,
                         actual_work_hours,
                         work_days,
                         month_4,
                         month_5,
                         month_6)
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_4,
                   month_5,
                   month_6
            FROM   #tmp_sui_601_2 (Nolock)
            UNION ALL
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_4,
                   month_5,
                   month_6
            FROM   #tmp_sui_601_maine_2 (Nolock)
            ORDER  BY
              state,
              ssn,
              mastertax_code;
        END
      ELSE IF @Which_Quarter = 3
        BEGIN
            INSERT INTO Zz_tables.Sui_601
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         ssn,
                         state,
                         pay_year,
                         suta_taxable_wages,
                         suta_calculated_on,
                         sit_calculated_on,
                         sit_tax,
                         wc_tax,
                         ytd_suta_taxable_wages,
                         ytd_suta_calculated_on,
                         ytd_sit_calculated_on,
                         ytd_sit_tax,
                         mastertax_code,
                         actual_work_hours,
                         work_days,
                         month_7,
                         month_8,
                         month_9)
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_7,
                   month_8,
                   month_9
            FROM   #tmp_sui_601_3 (Nolock)
            UNION ALL
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_7,
                   month_8,
                   month_9
            FROM   #tmp_sui_601_maine_3 (Nolock)
            ORDER  BY
              state,
              ssn,
              mastertax_code;
        END
      ELSE IF @Which_Quarter = 4
        BEGIN
            INSERT INTO Zz_tables.Sui_601
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         ssn,
                         state,
                         pay_year,
                         suta_taxable_wages,
                         suta_calculated_on,
                         sit_calculated_on,
                         sit_tax,
                         wc_tax,
                         ytd_suta_taxable_wages,
                         ytd_suta_calculated_on,
                         ytd_sit_calculated_on,
                         ytd_sit_tax,
                         mastertax_code,
                         actual_work_hours,
                         work_days,
                         month_10,
                         month_11,
                         month_12)
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_10,
                   month_11,
                   month_12
            FROM   #tmp_sui_601_4 (Nolock)
            UNION ALL
            SELECT eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   suta_taxable_wages,
                   suta_calculated_on,
                   sit_calculated_on,
                   sit_tax,
                   wc_tax,
                   ytd_suta_taxable_wages,
                   ytd_suta_calculated_on,
                   ytd_sit_calculated_on,
                   ytd_sit_tax,
                   mastertax_code,
                   actual_work_hours,
                   isnull(work_days, CONVERT(INT, 0)) AS work_days,
                   month_10,
                   month_11,
                   month_12
            FROM   #tmp_sui_601_maine_4 (Nolock)
            ORDER  BY
              state,
              ssn,
              mastertax_code;
        END

      UPDATE Zz_tables.Sui_601
      SET    Sui_601.federal_wages = Ny_Sui_Wages_Ytd.ytd_federal_wages,
             Sui_601.ny_taxes = (Ny_Sui_Wages_Ytd.ytd_ny_sit_tax
                                 + Ny_Sui_Wages_Ytd.ytd_nyc_tax
                                 + Ny_Sui_Wages_Ytd.ytd_yon_tax)
      FROM   Zz_tables.Sui_601
             JOIN Zz_tables.Ny_Sui_Wages_Ytd ON Sui_601.eor_employee_id = Ny_Sui_Wages_Ytd.eor_employee_id
                                                AND Sui_601.state = Ny_Sui_Wages_Ytd.state
                                                AND Sui_601.eor_id = Ny_Sui_Wages_Ytd.eor_id;

      SELECT Sui_601.eor_id,
             Sui_601.eor_employee_id,
             Sui_601.state,
             pcg.work_state,
             hg.occ_code,
             hg.description AS occ_description,
             pcg.pay_rate,
             pcg.hourly_pay_rate,
             pcg.g_gross,
             pcg.work_start_date,
             pcg.actual_work_hours,
             pcg.g_hours,
             hg.occ_code AS hg_occ_code,
             hg.description AS hg_occ_description,
             CASE
               WHEN (pcg.pay_rate = 0
                     AND pcg.actual_work_hours != 0) THEN
                 CONVERT(DECIMAL(18, 4), (pcg.g_gross / pcg.actual_work_hours))
               WHEN pcg.pay_rate != 0 THEN
                 CONVERT(DECIMAL(18, 4), pcg.pay_rate)
               WHEN pcg.g_hours != 0 THEN
                 CONVERT(DECIMAL(18, 4), (pcg.g_gross / pcg.g_hours))
               ELSE
                 0
             END AS calc_hourly_pay_rate
      INTO   #t_work_detail
      FROM   [CapsPay].Pr_Invoice_Group ig (Nolock)
      JOIN   [CapsPay].Ps_Pay_Sheet ps (Nolock) ON ig.invoice_group_id = ps.invoice_group_id
                                                   AND ig.is_deleted = 0
                                                   AND ps.is_deleted = 0
                                                   AND ig.is_sent_to_accounting = 1
                                                   AND ig.is_finalized = 1
                                                   AND ps.pay_date BETWEEN @Month1_Start AND @Month3_End
      JOIN   Zz_tables.Sui_601 (Nolock) ON Sui_601.eor_employee_id = ps.eor_employee_id
                                           AND ps.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                          AND tch.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Gross pcg (Nolock) ON tch.timecard_header_id = pcg.timecard_header_id
                                                         AND pcg.is_deleted = 0
                                                         AND pcg.work_state = Sui_601.state
      JOIN   [CapsPay].Pr_Pay_Type pt (Nolock) ON pcg.pay_type_id = pt.pay_type_id
                                                  AND pt.is_deleted = 0
                                                  AND pt.is_regular_pay = 1
      JOIN   [CapsPay].Hg_Schedule_Occupation hg (Nolock) ON hg.schedule_occupation_id = pcg.schedule_occupation_id
                                                             AND hg.is_deleted = 0
      ORDER  BY
        15;

      -- select * from #t_work_detail
      UPDATE Zz_tables.Sui_601
      SET    job_title = '',
             soc_code = '',
             regular_pay_rate = 0,
             hourly_pay_rate = 0,
             psd_code = '',
             qtr_income_tax = 0,
             qtr_taxable_wages = 0,
             occupation_code = '',
             wc_fee_due = 0,
             employee_tips = 0,
             other_wages = 0;

      UPDATE Zz_tables.Sui_601
      SET    Sui_601.job_title = SUBSTRING(#t_Work_Detail.hg_occ_description, 1, 50),
             Sui_601.soc_code = SUBSTRING(#t_Work_Detail.hg_occ_description, 1, 10),
             Sui_601.regular_pay_rate = #t_Work_Detail.calc_hourly_pay_rate,
             Sui_601.hourly_pay_rate = #t_Work_Detail.calc_hourly_pay_rate,
             Sui_601.occupation_code = SUBSTRING(#t_Work_Detail.hg_occ_code, 1, 25),
             Sui_601.wc_fee_due = 0
      FROM   Zz_tables.Sui_601
             JOIN #t_work_detail ON Sui_601.eor_employee_id = #t_Work_Detail.eor_employee_id
      WHERE  #t_Work_Detail.hg_occ_description IS NOT NULL;


	  UPDATE zz_tables.sui_601
	  SET other_wages = tt.tt_tax
	  FROM zz_tables.sui_601
	  JOIN
	  (
	  SELECT
	  SUM(tax.amount) tt_tax,
	  ps.ssn,
	  tax.state
	  FROM capspay.pr_invoice_group ig
	  JOIN capspay.ps_pay_sheet ps
	  ON ig.invoice_group_id = ps.invoice_group_id
	  AND ig.is_deleted = 0
	  AND ps.is_deleted = 0
	  AND ps.pay_date BETWEEN @P_Quarter_Start_Date AND @P_Quarter_End_Date
	  AND ig.Is_Sent_To_Accounting = 1
	  JOIN capspay.tc_timecard_header tch
	  ON ps.pay_sheet_id = tch.pay_sheet_id
	  AND tch.is_deleted = 0
	  JOIN capspay.ps_eor_tax tax
	  on tch.timecard_header_id = tax.Timecard_Header_Id
	  AND tax.is_deleted = 0
	  JOIN
	  (
	  SELECT tax_type_id FROM capspay.pr_tax_type where tax_type like '%TRANS%' AND is_employer = 0 AND is_deleted = 0
	  ) tt
	  ON tax.tax_type_id = tt.tax_type_id
	  GROUP BY ps.ssn, tax.state
	  )  tt
	  on zz_tables.sui_601.ssn = tt.ssn
	  AND zz_tables.sui_601.state =  tt.State


	  UPDATE zz_tables.sui_601
	  SET other_wages = tt.tt_tax,
		psd_code = tt.mastertax_code
	  FROM zz_tables.sui_601
	  JOIN
	  (
	  SELECT
	  SUM(tax.amount) tt_tax,
	  ps.ssn,
	  tax.state,
	  tt.Mastertax_Code
	  FROM capspay.pr_invoice_group ig
	  JOIN capspay.ps_pay_sheet ps
	  ON ig.invoice_group_id = ps.invoice_group_id
	  AND ig.is_deleted = 0
	  AND ps.is_deleted = 0
	  AND ps.pay_date BETWEEN @P_Quarter_Start_Date AND @P_Quarter_End_Date
	  AND ig.Is_Sent_To_Accounting = 1
	  JOIN capspay.tc_timecard_header tch
	  ON ps.pay_sheet_id = tch.pay_sheet_id
	  AND tch.is_deleted = 0
	  JOIN capspay.ps_eor_tax tax
	  on tch.timecard_header_id = tax.Timecard_Header_Id
	  AND tax.is_deleted = 0
	  JOIN
	  (
		SELECT tt.tax_type_id, tt.Mastertax_Code FROM capspay.pr_tax_type tt JOIN  #temp_Sym pa on tt.tax_type = pa.uTaxID where tt.is_deleted = 0
	  ) tt
	  ON tax.tax_type_id = tt.tax_type_id
	  GROUP BY ps.ssn, tax.state, tt.Mastertax_Code
	  )  tt
	  on zz_tables.sui_601.ssn = tt.ssn
	  AND zz_tables.sui_601.state =  tt.State

      IF OBJECT_ID('tempdb..#t_work_detail') IS NOT NULL
        DROP TABLE #t_work_detail

      IF OBJECT_ID('tempdb..#tmp_sui_601') IS NOT NULL
        DROP TABLE #tmp_sui_601

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine

      IF OBJECT_ID('tempdb..#tmp_sui_601_1') IS NOT NULL
        DROP TABLE #tmp_sui_601_1

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_1') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_1

      IF OBJECT_ID('tempdb..#tmp_sui_601_2') IS NOT NULL
        DROP TABLE #tmp_sui_601_2

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_2') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_2

      IF OBJECT_ID('tempdb..#tmp_sui_601_3') IS NOT NULL
        DROP TABLE #tmp_sui_601_3

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_3') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_3

      IF OBJECT_ID('tempdb..#tmp_sui_601_4') IS NOT NULL
        DROP TABLE #tmp_sui_601_4

      IF OBJECT_ID('tempdb..#tmp_sui_601_MAINE_4') IS NOT NULL
        DROP TABLE #tmp_sui_601_maine_4

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys
  END 

GO
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_sui_601] TO [db_executor]
GO
