SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_checkstub_sick_time]
(@P_Pay_Sheet_Id BIGINT)
AS

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN

    DECLARE @V_Pay_Sheet_Id BIGINT = @P_Pay_Sheet_Id;
    DECLARE @V_Sql NVARCHAR(MAX);
		DECLARE @V_Pay_Type_Id INT =(SELECT Pay_Type_Id FROM CapsPay.Pr_Pay_Type WHERE Pay_Type='675' AND Is_Deleted=0);

   DECLARE @PIs_Do_Not_Show_Sick_Time BIT =0

   SELECT @PIs_Do_Not_Show_Sick_Time=1
   WHERE EXISTS (
   SELECT 1
   FROM CapsPay.Tc_Timecard_Header tch
   JOIN CapsPay.Tc_Timecard_Gross tcg 
   ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
   AND tcg.Is_Deleted=0
   JOIN CapsPay.Hg_Contract hg
   ON hg.Contract_Id = tcg.Contract_Id
   AND hg.Is_Deleted=0 AND hg.Is_Active=1
   WHERE tch.Pay_Sheet_Id=@V_Pay_Sheet_Id
   AND ISNULL(hg.Is_Do_Not_Show_Sick_Time,0)=1
   AND tch.Is_Deleted=0)

   IF (@PIs_Do_Not_Show_Sick_Time=1)
   BEGIN  

   SELECT         null as   id,
                  null as   is_accrual,
                  null as   pay_date,
                  null as   work_state1,
                  null as   city1,
                  null as   hours1,
                  null as   accrued_hours1,
                  null as   work_state2,
                  null as   city2,
                  null as   hours2,
                  null as   accrued_hours2,
                  null as   work_state3,
                  null as   city3,
                  null as   hours3,
                  null as   accrued_hours3,
                  null as   isShowLastPPBalance1,
                  null as   isShowLastPPBalance2,
                  null as   isShowLastPPBalance3,
                  null as   Is_Covid_Sick_Time,
                  null as   pay_sheet_id,
                  null as   Verbiage1,
                  null as   Verbiage2,
                  null as   taken_hours1,
                  null as   taken_hours2,
                  null as   taken_hours3,
                  null as   Is_Sf_Pay_Type
				  WHERE 1=2

				  RETURN;
				  END


    DROP TABLE IF EXISTS #accrued_hours;

    CREATE TABLE #accrued_hours
    (
        client_id INT NULL,
        eor_employee_id INT NULL,
        rule_id INT NULL,
        work_state VARCHAR(50) NULL,
        city VARCHAR(100) NULL,
        total_worked_hours DECIMAL(8, 2) NULL
            DEFAULT ((0)),
        total_sick_time_availble DECIMAL(8, 2) NULL
            DEFAULT ((0)),
        total_sick_time_taken DECIMAL(8, 2) NULL
            DEFAULT ((0)),
        prev_year_sick_time_available DECIMAL(8, 2) NULL
            DEFAULT ((0)),
        last_paid_date DATE NULL,
        last_run_date DATE NULL,
        is_pool BIT
            DEFAULT ((0)),
        pay_sheet_id INT
    );

    DROP TABLE IF EXISTS #tworking1;
    CREATE TABLE #tworking1
    (
        pay_sheet_id BIGINT,
        work_state VARCHAR(20) NULL,
        city VARCHAR(20) NULL,
        is_accrual TINYINT NULL,
        pay_date DATE NULL,
        work_state1 VARCHAR(50) NULL,
        city1 VARCHAR(100) NULL,
        hours1 DECIMAL(8, 2) NULL,
        accrued_hours1 DECIMAL(8, 2) NULL,
        work_state2 VARCHAR(50) NULL,
        city2 VARCHAR(100) NULL,
        hours2 DECIMAL(8, 2) NULL,
        accrued_hours2 DECIMAL(8, 2) NULL,
        work_state3 VARCHAR(50) NULL,
        city3 VARCHAR(100) NULL,
        hours3 DECIMAL(8, 2) NULL,
        accrued_hours3 DECIMAL(8, 2) NULL,
        Is_Show_Last_Pay_Period_Balance1 BIT NULL,
        Is_Show_Last_Pay_Period_Balance2 BIT NULL,
        Is_Show_Last_Pay_Period_Balance3 BIT NULL,
        Is_Covid_Sick_Time BIT NOT NULL,
        Verbiage1 VARCHAR(100) NULL,
        Verbiage2 VARCHAR(100) NULL,
		rule_id INT,
		taken_hours1 DECIMAL(8, 2),
		taken_hours2 DECIMAL(8, 2),
		taken_hours3 DECIMAL(8, 2),
		[Is_Display_YTD_Sick_Time_Used1] [bit] NULL,
		[Is_Display_YTD_Sick_Time_Used2] [bit] NULL,
		[Is_Display_YTD_Sick_Time_Used3] [bit] NULL,
		Pay_Type_Id INT,
		rule_name1 VARCHAR(200),
		rule_name2 VARCHAR(200),
		rule_name3 VARCHAR(200)



    );

    DROP TABLE IF EXISTS #taccrual;
    CREATE TABLE #taccrual
    (
        table_id INT IDENTITY,
        employee_accrual_id BIGINT,
        work_state VARCHAR(50),
        city VARCHAR(100),
        hours DECIMAL(8, 2),
        accrued_hours DECIMAL(8, 2),
        taken_hours DECIMAL(8, 2),
        row_num INT,
        Is_Show_Last_Pay_Period_Balance BIT NULL
            DEFAULT ((0)),
        Is_Covid_Sick_Time BIT NOT NULL
            DEFAULT ((0)),
        pay_sheet_id INT,
        Verbiage VARCHAR(100) NULL,
		rule_id INT,
		[Is_Display_YTD_Sick_Time_Used] [bit] NULL,
		Pay_Type_Id INT,
		rule_name VARCHAR(200)
    );

    DROP TABLE IF EXISTS #taccrual2;
    CREATE TABLE #taccrual2
    (
        employee_accrual_id BIGINT,
        work_state VARCHAR(50),
        city VARCHAR(100),
        hours DECIMAL(8, 2),
        accrued_hours DECIMAL(8, 2),
        taken_hours DECIMAL(8, 2),
        total_accrued_hours DECIMAL(8, 2),
        rule_id INT,
        Is_Show_Last_Pay_Period_Balance BIT NULL
            DEFAULT ((0)),
        Is_Covid_Sick_Time BIT NOT NULL
            DEFAULT ((0)),
        pay_sheet_id INT,
        Verbiage VARCHAR(100) NULL,
		[Is_Display_YTD_Sick_Time_Used] [bit] NULL,
		Pay_Type_Id INT,
		rule_name VARCHAR(200)


    );

	;WITH grossworkstates
	AS
    (SELECT DISTINCT tch.Pay_Sheet_Id,ISNULL(proj_loc.State, loc.Loc_State) AS Work_State,proj_loc.Zip
	    FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
        INNER JOIN CapsPay.tc_timecard_gross tcg (NOLOCK)
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
            ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
        INNER JOIN CapsPay.Su_Location loc (NOLOCK)
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Pay_Sheet_Id = @V_Pay_Sheet_Id),
	expensestates
	AS(SELECT DISTINCT tch.Pay_Sheet_Id,
           ISNULL(proj_loc.State, loc.Loc_State) AS Work_state,
           proj_loc.Zip
    FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
        INNER JOIN CapsPay.tc_expense tce (NOLOCK)
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
            ON proj_loc.Project_Location_Id = tce.Project_Location_Id
        INNER JOIN CapsPay.Su_Location loc (NOLOCK)
            ON loc.Location_Id = ISNULL(proj_loc.Location_Id,tce.Location_Id)
               AND loc.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Pay_Sheet_Id = @V_Pay_Sheet_Id),
	otherpaystates
	AS(SELECT DISTINCT tch.Pay_Sheet_Id,
           ISNULL(proj_loc.State, loc.Loc_State) AS Work_state,
           proj_loc.Zip
    FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
        INNER JOIN CapsPay.Tc_Other_Pay tce (NOLOCK)
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
        INNER JOIN CapsPay.Su_Location loc (NOLOCK)
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Pay_Sheet_Id = @V_Pay_Sheet_Id),
		zipcity
		AS
        (SELECT DISTINCT ws.Pay_Sheet_Id,ws.Work_State,zip.City
		FROM grossworkstates ws 
		LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON ws.Zip BETWEEN zip.zip_from AND zip.zip_to
		AND ws.Work_State=zip.State
		and zip.is_deleted=0
		UNION ALL
		SELECT DISTINCT ws.Pay_Sheet_Id,ws.Work_State,zip.City
		FROM expensestates ws 
		LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON ws.Zip BETWEEN zip.zip_from AND zip.zip_to
		AND ws.Work_State=zip.State
		and zip.is_deleted=0
		UNION ALL
		SELECT DISTINCT ws.Pay_Sheet_Id,ws.Work_State,zip.City
		FROM otherpaystates ws 
		LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip ON ws.Zip BETWEEN zip.zip_from AND zip.zip_to
		AND ws.Work_State=zip.State
		and zip.is_deleted=0)

    INSERT INTO #tworking1
    (
        pay_sheet_id,
        work_state,
        city,
        Is_Covid_Sick_Time
    )
    SELECT DISTINCT @V_Pay_Sheet_Id,
           zipcity.Work_State AS Work_state,
           zipcity.City AS City,
           0
    FROM zipcity;
	/*
    INSERT INTO #tworking1
    (
        pay_sheet_id,
        work_state,
        city,
        Is_Covid_Sick_Time
    )
    --Expenses
    SELECT DISTINCT @V_Pay_Sheet_Id,
           loc.Loc_State AS Work_state,
           szip.City AS City,
           0
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.tc_expense tce (NOLOCK)
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
            ON proj_loc.Project_Location_Id = tce.Project_Location_Id
        INNER JOIN CapsPay.Su_Location loc (NOLOCK)
            ON loc.Location_Id = tce.Location_Id
               AND loc.Is_Deleted = 0
        LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping szip
            ON szip.State = ISNULL(proj_loc.State, loc.Loc_State)
               AND proj_loc.Zip
               BETWEEN szip.zip_from AND szip.zip_to
               AND szip.is_deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ps.Pay_Sheet_Id = @V_Pay_Sheet_Id;

    INSERT INTO #tworking1
    (
        pay_sheet_id,
        work_state,
        city,
        Is_Covid_Sick_Time
    )
    --Other Pay
    SELECT DISTINCT @V_Pay_Sheet_Id,
           loc.Loc_State AS Work_state,
           szip.City AS City,
           0
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Other_Pay tco (NOLOCK)
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
        INNER JOIN CapsPay.Su_Location loc (NOLOCK)
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
        LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping szip
            ON szip.State = ISNULL(proj_loc.State, loc.Loc_State)
               AND proj_loc.Zip
               BETWEEN szip.zip_from AND szip.zip_to
               AND szip.is_deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ps.Pay_Sheet_Id = @V_Pay_Sheet_Id;
		  */
    INSERT INTO #accrued_hours
    SELECT psph.Client_Id,
           psph.Eor_Employee_Id,
           psph.rule_id,
           psph.Work_State,
           psph.City,
           psph.Total_Worked_Hours,
           psph.Total_Sick_Time_Availble,
           psph.Total_Sick_Time_Taken,
           psph.prev_year_sick_time_available,
           psph.Last_Paid_Date,
           psph.Last_Run_Date,
           0 AS is_pool,
           c.pay_sheet_id
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data psph
        JOIN
        (
            SELECT isph.Client_Id,
                   isph.Eor_Employee_Id,
                   isph.rule_id,
                   MAX(isph.Processeed_History_Id) AS Processeed_History_Id,
                   b.pay_sheet_id AS pay_sheet_id
            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data isph
                JOIN
                (
                    SELECT sph.Client_Id,
                           sph.Eor_Employee_Id,
                           sph.rule_id,
                           sph.Last_Paid_Date AS Last_Paid_Date,
                           a.Last_Run_Date AS Last_Run_Date,
                           a.pay_sheet_id
                    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                        JOIN
                        (
                            SELECT sp.Client_Id,
                                   ps.Eor_Employee_Id,
                                   sp.rule_id,
                                   MAX(sp.Last_Run_Date) AS Last_Run_Date,
                                   MAX(sp.Processeed_History_Id) AS Processeed_History_Id,
                                   ps.Pay_Sheet_Id AS pay_sheet_id
                            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                                JOIN CapsPay.Ps_Pay_Sheet ps
                                    ON ps.Eor_Employee_Id = sp.Eor_Employee_Id
                                       AND ps.Is_Deleted = 0
                                JOIN CapsPay.Pr_Invoice_Group ig
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                JOIN CapsPay.Pr_Invoice inv
                                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                       AND inv.Is_Deleted = 0
                                JOIN CapsPay.Pa_Batch pb
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND pb.Is_Deleted = 0
                                JOIN CapsPay.Cl_Project proj
                                    ON proj.Project_Id = pb.Project_Id
                                       AND proj.Is_Deleted = 0
                                JOIN CapsPay.Cl_Client cl
                                    ON cl.Client_Id = proj.Client_Id
                                       AND cl.Is_Deleted = 0
                            WHERE ps.Pay_Sheet_Id = @V_Pay_Sheet_Id
                                  AND cl.Client_Id = sp.Client_Id
                                  AND sp.Last_Paid_Date < ps.Pay_Date
								  AND sp.is_deleted=0
                            GROUP BY sp.Client_Id,
                                     ps.Eor_Employee_Id,
                                     sp.rule_id,
                                     ps.Pay_Sheet_Id
                        ) AS a
                            ON a.Processeed_History_Id = sph.Processeed_History_Id
                ) AS b
                    ON b.Client_Id = isph.Client_Id
                       AND b.Eor_Employee_Id = isph.Eor_Employee_Id
                       AND b.rule_id = isph.rule_id
                       AND b.Last_Paid_Date > isph.Last_Paid_Date
            GROUP BY isph.Client_Id,
                     isph.Eor_Employee_Id,
                     isph.rule_id,
                     b.pay_sheet_id
        ) AS c
            ON c.Processeed_History_Id = psph.Processeed_History_Id;


    INSERT INTO #accrued_hours
    SELECT psph.Client_Sick_Time_Pool_Id,
           psph.Eor_Employee_Id,
           psph.rule_id,
           psph.Work_State,
           psph.City,
           psph.Total_Worked_Hours,
           psph.Total_Sick_Time_Availble,
           psph.Total_Sick_Time_Taken,
           psph.prev_year_sick_time_available,
           psph.Last_Paid_Date,
           psph.Last_Run_Date,
           1 AS is_pool,
           c.pay_sheet_id
    FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data psph
        JOIN
        (
            SELECT isph.Client_Sick_Time_Pool_Id,
                   isph.Eor_Employee_Id,
                   isph.rule_id,
                   MAX(isph.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
                   b.pay_sheet_id AS pay_sheet_id
            FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data isph
                JOIN
                (
                    SELECT sph.Client_Sick_Time_Pool_Id,
                           sph.Eor_Employee_Id,
                           sph.rule_id,
                           sph.Last_Paid_Date AS Last_Paid_Date,
                           a.Last_Run_Date AS Last_Run_Date,
                           a.pay_sheet_id
                    FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
                        JOIN
                        (
                            SELECT sp.Client_Sick_Time_Pool_Id,
                                   ps.Eor_Employee_Id,
                                   sp.rule_id,
                                   MAX(sp.Last_Run_Date) AS Last_Run_Date,
                                   MAX(sp.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
                                   ps.Pay_Sheet_Id AS pay_sheet_id
                            FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
                                JOIN CapsPay.Ps_Pay_Sheet ps
                                    ON ps.Eor_Employee_Id = sp.Eor_Employee_Id
                                       AND ps.Is_Deleted = 0
                                JOIN CapsPay.Pr_Invoice_Group ig
                                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                                JOIN CapsPay.Pr_Invoice inv
                                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                       AND inv.Is_Deleted = 0
                                JOIN CapsPay.Pa_Batch pb
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND pb.Is_Deleted = 0
                                JOIN CapsPay.Cl_Project proj
                                    ON proj.Project_Id = pb.Project_Id
                                       AND proj.Is_Deleted = 0
                                JOIN CapsPay.Cl_Client cl
                                    ON cl.Client_Id = proj.Client_Id
                                       AND cl.Is_Deleted = 0
                            WHERE ps.Pay_Sheet_Id = @V_Pay_Sheet_Id
                                  AND cl.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
                                  AND sp.Last_Paid_Date < ps.Pay_Date
								  AND sp.is_deleted=0
                            GROUP BY sp.Client_Sick_Time_Pool_Id,
                                     ps.Eor_Employee_Id,
                                     sp.rule_id,
                                     ps.Pay_Sheet_Id
                        ) AS a
                            ON a.Pool_Processeed_History_Id = sph.Pool_Processeed_History_Id
                ) AS b
                    ON b.Client_Sick_Time_Pool_Id = isph.Client_Sick_Time_Pool_Id
                       AND b.Eor_Employee_Id = isph.Eor_Employee_Id
                       AND b.rule_id = isph.rule_id
                       AND b.Last_Paid_Date > isph.Last_Paid_Date
            GROUP BY isph.Client_Sick_Time_Pool_Id,
                     isph.Eor_Employee_Id,
                     isph.rule_id,
                     b.pay_sheet_id
        ) AS c
            ON c.Pool_Processeed_History_Id = psph.Pool_Processeed_History_Id;

INSERT INTO #taccrual2
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        rule_id,
        total_accrued_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
        Verbiage,
		Is_Display_YTD_Sick_Time_Used,
		Pay_Type_Id
    )
    SELECT MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
           stapd.Work_State,
           stapd.City,
           SUM(stapd.Total_Sick_Time_Availble - stapd.Total_Sick_Time_Taken) AS Hours,
           SUM(stapd.Total_Sick_Time_Availble) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.Total_Sick_Time_Availble) AS total_accrued_hours,
           0 AS Is_Show_Last_Pay_Period_Balance,
           0,
           t1.Pay_Sheet_Id,
           stapd.Verbiage,
		   0 AS Is_Display_YTD_Sick_Time_Used,
		   stapd.Pay_Type_Id
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
        INNER JOIN
        (
            SELECT sheet.Eor_Employee_Id,
                   stapd.Am_Customer_Num,
                   Work_State,
                   stapd.City,
                   MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
                   MAX(stapd.Last_Paid_Date) AS Last_paid_date,
                   MAX(stapd.Last_Worked_Date) AS Last_Worked_Date,
                   sheet.Pay_Sheet_Id,
                   stapd.Pay_Type_Id
            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickrule
                    ON sickrule.Rule_Id = stapd.rule_id
                       AND sickrule.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                    ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE 
			sheet.Is_Deleted = 0
                  AND ig.Is_Deleted = 0
                  AND stapd.is_deleted = 0
                  AND stapd.Work_State IN
                      (
                          SELECT DISTINCT SUBSTRING(work_state, 0, 3)FROM #tworking1
                      ) 
                  AND stapd.Pay_Type_Id=@V_Pay_Type_Id
                  AND 
                      stapd.City IN
                      (
                          SELECT DISTINCT city FROM #tworking1
                      )
                       
                  AND cl.Am_Customer_Num = stapd.Am_Customer_Num
                  and sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
                 AND stapd.Last_Paid_Date < sheet.Pay_Date
            GROUP BY sheet.Eor_Employee_Id,
                     stapd.Am_Customer_Num,
                     Work_State,
                     stapd.City,
                     sheet.Pay_Sheet_Id,
                     stapd.Pay_Type_Id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1
               --AND stapd.Is_SF_Hem_Sick_Time = 1
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0
    WHERE 
	 stapd.Pay_Type_Id=@V_Pay_Type_Id
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
             t1.Pay_Sheet_Id,
             stapd.Verbiage,
			 stapd.Pay_Type_Id

    INSERT INTO #taccrual2
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        rule_id,
        total_accrued_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
		Is_Display_YTD_Sick_Time_Used,
		rule_name
    )
    SELECT MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
           stapd.Work_State,
           stapd.City,
           SUM(   (IIF(
                       (
                           (stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) > (CASE
                                                                                                         WHEN cesr.Available_Balance_Cap IS NOT NULL
                                                                                                              AND cesr.Available_Balance_Cap > 0 THEN
                                                                                                             cesr.Available_Balance_Cap
                                                                                                         WHEN csr.Available_Balance_Cap IS NOT NULL
                                                                                                              AND csr.Available_Balance_Cap > 0 THEN
                                                                                                             csr.Available_Balance_Cap
                                                                                                         ELSE
                                                                                                             sick.Available_Balance_Cap
                                                                                                     END
                                                                                                    )
                           AND (CASE
                                    WHEN cesr.Available_Balance_Cap IS NOT NULL
                                         AND cesr.Available_Balance_Cap > 0 THEN
                                        cesr.Available_Balance_Cap
                                    WHEN csr.Available_Balance_Cap IS NOT NULL
                                         AND csr.Available_Balance_Cap > 0 THEN
                                        csr.Available_Balance_Cap
                                    ELSE
                                        sick.Available_Balance_Cap
                                END
                               ) != 0
                       ),
                       (CASE
                            WHEN cesr.Available_Balance_Cap IS NOT NULL
                                 AND cesr.Available_Balance_Cap > 0 THEN
                                cesr.Available_Balance_Cap
                            WHEN csr.Available_Balance_Cap IS NOT NULL
                                 AND csr.Available_Balance_Cap > 0 THEN
                                csr.Available_Balance_Cap
                            ELSE
                                sick.Available_Balance_Cap
                        END
                       ) - stapd.Total_Sick_Time_Taken,
                       stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble
                       - stapd.Total_Sick_Time_Taken)
                  )
              ) AS Hours,
           SUM(IIF(acc_hours.total_sick_time_availble IS NOT NULL,
                   (stapd.Total_Sick_Time_Availble + stapd.prev_year_sick_time_available)  - (acc_hours.total_sick_time_availble+acc_hours.prev_year_sick_time_available),
                   stapd.Total_Sick_Time_Availble)
              ) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken
              ) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) AS total_accrued_hours,
           MAX(CONVERT(   TINYINT,
                          CASE
                              WHEN csr.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN
                                  ISNULL(csr.Is_Show_Last_Pay_Period_Balance, 0)
                              ELSE
                                  ISNULL(sick.Is_Show_Last_Pay_Period_Balance, 0)
                          END
                      )
              ) AS Is_Show_Last_Pay_Period_Balance,
           0,
           t1.Pay_Sheet_Id,
		   MAX(CONVERT(   TINYINT,
             CASE
                 WHEN csr.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN
                     ISNULL(csr.Is_Display_YTD_Sick_Time_Used, 0)
                 ELSE
                     ISNULL(sick.Is_Display_YTD_Sick_Time_Used, 0)
                         END
                    )
              ) AS Is_Display_YTD_Sick_Time_Used,
			  sick.Rule_Name
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
        INNER JOIN
        (
            SELECT sheet.Eor_Employee_Id,
                   ig.Client_Id,
                   Work_State,
                   stapd.City,
                   MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
                   MAX(stapd.Last_Paid_Date) AS Last_paid_date,
                   MAX(stapd.Last_Worked_Date) AS Last_Worked_Date,
                   sheet.Pay_Sheet_Id
            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickrule
                    ON sickrule.Rule_Id = stapd.rule_id
                       AND sickrule.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                    ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE sheet.Is_Deleted = 0
                  AND ig.Is_Deleted = 0
                  AND stapd.is_deleted = 0
                  AND ((stapd.Work_State IN
                      (
                          SELECT DISTINCT SUBSTRING(work_state, 0, 3)FROM #tworking1
                      )) OR  (sickrule.Rule_Name = 'GENERAL SICK TIME' ))
                  AND
                  (
                      stapd.City IN
                      (
                          SELECT DISTINCT city FROM #tworking1
                      )
                      OR ISNULL(stapd.City,'') = '' OR sickrule.Rule_Name = 'GENERAL SICK TIME' 
                  ) 
                  AND cl.Client_Id = stapd.Client_Id
                  AND sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
				  AND ISNULL(stapd.Pay_Type_Id,0) =0
				  AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 0
            GROUP BY sheet.Eor_Employee_Id,
                     ig.Client_Id,
                     Work_State,
                     stapd.City,
                     stapd.rule_id,
                     sheet.Pay_Sheet_Id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1
        LEFT JOIN #accrued_hours acc_hours
            ON acc_hours.eor_employee_id = stapd.Eor_Employee_Id
               AND acc_hours.client_id = stapd.Client_Id
               AND acc_hours.city = stapd.City
               AND acc_hours.work_state = stapd.Work_State
               AND acc_hours.is_pool = 0
			   AND acc_hours.rule_id = stapd.rule_id
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0
        LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
            ON csr.Sick_Time_Rule_Id = sick.Rule_Id
               AND csr.Client_Id = t1.Client_Id
               AND csr.Is_Active = 1
               AND csr.Is_Deleted = 0
               AND t1.Last_Worked_Date >= csr.Effective_Date
        LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual cesr
            ON cesr.Client_Id = t1.Client_Id
               AND cesr.Eor_Employee_Id = t1.Eor_Employee_Id
               AND cesr.Sick_Time_Rule_Id = sick.Rule_Id
               AND cesr.Client_Id = stapd.Client_Id
               AND cesr.Is_Deleted = 0
               AND cesr.Is_Apply_Sick_Time = 1
        LEFT JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = stapd.Client_Id
               AND cl.Is_Deleted = 0
    WHERE cl.Client_Sick_Time_Pool_Id IS NULL
          AND
          (
              (
                  csr.Client_Sick_Time_Accrual_Rule_Id IS NULL 
                  AND sick.is_show_on_check_stub = 1
              )  
              OR csr.Is_Show_On_Check_Stub = 1			  
          )
		  AND sick.Rule_Name!='GENERAL SICK TIME'
          AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 0
		  AND ISNULL(stapd.Pay_Type_Id,0) =0
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
             t1.Pay_Sheet_Id,
			 sick.Rule_Name;

	 INSERT INTO #taccrual2
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        rule_id,
        total_accrued_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
		Is_Display_YTD_Sick_Time_Used,
		rule_name
    )
    SELECT MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
           stapd.Work_State,
           stapd.City,
           SUM(   (IIF(
                       (
                           (stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) > (CASE
                                                                                                         WHEN csr.Available_Balance_Cap IS NOT NULL
                                                                                                              AND csr.Available_Balance_Cap > 0 THEN
                                                                                                             csr.Available_Balance_Cap
                                                                                                         ELSE
                                                                                                             sick.Available_Balance_Cap
                                                                                                     END
                                                                                                    )
                           AND (CASE
                                    WHEN csr.Available_Balance_Cap IS NOT NULL
                                         AND csr.Available_Balance_Cap > 0 THEN
                                        csr.Available_Balance_Cap
                                    ELSE
                                        sick.Available_Balance_Cap
                                END
                               ) != 0
                       ),
                       (CASE
                            WHEN csr.Available_Balance_Cap IS NOT NULL
                                 AND csr.Available_Balance_Cap > 0 THEN
                                csr.Available_Balance_Cap
                            ELSE
                                sick.Available_Balance_Cap
                        END
                       ) - stapd.Total_Sick_Time_Taken,
                       stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble
                       - stapd.Total_Sick_Time_Taken)
                  )
              ) AS Hours,
           SUM(IIF(acc_hours.total_sick_time_availble IS NOT NULL,
                   (stapd.Total_Sick_Time_Availble + stapd.prev_year_sick_time_available)  - (acc_hours.total_sick_time_availble+acc_hours.prev_year_sick_time_available),
                   stapd.Total_Sick_Time_Availble)
              ) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken
              ) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) AS total_accrued_hours,
           MAX(CONVERT(   TINYINT,
                          CASE
                              WHEN csr.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN
                                  ISNULL(csr.Is_Show_Last_Pay_Period_Balance, 0)
                              ELSE
                                  ISNULL(sick.Is_Show_Last_Pay_Period_Balance, 0)
                          END
                      )
              ) AS Is_Show_Last_Pay_Period_Balance,
           0,
           t1.Pay_Sheet_Id,
		   MAX(CONVERT(   TINYINT,
             CASE
                 WHEN csr.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN
                     ISNULL(csr.Is_Display_YTD_Sick_Time_Used, 0)
                 ELSE
                     ISNULL(sick.Is_Display_YTD_Sick_Time_Used, 0)
                         END
                    )
              ) AS Is_Display_YTD_Sick_Time_Used,
			  sick.Rule_Name
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
        INNER JOIN
        (
            SELECT sheet.Eor_Employee_Id,
                   ig.Client_Id,
                   Work_State,
                   stapd.City,
                   MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
                   MAX(stapd.Last_Paid_Date) AS Last_paid_date,
                   MAX(stapd.Last_Worked_Date) AS Last_Worked_Date,
                   sheet.Pay_Sheet_Id
            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickrule
                    ON sickrule.Rule_Id = stapd.rule_id
                       AND sickrule.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                    ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE sheet.Is_Deleted = 0
                  AND ig.Is_Deleted = 0
                  AND stapd.is_deleted = 0
                  AND ((stapd.Work_State IN
                      (
                          SELECT DISTINCT SUBSTRING(work_state, 0, 3)FROM #tworking1
                      )) OR  (sickrule.Rule_Name = 'GENERAL SICK TIME' ))
                  AND
                  (
                      stapd.City IN
                      (
                          SELECT DISTINCT city FROM #tworking1
                      )
                      OR ISNULL(stapd.City,'') = '' OR sickrule.Rule_Name = 'GENERAL SICK TIME' 
                  ) 
                  AND cl.Client_Id = stapd.Client_Id
                  AND sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
				  AND ISNULL(stapd.Pay_Type_Id,0) =0
				  AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 0
            GROUP BY sheet.Eor_Employee_Id,
                     ig.Client_Id,
                     Work_State,
                     stapd.City,
                     stapd.rule_id,
                     sheet.Pay_Sheet_Id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1
        LEFT JOIN #accrued_hours acc_hours
            ON acc_hours.eor_employee_id = stapd.Eor_Employee_Id
               AND acc_hours.client_id = stapd.Client_Id
               AND acc_hours.city = stapd.City
               AND acc_hours.work_state = stapd.Work_State
               AND acc_hours.is_pool = 0
			   AND acc_hours.rule_id = stapd.rule_id
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0
        INNER JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
            ON csr.Sick_Time_Rule_Id = sick.Rule_Id
               AND csr.Client_Id = t1.Client_Id
               AND csr.Is_Active = 1
               AND csr.Is_Deleted = 0
               AND t1.Last_Worked_Date >= csr.Effective_Date                
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = stapd.Client_Id
               AND cl.Is_Deleted = 0
    WHERE cl.Client_Sick_Time_Pool_Id IS NULL
          AND NOT EXISTS (SELECT 1
		  FROM CapsPay.Client_Employee_Sick_Time_Accrual cesr
            WHERE cesr.Client_Id = t1.Client_Id
               AND cesr.Eor_Employee_Id = t1.Eor_Employee_Id
               AND cesr.Sick_Time_Rule_Id = sick.Rule_Id
               AND cesr.Client_Id = stapd.Client_Id
               AND cesr.Is_Deleted = 0
			   AND cesr.Is_Apply_Sick_Time = 1)       
               AND csr.Is_Show_On_Check_Stub = 1 
               AND sick.Rule_Name='GENERAL SICK TIME'  
          AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 0
		  AND ISNULL(stapd.Pay_Type_Id,0) =0
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
             t1.Pay_Sheet_Id,
			 sick.Rule_Name;
	 INSERT INTO #taccrual2
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        rule_id,
        total_accrued_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
		Is_Display_YTD_Sick_Time_Used,
		rule_name
    )
    SELECT MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
           stapd.Work_State,
           stapd.City,
           SUM(   (IIF(
                       (
                           (stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) > (CASE
                                                                                                         WHEN cesr.Available_Balance_Cap IS NOT NULL
                                                                                                              AND cesr.Available_Balance_Cap > 0 THEN
                                                                                                             cesr.Available_Balance_Cap                                                                                                       
                                                                                                         ELSE
                                                                                                             sick.Available_Balance_Cap
                                                                                                     END
                                                                                                    )
                           AND (CASE
                                    WHEN cesr.Available_Balance_Cap IS NOT NULL
                                         AND cesr.Available_Balance_Cap > 0 THEN
                                        cesr.Available_Balance_Cap                                  
                                    ELSE
                                        sick.Available_Balance_Cap
                                END
                               ) != 0
                       ),
                       (CASE
                            WHEN cesr.Available_Balance_Cap IS NOT NULL
                                 AND cesr.Available_Balance_Cap > 0 THEN
                                cesr.Available_Balance_Cap                        
                            ELSE
                                sick.Available_Balance_Cap
                        END
                       ) - stapd.Total_Sick_Time_Taken,
                       stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble
                       - stapd.Total_Sick_Time_Taken)
                  )
              ) AS Hours,
           SUM(IIF(acc_hours.total_sick_time_availble IS NOT NULL,
                   (stapd.Total_Sick_Time_Availble + stapd.prev_year_sick_time_available)  - (acc_hours.total_sick_time_availble+acc_hours.prev_year_sick_time_available),
                   stapd.Total_Sick_Time_Availble)
              ) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken
              ) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) AS total_accrued_hours,
           1 AS Is_Show_Last_Pay_Period_Balance,
           0,
           t1.Pay_Sheet_Id,
		   1 AS Is_Display_YTD_Sick_Time_Used,
			  sick.Rule_Name
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
        INNER JOIN
        (
            SELECT sheet.Eor_Employee_Id,
                   ig.Client_Id,
                   Work_State,
                   stapd.City,
                   MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
                   MAX(stapd.Last_Paid_Date) AS Last_paid_date,
                   MAX(stapd.Last_Worked_Date) AS Last_Worked_Date,
                   sheet.Pay_Sheet_Id
            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickrule
                    ON sickrule.Rule_Id = stapd.rule_id
                       AND sickrule.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                    ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE sheet.Is_Deleted = 0
                  AND ig.Is_Deleted = 0
                  AND stapd.is_deleted = 0
                  AND ((stapd.Work_State IN
                      (
                          SELECT DISTINCT SUBSTRING(work_state, 0, 3)FROM #tworking1
                      )) OR  (sickrule.Rule_Name = 'GENERAL SICK TIME' ))
                  AND
                  (
                      stapd.City IN
                      (
                          SELECT DISTINCT city FROM #tworking1
                      )
                      OR ISNULL(stapd.City,'') = '' OR sickrule.Rule_Name = 'GENERAL SICK TIME' 
                  ) 
                  AND cl.Client_Id = stapd.Client_Id
                  AND sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
				  AND ISNULL(stapd.Pay_Type_Id,0) =0
				  AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 0
            GROUP BY sheet.Eor_Employee_Id,
                     ig.Client_Id,
                     Work_State,
                     stapd.City,
                     stapd.rule_id,
                     sheet.Pay_Sheet_Id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1
        LEFT JOIN #accrued_hours acc_hours
            ON acc_hours.eor_employee_id = stapd.Eor_Employee_Id
               AND acc_hours.client_id = stapd.Client_Id
               AND acc_hours.city = stapd.City
               AND acc_hours.work_state = stapd.Work_State
               AND acc_hours.is_pool = 0
			   AND acc_hours.rule_id = stapd.rule_id
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0 
		INNER JOIN CapsPay.Client_Employee_Sick_Time_Accrual cesr
            ON cesr.Client_Id = t1.Client_Id
               AND cesr.Eor_Employee_Id = t1.Eor_Employee_Id
               AND cesr.Sick_Time_Rule_Id = sick.Rule_Id
               AND cesr.Client_Id = stapd.Client_Id
               AND cesr.Is_Deleted = 0
			   AND cesr.Is_Apply_Sick_Time = 1
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = stapd.Client_Id
               AND cl.Is_Deleted = 0
    WHERE cl.Client_Sick_Time_Pool_Id IS NULL    
               AND sick.Rule_Name='GENERAL SICK TIME'		  
          AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 0
		  AND ISNULL(stapd.Pay_Type_Id,0) =0
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
             t1.Pay_Sheet_Id,
			 sick.Rule_Name;

    INSERT INTO #taccrual2
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        rule_id,
        total_accrued_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
		Is_Display_YTD_Sick_Time_Used,
		rule_name
    )
    SELECT MAX(stapd.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
           stapd.Work_State,
           stapd.City,
           SUM(   (IIF(
                       (
                           (stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) > (CASE
                                                                                                         WHEN poolemprule.Available_Balance_Cap IS NOT NULL
                                                                                                              AND poolemprule.Available_Balance_Cap > 0 THEN
                                                                                                             poolemprule.Available_Balance_Cap
                                                                                                         WHEN poolclrule.Available_Balance_Cap IS NOT NULL
                                                                                                              AND poolclrule.Available_Balance_Cap > 0 THEN
                                                                                                             poolclrule.Available_Balance_Cap
                                                                                                         ELSE
                                                                                                             sick.Available_Balance_Cap
                                                                                                     END
                                                                                                    )
                           AND (CASE
                                    WHEN poolemprule.Available_Balance_Cap IS NOT NULL
                                         AND poolemprule.Available_Balance_Cap > 0 THEN
                                        poolemprule.Available_Balance_Cap
                                    WHEN poolclrule.Available_Balance_Cap IS NOT NULL
                                         AND poolclrule.Available_Balance_Cap > 0 THEN
                                        poolclrule.Available_Balance_Cap
                                    ELSE
                                        sick.Available_Balance_Cap
                                END
                               ) != 0
                       ),
                       (CASE
                            WHEN poolemprule.Available_Balance_Cap IS NOT NULL
                                 AND poolemprule.Available_Balance_Cap > 0 THEN
                                poolemprule.Available_Balance_Cap
                            WHEN poolclrule.Available_Balance_Cap IS NOT NULL
                                 AND poolclrule.Available_Balance_Cap > 0 THEN
                                poolclrule.Available_Balance_Cap
                            ELSE
                                sick.Available_Balance_Cap
                        END
                       ) - stapd.Total_Sick_Time_Taken,
                       stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble
                       - stapd.Total_Sick_Time_Taken)
                  )
              ) AS Hours,
           SUM(IIF(acc_hours.total_sick_time_availble IS NOT NULL,
                    (stapd.Total_Sick_Time_Availble + stapd.prev_year_sick_time_available) - (acc_hours.total_sick_time_availble+acc_hours.prev_year_sick_time_available),
                   stapd.Total_Sick_Time_Availble)
              ) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken
              ) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) AS total_accrued_hours,
           MAX(CONVERT(   TINYINT,
                          CASE
                              WHEN poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN
                                  ISNULL(poolclrule.Is_Show_Last_Pay_Period_Balance, 0)
                              ELSE
                                  ISNULL(sick.Is_Show_Last_Pay_Period_Balance, 0)
                          END
                      )
              ) AS Is_Show_Last_Pay_Period_Balance,
           0,
           t1.Pay_Sheet_Id,
		             MAX(CONVERT(   TINYINT,
                          CASE
                              WHEN poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN
                                  ISNULL(poolclrule.Is_Display_YTD_Sick_Time_Used, 0)
                              ELSE
                                  ISNULL(sick.Is_Display_YTD_Sick_Time_Used, 0)
                          END
                      )
              ) AS Is_Display_YTD_Sick_Time_Used,
			  sick.Rule_Name
    FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data stapd
        INNER JOIN
        (
            SELECT sheet.Eor_Employee_Id,
                   stapd.Client_Sick_Time_Pool_Id,
                   Work_State,
                   stapd.City,
                   MAX(stapd.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
                   MAX(stapd.Last_Paid_Date) AS Last_paid_date,
                   MAX(stapd.Last_Worked_Date) AS Last_Worked_Date,
                   sheet.Pay_Sheet_Id
            FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data stapd
                INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickrule
                    ON sickrule.Rule_Id = stapd.rule_id
                       AND sickrule.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                    ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE sheet.Is_Deleted = 0
                  AND ig.Is_Deleted = 0
                  AND stapd.is_deleted = 0
                    AND ((stapd.Work_State IN
                      (
                          SELECT DISTINCT SUBSTRING(work_state, 0, 3)FROM #tworking1
                      )) OR  (sickrule.Rule_Name = 'GENERAL SICK TIME' ))
                  AND
                  (
                      stapd.City IN
                      (
                          SELECT DISTINCT city FROM #tworking1
                      )
                      OR ISNULL(stapd.City,'') = '' OR sickrule.Rule_Name = 'GENERAL SICK TIME' 
                  ) 
                  AND cl.Client_Sick_Time_Pool_Id = stapd.Client_Sick_Time_Pool_Id
                  AND sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
            GROUP BY sheet.Eor_Employee_Id,
                     stapd.Client_Sick_Time_Pool_Id,
                     Work_State,
                     stapd.City,
                     stapd.rule_id,
                     sheet.Pay_Sheet_Id
        ) t1
            ON t1.Pool_Processeed_History_Id = stapd.Pool_Processeed_History_Id
               AND stapd.Is_Eligible = 1
        LEFT JOIN #accrued_hours acc_hours
            ON acc_hours.eor_employee_id = stapd.Eor_Employee_Id
               AND acc_hours.client_id = stapd.Client_Sick_Time_Pool_Id
               AND acc_hours.city = stapd.City
               AND acc_hours.work_state = stapd.Work_State
			      AND acc_hours.rule_id = stapd.rule_id
               AND acc_hours.is_pool = 1
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Sick_Time_Pool clpool
            ON clpool.Client_Sick_Time_Pool_Id = stapd.Client_Sick_Time_Pool_Id
               AND clpool.Is_Deleted = 0
               AND clpool.Is_Active = 1
        LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Rule poolclrule
            ON poolclrule.Client_Sick_Time_Pool_Id = clpool.Client_Sick_Time_Pool_Id
               AND poolclrule.Sick_Time_Rule_Id = stapd.rule_id
               AND poolclrule.Is_Active = 1
               AND poolclrule.Is_Deleted = 0
               AND t1.Last_Worked_Date >= poolclrule.Effective_Date
        LEFT JOIN CapsPay.Pool_Employee_Sick_Time_Accrual poolemprule
            ON poolemprule.Client_Sick_Time_Pool_Id = clpool.Client_Sick_Time_Pool_Id
               AND poolemprule.Sick_Time_Rule_Id = stapd.rule_id
               AND poolemprule.Eor_Employee_Id = stapd.Eor_Employee_Id
               AND poolemprule.Is_Apply_Sick_Time = 1
               AND poolemprule.Is_Deleted = 0
    --AND t1.Last_Worked_Date >= poolemprule.Effective_Date
    WHERE clpool.Client_Sick_Time_Pool_Id IS NOT NULL
          AND
          (
              (
                  poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NULL
                  AND sick.is_show_on_check_stub = 1
              )
              OR ISNULL(poolclrule.Is_Show_On_Check_Stub, 0) = 1
			 

          )
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
             t1.Pay_Sheet_Id,
			 sick.Rule_Name;

			
    /*---- Covid Sick Time balances---------------------*/
    INSERT INTO #taccrual2
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        rule_id,
        total_accrued_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
        Verbiage,
		Is_Display_YTD_Sick_Time_Used
    )
    SELECT MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
           stapd.Work_State,
           stapd.City,
           SUM(stapd.Total_Sick_Time_Availble - stapd.Total_Sick_Time_Taken) AS Hours,
           SUM(stapd.Total_Sick_Time_Availble) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.Total_Sick_Time_Availble) AS total_accrued_hours,
           0 AS Is_Show_Last_Pay_Period_Balance,
           1,
           t1.Pay_Sheet_Id,
           stapd.Verbiage,
		   0 AS Is_Display_YTD_Sick_Time_Used
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
        INNER JOIN
        (
            SELECT sheet.Eor_Employee_Id,
                   stapd.Am_Customer_Num,
                   Work_State,
                   stapd.City,
                   MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
                   MAX(stapd.Last_Paid_Date) AS Last_paid_date,
                   MAX(stapd.Last_Worked_Date) AS Last_Worked_Date,
                   sheet.Pay_Sheet_Id,
                   stapd.Pay_Type_Id
            FROM CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                INNER JOIN CapsPay.Sick_Time_Accrual_Rule sickrule
                    ON sickrule.Rule_Id = stapd.rule_id
                       AND sickrule.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                    ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE sheet.Is_Deleted = 0
                  AND ig.Is_Deleted = 0
                  AND stapd.is_deleted = 0
                  AND stapd.Is_Covid_Sick_Time = 1
                  AND ((stapd.Work_State IN
                      (
                          SELECT DISTINCT SUBSTRING(work_state, 0, 3)FROM #tworking1
                      )) OR  (sickrule.Rule_Name = 'GENERAL SICK TIME' ))
                  AND
                  (
                      stapd.City IN
                      (
                          SELECT DISTINCT city FROM #tworking1
                      )
                      OR ISNULL(stapd.City,'') = '' OR sickrule.Rule_Name = 'GENERAL SICK TIME' 
                  ) 
                  AND cl.Am_Customer_Num = stapd.Am_Customer_Num
                  AND sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
            GROUP BY sheet.Eor_Employee_Id,
                     stapd.Am_Customer_Num,
                     Work_State,
                     stapd.City,
                     sheet.Pay_Sheet_Id,
                     stapd.Pay_Type_Id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1
               AND stapd.Is_Covid_Sick_Time = 1
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0			 
    WHERE ISNULL(sick.is_show_on_check_stub,0) = 1
          AND ISNULL(stapd.Is_Covid_Sick_Time, 0) = 1
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
             t1.Pay_Sheet_Id,
             stapd.Verbiage;
			 


    INSERT INTO #taccrual
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
        Verbiage,
		rule_id,
		Is_Display_YTD_Sick_Time_Used,
		Pay_Type_Id,
		rule_name
    )
    SELECT employee_accrual_id,
           work_state,
           city,
           hours,
           accrued_hours,
           taken_hours,
           Is_Show_Last_Pay_Period_Balance,
           Is_Covid_Sick_Time,
           pay_sheet_id,
           Verbiage,
		   rule_id,
		   Is_Display_YTD_Sick_Time_Used,
		   Pay_Type_Id,
		   rule_name
    FROM #taccrual2
	WHERE ISNULL(Is_Covid_Sick_Time,0)=0
	AND Pay_Type_Id IS NULL
    ORDER BY work_state,
             IIF(Verbiage = 'CA COVID-19 Supp Sick - COVID-19',
                 1,
                 IIF(Verbiage = 'CA COVID-19 Supp Sick - Covered Reason', 2, 
				 IIF(Verbiage = 'Available SF Emergency Leave Hours',3,0)));

    INSERT INTO #taccrual
    (
        employee_accrual_id,
        work_state,
        city,
        hours,
        accrued_hours,
        taken_hours,
        Is_Show_Last_Pay_Period_Balance,
        Is_Covid_Sick_Time,
        pay_sheet_id,
        Verbiage,
		rule_id,
		Is_Display_YTD_Sick_Time_Used,
		Pay_Type_Id,
		rule_name
    )
    SELECT employee_accrual_id,
           work_state,
           city,
           hours,
           accrued_hours,
           taken_hours,
           Is_Show_Last_Pay_Period_Balance,
           Is_Covid_Sick_Time,
           pay_sheet_id,
           Verbiage,
		   rule_id,
		   Is_Display_YTD_Sick_Time_Used,
		   Pay_Type_Id,
		   rule_name
    FROM #taccrual2
	WHERE (ISNULL(Is_Covid_Sick_Time,0)=1
	OR Pay_Type_Id IS NOT NULL)
    ORDER BY work_state,
             IIF(Verbiage = 'CA COVID-19 Supp Sick - COVID-19',
                 1,
                 IIF(Verbiage = 'CA COVID-19 Supp Sick - Covered Reason', 2, 
				 IIF(Verbiage = 'Available SF Emergency Leave Hours',3,0)));
  
    UPDATE #taccrual
    SET row_num = IIF((table_id % 3) != 0, table_id % 3, 3)
	WHERE Pay_Type_Id IS NULL;
	UPDATE #taccrual
    SET row_num = IIF((table_id % 4) != 0, table_id % 4, 4)
	WHERE Pay_Type_Id IS NOT NULL;
    INSERT INTO #tworking1
    (
        is_accrual,
        pay_sheet_id,
        Is_Covid_Sick_Time,
		rule_id,
		Pay_Type_Id
    )
    SELECT 1,
           @V_Pay_Sheet_Id,
           0,
		   rule_id,
		   Pay_Type_Id
    FROM #taccrual
    WHERE ISNULL(Is_Covid_Sick_Time, 0) = 0
	          AND Pay_Type_Id is NULL;

    INSERT INTO #tworking1
    (
        is_accrual,
        pay_sheet_id,
        pay_date,
        Is_Covid_Sick_Time,
		rule_id
    )
    SELECT DISTINCT 1,
           @V_Pay_Sheet_Id,
           ps.Pay_Date,
           0,
		   acc.rule_id
    FROM #taccrual acc
        JOIN CapsPay.Ps_Pay_Sheet AS ps
            ON ps.Pay_Sheet_Id = acc.pay_sheet_id
               AND ps.Is_Deleted = 0
    WHERE ISNULL(Is_Covid_Sick_Time, 0) = 0
          AND ps.Pay_Sheet_Id = @V_Pay_Sheet_Id
		  AND acc.Pay_Type_Id is NULL
		  --AND acc.Is_Show_Last_Pay_Period_Balance=1;
    INSERT INTO #tworking1
    (
        is_accrual,
        work_state1,
        city1,
        hours1,
        accrued_hours1,
        Is_Show_Last_Pay_Period_Balance1,
		taken_hours1,
        work_state2,
        city2,
        hours2,
        accrued_hours2,
        Is_Show_Last_Pay_Period_Balance2,
		taken_hours2,
        work_state3,
        city3,
        hours3,
        accrued_hours3,
        Is_Show_Last_Pay_Period_Balance3,
		taken_hours3,
        Is_Covid_Sick_Time,
        pay_sheet_id,
		rule_id,
		Is_Display_YTD_Sick_Time_Used1,
		Is_Display_YTD_Sick_Time_Used2,
		Is_Display_YTD_Sick_Time_Used3,
		Pay_Type_Id,
		Verbiage1,
		rule_name1,
		rule_name2,
		rule_name3
    )
    SELECT 1,
           a1.work_state,
           a1.city,
           a1.hours,
           a1.accrued_hours,
           a1.Is_Show_Last_Pay_Period_Balance,
		   a1.taken_hours,
           a2.work_state,
           a2.city,
           a2.hours,
           a2.accrued_hours,
           a2.Is_Show_Last_Pay_Period_Balance,
		   a2.taken_hours,
           a3.work_state,
           a3.city,
           a3.hours,
           a3.accrued_hours,
           a3.Is_Show_Last_Pay_Period_Balance,
		   a3.taken_hours,
           a1.Is_Covid_Sick_Time,
           a1.pay_sheet_id,
		   a1.rule_id,
		   a1.Is_Display_YTD_Sick_Time_Used,
		   a2.Is_Display_YTD_Sick_Time_Used,
		   a3.Is_Display_YTD_Sick_Time_Used,
		   a1.Pay_Type_Id,
		   a1.Verbiage,
		   a1.rule_name AS rule_name1,
		   a2.rule_name AS rule_name2,
		   a3.rule_name AS rule_name3		   
    FROM #taccrual a1
        LEFT OUTER JOIN #taccrual a2
            ON a1.table_id = a2.table_id - 1
               AND a1.row_num = a2.row_num - 1
               AND ISNULL(a2.Is_Covid_Sick_Time, 0) = 0
			   AND ISNULL(a2.Pay_Type_Id,0)=0
        LEFT OUTER JOIN #taccrual a3
            ON a1.table_id = a3.table_id - 2
               AND a1.row_num = a3.row_num - 2
               AND ISNULL(a3.Is_Covid_Sick_Time, 0) = 0
			   AND ISNULL(a3.Pay_Type_Id,0)=0
    WHERE a1.row_num = 1
          AND a1.Is_Covid_Sick_Time = 0
		 AND a1.table_id<=3
		 AND ISNULL(a1.Pay_Type_Id,0)=0;
		 
    INSERT INTO #tworking1
    (
        is_accrual,
        work_state1,
        city1,
        hours1,
        accrued_hours1,
        Is_Show_Last_Pay_Period_Balance1,
		taken_hours1,
        work_state2,
        city2,
        hours2,
        accrued_hours2,
        Is_Show_Last_Pay_Period_Balance2,
		taken_hours2,
        work_state3,
        city3,
        hours3,
        accrued_hours3,
        Is_Show_Last_Pay_Period_Balance3,
		taken_hours3,
        Is_Covid_Sick_Time,
        pay_sheet_id,
		rule_id,
		Is_Display_YTD_Sick_Time_Used1,
		Is_Display_YTD_Sick_Time_Used2,
		Is_Display_YTD_Sick_Time_Used3,
		Pay_Type_Id,
		Verbiage1,
		rule_name1,
		rule_name2,
		rule_name3

    )
    SELECT 1,
           a1.work_state,
           a1.city,
           a1.hours,
           0 AS accrued_hours,
           a1.Is_Show_Last_Pay_Period_Balance,
		   0 AS taken_hours,
           '' AS work_state,
           '' AS city,
           0 AS hours,
           0 AS accrued_hours,
           0 AS Is_Show_Last_Pay_Period_Balance,
		   0 as taken_hours,
           '' AS work_state,
           '' AS city,
           0 AS hours,
           0 AS accrued_hours,
           0 AS Is_Show_Last_Pay_Period_Balance,
		   0 AS taken_hours,
           0 AS Is_Covid_Sick_Time,
           a1.pay_sheet_id,
		   a1.rule_id,
		   a1.Is_Display_YTD_Sick_Time_Used,
		   0 AS Is_Display_YTD_Sick_Time_Used,
		   0 Is_Display_YTD_Sick_Time_Used,
		   a1.Pay_Type_Id,
		   a1.Verbiage,
		   '' as rule_name1,
		   '' as rule_name2,
		   '' as rule_name3
    FROM #taccrual a1
    WHERE a1.Is_Covid_Sick_Time = 0
		-- AND a1.table_id<=4
		 AND ISNULL(a1.Pay_Type_Id,0)=@V_Pay_Type_Id;

    INSERT INTO #tworking1
    (
        pay_sheet_id,
        work_state,
        city,
        is_accrual,
        pay_date,
        work_state1,
        city1,
        hours1,
        accrued_hours1,
        work_state2,
        city2,
        hours2,
        accrued_hours2,
        work_state3,
        city3,
        hours3,
        accrued_hours3,
		taken_hours1,
		taken_hours2,
		taken_hours3,
        Is_Show_Last_Pay_Period_Balance1,
        Is_Show_Last_Pay_Period_Balance2,
        Is_Show_Last_Pay_Period_Balance3,
        Is_Covid_Sick_Time,
        Verbiage1,
        Verbiage2,
		rule_id,
		Is_Display_YTD_Sick_Time_Used1,
		Is_Display_YTD_Sick_Time_Used2,
		Is_Display_YTD_Sick_Time_Used3,
		rule_name1,
		rule_name2,
		rule_name3
    )
    SELECT @V_Pay_Sheet_Id AS pay_sheet_id,
           NULL AS work_state,
           NULL AS city,
           0 AS is_accrual,
           NULL AS pay_date,
           'CA' AS work_state1,
           '' AS city1,
           0 AS hours1,
           0 AS accrued_hours1,
           'CA' AS work_state2,
           '' AS city2,
           0 AS hours2,
           0 AS accrued_hours2,
           '' AS work_state3,
           '' AS city3,
           0 AS hours3,
           0 AS accrued_hours3,
		   0 AS taken_hours1,
		   0 AS taken_hours2,
		   0 AS taken_hours3,
           0 AS Is_Show_Last_Pay_Period_Balance1,
           0 AS Is_Show_Last_Pay_Period_Balance2,
           0 AS Is_Show_Last_Pay_Period_Balance3,
           1 AS Is_Covid_Sick_Time,
           'CA COVID-19 Supp Sick - COVID-19' AS Verbiage1,
           'CA COVID-19 Supp Sick - Covered Reason' AS Verbiage2,
		   0 AS rule_id,
		   0 AS Is_Display_YTD_Sick_Time_Used1,
		   0 AS Is_Display_YTD_Sick_Time_Used2,
		   0 AS Is_Display_YTD_Sick_Time_Used3,
		      '' as rule_name1,
		   '' as rule_name2,
		   '' as rule_name3
    WHERE NOT EXISTS
    (
        SELECT 1 FROM #tworking1 WHERE Is_Covid_Sick_Time = 1
    )
          AND EXISTS
    (
        SELECT 1 FROM #tworking1 WHERE work_state LIKE 'CA%'
    );

          
    UPDATE wc
    SET wc.hours1 = acc.taken_hours
    FROM #tworking1 wc
        JOIN #taccrual acc
            ON acc.pay_sheet_id = wc.pay_sheet_id
    WHERE acc.Verbiage = 'CA COVID-19 Supp Sick - COVID-19'
          AND wc.Is_Covid_Sick_Time = 1;

    UPDATE wc
    SET wc.hours2 = acc.taken_hours
    FROM #tworking1 wc
        JOIN #taccrual acc
            ON acc.pay_sheet_id = wc.pay_sheet_id
    WHERE acc.Verbiage = 'CA COVID-19 Supp Sick - Covered Reason'
          AND wc.Is_Covid_Sick_Time = 1;


    DROP TABLE IF EXISTS #tresultser;
    CREATE TABLE #tresultser
    (
        id INT IDENTITY,
        is_accrual TINYINT
            DEFAULT '0',
        pay_date DATE,
        work_state1 VARCHAR(50),
        city1 VARCHAR(100),
        hours1 DECIMAL(8, 2),
        accrued_hours1 DECIMAL(8, 2),
        work_state2 VARCHAR(50),
        city2 VARCHAR(100),
        hours2 DECIMAL(8, 2),
        accrued_hours2 DECIMAL(8, 2),
        work_state3 VARCHAR(50),
        city3 VARCHAR(100),
        hours3 DECIMAL(8, 2),
        accrued_hours3 DECIMAL(8, 2),
        isShowLastPPBalance1 BIT
            DEFAULT ((0)),
        isShowLastPPBalance2 BIT
            DEFAULT ((0)),
        isShowLastPPBalance3 BIT
            DEFAULT ((0)),
        Is_Covid_Sick_Time BIT NOT NULL
            DEFAULT ((0)),
        pay_sheet_id INT,
        Verbiage1 VARCHAR(100) NULL,
        Verbiage2 VARCHAR(100) NULL,
	    taken_hours1 DECIMAL(8, 2),
		taken_hours2 DECIMAL(8, 2),
		taken_hours3 DECIMAL(8, 2),
		Is_Sf_Pay_Type  BIT  NOT NULL
            DEFAULT ((0))
			,
		rule_name1 VARCHAR(200),
		rule_name2  VARCHAR(200),
		rule_name3  VARCHAR(200)
		
    );

IF EXISTS (SELECT 1 FROM #tworking1 w1  JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id=w1.rule_id
	 AND sr.Is_Deleted=0 AND sr.Rule_Name='GENERAL SICK TIME' )
	 BEGIN 
    INSERT INTO #tresultser(is_accrual,
        pay_date,
        work_state1,
        city1,
        hours1,
        accrued_hours1,
        work_state2,
        city2,
        hours2,
        accrued_hours2,
        work_state3,
        city3,
        hours3,
        accrued_hours3,
        isShowLastPPBalance1,
        isShowLastPPBalance2,
        isShowLastPPBalance3,
        Is_Covid_Sick_Time,
        pay_sheet_id,
        Verbiage1,
        Verbiage2,
	    taken_hours1,
		taken_hours2,
		taken_hours3,
		Is_Sf_Pay_Type)
   SELECT * FROM ( 

   SELECT DISTINCT 
	       w1.is_accrual,
           w1.pay_date,
           w1.work_state1,
           w1.city1,
           w1.hours1 AS  hours1,
           w1.accrued_hours1,
           '' AS  work_state2,
           '' AS city2,
           NULL  AS hours2,
           NULL AS accrued_hours2,
           '' AS work_state3,
           '' AS city3,
           NULL AS hours3,
           NULL AS accrued_hours3,
           w1.Is_Show_Last_Pay_Period_Balance1,
           NULL AS Is_Show_Last_Pay_Period_Balance2,
           NULL asIs_Show_Last_Pay_Period_Balance3,
		   ISNULL(w1.Is_Covid_Sick_Time, 0) AS Is_Covid_Sick_Time,
           w1.pay_sheet_id,
           w1.Verbiage1,
           w1.Verbiage2,
		   IIF(W1.Is_Display_YTD_Sick_Time_Used1=1,w1.taken_hours1,NULL) AS taken_hours1 ,
		   NULL AS taken_hours2,
		   NULL AS taken_hours3,
		   0 AS Is_Sf_Pay_Type
		  FROM #tworking1 w1 LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id=w1.rule_id
	 AND sr.Is_Deleted=0 AND sr.Rule_Name='GENERAL SICK TIME'
	  WHERE   is_accrual = 0 
	  AND ISNULL(Is_Covid_Sick_Time, 0)=1 AND w1.rule_id=0
          OR
          (
              is_accrual = 1
              AND
              (
                  pay_date IS NOT NULL
                  OR work_state1 IS NOT NULL
              )
          )	  )a
    ORDER BY a.work_state1,
             IIF(Is_Covid_Sick_Time = 1 , 99, is_accrual),
             Is_Covid_Sick_Time OFFSET 0 ROWS FETCH NEXT 100 ROWS ONLY;
			 END
          ELSE
		  BEGIN
		    INSERT INTO #tresultser
			 SELECT * FROM ( 
			 SELECT DISTINCT 
	       w1.is_accrual,
           w1.pay_date,
           w1.work_state1,
           w1.city1,
           w1.hours1 AS  hours1,
		  --w1.hours1,
           w1.accrued_hours1,
           w1.work_state2,
           w1.city2,
           w1.hours2,
           w1.accrued_hours2,
           w1.work_state3,
           w1.city3,
           w1.hours3,
           w1.accrued_hours3,
           w1.Is_Show_Last_Pay_Period_Balance1,
           w1.Is_Show_Last_Pay_Period_Balance2,
           w1.Is_Show_Last_Pay_Period_Balance3,
           ISNULL(w1.Is_Covid_Sick_Time, 0) AS Is_Covid_Sick_Time,
           w1.pay_sheet_id,
           w1.Verbiage1,
           w1.Verbiage2,
		   IIF(ISNULL(w1.Is_Display_YTD_Sick_Time_Used1,0)=1,w1.taken_hours1,NULL) AS taken_hours1,
		   IIF(ISNULL(w1.Is_Display_YTD_Sick_Time_Used2,0)=1,w1.taken_hours2,NULL) AS taken_hours2,
		   IIF(ISNULL(w1.Is_Display_YTD_Sick_Time_Used3,0)=1,w1.taken_hours3,NULL) AS taken_hours3,
		  IIF( ptr.Pay_Type_Id IS NOT NULL ,1,0) AS Is_Sf_Pay_Type,
		  w1.rule_name1,
		  w1.rule_name2,
		  w1.rule_name3
    FROM #tworking1 w1 
LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id=w1.rule_id
	 AND sr.Is_Deleted=0 AND sr.Rule_Name !='GENERAL SICK TIME'
LEFT JOIN CapsPay.Pr_Pay_Type ptr ON w1.Pay_Type_Id=ptr.Pay_Type_Id
	 AND ptr.Is_Deleted=0 AND  ptr.Pay_Type='675'
	  WHERE    ISNULL(Is_Covid_Sick_Time, 0)=0 AND IIF( ptr.Pay_Type_Id IS NOT NULL ,1,0)=0
          and
          (
              is_accrual = 1
              AND
              (
                  pay_date IS NOT NULL
                  OR work_state1 IS NOT NULL
              )
          )	  )a
    ORDER BY a.work_state1,
             IIF(Is_Covid_Sick_Time = 1, 99, IIF(Is_Sf_Pay_Type=1, 100, is_accrual)),
             Is_Covid_Sick_Time OFFSET 0 ROWS FETCH NEXT 100 ROWS ONLY;

		    INSERT INTO #tresultser
			 SELECT * FROM ( 
			 SELECT DISTINCT 
	       w1.is_accrual,
           w1.pay_date,
           w1.work_state1,
           w1.city1,
           w1.hours1 AS  hours1,
		  --w1.hours1,
           w1.accrued_hours1,
           w1.work_state2,
           w1.city2,
           w1.hours2,
           w1.accrued_hours2,
           w1.work_state3,
           w1.city3,
           w1.hours3,
           w1.accrued_hours3,
           w1.Is_Show_Last_Pay_Period_Balance1,
           w1.Is_Show_Last_Pay_Period_Balance2,
           w1.Is_Show_Last_Pay_Period_Balance3,
           ISNULL(w1.Is_Covid_Sick_Time, 0) AS Is_Covid_Sick_Time,
           w1.pay_sheet_id,
           w1.Verbiage1,
           w1.Verbiage2,
		   IIF(ISNULL(w1.Is_Display_YTD_Sick_Time_Used1,0)=1,w1.taken_hours1,NULL) AS taken_hours1,
		   IIF(ISNULL(w1.Is_Display_YTD_Sick_Time_Used2,0)=1,w1.taken_hours2,NULL) AS taken_hours2,
		   IIF(ISNULL(w1.Is_Display_YTD_Sick_Time_Used3,0)=1,w1.taken_hours3,NULL) AS taken_hours3,
		  IIF( ptr.Pay_Type_Id IS NOT NULL ,1,0) AS Is_Sf_Pay_Type,
		    w1.rule_name1,
		  w1.rule_name2,
		  w1.rule_name3
    FROM #tworking1 w1 
LEFT JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id=w1.rule_id
	 AND sr.Is_Deleted=0 AND sr.Rule_Name !='GENERAL SICK TIME'
LEFT JOIN CapsPay.Pr_Pay_Type ptr ON w1.Pay_Type_Id=ptr.Pay_Type_Id
	 AND ptr.Is_Deleted=0 AND  ptr.Pay_Type='675'
	  WHERE   is_accrual = 0 
	  AND ISNULL(Is_Covid_Sick_Time, 0)=1 OR IIF( ptr.Pay_Type_Id IS NOT NULL ,1,0)=1
          	  )a
    ORDER BY a.work_state1,
             IIF(Is_Covid_Sick_Time = 1, 99, IIF(Is_Sf_Pay_Type=1, 100, is_accrual)),
             Is_Covid_Sick_Time OFFSET 0 ROWS FETCH NEXT 100 ROWS ONLY;
			 END	



    SET @V_Sql = N'Select id,
                    is_accrual,
                    pay_date,
                    work_state1,
                    city1,
                    hours1,
                    accrued_hours1,
                    work_state2,
                    city2,
                    hours2,
                    accrued_hours2,
                    work_state3,
                    city3,
                    hours3,
                    accrued_hours3,
                    isShowLastPPBalance1,
                    isShowLastPPBalance2,
                    isShowLastPPBalance3,
                    Is_Covid_Sick_Time,
                    pay_sheet_id,
                    Verbiage1,
                    Verbiage2,
                    taken_hours1,
                    taken_hours2,
                    taken_hours3,
                    Is_Sf_Pay_Type,
					rule_name1,
		            rule_name2,
		            rule_name3  From #tresultser ';

	
    EXEC sp_executesql @Statement = @V_Sql;

END;
GO