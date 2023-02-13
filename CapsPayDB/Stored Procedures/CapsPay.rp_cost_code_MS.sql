

ALTER PROC CapsPay.rp_cost_code_MS       (  @P_Office_Id        INT,  
                                           @P_Client_Id        VARCHAR(MAX),  
                                           @P_Project_Id       VARCHAR(MAX),  
                                           @P_Invoice_Group_Id_From INT,  
                                           @P_Invoice_Group_Id_To   INT,  
                                           @P_Invoice_Number_From   BIGINT,  
                                           @P_Invoice_Number_To     BIGINT,  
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
                                           @P_Is_Gtn_Process          BIT)  
               
AS  



DECLARE @V_Office_Id			 INT,
            @V_Client_Id			 VARCHAR(MAX),
            @V_Project_Id			 VARCHAR(MAX),
            @V_Invoice_Group_Id_From INT,
            @V_Invoice_Group_Id_To   INT,
            @V_Invoice_Number_From   BIGINT,
            @V_Invoice_Number_To     BIGINT,
            @V_Client_Prod_Job_Num_Id VARCHAR(MAX),
            @V_Batch_Id_From         INT,
            @V_Batch_Id_To           INT,
            @V_Work_State_From       VARCHAR(20),
            @V_Resident_State        VARCHAR(20),
            @V_Invoice_Date_From     DATE,
            @V_Invoice_Date_To       DATE,
            @V_Work_Date_From        DATE,
            @V_Work_Date_To          DATE,
            @V_Aggregate_By          VARCHAR(50),
            @V_Print_Params          VARCHAR(1),
            @V_Eor_Id                TINYINT,
            @V_User_Id               INT,
            @V_Report_Id             TINYINT,
			@V_Is_Gtn_Process          BIT

  







BEGIN  
  
    DROP TABLE IF EXISTS #headerkeys;  
    CREATE TABLE #headerkeys  
    (  
        Payee VARCHAR(200),  
        ssn VARCHAR(10),  
        emp_name VARCHAR(500),  
        Eor_Employee_Id INT,  
        Pay_Date DATE,  
        Invoice_Group_Id BIGINT,  
        Invoice BIGINT,  
        Corp_Code VARCHAR(100),  
        Corp_Name VARCHAR(200),  
        Addr_Line_1 VARCHAR(200),  
        Addr_Line_2 VARCHAR(200),  
        City VARCHAR(200),  
        State VARCHAR(20),  
        Zip VARCHAR(20),  
        logo_Path VARCHAR(100),  
        Client_Name VARCHAR(4000),  
        cl_Addr_Line_1 VARCHAR(100),  
        cl_Addr_Line_2 VARCHAR(100),  
        cl_City VARCHAR(100),  
        cl_State VARCHAR(100),  
        cl_Phone1 VARCHAR(100),  
        cl_Phone2 VARCHAR(100),  
        Proj_Name VARCHAR(200),  
        Timecard_Header_Id BIGINT,  
  cl_zip VARCHAR(10)  
  
    );  
    DROP TABLE IF EXISTS #result;  
        CREATE TABLE #result  
    (  
        Payee VARCHAR(200),  
        ssn VARCHAR(10),  
        --Eor_Employee_Id INT,  
        Pay_Date DATE,  
        Invoice_Group_Id BIGINT,  
        Invoice BIGINT,  
        Corp_Code VARCHAR(100),  
        Corp_Name VARCHAR(200),  
        Addr_Line_1 VARCHAR(200),  
        Addr_Line_2 VARCHAR(200),  
        City VARCHAR(200),  
        [State] VARCHAR(20),  
        Zip VARCHAR(20),  
        logo_Path VARCHAR(100),  
        Client_Name VARCHAR(4000),  
        cl_Addr_Line_1 VARCHAR(100),  
        cl_Addr_Line_2 VARCHAR(100),  
        cl_City VARCHAR(100),  
        cl_State VARCHAR(100),  
        cl_Phone1 VARCHAR(100),  
        cl_Phone2 VARCHAR(100),  
        cl_zip VARCHAR(20),  
        ATTN VARCHAR(100),  
        invoicenum BIGINT,  
        invoicedate VARCHAR(20),  
        payenddate VARCHAR(20),  
        wcstate VARCHAR(10),  
        Proj_Name VARCHAR(200),  
        costcodegroup VARCHAR(250),  
        batchId BIGINT,  
        Timecard_Header_Id BIGINT,  
        [Description] VARCHAR(100),  
        [Hours] DECIMAL(18, 2),  
        Rate DECIMAL(18, 2),  
        Misc_Pay DECIMAL(18, 2),  
        Fringe_Pay DECIMAL(18, 2),  
        Vac_Hol_Pay DECIMAL(18, 2),  
        Total_Hours DECIMAL(18, 2),  
        Total_Pay DECIMAL(18, 2),  
Eor_Employee_Id BIGINT,  
pay DECIMAL (18,2)  
    );  
  
    INSERT INTO #headerkeys  
    (  
        Payee,  
        ssn,  
        emp_name,  
        Eor_Employee_Id,  
        Pay_Date,  
        Invoice_Group_Id,  
        Invoice,  
        Corp_Code,  
        logo_Path,  
        Corp_Name,  
        Addr_Line_1,  
        Addr_Line_2,  
        City,  
        State,  
        Zip,  
        Client_Name,  
        cl_Addr_Line_1,  
        cl_Addr_Line_2,  
        cl_City,  
        cl_State,  
        cl_Phone1,  
        cl_Phone2,  
        Proj_Name,  
        Timecard_Header_Id,  
  cl_zip  
    )  
    SELECT DISTINCT  
           ps.Payee,  
           RIGHT(ps.Ssn, 4) AS ssn,  
           CONCAT(ps.Last_Name, ' ', ps.First_Name) AS emp_name,  
           ps.Eor_Employee_Id,  
           ps.Pay_Date,  
           ps.Invoice_Group_Id,  
           inv.Invoice_Id AS Invoice,  
           eor.Corp_Code,  
           eor.Logo_Path,  
           eor.Corp_Name,  
           eor.Addr_Line_1,  
           eor.Addr_Line_2,  
           eor.City,  
           eor.State,  
           eor.Zip,  
           cl.Client_Name,  
           clb.Addr_Line_1 AS cl_Addr_Line_1,  
           clb.Addr_Line_2 AS cl_Addr_Line_2,  
           clb.City AS cl_city,  
           clb.State AS cl_State,  
           clb.Phone1 AS cl_Phone1,  
           clb.Phone2 AS cl_phone2,  
           proj.Proj_Name,  
           tch.Timecard_Header_Id,  
     clb.Zip AS cl_zip  
    FROM CapsPay.Ps_Pay_Sheet ps  
        JOIN CapsPay.Tc_Timecard_Header tch  
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id  
               AND tch.Is_Deleted = 0  
        JOIN CapsPay.Pr_Invoice inv  
            ON inv.Invoice_Group_Id = ps.Invoice_Group_Id  
               AND inv.Is_Deleted = 0  
        JOIN CapsPay.Pa_Batch pb  
            ON pb.Batch_Id = tch.Batch_Id  
               AND pb.Is_Deleted = 0  
        JOIN CapsPay.Cl_Project proj  
            ON proj.Project_Id = pb.Project_Id  
               AND proj.Is_Deleted = 0  
        JOIN CapsPay.Cl_Client cl  
            ON cl.Client_Id = proj.Client_Id  
               AND cl.Is_Deleted = 0  
        JOIN CapsPay.Aa_Eor eor  
            ON eor.Eor_Id = cl.Eor_Id  
               AND eor.Is_Deleted = 0  
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clb  
            ON clb.Client_Id = cl.Client_Id  
               AND clb.Is_Deleted = 0  
               AND clb.Addr_Type = 'P'  
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id_From  
          AND ps.Is_Deleted = 0;  
  
  
  
    DROP TABLE IF EXISTS #tmp;  
    CREATE TABLE #tmp  
    (  
        Timecard_Header_Id BIGINT,  
        Tk1_Val VARCHAR(20),  
        Tk2_Val VARCHAR(20),  
        Tk3_Val VARCHAR(20),  
        Description VARCHAR(40),  
        grossHours DECIMAL(20, 6),  
        calcRate DECIMAL(20, 6),  
        eorEmployeeId INT,  
        workState VARCHAR(20),  
        gross DECIMAL(20, 6),  
        Work_Start_Date DATETIME,  
        workEndDate DATETIME,  
        Pay_Type_Id INT,  
        Payee VARCHAR(200),  
        ssn VARCHAR(10),  
        Eor_Employee_Id INT,  
        Pay_Date DATE,  
        Invoice_Group_Id BIGINT,  
        Invoice BIGINT,  
        Corp_Code VARCHAR(100),  
        Corp_Name VARCHAR(200),  
        Addr_Line_1 VARCHAR(200),  
        Addr_Line_2 VARCHAR(200),  
        City VARCHAR(200),  
        State VARCHAR(20),  
        Zip VARCHAR(20),  
        logo_Path VARCHAR(100),  
        Client_Name VARCHAR(4000),  
        cl_Addr_Line_1 VARCHAR(100),  
        cl_Addr_Line_2 VARCHAR(100),  
        cl_City VARCHAR(100),  
        cl_State VARCHAR(100),  
        cl_Phone1 VARCHAR(100),  
        cl_Phone2 VARCHAR(100),  
        Proj_Name VARCHAR(200)  
    );  
    INSERT INTO #tmp  
    (  
        Timecard_Header_Id,  
        Tk1_Val,  
        Tk2_Val,  
        Tk3_Val,  
        Description,  
        grossHours,  
        calcRate,  
        eorEmployeeId,  
        workState,  
        gross,  
        Work_Start_Date,  
        workEndDate,  
        Pay_Type_Id,  
        Payee,  
        ssn,  
        Eor_Employee_Id,  
        Pay_Date,  
        Invoice_Group_Id,  
        Invoice,  
        Corp_Code,  
        Corp_Name,  
        Addr_Line_1,  
        Addr_Line_2,  
        City,  
        State,  
        Zip,  
        logo_Path,  
        Client_Name,  
        cl_Addr_Line_1,  
        cl_Addr_Line_2,  
        cl_City,  
        cl_State,  
        cl_Phone1,  
        cl_Phone2,  
        Proj_Name  
    )  
    SELECT DISTINCT  
           tch.Timecard_Header_Id,  
           tcg.Tk1_Val,  
           tcg.Tk2_Val,  
           tcg.Tk3_Val,  
           pt.Description,  
           tcg.G_Hours AS grossHours,  
           tcg.G_Calc_Pay_Rate AS calcRate,  
           tch.Eor_Employee_Id  AS eorEmployeeId,  
           tcg.Work_State workState,  
           tcg.G_Gross AS gross,  
           tcg.Work_Start_Date,  
           tcg.Work_End_Date AS workEndDate,  
           pt.Pay_Type_Id,  
           tch.Payee,  
           tch.ssn,  
           tch.Eor_Employee_Id,  
           tch.Pay_Date,  
           tch.Invoice_Group_Id,  
           tch.Invoice,  
           tch.Corp_Code,  
           tch.Corp_Name,  
           tch.Addr_Line_1,  
           tch.Addr_Line_2,  
           tch.City,  
           tch.State,  
           tch.Zip,  
           tch.logo_Path,  
           tch.Client_Name,  
           tch.cl_Addr_Line_1,  
           tch.cl_Addr_Line_2,  
           tch.cl_City,  
           tch.cl_State,  
           tch.cl_Phone1,  
           tch.cl_Phone2,  
           tch.Proj_Name  
    FROM #headerkeys tch  
        JOIN CapsPay.Tc_Timecard_Gross tcg  
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id  
               AND tcg.Is_Deleted = 0  
        JOIN CapsPay.Pr_Pay_Type pt  
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id  
               AND pt.Is_Deleted = 0  
    UNION ALL  
    SELECT DISTINCT  
           tch.Timecard_Header_Id,  
           tcg.Tk1_Val,  
           tcg.Tk2_Val,  
           tcg.Tk3_Val,  
           pt.Description,  
           tcg.Expense_Quantity AS Hours,  
           tcg.Expense_Rate AS rate,  
           tch.Eor_Employee_Id,  
           tcg.Work_State,  
           tcg.Expense_Amount AS total,  
           tcg.Expense_Date,  
           tcg.Expense_Date,  
           pt.Pay_Type_Id,  
           tch.Payee,  
           tch.ssn,  
           tch.Eor_Employee_Id,  
           tch.Pay_Date,  
           tch.Invoice_Group_Id,  
           tch.Invoice,  
           tch.Corp_Code,  
           tch.Corp_Name,  
           tch.Addr_Line_1,  
           tch.Addr_Line_2,  
           tch.City,  
           tch.State,  
           tch.Zip,  
           tch.logo_Path,  
           tch.Client_Name,  
           tch.cl_Addr_Line_1,  
           tch.cl_Addr_Line_2,  
           tch.cl_City,  
           tch.cl_State,  
           tch.cl_Phone1,  
           tch.cl_Phone2,  
           tch.Proj_Name  
    FROM #headerkeys tch  
        JOIN CapsPay.Tc_Expense tcg  
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id  
               AND tcg.Is_Deleted = 0  
        JOIN CapsPay.Pr_Pay_Type pt  
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id  
               AND pt.Is_Deleted = 0  
    UNION ALL  
    SELECT DISTINCT  
           tch.Timecard_Header_Id,  
           tcg.Tk1_Val,  
           tcg.Tk2_Val,  
           tcg.Tk3_Val,  
           pt.Description,  
           tcg.Other_Pay_Quantity AS Hours,  
           tcg.Other_Pay_Rate AS rate,  
           tch.Eor_Employee_Id,  
           tcg.Work_State,  
           tcg.Other_Pay_Total_Gross AS total,  
           tcg.Other_Pay_Date,  
           tcg.Other_Pay_Date,  
           pt.Pay_Type_Id,  
           tch.Payee,  
           tch.ssn,  
           tch.Eor_Employee_Id,  
           tch.Pay_Date,  
           tch.Invoice_Group_Id,  
           tch.Invoice,  
           tch.Corp_Code,  
           tch.Corp_Name,  
           tch.Addr_Line_1,  
           tch.Addr_Line_2,  
           tch.City,  
           tch.State,  
           tch.Zip,  
           tch.logo_Path,  
           tch.Client_Name,  
           tch.cl_Addr_Line_1,  
           tch.cl_Addr_Line_2,  
           tch.cl_City,  
           tch.cl_State,  
           tch.cl_Phone1,  
           tch.cl_Phone2,  
           tch.Proj_Name  
    FROM #headerkeys tch  
        JOIN CapsPay.Tc_Other_Pay tcg  
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id  
               AND tcg.Is_Deleted = 0  
        JOIN CapsPay.Pr_Pay_Type pt  
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id  
               AND pt.Is_Deleted = 0;  
  
  
    DROP TABLE IF EXISTS #taxes;  
    SELECT DISTINCT  
        --hk.Timecard_Header_Id,  
        --tcbilling.Taxable_Amount,  
           tcbilling.Amount AS fringeamount,  
           --tcbilling.Description,  
           hk.Payee,  
           hk.ssn,  
           hk.Eor_Employee_Id,  
           hk.Pay_Date,  
           hk.Invoice_Group_Id,  
           hk.Invoice,  
           hk.Corp_Code,  
           hk.Corp_Name,  
           hk.Addr_Line_1,  
           hk.Addr_Line_2,  
           hk.City,  
           hk.State,  
           hk.Zip,  
           hk.logo_Path,  
           hk.Client_Name,  
           hk.cl_Addr_Line_1,  
           hk.cl_Addr_Line_2,  
           hk.cl_City,  
           hk.cl_State,  
           hk.cl_Phone1,  
           hk.cl_Phone2,  
           hk.Proj_Name,  
           hk.Timecard_Header_Id  
    INTO #taxes  
    FROM #headerkeys hk  
        JOIN CapsPay.Vw_Timecard_Billing tcbilling  
            ON tcbilling.Timecard_Header_Id = hk.Timecard_Header_Id  
               AND tcbilling.Is_Deleted = 0  
    WHERE Description NOT LIKE '%Handling%'  
          AND Description NOT LIKE '%postage%';  
    --  GROUP BY  
    --  -- tcbilling.Description,  
    --hk.Payee,  
    --hk.ssn,  
    --hk.Eor_Employee_Id,  
    --hk.Pay_Date,  
    --hk.Invoice_Group_Id,  
    --hk.Invoice,  
    --hk.Corp_Code,  
    --hk.Corp_Name,  
    --hk.Addr_Line_1,  
    --hk.Addr_Line_2,  
    --hk.City,  
    --hk.State,  
    --hk.Zip,  
    --hk.logo_Path,  
    --hk.Client_Name,  
    --hk.cl_Addr_Line_1,  
    --hk.cl_Addr_Line_2,  
    --hk.cl_City,  
    --hk.cl_State,  
    --hk.cl_Phone1,  
    --hk.cl_Phone2,  
    --hk.Proj_Name;  
  
    --SELECT * FROM #taxes  
  
  
  
    --SELECT SUM(tcfri.Fringe_Amount) AS amount,  
    ----fritype.Description  
    --hk.Payee,  
    --hk.ssn,  
    --hk.Eor_Employee_Id,  
    --hk.Pay_Date,  
    --hk.Invoice_Group_Id,  
    --hk.Invoice,  
    --hk.Corp_Code,  
    --hk.Corp_Name,  
    --hk.Addr_Line_1,  
    --hk.Addr_Line_2,  
    --hk.City,  
    --hk.State,  
    --hk.Zip,  
    --hk.logo_Path,  
    --hk.Client_Name,  
    --hk.cl_Addr_Line_1,  
    --hk.cl_Addr_Line_2,  
    --hk.cl_City,  
    --hk.cl_State,  
    --hk.cl_Phone1,  
    --hk.cl_Phone2,  
    --hk.Proj_Name  
  
    --FROM  
    --#headerkeys hk JOIN   
    --CapsPay.Tc_Fringe tcfri ON tcfri.Timecard_Header_Id = hk.Timecard_Header_Id  
    --JOIN CapsPay.Fr_Fringe_Line friline  
    --ON friline.Fr_Fringe_Line_Id = tcfri.Fr_Fringe_Line_Id  
    --AND friline.Is_Deleted=0  
    --JOIN CapsPay.Fr_Fringe_Type fritype   
    --ON fritype.Fr_Fringe_Type_Id = friline.Fr_Fringe_Type_Id  
    --AND fritype.Is_Deleted=0  
    --GROUP BY   
  
    --hk.Payee,  
    --hk.ssn,  
    --hk.Eor_Employee_Id,  
    --hk.Pay_Date,  
    --hk.Invoice_Group_Id,  
    --hk.Invoice,  
    --hk.Corp_Code,  
    --hk.Corp_Name,  
    --hk.Addr_Line_1,  
    --hk.Addr_Line_2,  
    --hk.City,  
    --hk.State,  
    --hk.Zip,  
    --hk.logo_Path,  
    --hk.Client_Name,  
    --hk.cl_Addr_Line_1,  
    --hk.cl_Addr_Line_2,  
    --hk.cl_City,  
    --hk.cl_State,  
    --hk.cl_Phone1,  
    --hk.cl_Phone2,  
    --hk.Proj_Name  
  
    DROP TABLE IF EXISTS #miscpay;  
    SELECT DISTINCT  
           hk.Timecard_Header_Id,  
           hk.Payee,  
           hk.ssn,  
           hk.Eor_Employee_Id,  
           hk.Pay_Date,  
           hk.Invoice_Group_Id,  
           hk.Invoice,  
           hk.Corp_Code,  
           hk.Corp_Name,  
           hk.Addr_Line_1,  
           hk.Addr_Line_2,  
           hk.City,  
           hk.State,  
           hk.Zip,  
           hk.logo_Path,  
           hk.Client_Name,  
           hk.cl_Addr_Line_1,  
           hk.cl_Addr_Line_2,  
           hk.cl_City,  
           hk.cl_State,  
           hk.cl_Phone1,  
           hk.cl_Phone2,  
           hk.Proj_Name,  
           tcex.Expense_Amount AS Miscellaneous,  
           otpay.Other_Pay_Total_Gross AS otheramount --SUM(tcg.G_Gross),SUM(tcex.Expense_Amount),SUM(otpay.Other_Pay_Total_Gross)  
    INTO #miscpay  
    FROM #headerkeys hk  
        --CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = hk.Timecard_Header_Id  
        --AND tcg.Is_Deleted=0  
        --LEFT JOIN CapsPay.Pr_Pay_Type  Pr_Pay_Type ON Pr_Pay_Type.Pay_Type_Id = tcg.Pay_Type_Id  
        --AND Pr_Pay_Type.Is_Deleted=0  
        LEFT JOIN CapsPay.Tc_Expense tcex  
            ON tcex.Timecard_Header_Id = hk.Timecard_Header_Id  
               AND tcex.Is_Deleted = 0  
        LEFT JOIN CapsPay.Tc_Other_Pay otpay  
            ON otpay.Timecard_Header_Id = hk.Timecard_Header_Id  
               AND otpay.Is_Deleted = 0  
    WHERE (  
              otpay.Is_Misc = 1  
              OR otpay.Is_Taxable = 0  
          )  
          OR  
          (  
              tcex.Is_Misc = 1  
              OR tcex.Is_Taxable = 0  
          );  
    --AND tcg.Is_Misc=1  
    --AND otpay.Is_Taxable=0  
    --AND Pr_Pay_Type.Is_Taxable=0  
    --AND tcex.Is_Taxable=0  
    --AND tcg.Is_Taxable=0  
    --GROUP BY  
    --hk.Timecard_Header_Id,  
    --hk.Payee,  
    --hk.ssn,  
    --hk.Eor_Employee_Id,  
    --hk.Pay_Date,  
    --hk.Invoice_Group_Id,  
    --hk.Invoice,  
    --hk.Corp_Code,  
    --hk.Corp_Name,  
    --hk.Addr_Line_1,  
    --hk.Addr_Line_2,  
    --hk.City,  
    --hk.State,  
    --hk.Zip,  
    --hk.logo_Path,  
    --hk.Client_Name,  
    --hk.cl_Addr_Line_1,  
    --hk.cl_Addr_Line_2,  
    --hk.cl_City,  
    --hk.cl_State,  
    --hk.cl_Phone1,  
    --hk.cl_Phone2,  
    --hk.Proj_Name  
  
  
  
    --SELECT OBJECT_NAME(object_id)  
    --FROM sys.sql_modules WHERE definition LIKE '%Tc_Fringe%'  
  
  
    DROP TABLE IF EXISTS #tmp_aggr;  
    SELECT t.Timecard_Header_Id,  
           Tk1_Val,  
           Tk2_Val,  
           Tk3_Val,  
           Description,  
           SUM(grossHours) gHours,  
           calcRate,  
           eorEmployeeId,  
           workState,  
           SUM(gross) pay,  
           MIN(Work_Start_Date) AS workStartDate,  
           MAX(workEndDate) AS workEndDate,  
           SUM(mis.otheramount) AS aa,  
           SUM(mis.Miscellaneous) AS bb  
    INTO #tmp_aggr  
    FROM #tmp t  
        JOIN #miscpay mis  
            ON mis.Timecard_Header_Id = t.Timecard_Header_Id  
    GROUP BY t.Timecard_Header_Id,  
             Tk1_Val,  
             Tk2_Val,  
             Tk3_Val,  
             Description,  
             calcRate,  
             eorEmployeeId,  
             workState;  
  
  
    DROP TABLE IF EXISTS #test;  
    SELECT Timecard_Header_Id,  
           SUM(Miscellaneous) AS a  
    INTO #test  
    FROM #miscpay  
    GROUP BY Timecard_Header_Id;  
  
  
    DROP TABLE IF EXISTS #pre_result;  
    -- SELECT DISTINCT tcb.* FROM CapsPay.Tc_Fringe tcb JOIN #headerkeys  
    -- hk ON hk.Timecard_Header_Id = tcb.Timecard_Header_Id  
    -- AND tcb.Is_Deleted=0  
    --SELECT TOP 10* FROM CapsPay.Tc_Fringe  
    SELECT DISTINCT  
           hk.Timecard_Header_Id,  
           hk.Corp_Code,  
           hk.Corp_Name,  
           hk.Addr_Line_1,  
           hk.Addr_Line_2,  
           hk.City,  
           hk.State,  
           hk.Zip,  
           hk.logo_Path,  
           hk.Client_Name,  
           hk.cl_Addr_Line_1,  
           hk.cl_Addr_Line_2,  
           hk.cl_City,  
           hk.cl_State,  
           hk.cl_Phone1,  
           hk.cl_Phone2,  
     hk.cl_zip,  
           hk.Invoice,  
           hk.Pay_Date AS invoiceDate,  
           hk.Proj_Name AS projectName,  
     hk.ssn,  
     hk.emp_name AS Payee,  
           NULL AS payEndDate,  
           t.workState,  
           t.Tk1_Val,  
           t.Tk2_Val,  
           t.Tk3_Val,  
           t.Description,  
           SUM(t.grossHours) AS ghours,  
           t.calcRate,  
           t.eorEmployeeId,  
           SUM(t.gross) AS pay,  
           MIN(t.Work_Start_Date) AS workStartDate,  
           MAX(t.workEndDate) AS workEndDate,  
           SUM(mis.otheramount) AS otheramount,  
           SUM(ISNULL(mis.Miscellaneous, 0)) AS Miscellaneous,  
     hk.Eor_Employee_Id  
      
    INTO #pre_result  
    FROM #tmp t  
        LEFT JOIN #headerkeys hk  
            ON hk.Timecard_Header_Id = t.Timecard_Header_Id  
        LEFT JOIN #miscpay mis  
            ON hk.Timecard_Header_Id = mis.Timecard_Header_Id  
    GROUP BY hk.Timecard_Header_Id,  
             hk.Corp_Code,  
             hk.Corp_Name,  
             hk.Addr_Line_1,  
             hk.Addr_Line_2,  
             hk.City,  
             hk.State,  
             hk.Zip,  
             hk.logo_Path,  
             hk.Client_Name,  
             hk.cl_Addr_Line_1,  
             hk.cl_Addr_Line_2,  
             hk.cl_City,  
             hk.cl_State,  
             hk.cl_Phone1,  
             hk.cl_Phone2,  
             hk.Invoice,  
             hk.Pay_Date,  
             hk.Proj_Name,  
             t.workState,  
             t.Tk1_Val,  
             t.Tk2_Val,  
             t.Tk3_Val,  
             t.Description,  
             t.calcRate,  
             t.eorEmployeeId,  
             t.workState,  
     hk.ssn,  
     hk.emp_name,  
     hk.cl_zip,  
     hk.Eor_Employee_Id;  
  
  
INSERT INTO #result  
(  
    Payee,  
    ssn,  
    Pay_Date,  
   
    Invoice,  
    Corp_Code,  
    Corp_Name,  
    Addr_Line_1,  
    Addr_Line_2,  
    City,  
    State,  
    Zip,  
    logo_Path,  
    Client_Name,  
    cl_Addr_Line_1,  
    cl_Addr_Line_2,  
    cl_City,  
    cl_State,  
    cl_Phone1,  
    cl_Phone2,  
    cl_zip,  
    ATTN,  
    invoicenum,  
    invoicedate,  
    payenddate,  
    wcstate,  
    Proj_Name,  
    costcodegroup,  
    batchId,  
    Timecard_Header_Id,  
    Description,  
    Hours,  
    Rate,  
    Misc_Pay,  
    Fringe_Pay,  
    Vac_Hol_Pay,  
    Total_Hours,  
    Total_Pay,  
 Eor_Employee_Id,  
 pay   
)  
  
   SELECT    
    Payee,  
    ssn,  
    invoiceDate AS Pay_Date,  
    
    Invoice,  
 Corp_Code AS    Corp_Code,  
 Corp_Name AS    Corp_Name,  
    Addr_Line_1,  
    Addr_Line_2,  
    City,  
    State,  
    Zip,  
    logo_Path,  
    Client_Name,  
    cl_Addr_Line_1,  
    cl_Addr_Line_2,  
    cl_City,  
    cl_State,  
    cl_Phone1,  
    cl_Phone2,  
    cl_zip,  
   '' as ATTN,  
    Invoice,  
    workEndDate,  
    payenddate,  
    State,  
    projectName,  
   '' AS  costcodegroup,  
   NULL AS  batchId,  
    Timecard_Header_Id,  
    Description,  
   ghours,  
    calcRate,  
  pay,  
   Miscellaneous,  
   otheramount,  
    
   0 AS  Total_Hours,  
   1 AS  Total_Pay,  
    Eor_Employee_Id,  
  pay   
FROM #pre_result  
  
SELECT * FROM #result  
--SELECT * FROM CapsPay.Rp_Report WHERE Report_Name='Cost Code Export (CPAS_CONS_ALL)'  
  
  
END;  
  
  