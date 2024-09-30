SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_gl_summary]
    @P_Invoice_Group_Id BIGINT,
    @P_Eor_Id TINYINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @V_User_Name VARCHAR(8000);
    DECLARE @V_Eor_Name VARCHAR(8000);
    DECLARE @V_Logo_Path VARCHAR(8000);
    DECLARE @V_Print_Params VARCHAR(MAX);
    DECLARE @Report_name VARCHAR(10);


    SET @V_Eor_Name =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor_Id
              AND Is_Deleted = 0
    );
    SET @V_Logo_Path =
    (
        SELECT ISNULL(CONVERT(VARCHAR, Logo_Path), '')
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor_Id
              AND Is_Deleted = 0
    );
    SET @V_User_Name =
    (
        SELECT ISNULL(CONVERT(VARCHAR, usr.First_Name), '') + ' ' + ISNULL(CONVERT(VARCHAR, usr.Last_Name), '')
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
              AND usr.Is_Deleted = 0
    );


    IF @P_Invoice_Group_Id IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id));
    END;
    ELSE
        SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');


    DROP TABLE IF EXISTS #details;

    CREATE TABLE #details
    (
        Client_Number VARCHAR(15),
        Invoice_Num BIGINT,
        Category VARCHAR(50),
        Cost_Code VARCHAR(20),
        Amount DECIMAL(20, 6),
        Description VARCHAR(100),
        Eor_Name VARCHAR(50),
        Logo_Path VARCHAR(200),
        User_Name VARCHAR(300)
    );
    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.G_Gross,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Gross'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;


    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Expense_Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Gross'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Expense tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;

    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Other_Pay_Total_Gross,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Gross'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Other_Pay tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;

    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Miscellaneous & Advances'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;


    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Miscellaneous & Advances'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;


    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Fringe_Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Union Fringes'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Fringe tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;

    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Employer Taxes'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Tax tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;

    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Handling Fees'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Fee tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;

    INSERT INTO #details
    (
        Client_Number,
        Invoice_Num,
        Category,
        Cost_Code,
        Amount,
        Eor_Name,
        Logo_Path,
        User_Name,
        Description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           CONCAT(ct.Cat_Type, '-', ct.Description) Category,
           tcg.Tk1_Val,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           'Workers Compensation'
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON proj.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cl.Eor_Id = cg.Eor_Id
               AND ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) = cg.Cost_Group_Id
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cg.Cost_Group_Id = cgd.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
               AND cc.Tk1_Val = tcg.Tk1_Val
        INNER JOIN CapsPay.Cc_Cat_Type ct
            ON cgd.Cat_Type_Id = ct.Cat_Type_Id
               AND cl.Eor_Id = ct.Eor_Id
               AND ct.Is_Deleted = 0
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ig.Is_Deleted = 0;

END;
GO


