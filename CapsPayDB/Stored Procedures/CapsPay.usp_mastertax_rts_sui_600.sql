SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_600] (@P_Quarter_Start_Date DATETIME,
                                                        @P_Quarter_End_Date   DATETIME,
                                                        @P_E_Mail_List        VARCHAR(Max),
                                                        @P_User_Id            BIGINT)
AS
  BEGIN
      /*  step #8 */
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
      SET @Month1_Start = @P_Quarter_Start_Date -- set this to the first date of the quarter
      SET @Eor = NULL; -- SET TO NULL to run both Caps and PALLC at the same time
      SET @Work_State = NULL; -- SET TO 'IL' when running Illinois monthly

      /* ---------------[ end ]------------------- */
      SELECT @Mastercode = mastertax_code
      FROM   [CapsPay].Aa_Eor (Nolock)
      WHERE  eor_id = @Eor;

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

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

      PRINT concat('month 1 start: ', @Month1_Start);

      PRINT concat('month 3 end: ', @Month3_End);

      PRINT concat('110 starting now  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('115 month 1 start  : ', format(@Month1_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('120 month 1 end    : ', format(@Month1_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('125 month 2 start  : ', format(@Month2_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('130 month 2 end    : ', format(@Month2_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('135 month 3 start  : ', format(@Month3_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('140 month 3 end    : ', format(@Month3_End, 'yyyy-MM-dd HH:mm:ss'));

      INSERT INTO Zz_tables.Sui_600
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   last_name,
                   first_name,
                   middle_initial,
                   ssn,
                   hire_date,
                   term_date,
                   gender,
                   employee_type_id,
                   addresstype,
                   address1,
                   address2,
                   city,
                   state,
                   zip,
                   country)
      SELECT     Aa_Eor.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 masterlist.eor_employee_id,
                 MAX(eemast.last_name) AS last_name,
                 MAX(eemast.first_name) AS first_name,
                 MAX(eemast.middle_initial) AS middle_initial,
                 MAX(eemast.ssn) AS ssn,
                 MAX(emp.eor_hire_date) AS hire_date,
                 MAX(emp.term_date) AS term_date,
                 MAX(eemast.gender) AS gender,
                 MIN(emp.employee_type_id) AS employee_type_id,
                 MAX(t1.addr_type) AS addressType,
                 MAX(t1.addr_line_1) AS address1,
                 MAX(t1.addr_line_2) AS address2,
                 MAX(t1.city) AS city,
                 MAX(t1.state) AS state,
                 MAX(t1.zip) AS zip,
                 MAX(t1.country) AS country
      FROM       (SELECT DISTINCT
                         sui.eor_employee_id
                  FROM   Zz_tables.Sui_Stats sui (Nolock)
                  JOIN   [CapsPay].Eo_Eor_Employee emp (Nolock) ON sui.eor_id = emp.eor_id
                                                                   AND sui.eor_employee_id = emp.eor_employee_id
                  WHERE  (sui.month_1 + sui.month_2 + sui.month_3
                          + sui.month_4 + sui.month_5 + sui.month_6
                          + sui.month_7 + sui.month_8 + sui.month_9
                          + sui.month_10 + sui.month_11 + sui.month_12 > 0)
                         AND sui.pay_year = @Pay_Year) masterlist
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address t1 (Nolock) ON masterlist.eor_employee_id = t1.eor_employee_id
                                                                  AND t1.is_deleted = 0
      LEFT JOIN  (SELECT MAX(eor_employee_address_id) AS eor_employee_address_id,
                         eor_employee_id,
                         MAX(effective_date) AS latest_date
                  FROM   [CapsPay].Eo_Eor_Employee_Address (Nolock)
                  WHERE  is_deleted = 0
                         AND addr_type = 'P'
                         AND is_latest = 1
                  GROUP  BY
                   eor_employee_id) latest ON t1.eor_employee_address_id = latest.eor_employee_address_id
      INNER JOIN [CapsPay].Eo_Eor_Employee emp (Nolock) ON t1.eor_employee_id = emp.eor_employee_id
                                                           AND emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON emp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      GROUP      BY
        emp.eor_id,
        Aa_Eor.eor_id,
        masterlist.eor_employee_id,
        Aa_Eor.mastertax_code,
        eemast.ssn
      ORDER      BY
        emp.eor_id,
        eemast.ssn

      PRINT 'sui_600 : rows added (1): '
            + CONVERT(VARCHAR(Max), @@ROWCOUNT);

      INSERT INTO Zz_tables.Sui_600
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   last_name,
                   first_name,
                   middle_initial,
                   ssn,
                   hire_date,
                   term_date,
                   gender,
                   employee_type_id,
                   addresstype,
                   address1,
                   address2,
                   city,
                   state,
                   zip,
                   country)
      SELECT     Aa_Eor.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 masterlist.eor_employee_id,
                 MAX(eemast.last_name) AS last_name,
                 MAX(eemast.first_name) AS first_name,
                 MAX(eemast.middle_initial) AS middle_initial,
                 MAX(eemast.ssn) AS ssn,
                 MAX(emp.eor_hire_date) AS hire_date,
                 MAX(emp.term_date) AS term_date,
                 MAX(eemast.gender) AS gender,
                 MIN(emp.employee_type_id) AS employee_type_id,
                 MAX(t1.addr_type) AS addressType,
                 MAX(t1.addr_line_1) AS address1,
                 MAX(t1.addr_line_2) AS address2,
                 MAX(t1.city) AS city,
                 MAX(t1.state) AS state,
                 MAX(t1.zip) AS zip,
                 MAX(t1.country) AS country
      FROM       (SELECT DISTINCT
                         sui.eor_employee_id
                  FROM   [zz_tables].[Sui_Wages] sui (Nolock)
                  JOIN   [CapsPay].Eo_Eor_Employee emp (Nolock) ON sui.eor_id = emp.eor_id
                                                                   AND sui.eor_employee_id = emp.eor_employee_id
                  WHERE  sui.pay_year = @Pay_Year
                         AND emp.eor_employee_id NOT IN (SELECT eor_employee_id
                                                         FROM   [zz_tables].Sui_600)) masterlist
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address t1 (Nolock) ON masterlist.eor_employee_id = t1.eor_employee_id
                                                                  AND t1.is_deleted = 0
      LEFT JOIN  (SELECT MAX(eor_employee_address_id) AS eor_employee_address_id,
                         eor_employee_id,
                         MAX(effective_date) AS latest_date
                  FROM   [CapsPay].Eo_Eor_Employee_Address (Nolock)
                  WHERE  is_deleted = 0
                         AND addr_type = 'P'
                         AND is_latest = 1
                  GROUP  BY
                   eor_employee_id) latest ON t1.eor_employee_address_id = latest.eor_employee_address_id
      INNER JOIN [CapsPay].Eo_Eor_Employee emp (Nolock) ON t1.eor_employee_id = emp.eor_employee_id
                                                           AND emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON emp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      GROUP      BY
        emp.eor_id,
        Aa_Eor.eor_id,
        masterlist.eor_employee_id,
        Aa_Eor.mastertax_code,
        eemast.ssn
      ORDER      BY
        emp.eor_id,
        eemast.ssn

      PRINT 'sui_600 : rows added (2): '
            + CONVERT(VARCHAR(Max), @@ROWCOUNT);

      PRINT concat('300 finished at  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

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
GRANT EXECUTE ON  [CapsPay].[usp_mastertax_rts_sui_600] TO [db_executor]
GO
