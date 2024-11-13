SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_gl_detail]
    @P_Invoice_Group_Id BIGINT,
    @P_Invoice_Num      BIGINT,
    @P_Eor              TINYINT,
    @P_User_Id          INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        /*
        
        EXECUTE CapsPay.rp_gl_detail null, 1001300228,1,10347
        
        */
        BEGIN TRY
            IF (
                   @P_Invoice_Group_Id IS NULL
                   AND @P_Invoice_Num IS NULL
               )
                BEGIN
                    RAISERROR(
                                 15600, -1, 1,
                                 'Both Invoice Group and Invoice Number parameters should not be null, atleast one parameter is mandatory'
                             );
                END;

            DECLARE @V_User_Name VARCHAR(8000);
            DECLARE @V_Eor_Name VARCHAR(8000);
            DECLARE @V_Logo_Path VARCHAR(8000);
            DECLARE @V_Param_String VARCHAR(MAX);
            DECLARE @Report_name VARCHAR(10);

            SET @V_Eor_Name =
                (
                    SELECT
                        Corp_Name
                    FROM
                        CapsPay.Aa_Eor
                    WHERE
                        Eor_Id = @P_Eor
                        AND Is_Deleted = 0
                );
            SET @V_Logo_Path =
                (
                    SELECT
                        ISNULL(CONVERT(VARCHAR, Logo_Path), '')
                    FROM
                        CapsPay.Aa_Eor
                    WHERE
                        Eor_Id = @P_Eor
                        AND Is_Deleted = 0
                );
            SET @V_User_Name =
                (
                    SELECT
                        ISNULL(CONVERT(VARCHAR, usr.First_Name), '') + ' '
                        + ISNULL(CONVERT(VARCHAR, usr.Last_Name), '')
                    FROM
                        CapsPay.Sys_Security_User usr
                    WHERE
                        usr.Security_User_Id = @P_User_Id
                        AND usr.Is_Deleted = 0
                );

            IF @P_Invoice_Group_Id IS NOT NULL
                BEGIN
                    SET @V_Param_String
                        = CONCAT(@V_Param_String, 'Invoice Group : ', CONVERT(VARCHAR(100), @P_Invoice_Group_Id));
                END;
            ELSE
                SET @V_Param_String = CONCAT(@V_Param_String, ';    ');


            IF @P_Invoice_Num IS NOT NULL
                BEGIN
                    SET @V_Param_String
                        = CONCAT(@V_Param_String, 'Invoice Number : ', CONVERT(VARCHAR(100), @P_Invoice_Num));
                END;
            ELSE
                SET @V_Param_String = CONCAT(@V_Param_String, ';    ');

            DROP TABLE IF EXISTS #tmpkeys;
            SELECT  DISTINCT
                    cl.Am_Customer_Num,
                    inv.Invoice_Num,
                    eor.Corp_Name,
                    eor.Logo_Path,
                    @V_User_Name                                 AS userName,
                    tch.Timecard_Header_Id,
                    ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) AS Cost_Group_Id
            INTO    #tmpkeys
            FROM
                    CapsPay.Pr_Invoice         inv
                JOIN
                    CapsPay.Pa_Batch           pb
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project         proj
                        ON proj.Project_Id = pb.Project_Id
                           AND proj.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Client          cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Timecard_Header tch
                        ON tch.Batch_Id = pb.Batch_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    CapsPay.Aa_Eor             eor
                        ON eor.Eor_Id = cl.Eor_Id
                           AND eor.Eor_Id = @P_Eor
            WHERE
                    (
                        @P_Invoice_Num IS NULL
                        OR inv.Invoice_Num = @P_Invoice_Num
                    )
                    AND
                        (
                            @P_Invoice_Group_Id IS NULL
                            OR inv.Invoice_Group_Id = @P_Invoice_Group_Id
                        )
                    AND inv.Is_Deleted = 0;


					CREATE INDEX IX_timecard_temp_keys ON #tmpkeys(Timecard_Header_Id) INCLUDE(Am_Customer_Num,Invoice_Num,Corp_Name,Logo_Path,userName)


            DROP TABLE IF EXISTS #details;

            CREATE TABLE #details
                (
                    client_number VARCHAR(15),
                    invoice_num   BIGINT,
                    category      VARCHAR(50),
                    cost_code     VARCHAR(20),
                    amount        DECIMAL(20, 6),
                    eor_name      VARCHAR(50),
                    logo_path     VARCHAR(200),
                    user_name     VARCHAR(300),
                    description   VARCHAR(100)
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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val,
                                tcg.G_Gross,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                payty.Description
                        FROM
                                #tmpkeys                     t
                            INNER JOIN
                                CapsPay.Tc_Timecard_Gross    tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Pay_Type          payty
                                    ON tcg.Pay_Type_Id = payty.Pay_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group        cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code         cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type          ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;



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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val,
                                tcg.Expense_Amount,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                payty.Description
                        FROM
                                #tmpkeys                     t
                            INNER JOIN
                                CapsPay.Tc_Expense           tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Pay_Type          payty
                                    ON tcg.Pay_Type_Id = payty.Pay_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group        cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code         cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type          ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;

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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val,
                                tcg.Other_Pay_Total_Gross,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                payty.Description
                        FROM
                                #tmpkeys                     t
                            INNER JOIN
                                CapsPay.Tc_Other_Pay         tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Pay_Type          payty
                                    ON tcg.Pay_Type_Id = payty.Pay_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group        cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code         cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type          ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;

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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val_Fringe,
                                tcg.Amount,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                dedty.Deduction_Type
                        FROM
                                #tmpkeys                              t
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Deduction tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Deduction_Type             dedty (NOLOCK)
                                    ON tcg.Deduction_Type_Id = dedty.Deduction_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group                 cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail          cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code                  cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type                   ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;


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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val_Fringe,
                                tcg.Fringe_Amount,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                fty.Fringe_Type
                        FROM
                                #tmpkeys                     t
                            INNER JOIN
                                CapsPay.Tc_Fringe            tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Fr_Fringe_Line       fln
                                    ON tcg.Fr_Fringe_Line_Id = fln.Fr_Fringe_Line_Id
                                       AND fln.Is_Bill_To_Client = 1
                            INNER JOIN
                                CapsPay.Fr_Fringe_Type       fty
                                    ON fln.Fr_Fringe_Type_Id = fty.Fr_Fringe_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group        cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code         cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type          ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;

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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val_Fringe,
                                tcg.Amount,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                taxty.Overhead_Type
                        FROM
                                #tmpkeys                        t
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Tax tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Tax_Type             taxty
                                    ON tcg.Tax_Type_Id = taxty.Tax_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group           cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail    cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code            cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type             ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;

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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type  Category,
                                tcg.Tk1_Val_Fringe,
                                tcg.Amount,
                                @V_Eor_Name  AS Eor_Name,
                                @V_Logo_Path AS logo_path,
                                @V_User_Name AS User_Name,
                                feeType.Description
                        FROM
                                #tmpkeys                        t
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Fee tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cf_Fee_Type             feeType
                                    ON tcg.Fee_Type_Id = feeType.Fee_Type_Id
                            INNER JOIN
                                CapsPay.Cc_Cost_Group           cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail    cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code            cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type             ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;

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
                        SELECT
                                t.Am_Customer_Num,
                                t.Invoice_Num,
                                ct.Cat_Type           Category,
                                tcg.Tk1_Val_Fringe,
                                tcg.Amount,
                                @V_Eor_Name           AS Eor_Name,
                                @V_Logo_Path          AS logo_path,
                                @V_User_Name          AS User_Name,
                                'Workers Compensation'
                        FROM
                                #tmpkeys                                 t
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Workers_Comp tcg
                                    ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group                    cg
                                    ON @P_Eor = cg.Eor_Id
                                       AND t.Cost_Group_Id = cg.Cost_Group_Id
                                       AND cg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Group_Detail             cgd
                                    ON cg.Cost_Group_Id = cgd.Cost_Group_Id
                                       AND cgd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cc_Cost_Code                     cc
                                    ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                       AND cc.Is_Deleted = 0
                                       AND cc.Tk1_Val = tcg.Tk1_Val
                            INNER JOIN
                                CapsPay.Cc_Cat_Type                      ct
                                    ON cgd.Cat_Type_Id = ct.Cat_Type_Id
                                       AND @P_Eor = ct.Eor_Id
                                       AND ct.Is_Deleted = 0;


            SELECT
                client_number,
                invoice_num,
                category,
                cost_code,
                SUM(amount)  Amount,
                eor_name,
                logo_path,
                user_name,
                description
            FROM
                #details
            GROUP BY
                client_number,
                invoice_num,
                category,
                cost_code,
                eor_name,
                logo_path,
                user_name,
                description;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;
GO








