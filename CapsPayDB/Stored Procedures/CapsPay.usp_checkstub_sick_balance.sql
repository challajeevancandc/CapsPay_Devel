SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_checkstub_sick_balance]
(@P_Pay_Sheet_Id BIGINT,
 @P_Invoice_Group_ID BIGINT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
	
	DECLARE @V_Pay_Sheet_Id BIGINT = @P_Pay_Sheet_Id;
	DECLARE @V_Invoice_Group_ID BIGINT = @P_Invoice_Group_ID;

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
			pay_sheet_id int
    );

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
				   b.pay_sheet_id as pay_sheet_id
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
								   ps.pay_sheet_id as pay_sheet_id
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
                            WHERE (ps.Pay_Sheet_Id = @V_Pay_Sheet_Id
							OR ps.Invoice_Group_Id = @V_Invoice_Group_ID)
                                  AND cl.Client_Id = sp.Client_Id
                                  AND sp.Last_Paid_Date < ps.Pay_Date
								  AND sp.is_deleted=0
                            GROUP BY sp.Client_Id,
                                     ps.Eor_Employee_Id,
                                     sp.rule_id,
									 ps.pay_sheet_id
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
				   b.pay_sheet_id as pay_sheet_id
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
								   ps.pay_sheet_id as pay_sheet_id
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
                            WHERE (ps.Pay_Sheet_Id = @V_Pay_Sheet_Id
							OR ps.Invoice_Group_Id = @V_Invoice_Group_ID)
                                  AND cl.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
                                  AND sp.Last_Paid_Date < ps.Pay_Date
								  AND sp.is_deleted=0
                            GROUP BY sp.Client_Sick_Time_Pool_Id,
                                     ps.Eor_Employee_Id,
                                     sp.rule_id,
									 ps.pay_sheet_id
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
		pay_sheet_id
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
                   stapd.Total_Sick_Time_Availble - acc_hours.total_sick_time_availble,
                   stapd.Total_Sick_Time_Availble)
              ) AS accrued_hours,
           SUM(IIF(acc_hours.total_sick_time_taken IS NOT NULL,
                   stapd.Total_Sick_Time_Taken - acc_hours.total_sick_time_taken,
                   stapd.Total_Sick_Time_Taken)
              ) AS taken_hours,
           stapd.rule_id,
           SUM(Stapd.prev_year_sick_time_available
                     + Stapd.total_sick_time_availble
              ) AS total_accrued_hours,
		   MAX(CONVERT(TINYINT,CASE WHEN csr.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN ISNULL(csr.Is_Show_Last_Pay_Period_Balance,0)
		        ELSE ISNULL(sick.Is_Show_Last_Pay_Period_Balance,0) END)) AS Is_Show_Last_Pay_Period_Balance,
				0,
				t1.pay_sheet_id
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
				   sheet.pay_sheet_id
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
                  AND Stapd.work_state IN (SELECT DISTINCT
                                                  SUBSTRING(work_state, 0, 3)
                                          FROM   #tworking1)
                  AND (Stapd.city IN (SELECT DISTINCT
                                          city
                                      FROM   #tworking1)
                      OR Stapd.city = '')
                  AND cl.Client_Id = stapd.Client_Id
                  AND (sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
							OR sheet.Invoice_Group_Id = @V_Invoice_Group_ID)
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
            GROUP BY sheet.Eor_Employee_Id,
                     ig.Client_Id,
                     Work_State,
                     stapd.City,
                     stapd.rule_id,
					 sheet.pay_sheet_id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1
        LEFT JOIN #accrued_hours acc_hours
            ON acc_hours.eor_employee_id = stapd.Eor_Employee_Id
               AND acc_hours.client_id = stapd.Client_Id
               AND acc_hours.city = stapd.City
			   AND acc_hours.work_state=stapd.Work_State
               AND acc_hours.is_pool = 0
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0
        LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
            ON csr.Sick_Time_Rule_Id = sick.Rule_Id
               AND csr.Client_Id = t1.Client_Id
               AND csr.Is_Active = 1 AND csr.Is_Deleted=0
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
		  AND ISNULL(stapd.Is_Covid_Sick_Time,0)=0
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
			 t1.pay_sheet_id;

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
		pay_sheet_id
    )
    SELECT MAX(stapd.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
           stapd.Work_State,
           stapd.City,
           SUM(   (IIF(
                       (
                           (stapd.prev_year_sick_time_available + stapd.Total_Sick_Time_Availble) > (CASE WHEN poolemprule.Available_Balance_Cap IS NOT NULL
						   AND poolemprule.Available_Balance_Cap>0 THEN poolemprule.Available_Balance_Cap
                                                                                                         WHEN poolclrule.Available_Balance_Cap IS NOT NULL
                                                                                                              AND poolclrule.Available_Balance_Cap > 0 THEN
                                                                                                             poolclrule.Available_Balance_Cap
                                                                                                         ELSE
                                                                                                             sick.Available_Balance_Cap
                                                                                                     END
                                                                                                    )
                           AND (CASE WHEN poolemprule.Available_Balance_Cap IS NOT NULL
						   AND poolemprule.Available_Balance_Cap>0 THEN poolemprule.Available_Balance_Cap
                                    WHEN poolclrule.Available_Balance_Cap IS NOT NULL
                                         AND poolclrule.Available_Balance_Cap > 0 THEN
                                        poolclrule.Available_Balance_Cap
                                    ELSE
                                        sick.Available_Balance_Cap
                                END
                               ) != 0
                       ),
                       (CASE WHEN poolemprule.Available_Balance_Cap IS NOT NULL
						   AND poolemprule.Available_Balance_Cap>0 THEN poolemprule.Available_Balance_Cap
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
                   stapd.Total_Sick_Time_Availble - acc_hours.total_sick_time_availble,
                   stapd.Total_Sick_Time_Availble)
              ) AS accrued_hours,
           SUM(IIF(acc_hours.total_sick_time_taken IS NOT NULL,
                   stapd.Total_Sick_Time_Taken - acc_hours.total_sick_time_taken,
                   stapd.Total_Sick_Time_Taken)
              ) AS taken_hours,
           stapd.rule_id,
           SUM(Stapd.prev_year_sick_time_available
                     + Stapd.total_sick_time_availble
              ) AS total_accrued_hours,
		   MAX(CONVERT(TINYINT,CASE WHEN poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN ISNULL(poolclrule.Is_Show_Last_Pay_Period_Balance,0)
		        ELSE ISNULL(sick.Is_Show_Last_Pay_Period_Balance,0) END)) AS Is_Show_Last_Pay_Period_Balance,
				0,
				t1.pay_sheet_id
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
				   sheet.pay_sheet_id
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
                  AND Stapd.work_state IN (SELECT DISTINCT
                                                  SUBSTRING(work_state, 0, 3)
                                          FROM   #tworking1)
                  AND (Stapd.city IN (SELECT DISTINCT
                                          city
                                      FROM   #tworking1)
                      OR Stapd.city = '')
                  AND cl.Client_Sick_Time_Pool_Id = stapd.Client_Sick_Time_Pool_Id
                  AND (sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
							OR sheet.Invoice_Group_Id = @V_Invoice_Group_ID)
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
            GROUP BY sheet.Eor_Employee_Id,
                     stapd.Client_Sick_Time_Pool_Id,
                     Work_State,
                     stapd.City,
                     stapd.rule_id,
					 sheet.pay_sheet_id
        ) t1
            ON t1.Pool_Processeed_History_Id = stapd.Pool_Processeed_History_Id
               AND stapd.Is_Eligible = 1
        LEFT JOIN #accrued_hours acc_hours
            ON acc_hours.eor_employee_id = stapd.Eor_Employee_Id
               AND acc_hours.client_id = stapd.Client_Sick_Time_Pool_Id
               AND acc_hours.city = stapd.City
			   AND acc_hours.work_state=stapd.Work_State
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
			 t1.pay_sheet_id;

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
		Verbiage
    )
    SELECT MAX(stapd.Processeed_History_Id) AS Employee_accrual_id,
           stapd.Work_State,
           stapd.City,
           SUM(   stapd.Total_Sick_Time_Availble-stapd.Total_Sick_Time_Taken) AS Hours,
           SUM(stapd.Total_Sick_Time_Availble
              ) AS accrued_hours,
           SUM(stapd.Total_Sick_Time_Taken
              ) AS taken_hours,
           stapd.rule_id,
           SUM(stapd.Total_Sick_Time_Availble
              ) AS total_accrued_hours,
		   0 AS Is_Show_Last_Pay_Period_Balance,
				1,
				t1.pay_sheet_id,
				stapd.Verbiage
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
				   sheet.pay_sheet_id,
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
				  AND stapd.Is_Covid_Sick_Time=1
                  AND Stapd.work_state IN (SELECT DISTINCT
                                                  SUBSTRING(work_state, 0, 3)
                                          FROM   #tworking1)
                  AND (Stapd.city IN (SELECT DISTINCT
                                          city
                                      FROM   #tworking1)
                      OR Stapd.city = '')
                  AND cl.Am_Customer_Num = stapd.Am_Customer_Num
                  AND (sheet.Pay_Sheet_Id = @V_Pay_Sheet_Id
							OR sheet.Invoice_Group_Id = @V_Invoice_Group_ID)
                  AND stapd.Last_Paid_Date < sheet.Pay_Date
            GROUP BY sheet.Eor_Employee_Id,
                     stapd.Am_Customer_Num,
                     Work_State,
                     stapd.City,
					 sheet.pay_sheet_id,
					 stapd.Pay_Type_Id
        ) t1
            ON t1.Employee_accrual_id = stapd.Processeed_History_Id
               AND stapd.Is_Eligible = 1 AND stapd.Is_Covid_Sick_Time=1
        INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick
            ON sick.Rule_Id = stapd.rule_id
               AND ISNULL(sick.City, '') = ISNULL(stapd.City, '')
               AND sick.Is_Deleted = 0
    WHERE 
          (
              (
                  sick.is_show_on_check_stub = 1
              )
          )
		  AND ISNULL(stapd.Is_Covid_Sick_Time,0)=1
    GROUP BY stapd.Work_State,
             stapd.City,
             stapd.rule_id,
			 t1.pay_sheet_id,
			 stapd.Verbiage;
END;
GO
