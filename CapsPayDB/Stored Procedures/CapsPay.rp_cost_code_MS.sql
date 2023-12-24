SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
CREATE PROCEDURE CapsPay.rp_cost_code_MS (@P_Office_Id        INT,    
                                           @P_Client_Id        VARCHAR(MAX),    
                                           @P_Project_Id       VARCHAR(MAX),    
                                           @P_Invoice_Group_Id_From INT,    
                                           @P_Invoice_Group_Id_To   INT,    
                                           @P_Invoice_From   BIGINT,    
                                           @P_Invoice_To     BIGINT,    
                                           @P_Client_Prod_Job_Num_Id VARCHAR(MAX),    
                                           @P_Batch_Id_From         INT,    
                                           @P_Batch_Id_To           INT,    
                                           @P_Work_State_From       VARCHAR(20),    
                                           @P_Resident_State        VARCHAR(20),    
                                           @P_Invoice_Date_From     DATE,    
                                           @P_Invoice_Date_To       DATE,    
                                           @P_Work_Date_From        DATE,    
                                           @P_Work_Date_To          DATE,    
                                           @P_Aggregate_By          VARCHAR(50),    
                                           @P_Print_Params          VARCHAR(1),    
                                           @P_Eor_Id                TINYINT,    
                                           @P_User_Id               INT,    
                                           @P_Report_Id             TINYINT,    
                                           @P_Is_Gtn_Process          BIT,
										   @P_Is_Gtn				 BIT )
                 
AS   
BEGIN  
    SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
  
    --  Development  
    DECLARE @V_Row_Number VARCHAR(8000);  
    DECLARE @V_Pay_Sheet_Id VARCHAR(8000);  
    DECLARE @V_User_Name VARCHAR(8000);  
    DECLARE @V_Eor_Name VARCHAR(8000);  
    DECLARE @V_Logo_Path VARCHAR(8000);  
    DECLARE @Sql NVARCHAR(MAX);  

    IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from report design, not Application  
    BEGIN  
        DECLARE @P_Invoice_Id_From INT;  
        DECLARE @P_Invoice_Id_To INT;  
        SET @P_Office_Id = NULL;  
        SET @P_Client_Id = NULL;  
        SET @P_Project_Id = NULL;  
        SET @P_Invoice_Group_Id_From = NULL;  
        SET @P_Invoice_Group_Id_To = NULL;  
        SET @P_Invoice_Id_From = NULL;  
        SET @P_Invoice_Id_To = NULL;  
        SET @P_Batch_Id_From = '58197';  
        SET @P_Batch_Id_To = '58197';  
        SET @P_Invoice_Date_From = NULL;  
        SET @P_Invoice_Date_To = NULL;  
        SET @P_Eor_Id = 1;  
        SET @P_User_Id = 8;  
    END;  
  
    --  check for valid parameters  
    --  temp tables and variables  
    SET @V_Row_Number = 1;  
    SET @V_Pay_Sheet_Id = 0;  
    SET @V_User_Name =  
    (  
        SELECT ISNULL(CONVERT(VARCHAR, usr.First_Name), '') + ' ' + ISNULL(CONVERT(VARCHAR, usr.Last_Name), '')  
        FROM CapsPay.Sys_Security_User usr  
        WHERE usr.Security_User_Id = @P_User_Id  
    );  
    SET @V_Eor_Name =  
    (  
        SELECT IIF(@P_Eor_Id=3,Corp_Name,'')  
        FROM CapsPay.Aa_Eor  
        WHERE Eor_Id = @P_Eor_Id  
              AND Is_Deleted = 0  
    );  
    SET @V_Logo_Path =  
    (  
        SELECT IIF(@P_Eor_Id=1,ISNULL(CONVERT(VARCHAR, Logo_Path), ''),'')  
        FROM CapsPay.Aa_Eor  
        WHERE Eor_Id = @P_Eor_Id  
              AND Is_Deleted = 0  
    );  
  
    IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL  
        DROP TABLE #tmpcrkeys;  
  
    IF OBJECT_ID('tempdb..#tmpCRKeys0') IS NOT NULL  
        DROP TABLE #tmpcrkeys0;  
  
    IF OBJECT_ID('tempdb..#tmpcrkeys') IS NOT NULL  
        DROP TABLE #tmpcrkeys;  
  
    IF OBJECT_ID('tempdb..#tmpCRTx') IS NOT NULL  
        DROP TABLE #tmpcrtx;  
  
 IF OBJECT_ID('tempdb..#tmpCRAgg') IS NOT NULL  
        DROP TABLE #tmpcragg;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg2') IS NOT NULL  
        DROP TABLE #tmpcragg2;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg3') IS NOT NULL  
        DROP TABLE #tmpcragg3;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg4') IS NOT NULL  
        DROP TABLE #tmpcragg4;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg5') IS NOT NULL  
        DROP TABLE #tmpcragg5;  
  
    IF OBJECT_ID('tempdb..#tmpCRRegister') IS NOT NULL  
        DROP TABLE #tmpcrregister;  
  
    IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL  
        DROP TABLE #wc_state_effective;  
  
    IF OBJECT_ID('tempdb..#tmpCC') IS NOT NULL  
        DROP TABLE #tmpcc;  
  
    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL  
        DROP TABLE #tmp_client_id;  
  
    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL  
        DROP TABLE #tmp_project_id;  
  
    IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL  
        DROP TABLE #tmp_office_id;  


		DROP TABLE IF EXISTS #generic_dates_stuff_11
		DROP TABLE IF EXISTS #tmp_pay_sheet_emp_work_dates
		DROP TABLE IF EXISTS #generic_dates_stuff_22
		DROP TABLE IF EXISTS #generic_dates_stuff
		DROP TABLE IF EXISTS #tmp_WorkDays
  
    CREATE TABLE #tmpcrkeys  
    (  
        eor_id BIGINT,  
        client_id BIGINT,  
        cost_group_id BIGINT,  
        invoice_id BIGINT,  
        pay_sheet_id BIGINT,  
        occ_description VARCHAR(100),  
        work_state VARCHAR(50),  
        union_name VARCHAR(100),  
        tracking_key_set_id BIGINT,
		aggregate_by VARCHAR(100)
    );  
  
    CREATE TABLE #tmpcrtx  
    (  
        table_id BIGINT IDENTITY,  
        invoice_id BIGINT,  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(10),  
        tx_occupation VARCHAR(100),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(100),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        rownum BIGINT NULL,  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),
		Sortorder VARCHAR(20),
        PRIMARY KEY (table_id)  
    );  
  
    DROP TABLE IF EXISTS #tmpcrtx1;  
    CREATE TABLE #tmpcrtx1  
    (  
        table_id BIGINT IDENTITY,  
        invoice_id BIGINT,  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(10),  
        tx_occupation VARCHAR(100),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(100),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        rownum BIGINT NULL,  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),
		Sortorder VARCHAR(20),
        PRIMARY KEY (table_id)  
    );  
    CREATE TABLE #tmpcragg  
    (  
        table_id BIGINT IDENTITY,  
        client_id BIGINT,  
        invoice_id BIGINT,  
        category_code VARCHAR(500),  
        category_desc VARCHAR(100),  
        cost_code VARCHAR(500),  
        cost_code_desc VARCHAR(250),  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(20),  
        tx_occupation VARCHAR(250),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(100),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        rownum BIGINT NULL,  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),  
        totalrownum BIGINT NULL,
		Sortorder VARCHAR(20),
        PRIMARY KEY (table_id)  
    );  
  
    CREATE TABLE #tmpcragg2  
    (  
        table_id BIGINT IDENTITY,  
        client_id BIGINT,  
      invoice_id BIGINT,  
        category_code VARCHAR(50),  
        category_desc VARCHAR(100),  
        cost_code VARCHAR(500),  
        cost_code_desc VARCHAR(250),  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(20),  
        tx_occupation VARCHAR(250),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(100),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        rownum BIGINT NULL,  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),  
        totalrownum BIGINT NULL,
		Sortorder VARCHAR(20),
		PRIMARY KEY (table_id)  
    );  
  
    CREATE TABLE #tmpcragg3  
    (  
        table_id BIGINT IDENTITY,  
        client_id BIGINT,  
        invoice_id BIGINT,  
        category_code VARCHAR(50),  
        category_desc VARCHAR(100),  
        cost_code VARCHAR(500),  
        cost_code_desc VARCHAR(250),  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(20),  
        tx_occupation VARCHAR(250),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(100),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),  
        rownum BIGINT NULL,  
        totalrownum BIGINT NULL,
		Sortorder VARCHAR(20),
        PRIMARY KEY (table_id)  
    );  
  
    CREATE TABLE #tmpcragg4  
    (  
        table_id BIGINT IDENTITY,  
        client_id BIGINT,  
        invoice_id BIGINT,  
        category_code VARCHAR(50),  
        category_desc VARCHAR(100),  
        cost_code VARCHAR(500),  
        cost_code_desc VARCHAR(250),  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(20),  
        tx_occupation VARCHAR(250),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(100),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        rownum BIGINT NULL,  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),  
        totalrownum BIGINT NULL,  
		Sortorder VARCHAR(20),
        PRIMARY KEY (table_id)  
    );  
  
    CREATE TABLE #tmpcragg5  
    (  
        table_id BIGINT IDENTITY,  
        client_id BIGINT,  
        invoice_id BIGINT,  
        category_code VARCHAR(50),  
        category_desc VARCHAR(100),  
        cost_code VARCHAR(500),  
        cost_code_desc VARCHAR(250),  
        pay_sheet_id BIGINT,  
        tx_type VARCHAR(20),  
        tx_occupation VARCHAR(250),  
        tx_work_state VARCHAR(50),  
        tx_union_name VARCHAR(50),  
        tx_cost_code VARCHAR(500),  
        tx_work_start DATE,  
        tx_work_end DATE,  
        tx_description VARCHAR(100),  
        tx_units DECIMAL(18, 2),  
        tx_rate DECIMAL(20, 6),  
        tx_rate_type VARCHAR(20),  
        tx_scale DECIMAL(18, 2),  
        tx_amount DECIMAL(20, 2),  
        tx_sort VARCHAR(50),  
        rownum BIGINT NULL,  
        misc_pay DECIMAL(20, 2),  
        fringe_pay DECIMAL(20, 2),  
        vac_pay DECIMAL(20, 2),  
        totalrownum BIGINT NULL,  
		Sortorder VARCHAR(20),
        PRIMARY KEY (table_id)  
    );  
  
    CREATE TABLE #tmp_client_id  
    (  
        client_id INT  
    );  
  
    SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');  
  
    EXEC sp_executesql @Sql;  
  
    CREATE TABLE #tmp_project_id  
    (  
        project_id INT  
    );  
  
    SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');  
  
    EXEC sp_executesql @Sql;  
  DROP TABLE IF EXISTS #tmp_Work_State
   CREATE TABLE #tmp_Work_State 
    (  
        Work_state VARCHAR(50)  
    );  
  
    SET @Sql = N'INSERT INTO #tmp_Work_State Select ' + REPLACE(CONCAT('''',@P_Work_State_From,''''), ',', ' UNION ALL Select ');  
  
    EXEC sp_executesql @Sql;  
    --  -----------------------------------  
    --  Grab the keys  
    --  -----------------------------------  
    INSERT #tmpcrkeys  
    SELECT  ig.Eor_Id AS eor_id,  
           MAX(cl.Client_Id) AS client_id,  
           MAX(COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)) AS cost_group_id,  
           pb.Invoice_Id AS invoice_id,  
          ps.Pay_Sheet_Id,  
           MAX(sched_occ.Description) AS occ_description,  
           MAX(tcg.Work_State) AS work_state,  
           MAX(un.Description) AS union_name,  
           MAX(COALESCE(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id)) AS tracking_key_set_id,
		   CASE WHEN @P_Aggregate_By='Invoice' THEN ig.Invoice_Group_Id
		   WHEN @P_Aggregate_By='Job' THEN proj.Job_Number
		   WHEN @P_Aggregate_By='Employee' THEN ps.Eor_Employee_Id
		   ELSE '' END AS aggregate_by
    FROM CapsPay.Pr_Invoice_Group ig  
        INNER JOIN CapsPay.Pr_Invoice inv  
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id  
               AND inv.Is_Deleted = 0  
        INNER JOIN CapsPay.Pa_Batch pb  
            ON inv.Invoice_Id = pb.Invoice_Id  
               AND pb.Is_Deleted = 0  
        INNER JOIN CapsPay.Ps_Pay_Sheet ps  
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id  
               AND ps.Is_Deleted = 0  
        INNER JOIN CapsPay.Tc_Timecard_Header tch  
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id  
               AND tch.Is_Deleted = 0  
        INNER JOIN CapsPay.Cl_Project proj  
            ON pb.Project_Id = proj.Project_Id  
        INNER JOIN CapsPay.Cl_Client cl  
            ON proj.Client_Id = cl.Client_Id  
        INNER JOIN CapsPay.Ax_Office office  
            ON pb.Office_Id = office.Office_Id  
        INNER JOIN CapsPay.Eo_Eor_Employee eor_emp  
            ON ps.Eor_Employee_Id = eor_emp.Eor_Employee_Id  
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg  
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id  
               AND tcg.Is_Deleted = 0  
        INNER JOIN CapsPay.Ax_Union_Local un  
            ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)  
               AND un.Is_Deleted = 0  
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON sched_occ.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id  
    WHERE ig.Eor_Id = @P_Eor_Id  
          AND  
          (  
              @P_Invoice_Group_Id_From IS NULL  
              OR  
              (  
                  ig.Invoice_Group_Id >= @P_Invoice_Group_Id_From  
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_Id_To  
              )  
          )  
          AND  
          (  
              @P_Invoice_From IS NULL  
              OR  
              (  
                  inv.Invoice_Num >= @P_Invoice_From  
                  AND inv.Invoice_Num <= @P_Invoice_To  
              )  
          )  
          AND  
          (  
              @P_Batch_Id_From IS NULL  
              OR  
              (  
                  pb.Batch_Id >= @P_Batch_Id_From  
                  AND pb.Batch_Id <= @P_Batch_Id_To  
              )  
          )  
          AND  
          (  
              @P_Client_Id IS NULL  
              OR (cl.Client_Id IN  
                  (  
                      SELECT client_id FROM #tmp_client_id  
                  )  
                 )  
          )  
          AND  
          (  
              @P_Project_Id IS NULL  
              OR (proj.Project_Id IN  
                  (  
                      SELECT project_id FROM #tmp_project_id  
                  )  
                 )  
          )  
          AND  
          (  
              @P_Invoice_Date_From IS NULL  
              OR  
              (  
                  ig.Pay_Date >= @P_Invoice_Date_From  
                  AND ig.Pay_Date <= @P_Invoice_Date_To  
              )  
          ) 
		  AND  
          (  
              @P_Work_Date_From IS NULL  
              OR  
              (  
                  ig.Pay_Date >= @P_Work_Date_From  
                  AND ig.Pay_Date <= @P_Work_Date_To  
              )  
          )  
          AND  
          (  
              (  
                  @P_Invoice_Group_Id_From IS NOT NULL  
                  OR @P_Invoice_From IS NOT NULL  
                  OR @P_Batch_Id_From IS NOT NULL  
              )  
              OR ig.Is_Finalized = 1  
          )
		  AND (@P_Work_State_From IS NULL 
		  OR (tcg.Work_State IN (
		  SELECT Work_state FROM #tmp_Work_State)))
		          AND ig.Is_Deleted = 0  
    GROUP BY   ig.eor_id,
            
             pb.Invoice_Id,  
             ps.Pay_Sheet_Id,  
            CASE WHEN @P_Aggregate_By='Invoice' THEN ig.Invoice_Group_Id
		   WHEN @P_Aggregate_By='Job' THEN proj.Job_Number
		   WHEN @P_Aggregate_By='Employee' THEN ps.Eor_Employee_Id
		   ELSE '' END
    
    --  Transactions  
    --  Gross Pay  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		Sortorder
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'a' AS tx_type,  
           ISNULL(sched_occ.Description,  '') AS tx_occupation,  
           loc.Loc_State AS tx_state,  
           un.Description AS tx_union_name,  
           concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           (tcg.Work_Start_Date) AS tx_work_start,  
           (tcg.Work_End_Date) AS tx_work_end,  
           pt.Description AS tx_description,  
           SUM(tcg.G_Hours) AS tx_units,  
           tcg.G_Calc_Pay_Rate AS tx_rate,  
           NULL AS tx_rate_type,  
           (CONVERT(DECIMAL, tcg.G_Mult) / 100) AS tx_scale,  
           SUM(tcg.G_Gross) AS tx_amount,  
           MAX(pt.Sort_Order) AS tx_sort,
		   tcg.Pay_Type AS Sortorder
		   

		  
    FROM  
    (  
        SELECT DISTINCT  
               pay_sheet_id,  
               invoice_id  
        FROM #tmpcrkeys  
    ) AS #tmpcrkeys  
        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
		JOIN CapsPay.vw_Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id=tch.Timecard_Header_Id
		AND tcg.Is_Deleted=0
       INNER JOIN CapsPay.Pr_Pay_Type pt  
            ON tcg.Pay_Type_Id = pt.Pay_Type_Id  
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcg.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
        INNER JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        INNER JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        INNER JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
        INNER JOIN CapsPay.Su_Location loc  
            ON tcg.Location_Id = loc.Location_Id  
    WHERE pt.Description NOT LIKE '%VACATION%'  
          AND pt.Description NOT LIKE '%HOLIDAY%' 
		  AND NOT pt.Is_Expense=1 
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)),  
             ISNULL(sched_occ.Description, ''),
			     tcg.Work_Start_Date ,  
                 tcg.Work_End_Date ,  
             loc.Loc_State,  
             un.Description,  
             pt.Description,  
             tcg.G_Calc_Pay_Rate,  
             (CONVERT(DECIMAL, tcg.G_Mult) / 100),
			 tcg.Pay_Type
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_sort,
			 tcg.Pay_Type,
             tx_description
			 ;  

			  INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'a' AS tx_type,  
           null AS tx_occupation,  
           loc.Loc_State AS tx_state,   
           NULL AS tx_union_name,  
           concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           tcg.Expense_Date AS tx_work_start,  
           tcg.Expense_Date AS tx_work_end,  
         pt.Description  AS tx_description,  
           NULL AS tx_units,  
           tcg.Expense_Rate AS tx_rate,  
           NULL AS tx_rate_type,  
           1 AS tx_scale,  
           SUM(tcg.Expense_Amount) AS tx_amount,  
           MAX(pt.Sort_Order) AS tx_sort,
		   NULL AS sortorder
		   
    FROM  
    (  
        SELECT DISTINCT  
               pay_sheet_id,  
                invoice_id  
        FROM #tmpcrkeys  
    ) AS #tmpcrkeys  
	     INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		 AND tch.Is_Deleted=0
        INNER JOIN CapsPay.vw_Tc_Expense tcg  
          ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
		  AND tcg.Is_Deleted=0
        INNER JOIN CapsPay.Pr_Pay_Type pt  
            ON tcg.Pay_Type_Id = pt.Pay_Type_Id  
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcg.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
        INNER JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        INNER JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        INNER JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
        INNER JOIN CapsPay.Su_Location loc  
            ON tcg.Location_Id = loc.Location_Id  
       WHERE pt.Description NOT LIKE '%VACATION%'  
          AND pt.Description NOT LIKE '%HOLIDAY%' 
         AND NOT pt.Is_Expense=1 
		    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
            concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)),  
          
			
			  loc.Loc_State, 
			  pt.Description,
			  tcg.Expense_Date,
              tcg.Expense_Rate
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_sort,  
             tx_description;  
  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'a' AS tx_type,  
           ISNULL(sched_occ.Description, '') AS tx_occupation,  
           loc.Loc_State AS tx_state,  
           un.Description AS tx_union_name,  
          concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           (tcg.Other_Pay_Date) AS tx_work_start,  
           (tcg.Other_Pay_Date) AS tx_work_end,  
           pt.Description AS tx_description,  
           SUM(tcg.Other_Pay_Quantity) AS tx_units,  
           tcg.Other_Pay_Rate AS tx_rate,  
           NULL AS tx_rate_type,  
           1 AS tx_scale,  
           SUM(tcg.Other_Pay_Total_Gross) AS tx_amount,  
           MAX(pt.Sort_Order) AS tx_sort,
		   NULL AS sortorder
		   
    FROM  
    (  
        SELECT DISTINCT  
               pay_sheet_id,  
               invoice_id  
        FROM #tmpcrkeys  
    ) AS #tmpcrkeys  
	    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
   		INNER JOIN CapsPay.vw_Tc_Other_Pay tcg  
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
		AND tcg.Is_Deleted=0
        INNER JOIN CapsPay.Pr_Pay_Type pt  
            ON tcg.Pay_Type_Id = pt.Pay_Type_Id  
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcg.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
        INNER JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        INNER JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        INNER JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
        INNER JOIN CapsPay.Su_Location loc  
            ON tch.Location_Id = loc.Location_Id  
    WHERE pt.Description NOT LIKE '%VACATION%'  
          AND pt.Description NOT LIKE '%HOLIDAY%' 
         AND  tcg.Is_Taxable=1
		 AND NOT pt.Is_Expense=1 
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
            concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)),  
             ISNULL(sched_occ.Description, ''),  
			  tcg.Other_Pay_Date ,   
             loc.Loc_State,  
             un.Description,  
             pt.Description,  
             tcg.Other_Pay_Rate 
             
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_sort,  
             tx_description;
			 
			 

    --  Fringes (Billing, excl WC)  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           COALESCE(   CASE  
                           WHEN tcb.Work_State = '' THEN  
                               NULL  
                           ELSE  
                               tcb.Work_State  
                       END,  
                       #tmpcrkeys.work_state  
                   ) AS tx_work_state,  
           COALESCE(un.Description, #tmpcrkeys.union_name) AS tx_union_name,  
           COALESCE(  
                       tcb.Tk1_Val_Fringe,  
                      CONCAT((CASE
                          WHEN ISNULL(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN ISNULL(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   CONCAT('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN ISNULL((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN ISNULL(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 CONCAT('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN ISNULL(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        CONCAT('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN ISNULL(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               CONCAT('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN ISNULL(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      CONCAT('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN ISNULL(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             CONCAT('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN ISNULL(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    CONCAT('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN ISNULL(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           CONCAT('~', tcb.tk10_val)
                                                                                       END))
                   ) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           0 AS tx_units,  
           COALESCE(   CASE  
                           WHEN client_fee.Rate != 0 THEN  
                               client_fee.Rate  
                           ELSE  
                               NULL  
                       END,  
                       CASE  
                           WHEN ISNULL(CONVERT(VARCHAR, feeType.Fee_Type), '') = '' THEN  
                               tcb.Tax_Rate  
                           ELSE  
                               feeType.Rate  
                       END  
                   ) AS tx_rate,  
           COALESCE(MAX(feeType.Rate_Type), MAX(tcb.Calc_By), '') AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(tcb.Amount) AS tx_amount,  
           'a' AS tx_sort,
		   NULL AS sortorder		   
    FROM #tmpcrkeys  
        INNER JOIN CapsPay.Tc_Timecard_Header tch  
            ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id  
               AND tch.Is_Deleted = 0  
        INNER JOIN CapsPay.Vw_Timecard_Billing tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        LEFT JOIN CapsPay.Cf_Fee_Type feeType  
            ON tcb.Fee_Type_Id = feeType.Fee_Type_Id  
               AND feeType.Is_Deleted = 0  
        JOIN CapsPay.Pr_Invoice inv 
		ON inv.Invoice_Id=#tmpcrkeys.invoice_id
		AND inv.Is_Deleted=0
		JOIN CapsPay.Pr_Invoice_Group ig 
		ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
		AND ig.is_deleted=0
        LEFT JOIN CapsPay.Cl_Client_Fee client_fee  
            ON #tmpcrkeys.client_id = client_fee.Client_Id  
               AND tcb.Fee_Type_Id = client_fee.Fee_Type_Id  
               AND client_fee.Is_Deleted = 0  
			 	AND client_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
										       FROM CapsPay.Cl_Client_Fee fee
										       WHERE fee.Client_Fee_Id=client_fee.Client_Fee_Id
										       AND fee.Effective_Date<=ig.Pay_Date
											   AND fee.Effective_Date<= GETDATE()
										       AND (CASE WHEN fee.Expiry_Date IS NOT NULL
										       THEN
                                                                              fee.Expiry_Date
										        ELSE
										        DATEADD(DAY,1,ig.Pay_Date)
										        END )>ig.Pay_Date
										        AND fee.Is_Deleted=0)
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcb.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
               AND ISNULL(sched_occ.Description, '') = ISNULL(#tmpcrkeys.occ_description, '')  
        LEFT JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        LEFT JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        LEFT JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
               AND ISNULL(un.Description, '') = ISNULL(#tmpcrkeys.union_name, '')  
    WHERE ISNULL(tcb.Line_Type, '') NOT IN ( 'W','D')   
		  

    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             COALESCE(  
                         tcb.Tk1_Val_Fringe,  
                        CONCAT((CASE
                          WHEN ISNULL(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN ISNULL(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   CONCAT('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN ISNULL((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN ISNULL(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 CONCAT('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN ISNULL(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        CONCAT('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN ISNULL(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               CONCAT('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN ISNULL(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      CONCAT('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN ISNULL(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             CONCAT('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN ISNULL(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    CONCAT('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN ISNULL(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           CONCAT('~', tcb.tk10_val)
                                                                                       END))
                     ),  
             COALESCE(   CASE  
                             WHEN tcb.Work_State = '' THEN  
                                 NULL  
                             ELSE  
                                 tcb.Work_State  
                         END,  
                         #tmpcrkeys.work_state  
                     ),  
             COALESCE(un.Description, #tmpcrkeys.union_name),  
             tcb.Description,  
             COALESCE(   CASE  
                             WHEN client_fee.Rate != 0 THEN  
                                 client_fee.Rate  
                             ELSE  
                                 NULL  
                         END,  
                         CASE  
                             WHEN ISNULL(CONVERT(VARCHAR, feeType.Fee_Type), '') = '' THEN  
                                 tcb.Tax_Rate  
                             ELSE  
                                 feeType.Rate  
                         END  
                     )  
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             MAX(tcb.Line_Type) DESC;
 
    --  Fringes (WC)  
    --  effective dated WC rates  
    SELECT #tmpcrkeys.invoice_id,  
           ws.Wc_Group_Id,  
           ws.Wc_Code_Id,  
           ws.State,  
           MAX(ws.Effective_Date) AS effective_date,  
           MAX(ws.sub_wc_code) AS sub_wc_code  
    INTO #wc_state_effective  
    FROM #tmpcrkeys  
        INNER JOIN CapsPay.Pr_Invoice inv  
            ON #tmpcrkeys.invoice_id = inv.Invoice_Id  
               AND inv.Is_Deleted = 0  
        INNER JOIN CapsPay.Pr_Invoice_Group ig  
            ON inv.Invoice_Group_Id = ig.Invoice_Group_Id  
               AND ig.Is_Deleted = 0  
        INNER JOIN CapsPay.Pa_Batch pb  
            ON inv.Invoice_Id = pb.Invoice_Id  
               AND pb.Is_Deleted = 0  
        INNER JOIN CapsPay.Cl_Project proj  
            ON pb.Project_Id = proj.Project_Id  
        INNER JOIN CapsPay.Cl_Client cl  
            ON proj.Client_Id = cl.Client_Id  
        INNER JOIN CapsPay.Cf_Wc_State ws  
            ON COALESCE(ig.Wc_Group_Id, proj.Wc_Group_Id, cl.Wc_Group_Id) = ws.Wc_Group_Id  
    WHERE CONVERT(DATE, ws.Effective_Date) <= ig.Pay_Date  
          AND ws.Is_Employee_Workers_Comp = 0  
    GROUP BY #tmpcrkeys.invoice_id,  
      ws.Wc_Group_Id,  
             ws.Wc_Code_Id,  
             ws.State;  
  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           COALESCE(   CASE  
                           WHEN tcb.Work_State = '' THEN  
                               NULL  
                           ELSE  
                               tcb.Work_State  
                       END,  
                       #tmpcrkeys.work_state  
                   ) AS tx_work_state,  
           COALESCE(un.Description, #tmpcrkeys.union_name) AS tx_union_name,  
           COALESCE(  
                       tcb.Tk1_Val_Fringe,  
                       concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END))
                   ) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           0 AS tx_units,  
           wcState.Rate AS tx_rate,  
           MAX(tcb.Calc_By) AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(tcb.Amount) AS tx_amount,  
           'b' AS tx_sort,
		   NULL AS sortorder		   
     FROM  
    #tmpcrkeys   
        INNER JOIN CapsPay.Cl_Client cl  
            ON #tmpcrkeys.client_id = cl.Client_Id  
               AND cl.Is_Deleted = 0  
        INNER JOIN CapsPay.Tc_Timecard_Header tch  
            ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id  
               AND tch.Is_Deleted = 0  
        INNER JOIN CapsPay.Vw_Timecard_Billing tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN CapsPay.Cf_Wc_Code wcType  
            ON tcb.Wc_Code_Id = wcType.Wc_Code_Id  
               AND wcType.Is_Deleted = 0  
        LEFT JOIN #wc_state_effective  
            ON #tmpcrkeys.invoice_id = #wc_state_effective.invoice_id  
               AND cl.Wc_Group_Id = #wc_state_effective.Wc_Group_Id  
               AND tcb.Wc_Code_Id = #wc_state_effective.Wc_Code_Id  
               AND tcb.Work_State = #wc_state_effective.State  
        LEFT JOIN CapsPay.Cf_Wc_State wcState  
            ON #wc_state_effective.Wc_Group_Id = wcState.Wc_Group_Id  
               AND #wc_state_effective.Wc_Code_Id = wcState.Wc_Code_Id  
               AND #wc_state_effective.State = wcState.State  
               AND #wc_state_effective.effective_date = wcState.Effective_Date  
               AND wcState.sub_wc_code = #wc_state_effective.sub_wc_code  
               AND wcState.Is_Deleted = 0  
               AND wcState.Is_Employee_Workers_Comp = 0  
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcb.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
               AND ISNULL(sched_occ.Description, '') = ISNULL(#tmpcrkeys.occ_description, '')  
        LEFT JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        LEFT JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        LEFT JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
               AND ISNULL(un.Description, '') = ISNULL(#tmpcrkeys.union_name, '')  
    WHERE tcb.Line_Type = 'W'  
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             COALESCE(  
                         tcb.Tk1_Val_Fringe,  
                        concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)) 
                     ),  
             COALESCE(   CASE  
                             WHEN tcb.Work_State = '' THEN  
                                 NULL  
                             ELSE  
                                 tcb.Work_State  
                         END,  
                         #tmpcrkeys.work_state  
                     ),  
             COALESCE(un.Description, #tmpcrkeys.union_name), 
             wcState.Rate  
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;  
  
    --  Fringes (Union)  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		sortorder
		
    )  
     SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           COALESCE(un.Description, #tmpcrkeys.union_name) AS tx_union_name,  
           COALESCE(  
                       tcb.Tk1_Val_Fringe,  
                      concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END))
                   ) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
         NULL AS tx_description,  
           0 AS tx_units,  
           CASE  
               WHEN MAX(tcb.Calc_By) = '%' THEN  
           (MAX(tcb.Fringe_Rate) * 100)  
               ELSE  
                   MAX(tcb.Fringe_Rate)  
           END AS tx_rate,  
           MAX(tcb.Calc_By) AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.Fringe_Amount, 0)) AS tx_amount,  
           'c' AS tx_sort,
		   NULL AS sortorder		   
    FROM  
    #tmpcrkeys    
        INNER JOIN CapsPay.Tc_Timecard_Header tch  
            ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id  
               AND tch.Is_Deleted = 0  
        INNER JOIN CapsPay.Tc_Fringe tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN CapsPay.Fr_Fringe_Line frLine  
            ON tcb.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id  
               AND frLine.Is_Bill_To_Client = 1  
        INNER JOIN CapsPay.Fr_Fringe_Type frType  
            ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id  
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcb.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
               AND ISNULL(sched_occ.Description, '') = ISNULL(#tmpcrkeys.occ_description, '')  
        LEFT JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        LEFT JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        LEFT JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
               AND ISNULL(un.Description, '') = ISNULL(#tmpcrkeys.union_name, '')  
         
    WHERE frType.Is_Holiday = 0  
          AND frType.Is_Vacation = 0  
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             COALESCE(  
                         tcb.Tk1_Val_Fringe,  
                         concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END))
                     ),  
             #tmpcrkeys.work_state,  
             COALESCE(un.Description, #tmpcrkeys.union_name),  
  
             CASE  
                 WHEN tcb.Calc_By = '%' THEN  
             (tcb.Fringe_Rate * 100)  
                 ELSE  
                     tcb.Fringe_Rate  
             END  
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;  
  
    --  Batch Fees  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,
		sortorder		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           #tmpcrkeys.union_name AS tx_union_name,  
          concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           0 AS tx_units,  
           COALESCE(client_fee.Rate, feeType.Rate) AS tx_rate,  
           COALESCE(MAX(feeType.Rate_Type), MAX(tcb.Calc_By)) AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.Amount, 0)) AS tx_amount,  
           'd' AS tx_sort,
		   NULL AS sortorder		   
    FROM #tmpcrkeys  
        INNER JOIN CapsPay.Pa_Batch pb  
            ON #tmpcrkeys.invoice_id = pb.Invoice_Id  
               AND pb.Is_Deleted = 0  
        INNER JOIN CapsPay.Pa_Batch_Billing tcb  
            ON pb.Batch_Id = tcb.Batch_Id  
               AND tcb.Is_Deleted = 0  
        LEFT JOIN CapsPay.Cf_Fee_Type feeType  
            ON tcb.Fee_Type_Id = feeType.Fee_Type_Id  
        INNER JOIN CapsPay.Cl_Project proj  
            ON pb.Project_Id = proj.Project_Id  
               AND proj.Is_Deleted = 0  
        INNER JOIN CapsPay.Pr_Invoice inv
      	ON inv.Invoice_Id=#tmpcrkeys.invoice_id
		AND inv.Is_Deleted=0
		JOIN CapsPay.Pr_Invoice_Group ig 
		ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
		AND ig.is_deleted=0
        LEFT JOIN CapsPay.Cl_Client_Fee client_fee  
            ON proj.Client_Id = client_fee.Client_Id  
               AND tcb.Fee_Type_Id = client_fee.Fee_Type_Id  
               AND client_fee.Is_Deleted = 0  
			 	AND client_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
										    	FROM CapsPay.Cl_Client_Fee fee
										    	WHERE fee.Client_Fee_Id=client_fee.Client_Fee_Id
										    	AND fee.Effective_Date<=ig.Pay_Date
												AND fee.Effective_Date<= GETDATE()
										    	AND (CASE WHEN fee.Expiry_Date IS NOT NULL
										    	THEN
                                                 fee.Expiry_Date
										    	 ELSE
										    	 DATEADD(DAY,1,ig.Pay_Date)
										    	 END )>ig.Pay_Date
										    	AND fee.Is_Deleted=0)
        GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
            concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)),  
             #tmpcrkeys.work_state,  
             #tmpcrkeys.union_name,  
             COALESCE(client_fee.Rate, feeType.Rate)  
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;  
    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        misc_pay,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           MAX(occ_description) AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           #tmpcrkeys.union_name AS tx_union_name,  
concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           0 AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.Amount, 0)) AS misc_pay,  
           'd' AS tx_sort,
		   NULL AS sortorder		   
  FROM #tmpcrkeys  
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.Pay_Sheet_Id
		AND tch.Is_Deleted=0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN Capspay.Pr_Deduction_Type dedType ON tcb.deduction_type_id = dedType.deduction_type_id
                                                      AND dedType.is_deleted = 0
        
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
            concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)),  
             #tmpcrkeys.work_state,  
             #tmpcrkeys.union_name
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;
			   
	INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        misc_pay,  
        tx_sort,
		sortorder		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           #tmpcrkeys.union_name AS tx_union_name,  
     concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           pt.Description AS tx_description,  
           0 AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.G_Gross, 0)) AS misc_pay,  
           'd' AS tx_sort,
		   NULL AS sortorder		   
    FROM #tmpcrkeys  
        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN Capspay.Pr_Pay_Type pt ON tcb.pay_type_id = pt.pay_type_id
      WHERE pt.Description NOT LIKE '%VACATION%'  
          AND pt.Description NOT LIKE '%HOLIDAY%'
		  AND pt.Is_Expense=1 
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)),  
             #tmpcrkeys.work_state,  
             #tmpcrkeys.union_name,
			 pt.Description
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;


	INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        misc_pay,  
        tx_sort,
		sortorder		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
        NULL AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           #tmpcrkeys.union_name AS tx_union_name,  
     concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
            pt.Description AS tx_description,  
           0 AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.Expense_Amount, 0)) AS misc_pay,  
           'd' AS tx_sort,
		   NULL AS sortorder		   
    FROM #tmpcrkeys  
         INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
        INNER JOIN CapsPay.vw_Tc_Expense tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN Capspay.Pr_Pay_Type pt ON tcb.pay_type_id = pt.pay_type_id
      WHERE pt.Description NOT LIKE '%VACATION%'  
          AND pt.Description NOT LIKE '%HOLIDAY%'
		  AND pt.Is_Expense=1 

    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
  
             concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)),  
             #tmpcrkeys.work_state,
			 pt.Description,
             #tmpcrkeys.union_name
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;

	INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        misc_pay,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           #tmpcrkeys.occ_description AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           #tmpcrkeys.union_name AS tx_union_name,  
        concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           0 AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.Other_Pay_Total_Gross, 0)) AS misc_pay,  
           'd' AS tx_sort,
		   NULL AS sortorder		   
    FROM #tmpcrkeys  
         INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
        INNER JOIN CapsPay.vw_Tc_Other_Pay tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN Capspay.Pr_Pay_Type pt ON tcb.pay_type_id = pt.pay_type_id
      WHERE pt.Description NOT LIKE '%VACATION%'  
          AND pt.Description NOT LIKE '%HOLIDAY%'
		  AND pt.Is_Expense=1 

    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             #tmpcrkeys.occ_description,  
            concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)),  
             #tmpcrkeys.work_state,  
             #tmpcrkeys.union_name
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;

------------------------------------------------------------------------------------------------------------------------------

    INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        vac_pay,  
        tx_sort,
		sortorder		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           loc.Loc_State AS tx_state,  
           un.Description AS tx_union_name,  
           concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           NULL AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(tcg.G_Gross) AS vac_pay,  
           NULL AS tx_sort,
		   NULL AS sortorder		   
    FROM  
    (  
        SELECT DISTINCT  
               pay_sheet_id,   
               invoice_id  
        FROM #tmpcrkeys  
    ) AS #tmpcrkeys  
        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
		JOIN CapsPay.vw_Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id=tch.Timecard_Header_Id
		AND tcg.Is_Deleted=0
        INNER JOIN CapsPay.Pr_Pay_Type pt  
            ON tcg.Pay_Type_Id = pt.Pay_Type_Id  
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ  
            ON tcg.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id  
        INNER JOIN CapsPay.Hg_Schedule sched  
            ON sched_occ.Schedule_Id = sched.Schedule_Id  
        INNER JOIN CapsPay.Hg_Union_Contract un_cont  
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id  
        INNER JOIN CapsPay.Ax_Union_Local un  
            ON un_cont.Union_Local_Id = un.Union_Local_Id  
        INNER JOIN CapsPay.Su_Location loc  
            ON tcg.Location_Id = loc.Location_Id  
    WHERE (  
              pt.Description LIKE '%VACATION%'  
              OR pt.Description LIKE '%HOLIDAY%'  
          )  
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             ISNULL(sched_occ.Description, ''),  
            concat((CASE
                          WHEN isnull(tcg.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcg.tk1_val
                        END), (CASE
                                 WHEN isnull(tcg.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcg.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcg.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcg.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcg.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcg.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcg.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcg.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcg.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcg.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcg.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcg.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcg.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcg.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcg.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcg.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcg.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcg.tk10_val)
                                                                                       END)),  
             loc.Loc_State,  
             un.Description  
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_sort,  
             tx_description;  
  
  INSERT #tmpcrtx  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        vac_pay,  
        tx_sort,
		sortorder
		
    )  
    SELECT #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           'b' AS tx_type,  
           NULL AS tx_occupation,  
           #tmpcrkeys.work_state AS tx_state,  
           #tmpcrkeys.union_name AS tx_union_name,  
     CONCAT((CASE
                          WHEN ISNULL(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN ISNULL(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   CONCAT('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN ISNULL((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN ISNULL(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 CONCAT('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN ISNULL(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        CONCAT('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN ISNULL(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               CONCAT('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN ISNULL(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      CONCAT('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN ISNULL(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             CONCAT('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN ISNULL(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    CONCAT('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN ISNULL(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           CONCAT('~', tcb.tk10_val)
                                                                                       END)) AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           NULL AS tx_description,  
           NULL AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           SUM(ISNULL(tcb.Expense_Amount, 0)) AS vac_pay ,  
           'd' AS tx_sort,
		   NULL AS sortorder		   
    FROM #tmpcrkeys  
         INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
		AND tch.Is_Deleted=0
        INNER JOIN CapsPay.vw_Tc_Expense tcb  
            ON tch.Timecard_Header_Id = tcb.Timecard_Header_Id  
               AND tcb.Is_Deleted = 0  
        INNER JOIN Capspay.Pr_Pay_Type pt ON tcb.pay_type_id = pt.pay_type_id
      WHERE (pt.Description  LIKE '%VACATION%'  
          OR pt.Description  LIKE '%HOLIDAY%')
    GROUP BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             #tmpcrkeys.occ_description,  
             concat((CASE
                          WHEN isnull(tcb.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            tcb.tk1_val
                        END), (CASE
                                 WHEN isnull(tcb.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('~', tcb.tk2_val)
                               END), (CASE
                                        WHEN isnull((tcb.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('~', tcb.tk3_val)
                                      END), (CASE
                                               WHEN isnull(tcb.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('~', tcb.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(tcb.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('~', tcb.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(tcb.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('~', tcb.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(tcb.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('~', tcb.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(tcb.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('~', tcb.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(tcb.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('~', tcb.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(tcb.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('~', tcb.tk10_val)
                                                                                       END)),  
             #tmpcrkeys.work_state,  
             #tmpcrkeys.union_name,
			 pt.Description
    ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_description;
    INSERT INTO #tmpcrtx1  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,  
        rownum,  
        misc_pay,  
        fringe_pay,  
        vac_pay,
		sortorder
		
    )  
    SELECT invoice_id,  
           pay_sheet_id,  
           tx_type,  
           tx_occupation,  
           tx_work_state,  
           tx_union_name,  
           tx_cost_code,  
           MIN(tx_work_start) AS tx_work_start,  
           MAX(tx_work_end) AS tx_work_end,  
           tx_description,  
           SUM(tx_units) AS tx_units,  
           tx_rate AS tx_rate ,  
           NULL  AS tx_rate_type,  
           tx_scale AS tx_scale,  
           sum(tx_amount) AS tx_amount,  
           NULL AS tx_sort,  
           rownum AS rownum,  
           sum(misc_pay) AS misc_pay,  
           sum(fringe_pay) AS fringe_pay,  
           sum(vac_pay) AS vac_pay,
		   sortorder
     FROM #tmpcrtx  #tmpcrkeys
    WHERE #tmpcrkeys.tx_work_start IS NOT NULL  
          AND #tmpcrkeys.tx_work_end IS NOT NULL
		  GROUP BY
		  invoice_id,  
           pay_sheet_id,  
           tx_type,  
           tx_occupation,  
           tx_work_state,  
           tx_union_name,  
           tx_cost_code,
		   sortorder,
		   tx_description,
           tx_rate,
           tx_scale,
           rownum
		  ORDER BY #tmpcrkeys.invoice_id,  
             #tmpcrkeys.pay_sheet_id,  
             tx_cost_code,  
             tx_sort,
			 sortorder,
             tx_description;  
  
    INSERT INTO #tmpcrtx1  
    (  
        invoice_id,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,  
        rownum,  
        misc_pay,  
        fringe_pay,  
        vac_pay,
		sortorder
    )  
    SELECT invoice_id,  
           pay_sheet_id,  
           NULL AS tx_type,  
           tx_occupation,  
           NULL AS tx_work_state,  
           NULL AS tx_union_name,  
           tx_cost_code AS tx_cost_code,  
           NULL AS tx_work_start,  
           NULL AS tx_work_end,  
           tx_description AS tx_description,  
           SUM(tx_units) AS tx_units,  
           NULL AS tx_rate,  
           NULL AS tx_rate_type,  
           NULL AS tx_scale,  
           NULL AS tx_amount,  
           NULL AS tx_sort,  
           NULL AS rownum,  
           SUM(misc_pay) AS misc_pay,  
           SUM(tx_amount) AS fringe_pay,  
           SUM(vac_pay) AS vac_pay,
		   Sortorder
    FROM #tmpcrtx  
    WHERE tx_work_start IS NULL  
          AND tx_work_end IS NULL  
    GROUP BY invoice_id,  
             pay_sheet_id,  
             tx_occupation,  
             tx_cost_code,
			 sortorder,
			 tx_description; 
  
		DROP TABLE IF EXISTS #maxsortorder;
		SELECT invoice_id,
			   --pay_sheet_id,
			   MAX(Sortorder) + 1 AS maxSortOrder
		INTO #maxsortorder
		FROM #tmpcrtx
		GROUP BY invoice_id--,
				 --pay_sheet_id;

		UPDATE #tmpcrtx1
		SET Sortorder = maxSortOrder
		FROM #tmpcrtx1 #tmpcrtx1
			JOIN #maxsortorder ms
				ON ms.invoice_id = #tmpcrtx1.invoice_id
				   --AND ms.pay_sheet_id = #tmpcrtx1.pay_sheet_id
		WHERE #tmpcrtx1.tx_work_state IS NULL
			  AND #tmpcrtx1.tx_work_end IS NULL;
  
    --  create aggregate table and   
    --  roll-ups for Cost Code and Category   
    -- aggr. CCs  
    SELECT cl.client_id,  
           ct.Cat_Type AS category_code,  
           MAX(ct.Description) AS category_desc,  
           MAX(cgd.Description) AS cost_code_desc,  
           CASE  
               WHEN cc.Tk1_Val = '' THEN  
                   '000'  
               ELSE  
                   cc.Tk1_Val  
           END + CASE  
                     WHEN ISNULL(CONVERT(VARCHAR, cc.Tk2_Val), '') > '' THEN  
                         ' | ' + cc.Tk2_Val  
                     ELSE  
                         ''  
                 END + CASE  
                           WHEN ISNULL(CONVERT(VARCHAR, cc.Tk3_Val), '') > '' THEN  
                               ' | ' + cc.Tk3_Val  
                           ELSE  
                               ''  
                       END + CASE  
                                 WHEN ISNULL(CONVERT(VARCHAR, cc.Tk4_Val), '') > '' THEN  
                                     ' | ' + cc.Tk4_Val  
                                 ELSE  
                                     ''  
                             END + CASE  
                                       WHEN ISNULL(CONVERT(VARCHAR, cc.Tk5_Val), '') > '' THEN  
                                           ' | ' + cc.Tk5_Val  
                                       ELSE  
                                           ''  
                                   END + CASE  
                                             WHEN ISNULL(CONVERT(VARCHAR, cc.Tk6_Val), '') > '' THEN  
                                                 ' | ' + cc.Tk6_Val  
                                             ELSE  
                                                 ''  
                                         END + CASE  
                                                   WHEN ISNULL(CONVERT(VARCHAR, cc.Tk7_Val), '') > '' THEN  
                                                       ' | ' + cc.Tk7_Val  
                                                   ELSE  
                                                       ''  
                                               END + CASE  
                                                         WHEN ISNULL(CONVERT(VARCHAR, cc.Tk8_Val), '') > '' THEN  
                                                             ' | ' + cc.Tk8_Val  
                                                         ELSE  
                                                             ''  
                                                     END + CASE  
                                                               WHEN ISNULL(CONVERT(VARCHAR, cc.Tk9_Val), '') > '' THEN  
                                                                   ' | ' + cc.Tk9_Val  
                                                               ELSE  
                                                                   ''  
                                                           END  
           + CASE  
                 WHEN ISNULL(CONVERT(VARCHAR, cc.Tk10_Val), '') > '' THEN  
                     ' | ' + cc.Tk10_Val  
                 ELSE  
                     ''  
             END AS cost_code,  
           MAX(cgd.Description) AS cost_code_occupation  
    INTO #tmpcc  
    FROM #tmpcrkeys cl  
        INNER JOIN CapsPay.Cc_Cost_Group cg  
            ON cl.eor_id = cg.Eor_Id  
               AND cl.cost_group_id = cg.Cost_Group_Id  
               AND cg.Is_Deleted = 0  
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd  
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id  
               AND cgd.Is_Deleted = 0  
        INNER JOIN CapsPay.Cc_Cost_Code cc  
            ON cgd.Cost_Code_Id = cc.Cost_Code_Id  
               AND cl.eor_id = cc.Eor_Id  
               AND cc.Is_Deleted = 0  
        INNER JOIN CapsPay.Cc_Cat_Type ct  
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id  
               AND cl.eor_id = ct.Eor_Id  
               AND ct.Is_Deleted = 0  
    GROUP BY cl.client_id,  
             ct.Cat_Type,  
             CASE  
                 WHEN cc.Tk1_Val = '' THEN  
                     '000'  
                 ELSE  
                     cc.Tk1_Val  
             END + CASE  
                       WHEN ISNULL(CONVERT(VARCHAR, cc.Tk2_Val), '') > '' THEN  
                           ' | ' + cc.Tk2_Val  
                       ELSE  
                           ''  
                   END + CASE  
                             WHEN ISNULL(CONVERT(VARCHAR, cc.Tk3_Val), '') > '' THEN  
                                 ' | ' + cc.Tk3_Val  
                             ELSE  
                                 ''  
                         END + CASE  
                                   WHEN ISNULL(CONVERT(VARCHAR, cc.Tk4_Val), '') > '' THEN  
                                       ' | ' + cc.Tk4_Val  
                                   ELSE  
                                       ''  
                               END + CASE  
                                         WHEN ISNULL(CONVERT(VARCHAR, cc.Tk5_Val), '') > '' THEN  
                                             ' | ' + cc.Tk5_Val  
                                         ELSE  
                                             ''  
                                     END + CASE  
                                               WHEN ISNULL(CONVERT(VARCHAR, cc.Tk6_Val), '') > '' THEN  
                                                   ' | ' + cc.Tk6_Val  
                                               ELSE  
                                                   ''  
                                           END + CASE  
                                                     WHEN ISNULL(CONVERT(VARCHAR, cc.Tk7_Val), '') > '' THEN  
                                                         ' | ' + cc.Tk7_Val  
                                                     ELSE  
                                                         ''  
                                                 END + CASE  
                                                           WHEN ISNULL(CONVERT(VARCHAR, cc.Tk8_Val), '') > '' THEN  
                                                               ' | ' + cc.Tk8_Val  
                                                           ELSE  
                                                               ''  
                                                       END  
             + CASE  
                   WHEN ISNULL(CONVERT(VARCHAR, cc.Tk9_Val), '') > '' THEN  
                       ' | ' + cc.Tk9_Val  
                   ELSE  
                       ''  
               END + CASE  
                         WHEN ISNULL(CONVERT(VARCHAR, cc.Tk10_Val), '') > '' THEN  
                             ' | ' + cc.Tk10_Val  
                         ELSE  
                             ''  
                     END;  
  
    --  base agg (tx plus category and CC)  
    INSERT #tmpcragg  
    (  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_amount,  
        tx_scale,  
        tx_sort,  
        misc_pay,  
        fringe_pay,  
        vac_pay,
		sortorder
    )  
    SELECT NULL AS client_id,  
           #tmpcrkeys.invoice_id,
		   NULL   AS category_code,  
           NULL AS category_desc,  
           ISNULL(CONVERT(VARCHAR(500), #tmpcrtx.tx_cost_code), '') AS cost_code,  
           NULL AS cost_code_desc,
           #tmpcrtx.pay_sheet_id,  
           #tmpcrtx.tx_type,  
           #tmpcrtx.tx_occupation AS tx_occupation,  
           #tmpcrtx.tx_work_state,  
           #tmpcrtx.tx_union_name,  
           #tmpcrtx.tx_work_start,  
           #tmpcrtx.tx_work_end,  
           #tmpcrtx.tx_description,  
           #tmpcrtx.tx_units,  
           #tmpcrtx.tx_rate,  
           #tmpcrtx.tx_rate_type,  
           #tmpcrtx.tx_amount,  
           #tmpcrtx.tx_scale,  
           #tmpcrtx.tx_sort,  
           #tmpcrtx.misc_pay,  
           #tmpcrtx.fringe_pay,  
           #tmpcrtx.vac_pay,
		   sortorder
    FROM #tmpcrtx1 #tmpcrtx  
        INNER JOIN  
        (  
            SELECT DISTINCT  
                   invoice_id,  
                   pay_sheet_id
            FROM #tmpcrkeys  
        ) AS #tmpcrkeys  
            ON #tmpcrtx.invoice_id = #tmpcrkeys.invoice_id  
               AND #tmpcrtx.pay_sheet_id = #tmpcrkeys.pay_sheet_id  
    ORDER BY   
             -- 
             #tmpcrtx.invoice_id,  
             #tmpcrtx.pay_sheet_id,
			 category_code,
			 sortorder

 
    SET IDENTITY_INSERT #tmpcragg2 ON;  

    INSERT #tmpcragg2  
    (  
        table_id,  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,  
        rownum,  
        misc_pay,  
        fringe_pay,  
        vac_pay,  
        totalrownum,
		sortorder
    )  
    SELECT table_id,  
           client_id,  
           invoice_id,  
           category_code,  
           category_desc,  
           cost_code,  
           cost_code_desc,  
           pay_sheet_id,  
           tx_type,  
           tx_occupation,  
           tx_work_state,  
           tx_union_name,  
           tx_cost_code,  
           tx_work_start,  
           tx_work_end,  
           tx_description,  
           tx_units,  
           tx_rate,  
           tx_rate_type,  
           tx_scale,  
           tx_amount,  
           tx_sort,  
           rownum,  
           misc_pay,  
           fringe_pay,  
           vac_pay,  
           totalrownum,
		   sortorder
    FROM #tmpcragg;  
  
    SET IDENTITY_INSERT #tmpcragg2 OFF;  
    SET IDENTITY_INSERT #tmpcragg3 ON;  
  
    INSERT #tmpcragg3  
    (  
        table_id,  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,  
        rownum,  
        misc_pay,  
        fringe_pay,  
        vac_pay,  
        totalrownum,
		sortorder
    )  
    SELECT table_id,  
           client_id,  
           invoice_id,  
           category_code,  
           category_desc,  
           cost_code,  
           cost_code_desc,  
           pay_sheet_id,  
           tx_type,  
           tx_occupation,  
           tx_work_state,  
           tx_union_name,  
           tx_cost_code,  
           tx_work_start,  
           tx_work_end,  
           tx_description,  
           tx_units,  
           tx_rate,  
           tx_rate_type,  
           tx_scale,  
           tx_amount,  
           tx_sort,  
           rownum,  
           misc_pay,  
           fringe_pay,  
           vac_pay,  
           totalrownum,
		   sortorder
    FROM #tmpcragg;  
  
    SET IDENTITY_INSERT #tmpcragg3 OFF;  
  
    --  calc other aggregates  
    --  cost code aggregate  
    --  skip if only 1 pay sheet for the agg  
    INSERT #tmpcragg  
    (  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_work_start,  
        tx_work_end,  
        tx_type,  
        tx_union_name,  
        tx_occupation,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,
		sortorder
    )  
    SELECT client_id,  
           #tmpcragg2.invoice_id,  
           category_code,  
           MAX(category_desc),  
           cost_code,  
           MAX(cost_code_desc),  
           0 AS pay_sheet_id,  
           MIN(tx_work_start) AS tx_work_start,  
           MAX(tx_work_end) AS tx_work_end,  
           tx_type,  
           CASE  
               WHEN tx_type = 'a' THEN  
                   tx_union_name  
               ELSE  
                   ''  
           END,  
           CASE  
               WHEN tx_type = 'a' THEN  
                   tx_occupation  
               ELSE  
                   ''  
           END,  
           tx_description,  
           SUM(tx_units) AS tx_units,  
           tx_rate,  
           MAX(tx_rate_type),  
           tx_scale,  
           SUM(tx_amount) AS tx_amount,
		   sortorder
    FROM #tmpcragg2  
        INNER JOIN  
        (  
            SELECT invoice_id,  
                   category_code AS cat,  
                   cost_code AS cost,  
                   COUNT(DISTINCT pay_sheet_id) AS paysheet_count  
            FROM #tmpcragg3  
            GROUP BY invoice_id,  
                     category_code,  
                     cost_code  
        ) aggCnt  
            ON #tmpcragg2.invoice_id = aggCnt.invoice_id  
               AND #tmpcragg2.category_code = aggCnt.cat  
               AND #tmpcragg2.cost_code = aggCnt.cost  
    WHERE paysheet_count > 1  
    GROUP BY client_id,  
             #tmpcragg2.invoice_id,  
             category_code,  
             cost_code,  
             tx_type,  
             CASE  
                 WHEN tx_type = 'a' THEN  
                     tx_union_name  
                 ELSE  
                     ''  
             END,  
             CASE  
                 WHEN tx_type = 'a' THEN  
                     tx_occupation  
                 ELSE  
                     ''  
             END,  
             tx_sort,  
             tx_description,  
             tx_rate,  
             tx_scale,
			 sortorder;  
  
    --category_desc,cost_code_desc,tx_rate_type  
    --  category aggregate  
    --  skip if only 1 pay sheet for the agg  
    INSERT #tmpcragg  
    (  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_work_start,  
        tx_work_end,  
        tx_type,  
        tx_union_name,  
        tx_occupation,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,
		sortorder
    )  
    SELECT client_id,  
           #tmpcragg2.invoice_id,  
           category_code,  
           MAX(category_desc),  
           '' AS cost_code,  
           '' AS cost_code_desc,  
           0 AS pay_sheet_id,  
           MIN(tx_work_start) AS tx_work_start,  
           MAX(tx_work_end) AS tx_work_end,  
           tx_type,  
           CASE  
               WHEN tx_type = 'a' THEN  
                   tx_union_name  
               ELSE  
                   ''  
           END,  
           CASE  
               WHEN tx_type = 'a' THEN  
                   tx_occupation  
               ELSE  
                   ''  
           END,  
           tx_description,  
           SUM(tx_units) AS tx_units,  
           tx_rate,  
           tx_rate_type,  
           tx_scale,  
           SUM(tx_amount) AS tx_amount,
		   sortorder
    FROM #tmpcragg2  
        INNER JOIN  
        (  
            SELECT invoice_id,  
                   category_code AS cat,  
                   COUNT(DISTINCT pay_sheet_id) AS paysheet_count  
            FROM #tmpcragg3  
            GROUP BY invoice_id,  
                     category_code  
        ) aggCnt  
            ON #tmpcragg2.invoice_id = aggCnt.invoice_id  
               AND #tmpcragg2.category_code = aggCnt.cat  
    WHERE paysheet_count > 1  
          AND ISNULL(CONVERT(VARCHAR, category_code), '') != ''  
    GROUP BY client_id,  
             #tmpcragg2.invoice_id,  
             category_code,  
             tx_type,  
             CASE  
                 WHEN tx_type = 'a' THEN  
                     tx_union_name  
                 ELSE  
                     ''  
             END,  
             CASE  
                 WHEN tx_type = 'a' THEN  
                     tx_occupation  
                 ELSE  
                     ''  
             END,  
             tx_sort,  
             tx_description,  
             tx_rate,  
             tx_rate_type,  
             tx_scale,
			 sortorder;  
  
    --  
    --  work-around for issue with referencing temp table more than once in same query: clone the table  
    --  
    --SELECT TOP 0 * INTO #tmpCRAgg4 FROM #tmpCRAgg  
    SET IDENTITY_INSERT #tmpcragg4 ON;  
  
    INSERT #tmpcragg4  
    (  
        table_id,  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,  
        rownum,  
        totalrownum,
		sortorder
    )  
    SELECT table_id,  
           client_id,  
           invoice_id,  
           category_code,  
           category_desc,  
           cost_code,  
           cost_code_desc,  
           pay_sheet_id,  
           tx_type,  
           tx_occupation,  
           tx_work_state,  
           tx_union_name,  
           tx_cost_code,  
           tx_work_start,  
           tx_work_end,  
           tx_description,  
           tx_units,  
           tx_rate,  
           tx_rate_type,  
           tx_scale,  
           tx_amount,  
           tx_sort,  
           rownum,  
           totalrownum,
		   sortorder
    FROM #tmpcragg;  
  
    SET IDENTITY_INSERT #tmpcragg4 OFF;  
  
    --  
    --  sequence number within the inv, cat, code, pay sheet and type  
    --  
    UPDATE #tmpcragg  
    SET rownum =  
        (  
            SELECT COUNT(*)  
            FROM #tmpcragg4  
            WHERE #tmpcragg4.invoice_id = #tmpcragg.invoice_id  
                  AND #tmpcragg4.category_code = #tmpcragg.category_code  
                  AND #tmpcragg4.cost_code = #tmpcragg.cost_code  
                  AND #tmpcragg4.pay_sheet_id = #tmpcragg.pay_sheet_id  
                  AND #tmpcragg4.tx_type = #tmpcragg.tx_type  
                  AND #tmpcragg4.table_id <= #tmpcragg.table_id  
        );  
  
    --SELECT TOP 0 * INTO #tmpCRAgg5 FROM #tmpCRAgg  
    --INSERT #tmpCRAgg5 SELECT * FROM #tmpCRAgg  
    SET IDENTITY_INSERT #tmpcragg5 ON;  
  
    INSERT #tmpcragg5  
    (  
        table_id,  
        client_id,  
        invoice_id,  
        category_code,  
        category_desc,  
        cost_code,  
        cost_code_desc,  
        pay_sheet_id,  
        tx_type,  
        tx_occupation,  
        tx_work_state,  
        tx_union_name,  
        tx_cost_code,  
        tx_work_start,  
        tx_work_end,  
        tx_description,  
        tx_units,  
        tx_rate,  
        tx_rate_type,  
        tx_scale,  
        tx_amount,  
        tx_sort,  
        rownum,  
        totalrownum,
		sortorder
    )  
    SELECT table_id,  
           client_id,  
           invoice_id,  
           category_code,  
           category_desc,  
           cost_code,  
           cost_code_desc,  
           pay_sheet_id,  
           tx_type,  
           tx_occupation,  
           tx_work_state,  
           tx_union_name,  
           tx_cost_code,  
           tx_work_start,  
           tx_work_end,  
           tx_description,  
       tx_units,  
           tx_rate,  
           tx_rate_type,  
           tx_scale,  
           tx_amount,  
           tx_sort,  
           rownum,  
           totalrownum,
		   sortorder
    FROM #tmpcragg;  
  
    SET IDENTITY_INSERT #tmpcragg5 OFF;  

    --  this is for report 'Print When Expression' only  
    UPDATE #tmpcragg  
    SET totalrownum =  
        (  
            SELECT MAX(rownum)  
            FROM #tmpcragg5  
            WHERE #tmpcragg5.invoice_id = #tmpcragg.invoice_id  
                  AND #tmpcragg5.category_code = #tmpcragg.category_code  
                  AND #tmpcragg5.cost_code = #tmpcragg.cost_code  
                  AND #tmpcragg5.pay_sheet_id = #tmpcragg.pay_sheet_id  
                  AND #tmpcragg5.tx_type = #tmpcragg.tx_type  
        );  
  
    --  Client/Project/Employee data  
 
  DROP TABLE IF EXISTS #tmpinvoice
  SELECT invoice_id,
             FORMAT(MIN(tx_work_start),'MM/dd/yyyy') AS inv_min_work_date,
             FORMAT(MAX(tx_work_end),'MM/dd/yyyy') AS inv_max_work_date
      INTO   #tmpinvoice
      FROM   #tmpcrtx
      GROUP  BY invoice_id

	    DROP TABLE IF EXISTS #tmp_gross_lines
  SELECT pay_sheet_id,
             (tx_work_start) AS Work_Start_Date,
             (tx_work_end) AS work_end_date
      INTO   #tmp_gross_lines
      FROM   #tmpcrtx
      --GROUP  BY pay_sheet_id
	  
	 SELECT  DISTINCT Pay_Sheet_Id,Work_Start_Date,DAY(Work_Start_Date) AS dt,
				MONTH(Work_Start_Date) AS dm, YEAR(Work_Start_Date) AS dy
				INTO #generic_dates_stuff_11
                FROM #tmp_gross_lines WHERE work_start_date=work_end_date
				ORDER BY
                Work_Start_Date

	 SELECT pay_sheet_id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             ROW_NUMBER()
               OVER(
                 ORDER BY pay_sheet_id) AS rownum
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmp_gross_lines WHERE work_start_date<>work_end_date

	  DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0
 

         CREATE TABLE #generic_dates_stuff_22
        (
           pay_sheet_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )

      SET @V_Pay_Sheets=(SELECT COUNT(*)
                         FROM   #tmp_pay_sheet_emp_work_dates)

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_pay_sheet_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                 INSERT INTO #generic_dates_stuff_22 
                  SELECT DISTINCT
                         pay_sheet_id,
                         DATEADD(DAY, @I, @V_Min_Work_Date)AS Work_Start_Date,
                         DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
                    FROM   #tmp_pay_sheet_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

	;WITH cte AS (SELECT * FROM #generic_dates_stuff_11
	UNION 
	SELECT * FROM #generic_dates_stuff_22)
	SELECT * INTO #generic_dates_stuff	 FROM cte		

	  DROP TABLE IF EXISTS #generic_dates_stuff2
	        	SELECT DISTINCT
                  t2.pay_sheet_id,
            STRING_AGG(CONCAT(t2.dm,'/',t2.dt),', ')  AS work_days
      INTO   #tmp_WorkDays
      FROM   #generic_dates_stuff AS t2
	  GROUP BY t2.pay_sheet_id

	  DROP TABLE IF EXISTS #maxbillingcontact
		  SELECT aggregate_by,MAX(clb.Client_Billing_Contact_Id) AS Client_Billing_Contact_Id
		  INTO #maxbillingcontact
	  	  FROM #tmpcrkeys  
	INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id AND ps.Is_Deleted=0
	INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
        INNER JOIN CapsPay.Pr_Invoice inv  
            ON #tmpcrkeys.invoice_id = inv.Invoice_Id  
			AND inv.Invoice_Group_Id=ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0   
        INNER JOIN CapsPay.Pa_Batch pb  
            ON inv.Invoice_Id = pb.Invoice_Id  
               AND pb.Is_Deleted = 0  
        INNER JOIN CapsPay.Cl_Project proj  
            ON pb.Project_Id = proj.Project_Id  
        INNER JOIN CapsPay.Cl_Client cl  
            ON proj.Client_Id = cl.Client_Id  
        INNER JOIN CapsPay.Cl_Client_Billing_Contact clb  
            ON clb.Client_Id = cl.Client_Id  
               AND clb.Is_Deleted = 0  
               AND clb.Addr_Type = 'P'
			   GROUP BY aggregate_by

	  DROP TABLE IF EXISTS #tmpcrregisterdetails

      SELECT DISTINCT  #tmpcrkeys.aggregate_by,
           office.Process_Center_Name AS Process_Center_Name,  
           ISNULL(office.Addr_Line_1, '') AS Addr_Line_1,  
           ISNULL(office.Addr_Line_2, '') AS Addr_Line_2,  
           ISNULL(office.Addr_City, '') AS Addr_City,  
           ISNULL(office.Addr_State, '') AS Addr_State,  
           ISNULL(office.Addr_Zip, '') AS Addr_Zip,  
           ISNULL(office.Addr_Country, '') AS Addr_Country,  
           ISNULL(office.Phone, '') AS phone,  
           ISNULL(office.Fax, '') AS fax,  
           '' AS email,  
           #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           cl.Am_Customer_Num AS am_customer_num,  
           cl.Client_Id AS client_id,  
           cl.Client_Name AS Client_Name,  
           proj.Contract_Type_Id AS client_type,  
           proj.Proj_Name AS Proj_Name, 
		   proj.Contract_Type_Id,
           proj.Job_Number AS job_number,  
           inv.Invoice_Num AS invoice_num,  
           pb.Batch_Id,  
           NULL AS project_employee_id,  
           NULL AS eor_employee_id,  
           NULL  AS SSN,  
           NULL  AS payee          
		INTO #tmpcrregisterdetails
	  FROM #tmpcrkeys  
	INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id AND ps.Is_Deleted=0
	INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
        INNER JOIN CapsPay.Pr_Invoice inv  
            ON #tmpcrkeys.invoice_id = inv.Invoice_Id  
			AND inv.Invoice_Group_Id=ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0   
        INNER JOIN CapsPay.Pa_Batch pb  
            ON inv.Invoice_Id = pb.Invoice_Id  
               AND pb.Is_Deleted = 0  
        INNER JOIN CapsPay.Cl_Project proj  
            ON pb.Project_Id = proj.Project_Id  
        INNER JOIN CapsPay.Cl_Client cl  
            ON proj.Client_Id = cl.Client_Id  
        INNER JOIN CapsPay.Ax_Office office  
            ON COALESCE(ig.Invoice_Office_Id, pb.Invoice_Office_Id) = office.Office_Id  
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out  
            ON ps.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id  
        LEFT JOIN #maxbillingcontact mbc ON mbc.aggregate_by = #tmpcrkeys.aggregate_by
		LEFT JOIN CapsPay.Cl_Client_Billing_Contact clb  
            ON clb.Client_Billing_Contact_Id = mbc.Client_Billing_Contact_Id
               AND clb.Is_Deleted = 0  
               AND clb.Addr_Type = 'P'

			   DROP TABLE IF EXISTS #tmpcrregister_stuff
    SELECT DISTINCT  
	       #tmpcrkeys.aggregate_by,
           #tmpcrkeys.Process_Center_Name,  
           #tmpcrkeys.Addr_Line_1,  
           #tmpcrkeys.Addr_Line_2,  
           #tmpcrkeys.Addr_City,  
           #tmpcrkeys.Addr_State,  
           #tmpcrkeys.Addr_Zip,  
           #tmpcrkeys.Addr_Country,  
           #tmpcrkeys.phone,  
           #tmpcrkeys.fax,  
           '' AS email,  
           #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           REPLACE((STUFF(  
                    (  
                        SELECT DISTINCT  
                               CONCAT(',', cli1.am_customer_num)  
                        FROM #tmpcrregisterdetails cli1  
                        WHERE #tmpcrkeys.aggregate_by = cli1.aggregate_by  
                        ORDER BY CONCAT(',', cli1.am_customer_num)  
                        FOR XML PATH('')  
                    ),  
                    1,  
                    1,  
                    ''  
                         )  
                   ),  
                   '&amp;',  
                   '&'  
                  ) AS am_customer_num,  
            REPLACE((STUFF(  
                    (  
                        SELECT DISTINCT  
                               CONCAT(',', cli1.client_id)  
                        FROM #tmpcrregisterdetails cli1  
                        WHERE #tmpcrkeys.aggregate_by = cli1.aggregate_by  
                        ORDER BY CONCAT(',', cli1.client_id)  
                        FOR XML PATH('')  
                    ),  
                    1,  
                    1,  
                    ''  
                         )  
                   ),  
                   '&amp;',  
                   '&'  
                  ) AS client_id,  
           REPLACE((STUFF(  
                    (  
                        SELECT DISTINCT  
                               CONCAT(',', cli1.Client_Name)  
                        FROM #tmpcrregisterdetails cli1  
                        WHERE #tmpcrkeys.aggregate_by = cli1.aggregate_by  
                        ORDER BY CONCAT(',', cli1.Client_Name)  
                        FOR XML PATH('')  
                    ),  
                    1,  
                    1,  
                    ''  
                         )  
                   ),  
                   '&amp;',  
                   '&'  
                  ) AS Client_Name,  
           STUFF(  
           (  
               SELECT DISTINCT  
                      CONCAT(',', cont_type.Contract_Type)  
               FROM #tmpcrregisterdetails proj3  
                   INNER JOIN CapsPay.Hg_Contract_Type cont_type  
                       ON cont_type.Contract_Type_Id = proj3.Contract_Type_Id  
                          AND cont_type.Is_Deleted = 0  
               WHERE #tmpcrkeys.aggregate_by = proj3.aggregate_by  
     
               ORDER BY CONCAT(',', cont_type.Contract_Type)  
               FOR XML PATH('')  
           ),  
           1,  
           1,  
           ''  
                ) AS client_type,  
           STUFF(  
           (  
               SELECT DISTINCT  
                      CONCAT(',', proj4.Proj_Name)  
               FROM #tmpcrregisterdetails proj4  
               WHERE #tmpcrkeys.aggregate_by = proj4.aggregate_by  
   
               ORDER BY CONCAT(',', proj4.Proj_Name)  
               FOR XML PATH('')  
           ),  
           1,  
           1,  
           ''  
                ) AS Proj_Name,  
           STUFF(  
           (  
               SELECT DISTINCT  
                      CONCAT(',', proj2.Job_Number)  
               FROM #tmpcrregisterdetails proj2  
               WHERE #tmpcrkeys.aggregate_by = proj2.aggregate_by  

               ORDER BY CONCAT(',', proj2.Job_Number)  
               FOR XML PATH('')  
           ),  
           1,  
           1,  
           ''  
                ) AS job_number,  
           #tmpcrkeys.Invoice_Num AS invoice_num,  
           STUFF(  
           (  
               SELECT DISTINCT  
                      CONCAT(',', batch1.Batch_Id)  
               FROM #tmpcrregisterdetails batch1  
               WHERE #tmpcrkeys.aggregate_by = batch1.aggregate_by  

               ORDER BY CONCAT(',', batch1.Batch_Id)  
               FOR XML PATH('')  
           ),  
           1,  
           1,  
           ''  
                ) AS batches,  
           null AS project_employee_id
    INTO #tmpcrregister_stuff  
    FROM  
    #tmpcrregisterdetails #tmpcrkeys


  
	
	SELECT DISTINCT  #tmpcrkeys.aggregate_by,
           #tmpcrkeys.Process_Center_Name,  
           #tmpcrkeys.Addr_Line_1,  
           #tmpcrkeys.Addr_Line_2,  
           #tmpcrkeys.Addr_City,  
           #tmpcrkeys.Addr_State,  
           #tmpcrkeys.Addr_Zip,  
           #tmpcrkeys.Addr_Country,  
           #tmpcrkeys.phone,  
           #tmpcrkeys.fax,  
           '' AS email,  
           #tmpcrkeys.invoice_id,  
           #tmpcrkeys.pay_sheet_id,  
           #tmpcrkeys.am_customer_num,  
           #tmpcrkeys.client_id,  
           #tmpcrkeys.Client_Name,  
           #tmpcrkeys.client_type,  
           #tmpcrkeys.Proj_Name,  
           #tmpcrkeys.job_number,  
           #tmpcrkeys.Invoice_Num AS invoice_num,  
          #tmpcrkeys.batches,  
           null AS project_employee_id,  
           ps.Eor_Employee_Id AS eor_employee_id,  
              CASE  
               WHEN LEN(ISNULL(ps.Ssn, '')) > 8 THEN  
                   STUFF((STUFF(ps.Ssn, 4, 0, '-')), 7, 0, '-')  
               ELSE  
                   ps.Ssn  
           END AS SSN,  
           (ISNULL(ps.Last_Name + ', ', '')) + ISNULL(ps.First_Name, '') + (ISNULL(' ' + ps.Middle_Initial, '')) AS payee,  
           loan_out.Corp_Name AS corp_name,  
           loan_out.Fed_Id AS fed_id,  
           inv.Invoice_Group_Id AS invoice_group_id,  
           ps.Pay_Date AS pay_date,  
           clb.Addr_Line_1 AS cl_Addr_Line_1,  
           clb.Addr_Line_2 AS cl_Addr_Line_2,  
           clb.State AS cl_State,  
           clb.Zip AS cl_zip ,
		   clb.City AS cl_city,
		           CONCAT(
                     ISNULL(clb.Contact_Last_Name, ''),
                     IIF(ISNULL(clb.Contact_Last_Name, '') != '', CONCAT(', ', ISNULL(clb.Contact_First_Name, '')), '')
                 ) AS ATTN,
				            CONCAT(tinv.inv_min_work_date,' - ',tinv.inv_max_work_date)AS payenddate,
							   IIF(wd.work_days IS NOT NULL, CONCAT('Dates Worked: ', wd.work_days,' ',' '),'')  AS work_days

    INTO #tmpcrregister  
    FROM  
    #tmpcrregister_stuff #tmpcrkeys
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id AND ps.Is_Deleted=0
	INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
        INNER JOIN CapsPay.Pr_Invoice inv  
            ON #tmpcrkeys.invoice_id = inv.Invoice_Id  
			AND inv.Invoice_Group_Id=ig.Invoice_Group_Id
               AND inv.Is_Deleted = 0   
        INNER JOIN CapsPay.Pa_Batch pb  
            ON inv.Invoice_Id = pb.Invoice_Id  
               AND pb.Is_Deleted = 0  
        INNER JOIN CapsPay.Cl_Project proj  
            ON pb.Project_Id = proj.Project_Id  
        INNER JOIN CapsPay.Cl_Client cl  
            ON proj.Client_Id = cl.Client_Id  
        INNER JOIN CapsPay.Ax_Office office  
            ON COALESCE(ig.Invoice_Office_Id, pb.Invoice_Office_Id) = office.Office_Id  
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out  
            ON ps.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id  
        LEFT JOIN #maxbillingcontact mbc ON mbc.aggregate_by = #tmpcrkeys.aggregate_by
		LEFT JOIN CapsPay.Cl_Client_Billing_Contact clb  
            ON clb.Client_Billing_Contact_Id = mbc.Client_Billing_Contact_Id
               AND clb.Is_Deleted = 0  
               AND clb.Addr_Type = 'P'
    JOIN #tmpinvoice tinv ON tinv.invoice_id = #tmpcrkeys.invoice_id
    JOIN #tmp_WorkDays wd ON wd.pay_sheet_id = #tmpcrkeys.pay_sheet_id
	
	
	
	
	;  
    --  final RS  
	
    DROP TABLE IF EXISTS #pre_result;  
    SELECT REPLACE(#tmpcrregister.Process_Center_Name, '&amp;', '&') AS Process_Center_Name,  
           #tmpcrregister.Addr_Line_1 ,  
           #tmpcrregister.Addr_Line_2,  
           #tmpcrregister.Addr_City AS City,  
           #tmpcrregister.Addr_State AS State,  
           #tmpcrregister.Addr_Zip AS Zip,  
           #tmpcrregister.Addr_Country AS country,  
           #tmpcrregister.phone,  
           #tmpcrregister.fax,  
           #tmpcrregister.email,  
           CONCAT('ACCOUNT', ' ', cost_code, ' ', IIF(tx_occupation IS NOT NULL AND cost_code IS NOT NULL  AND ISNULL(tx_occupation,'')!='', '(',''),
		   IIF(REPLACE(tx_occupation,'(',' -') LIKE '% -%' OR tx_occupation LIKE '%- %', 
		   SUBSTRING( tx_occupation,0,CHARINDEX(' -', REPLACE(tx_occupation,'(','-'))), tx_occupation),
		   IIF(tx_occupation IS NOT NULL AND cost_code IS NOT NULL  AND ISNULL(tx_occupation,'')!='', ')','')) AS costcodegroup,  
           REPLACE(#tmpcragg.category_desc, '&amp;', '&') AS category_desc,  
           #tmpcragg.cost_code,  
           REPLACE(#tmpcragg.cost_code_desc, '&amp;', '&') AS cost_code_desc,  
           #tmpcrregister.client_id AS idClient,  
           #tmpcrregister.pay_sheet_id AS idPay_sheet,  
           #tmpcrregister.am_customer_num,  
           REPLACE(#tmpcrregister.Client_Name, '&amp;', '&') AS Client_Name,  
           REPLACE(#tmpcrregister.client_type, '&amp;', '&') AS client_type,  
           REPLACE(#tmpcrregister.Proj_Name, '&amp;', '&') AS Proj_Name,  
           #tmpcrregister.job_number,  
           #tmpcrregister.invoice_num AS invoicenum,  
           #tmpcrregister.batches AS batchId,  
           #tmpcrregister.project_employee_id AS idProject_employee,  
           #tmpcrregister.eor_employee_id AS ideor_employee,  
           ISNULL(RIGHT(#tmpcrregister.SSN,4),'') AS ssn,  
           #tmpcrregister.payee,  
           @V_Eor_Name AS corp_name,            
           #tmpcrregister.fed_id,  
           #tmpcrregister.invoice_group_id AS Invoice_Group_Id,  
           #tmpcrregister.pay_date AS invoicedate,  
           #tmpcragg.tx_type,  
           REPLACE(#tmpcragg.tx_occupation, '&amp;', '&') AS tx_occupation,  
           #tmpcragg.tx_work_state AS wcstate,  
           REPLACE(#tmpcragg.tx_union_name, '&amp;', '&') AS tx_union_name,  
           #tmpcragg.tx_work_start,  
           #tmpcragg.tx_work_end, 
		   #tmpcrregister.pay_date AS pay_date,
           ISNULL(#tmpcragg.tx_description,'') AS Description,  
            CONVERT(DECIMAL(18,2),ISNULL(#tmpcragg.tx_units,0)) AS Hours,  
            CONVERT(DECIMAL(20,6),ISNULL( CASE  
               WHEN #tmpcragg.tx_rate = 0 THEN  
                   NULL  
               ELSE  
                   #tmpcragg.tx_rate  
           END,0)) AS rate,  
          CONVERT(DECIMAL(20,6),  CASE  
               WHEN #tmpcragg.tx_rate = 0 THEN  
                   NULL  
               ELSE  
                   lu.Description  
           END )AS tx_rate_type,  
           #tmpcragg.tx_scale,  
           CONVERT(DECIMAL(20,2),ISNULL(#tmpcragg.tx_amount,0)) AS pay,  
           #tmpcragg.rownum,  
           #tmpcragg.totalrownum,  
           #tmpcrregister.invoice_num AS aggregate_by,  
           @V_Eor_Name AS Corp_Code, 
		   '' AS crop_name,
           @V_Logo_Path AS logo_path,  
           @V_User_Name AS UserName,  
           CONVERT(DECIMAL(20,2),ISNULL(fringe_pay,0)) AS fringe_pay,  
           CONVERT(DECIMAL(18,2),ISNULL(vac_pay,0)) AS Vac_Hol_Pay,  
           CONVERT(DECIMAL(20,2),ISNULL(misc_pay,0)) AS misc_pay,  
           cl_Addr_Line_1,  
           cl_Addr_Line_2,  
           cl_State,  
           cl_zip  ,
		   cl_city,
		    ATTN AS ATTN,
			NULL AS invoice,
			NULL AS Timecard_Header_Id,
			payenddate AS payenddate,
			IIF(#tmpcragg.tx_work_start IS NOT NULL AND tx_work_state IS NOT NULL ,work_days,'') AS work_days,
			 #tmpcragg.sortorder
    INTO #pre_result
    FROM #tmpcragg  
        INNER JOIN #tmpcrregister  
            ON #tmpcrregister.invoice_id = #tmpcragg.invoice_id  
               AND #tmpcrregister.pay_sheet_id = #tmpcragg.pay_sheet_id  
        LEFT JOIN CapsPay.Su_Lookup lu  
            ON lu.Lookup_Name = 'RATE_TYPE'  
               AND lu.Value = #tmpcragg.tx_rate_type  
			    WHERE (ISNULL(#tmpcragg.tx_units,0)!=0
				OR ISNULL( CASE  
				               WHEN #tmpcragg.tx_rate = 0 THEN  
				                   NULL  
				               ELSE  
				                   #tmpcragg.tx_rate  
				           END,0)!=0 OR ISNULL(#tmpcragg.tx_amount,0)!=0 OR ISNULL(fringe_pay,0)!=0
				OR ISNULL(vac_pay,0)!=0 OR ISNULL(misc_pay,0)!=0)
    ORDER BY REPLACE(#tmpcrregister.Client_Name, '&amp;', '&'),
             REPLACE(#tmpcrregister.Proj_Name, '&amp;', '&'),  
    --         #tmpcrregister.invoice_num,  
			 --idPay_sheet,
			 costcodegroup,
             #tmpcragg.category_code,
			  eor_employee_id,
		      work_days,
			 #tmpcragg.sortorder,
			 	
					--rownum,
			 
    --         CASE  
    --             WHEN #tmpcragg.cost_code = '' THEN  
    --                 'z'  
    --             ELSE  
    --                 'a'  
    --         END,  
    --         #tmpcragg.cost_code
			 --,  
			 #tmpcragg.tx_description
             --CASE  
             --    WHEN #tmpcragg.pay_sheet_id = 0 THEN  
             --        'z'  
             --    ELSE  
             --        'a'  
             --END,  
             --CASE  
             --    WHEN ISNULL(CONVERT(VARCHAR, #tmpcrregister.payee), '') = '' THEN  
             --        'z'  
             --    ELSE  
             --        #tmpcrregister.payee  
             --END,  
             --#tmpcrregister.SSN,  
             --#tmpcrregister.pay_sheet_id,  
             --#tmpcragg.tx_type,  
             --#tmpcragg.rownum,  
             --#tmpcragg.tx_sort        
			 ;  

	DECLARE @ig_totals_sp_call BIT=0;
	   IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
	  BEGIN

	  SELECT @ig_totals_sp_call=1
	  WHERE EXISTS(SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals=1);

	  END;
		 IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1)
		 BEGIN
		SELECT 
		#pre_result.Invoice_Group_Id AS Invoice_Group_Id,
		1092 AS Report_Id,
		'CapsPay.rp_cost_code_MS' AS SP_Name,
		SUM(ISNULL(#pre_result.pay,0)+ISNULL(#pre_result.fringe_pay,0)+ISNULL(#pre_result.misc_pay,0)+ISNULL(#pre_result.Vac_Hol_Pay,0)) AS Invoice_Total,
		NULL AS Sub_Report_Id
		 FROM #pre_result 
		 GROUP BY #pre_result.Invoice_Group_Id
		 
	END;
	ELSE
	BEGIN 
			 SELECT 
			 Process_Center_Name,  
             Addr_Line_1 ,  
             Addr_Line_2,  
             City,  
             State,  
             Zip,  
             country,  
             phone,  
             fax,  
             email,  
             costcodegroup,  
             category_desc,  
             cost_code,  
             cost_code_desc,  
             idClient,  
             idPay_sheet,  
             am_customer_num,  
             Client_Name,  
             client_type,  
             Proj_Name,  
             job_number,  
             invoicenum,  
             batchId,  
             idProject_employee,  
             ideor_employee,  
             ssn,  
             payee,  
             corp_name,            
             fed_id,  
             Invoice_Group_Id,  
             invoicedate,  
             tx_type,  
             tx_occupation,  
             wcstate,  
             tx_union_name,  
             tx_work_start,  
             tx_work_end, 
		     pay_date,
             [Description] AS Description,  
             [Hours] AS Hours,  
             rate,  
             tx_rate_type,  
             tx_scale,  
             pay,  
             rownum,  
             totalrownum,  
             aggregate_by,  
             Corp_Code, 
		     crop_name,
             logo_path,  
             UserName,  
             fringe_pay,  
             Vac_Hol_Pay,  
             misc_pay,  
             cl_Addr_Line_1,  
             cl_Addr_Line_2,  
             cl_State,  
             cl_zip  ,
		     cl_city,
		     ATTN,
		     invoice,
		     Timecard_Header_Id,
			 payenddate,
			 work_days,
			 sortorder
			 FROM #pre_result
			 END;
    IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL  
        DROP TABLE #tmpcrkeys;  
  
    IF OBJECT_ID('tempdb..#tmpCRKeys0') IS NOT NULL  
        DROP TABLE #tmpcrkeys0;  
  
    IF OBJECT_ID('tempdb..#tmpcrkeys') IS NOT NULL  
        DROP TABLE #tmpcrkeys;  
  
    IF OBJECT_ID('tempdb..#tmpCRTx') IS NOT NULL  
        DROP TABLE #tmpcrtx;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg') IS NOT NULL  
        DROP TABLE #tmpcragg;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg2') IS NOT NULL  
        DROP TABLE #tmpcragg2;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg3') IS NOT NULL  
        DROP TABLE #tmpcragg3;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg4') IS NOT NULL  
        DROP TABLE #tmpcragg4;  
  
    IF OBJECT_ID('tempdb..#tmpCRAgg5') IS NOT NULL  
        DROP TABLE #tmpcragg5;  
  
    IF OBJECT_ID('tempdb..#tmpCRRegister') IS NOT NULL  
        DROP TABLE #tmpcrregister;  
  
    IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL  
        DROP TABLE #wc_state_effective;  
  
    IF OBJECT_ID('tempdb..#tmpCC') IS NOT NULL  
        DROP TABLE #tmpcc;  
END;  
