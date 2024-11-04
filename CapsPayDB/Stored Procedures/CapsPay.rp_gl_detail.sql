SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_gl_detail]
    @P_Invoice_Group_From BIGINT,
    @P_Invoice_Group_To BIGINT,
    @P_Invoice_From BIGINT,
    @P_Invoice_To BIGINT,
    @P_Eor TINYINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @V_User_Name VARCHAR(8000);
    DECLARE @V_Eor_Name VARCHAR(8000);
    DECLARE @V_Logo_Path VARCHAR(8000);
    DECLARE @V_Param_String VARCHAR(MAX);
    DECLARE @Report_name VARCHAR(10);
    

    --IF @P_Invoice_Group_Id = ''
    --    SET @P_Invoice_Group_Id = NULL;

    ----  check parameters
    ----  ---------------------------
    --IF ISNULL((@P_Aggregate_By), '') = ''
    --    SET @P_Aggregate_By = 'Category';


    SET @V_Eor_Name =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );
    SET @V_Logo_Path =
    (
        SELECT ISNULL(CONVERT(VARCHAR, Logo_Path), '')
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );
    SET @V_User_Name =
    (
        SELECT ISNULL(CONVERT(VARCHAR, usr.First_Name), '') + ' ' + ISNULL(CONVERT(VARCHAR, usr.Last_Name), '')
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
              AND usr.Is_Deleted = 0
    );


    IF @P_Invoice_Group_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Group: ', @P_Invoice_Group_From);

        IF @P_Invoice_Group_From IS NOT NULL
           AND @P_Invoice_Group_To != @P_Invoice_Group_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Invoice_Group_From, ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Number: ', @P_Invoice_From);

        IF @P_Invoice_To IS NOT NULL
           AND @P_Invoice_To != @P_Invoice_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Invoice_To, ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    DROP TABLE IF EXISTS #details;

    CREATE TABLE #details
    (
        client_number VARCHAR(15),
        invoice_num BIGINT,
        category VARCHAR(50),
        cost_code VARCHAR(20),
        amount DECIMAL(20, 6),
        eor_name VARCHAR(50),
        logo_path VARCHAR(200),
        user_name VARCHAR(300),
        description VARCHAR(100)
    );
    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           --CONCAT(ct.Cat_Type, '-', ct.Description)
           ct.Cat_Type Category,
           tcg.Tk1_Val,
           tcg.G_Gross,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           payty.Description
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
        INNER JOIN CapsPay.Pr_Pay_Type payty
            ON tcg.Pay_Type_Id = payty.Pay_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );


    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val,
           tcg.Expense_Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           payty.Description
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
        INNER JOIN CapsPay.Pr_Pay_Type payty
            ON tcg.Pay_Type_Id = payty.Pay_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );

    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val,
           tcg.Other_Pay_Total_Gross,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           payty.Description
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
        INNER JOIN CapsPay.Pr_Pay_Type payty
            ON tcg.Pay_Type_Id = payty.Pay_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );

    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val_Fringe,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           dedty.Deduction_Type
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
        INNER JOIN CapsPay.Pr_Deduction_Type dedty (NOLOCK)
            ON tcg.Deduction_Type_Id = dedty.Deduction_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );


    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val_Fringe,
           tcg.Fringe_Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           fty.Fringe_Type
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
        INNER JOIN CapsPay.Fr_Fringe_Line fln
            ON tcg.Fr_Fringe_Line_Id = fln.Fr_Fringe_Line_Id
               AND fln.Is_Bill_To_Client = 1
        INNER JOIN CapsPay.Fr_Fringe_Type fty
            ON fln.Fr_Fringe_Type_Id = fty.Fr_Fringe_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );

    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val_Fringe,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           taxty.Overhead_Type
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
        LEFT JOIN CapsPay.Pr_Tax_Type taxty
            ON tcg.Tax_Type_Id = taxty.Tax_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );

    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val_Fringe,
           tcg.Amount,
           @V_Eor_Name AS Eor_Name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS User_Name,
           feeType.Description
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
        INNER JOIN CapsPay.Cf_Fee_Type feeType
            ON tcg.Fee_Type_Id = feeType.Fee_Type_Id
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );

    INSERT INTO #details
    (
        client_number,
        invoice_num,
        category,
        cost_code,
        amount,
        eor_name,
        logo_path,
        user_name,
        description
    )
    SELECT cl.Am_Customer_Num,
           inv.Invoice_Num,
           ct.Cat_Type Category,
           tcg.Tk1_Val_Fringe,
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
    WHERE ig.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor
          AND
          (
              @P_Invoice_Group_From IS NULL
              OR
              (
                  ig.Invoice_Group_Id >= @P_Invoice_Group_From
                  AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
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
          );

    SELECT client_number,
           invoice_num,
           category,
           cost_code,
           SUM(amount) Amount,
           eor_name,
           logo_path,
           user_name,
		   description
    FROM #details
    GROUP BY client_number,
             invoice_num,
             category,
             cost_code,
             eor_name,
             logo_path,
             user_name,
			 description;


END;
GO








