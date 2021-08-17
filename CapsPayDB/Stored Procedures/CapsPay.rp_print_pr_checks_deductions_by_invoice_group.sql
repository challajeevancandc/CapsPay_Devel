SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_deductions_by_Invoice_Group] 
															@P_Invoice_Group_ID	BIGINT,
															@P_Pay_Sheet_Id              BIGINT,
                                                            @P_Is_Separate_Expense_Check BIT,
                                                            @P_Void_Status               BIT,
                                                            @P_Return_Rows               INT,
                                                            @P_Check_Page                BIGINT,
                                                            @P_Column                    INT,
                                                            @P_Display_Deductions        BIT
AS

    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Pay_Sheet_Id_Reprint BIGINT
      DECLARE @V_Check_Page BIGINT
      DECLARE @V_Return_Rows INT
      DECLARE @V_Column INT
      DECLARE @V_Offset BIGINT
	 
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tworkingded') IS NOT NULL
        DROP TABLE #tworkingded

      IF OBJECT_ID('tempdb..#tresultded') IS NOT NULL
        DROP TABLE #tresultded

      ----------------------------------------------------------------------------------------------------
      SET @V_Pay_Sheet_Id_Reprint =(SELECT TOP(1) Pay_sheet_id
                                    FROM   Capspay.Ps_pay_sheet ps
                                    WHERE  Ps.Pay_sheet_reprint_id = @P_Pay_Sheet_Id
                                           AND Ps.Is_deleted = 0)

      CREATE TABLE #tworkingded
        (
           Sort_order               DECIMAL(5, 2),
           Pay_sheet_id             BIGINT,
           Deduction_description    VARCHAR(100),
           Current_deduction_amount DECIMAL(18, 2),
           Ytd_deduction_amount     DECIMAL(18, 2),
		   is_reissue_prior_year_check   BIT,
           Is_ytd                   SMALLINT
        )

      CREATE TABLE #tresultded
        (
           Sort_order               DECIMAL(5, 2),
           Pay_sheet_id             BIGINT,
           Deduction_description    VARCHAR(100),
           Current_deduction_amount DECIMAL(18, 2),
           Ytd_deduction_amount     DECIMAL(18, 2),
           Is_ytd                   SMALLINT
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here

   IF @P_Pay_Sheet_Id IS NULL
        BEGIN
            SELECT Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount
            FROM   #tresultded

            RETURN
        END

 --/** Main part starts here **/--


	IF (@P_Invoice_Group_ID IS NOT NULL AND @P_Pay_Sheet_Id IS NULL)
	BEGIN
	  -- TAXES
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT     (CASE
                    WHEN Tax_type.Is_fed = 1 THEN
                      1.1
                    WHEN Res_addr.State = Tax_type.State THEN
                      1.2
                    ELSE
                      1.9
                  END) AS Sort_order,
                 Sheet.Pay_sheet_id,
                 Tax_type.Description,
                 Tax.Tax_amount AS Current_deduction_amount,
                 Tax_ytd.Tax_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Tax.Tax_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_pay_sheet sheet
      INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Sheet.Invoice_group_id
                                                AND Ig.Is_deleted = 0
      LEFT JOIN  Capspay.Eo_eor_employee_address res_addr ON Res_addr.Eor_employee_address_id = Sheet.Eor_employee_address_res_id
      LEFT JOIN  
				(SELECT     Ps.Pay_sheet_id,
                             Tax.Tax_type_id,
                             Ig.Finalized_date,
                             SUM(Tax.Amount) AS Tax_amount
                  FROM       Capspay.Ps_eor_tax tax
                  INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tax.Timecard_header_id
                                                               AND Tch.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Tch.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet.Invoice_group_id = Sheet_ig.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
                  WHERE      (@P_Invoice_Group_ID = Ps.Invoice_Group_Id)
                             AND Tax.Is_deleted = 0
                             AND Tax.Is_employee_tax = 1
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))

                  GROUP      BY
                   Ps.Pay_sheet_id,
                   Tax.Tax_type_id,
                   Ig.Finalized_date) tax_ytd ON Tax_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN Capspay.Pr_tax_type tax_type ON Tax_type.Tax_type_id = Tax_ytd.Tax_type_id
                                                 AND Tax_type.Is_deleted = 0
      LEFT JOIN  
				(SELECT          Tch.Pay_sheet_id,
                                  isnull(Tcha.Is_void_check, 0) AS Is_void_check,
                                  Tax.Tax_type_id,
                                  SUM(Tax.Amount) AS Tax_amount
                  FROM            Capspay.ps_pay_Sheet ps
				  INNER JOIN Capspay.Tc_timecard_header tch ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
                  INNER JOIN      Capspay.Ps_eor_tax tax ON Tch.Timecard_header_id = Tax.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tcha.Is_deleted = 0
                  WHERE           Tax.Is_deleted = 0
                                  AND (isnull(@P_Invoice_Group_ID, '') = ''
                                        OR @P_Invoice_Group_ID = ps.Invoice_Group_Id)
                                  AND Tax.Is_employee_tax = 1
                  GROUP           BY
                   Tch.Pay_sheet_id,
                   Tax.Tax_type_id,
                   isnull(Tcha.Is_void_check, 0)

			    --Reissue check taxes as per redesign(above query covers old reissuechecks)
			    UNION		
				
			    SELECT          Tch.Pay_sheet_id,
                                  isnull(Tcha.Is_void_check, 0) AS Is_void_check,
                                  Tax.Tax_type_id,
                                  SUM(Tax.Amount) AS Tax_amount
                  FROM            Capspay.ps_pay_Sheet ps
				  INNER JOIN Capspay.Tc_timecard_header tch ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
                  INNER JOIN      Capspay.Ps_eor_tax tax ON Tch.Timecard_header_id = Tax.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                  INNER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tcha.Is_deleted = 0
                  WHERE           Tax.Is_deleted = 0
                                  AND (isnull(@P_Invoice_Group_ID, '') = ''
                                        OR @P_Invoice_Group_ID = ps.Invoice_Group_Id)
                                  AND Tax.Is_employee_tax = 1
						    AND tcha.Is_Negative_Adjustment=0
						    AND tcha.Adjustment_Type='REISSUE_CHECK'
                  GROUP           BY
                   Tch.Pay_sheet_id,
                   Tax.Tax_type_id,
                   isnull(Tcha.Is_void_check, 0)) tax ON Tax.Pay_sheet_id = Sheet.Pay_sheet_id
                                                         AND Tax.Tax_type_id = Tax_ytd.Tax_type_id
      WHERE      (@P_Invoice_Group_ID = sheet.Invoice_Group_Id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Tax.Is_void_check, 0))                

      -- DEDUCTIONS
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT     2 AS Sort_order,
                 Sheet.Pay_sheet_id,
                 Pr_deduction_type.Description,
                 Ded.Deduction_amount AS Current_deduction_amount,
                 Ded_ytd.Deduction_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Ded.Deduction_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_pay_sheet sheet
      INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                      AND Sheet_ig.Is_deleted = 0
      LEFT JOIN  
				  (SELECT     Ps.Pay_sheet_id,
                             Tc_ded.Deduction_type_id,
                             Ig.Finalized_date,
                             SUM(Tc_ded.Amount) AS Deduction_amount
                  FROM       Capspay.Tc_timecard_deduction tc_ded
                  INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tc_ded.Timecard_header_id
                                                               AND Tch.Is_deleted = 0
                                                               AND Tc_ded.Is_deleted = 0
                                                               AND Tc_ded.Is_not_taken = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Tch.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
                  WHERE      (@P_Invoice_Group_ID = Ps.Invoice_Group_Id
                               --OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Ps.Pay_sheet_id
						 )
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))
                  GROUP      BY
                   Ps.Pay_sheet_id,
                   Tc_ded.Deduction_type_id,
                   Ig.Finalized_date) ded_ytd ON Ded_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN Capspay.Pr_deduction_type ON Pr_deduction_type.Deduction_type_id = Ded_ytd.Deduction_type_id
                                      AND Pr_deduction_type.Is_deleted = 0
      LEFT JOIN  (SELECT          Tch.Pay_sheet_id,
                                  isnull(Tcha.Is_void_check, 0) AS Is_void_check,
                                  Tc_ded1.Deduction_type_id,
                                  SUM(Tc_ded1.Amount) AS Deduction_amount
                  FROM            Capspay.Tc_timecard_deduction tc_ded1
                  INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tc_ded1.Timecard_header_id
                                                                    AND Tch.Is_deleted = 0
                                                                    AND Tc_ded1.Is_deleted = 0
                                                                    AND Tc_ded1.Is_not_taken = 0
				  INNER JOIN Capspay.ps_pay_Sheet ps ON tch.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tcha.Is_deleted = 0
                  WHERE           (isnull(@P_Invoice_Group_ID, '') = ''
                                    OR @P_Invoice_Group_ID = ps.Invoice_Group_Id
                                    OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Tch.Pay_sheet_id)
                  GROUP           BY
                   Tch.Pay_sheet_id,
                   isnull(Tcha.Is_void_check, 0),
                   Tc_ded1.Deduction_type_id) ded ON Ded.Pay_sheet_id = Sheet.Pay_sheet_id
                                                     AND Ded.Deduction_type_id = Ded_ytd.Deduction_type_id
      WHERE      (@P_Invoice_Group_ID = sheet.Invoice_Group_Id
                   OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Sheet.Pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Ded.Is_void_check, 0))

      -- GARNISHMENT
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT          3 AS Sort_order,
                      Sheet.Pay_sheet_id,
                      Garn_type.Garnishment_type + isnull(concat(' - ', COALESCE( CASE WHEN Eor_garn.Case_identifier = '' THEN NULL ELSE Eor_garn.Case_identifier END, CASE WHEN
                      Eor_garn.Order_identifier
                      =
                      '' THEN NULL ELSE
                      Eor_garn.Order_identifier END, CASE WHEN Eor_garn.Identifier = '' THEN NULL ELSE Eor_garn.Identifier END )), '') AS Deduction_description,
                      Ded.Garnishment_amount AS Current_deduction_amount,
                      Ded_ytd.Garnishment_amount AS Ytd_deduction_amount,
                      CASE
                        WHEN isnull(Ded.Garnishment_amount, 0) = 0 THEN
                          1
                        ELSE
                          0
                      END AS Is_ytd
      FROM            Capspay.Ps_pay_sheet sheet
      INNER JOIN      Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                           AND Sheet_ig.Is_deleted = 0
      LEFT JOIN       
					(SELECT     Ps.Pay_sheet_id,
                                  Ded.Eor_employee_garnishment_id,
                                  -- 			ps.pay_year,
                                  -- 			ps.pay_period_d,			
                                  Ig.Finalized_date,
                                  SUM(Ded.Amount) AS Garnishment_amount
                       FROM       Capspay.Ps_pay_sheet sheet
                       INNER JOIN Capspay.Ps_deduction ded ON Sheet.Pay_sheet_id = Ded.Pay_sheet_id
                                                                AND Sheet.Is_deleted = 0
                                                                AND Ded.Is_deleted = 0
                       INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                                       AND Sheet_ig.Is_deleted = 0
                       INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                             -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                             AND Ps.Is_deleted = 0
                       INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                                 AND Ig.Is_deleted = 0
                       WHERE      Ded.Eor_employee_garnishment_id IS NOT NULL
                                  AND (isnull(@P_Invoice_Group_ID, '') = ''
                                        OR @P_Invoice_Group_ID = Ps.Invoice_Group_Id)
                                  AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                        AND Sheet_ig.Is_finalized = 1
                                        AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                        AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                        AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                       )
                                        OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
								AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))
                       GROUP      BY
                        Ps.Pay_sheet_id,
                        Ded.Eor_employee_garnishment_id,
                        Ig.Finalized_date) ded_ytd ON Ded_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN      Capspay.Eo_eor_employee_garnishment eor_garn ON Eor_garn.Eor_employee_garnishment_id = Ded_ytd.Eor_employee_garnishment_id
      LEFT OUTER JOIN Capspay.Pr_garnishment_type garn_type ON Garn_type.Garnishment_type_id = Eor_garn.Garnishment_type_id
                                                               AND Garn_type.Is_deleted = 0
      LEFT JOIN       
					(SELECT          Ded.Pay_sheet_id,
                                       IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0) AS Is_void_check,
                                       Ded.Eor_employee_garnishment_id,
                                       SUM(Ded.Amount) AS Garnishment_amount
                       FROM            Capspay.ps_pay_Sheet ps
					   INNER JOIN Capspay.Ps_deduction ded ON ded.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
                       WHERE           Ded.Is_deleted = 0
                                       AND (isnull(@P_Invoice_Group_ID, '') = ''
                                             OR @P_Invoice_Group_ID = ps.Invoice_Group_Id)
                                       AND CAST(Ded.Eor_employee_garnishment_id AS BIT) <> 0
                       GROUP           BY
                        Ded.Pay_sheet_id,
                        IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0),
                        Ded.Eor_employee_garnishment_id) ded ON Ded.Pay_sheet_id = Sheet.Pay_sheet_id
                                                                AND Ded.Eor_employee_garnishment_id = Ded_ytd.Eor_employee_garnishment_id
      WHERE           (@P_Invoice_Group_ID = sheet.Invoice_Group_Id)
                      AND (@P_Void_Status IS NULL
                            OR @P_Void_Status = isnull(Ded.Is_void_check, 0))

      -- TRUST FUND
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT     4 AS Sort_order,
                 Sheet.Pay_sheet_id,
                 concat('Trust Fund', isnull (concat(' - ', CASE
                                                              WHEN COALESCE(Vendor2.Vendor_name, Vendor.Vendor_name) = '' THEN
                                                                NULL
                                                              ELSE
                                                                COALESCE(Vendor2.Vendor_name, Vendor.Vendor_name)
                                                            END), '')) AS Deduction_description,
                 Ded.Trust_fund_amount AS Current_deduction_amount,
                 Ded_ytd.Trust_fund_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Ded.Trust_fund_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_pay_sheet sheet
      INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                      AND Sheet_ig.Is_deleted = 0
      LEFT JOIN  
				(SELECT     Ps.Pay_sheet_id,
                             Ded.Eor_employee_minor_trust_fund_id,
                             -- 			ps.pay_year,
                             -- 			ps.pay_period_d,			
                             Ig.Finalized_date,
                             SUM(Ded.Amount) AS Trust_fund_amount
                  FROM       Capspay.Ps_pay_sheet sheet
                  INNER JOIN Capspay.Ps_deduction ded ON Sheet.Pay_sheet_id = Ded.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                                                           AND Ded.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
                  WHERE      Ded.Eor_employee_minor_trust_fund_id IS NOT NULL
                             AND (isnull(@P_Invoice_Group_ID, '') = ''
                                   OR @P_Invoice_Group_ID = Ps.Invoice_Group_Id)
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))
                  GROUP      BY
                   Ps.Pay_sheet_id,
                   Ded.Eor_employee_minor_trust_fund_id,
                   -- 			ps.pay_year,
                   -- 			ps.pay_period_d
                   Ig.Finalized_date) ded_ytd ON Ded_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN Capspay.Eo_eor_employee_minor_trust_fund eor_mtf ON Eor_mtf.Eor_employee_minor_trust_fund_id = Ded_ytd.Eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_vendor vendor ON Eor_mtf.Pr_vendor_id = Vendor.Pr_vendor_id
      LEFT JOIN  Capspay.Pr_vendor vendor2 ON Eor_mtf.Pr_vendor2_id = Vendor2.Pr_vendor_id

      LEFT JOIN  (SELECT    Ded.Pay_sheet_id,
                            IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0) AS Is_void_check,
                            Ded.Eor_employee_minor_trust_fund_id,
                            SUM(Ded.Amount) AS Trust_fund_amount
                       FROM            Capspay.ps_pay_Sheet ps
					   INNER JOIN Capspay.Ps_deduction ded ON ded.pay_sheet_id=ps.Pay_Sheet_id and ps.is_deleted = 0
						WHERE     Ded.Is_deleted = 0
                            AND (isnull(@P_Invoice_Group_ID, '') = ''
                                  OR @P_Invoice_Group_ID = ps.Invoice_Group_Id)
                            AND Ded.Eor_employee_minor_trust_fund_id <> 0
                  GROUP     BY
                   Ded.Pay_sheet_id,
                   IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0),
                   Ded.Eor_employee_minor_trust_fund_id) ded ON Ded.Pay_sheet_id = Sheet.Pay_sheet_id
                                                                AND Ded.Eor_employee_minor_trust_fund_id = Ded_ytd.Eor_employee_minor_trust_fund_id
      WHERE      (@P_Invoice_Group_ID = sheet.Invoice_Group_Id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Ded.Is_void_check, 0))

	END
	ELSE
	IF (@P_Invoice_Group_ID IS NULL AND @P_Pay_Sheet_Id IS NOT NULL)
	BEGIN
		
      -- TAXES
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT     (CASE
                    WHEN Tax_type.Is_fed = 1 THEN
                      1.1
                    WHEN Res_addr.State = Tax_type.State THEN
                      1.2
                    ELSE
                      1.9
                  END) AS Sort_order,
                 Sheet.Pay_sheet_id,
                 Tax_type.Description,
                 Tax.Tax_amount AS Current_deduction_amount,
                 Tax_ytd.Tax_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Tax.Tax_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_pay_sheet sheet
      INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Sheet.Invoice_group_id
                                                AND Ig.Is_deleted = 0
      LEFT JOIN  Capspay.Eo_eor_employee_address res_addr ON Res_addr.Eor_employee_address_id = Sheet.Eor_employee_address_res_id
      LEFT JOIN  (SELECT     Ps.Pay_sheet_id,
                             Tax.Tax_type_id,
                             Ig.Finalized_date,
                             SUM(Tax.Amount) AS Tax_amount
                  FROM       Capspay.Ps_eor_tax tax
                  INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tax.Timecard_header_id
                                                               AND Tch.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Tch.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet.Invoice_group_id = Sheet_ig.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
                  WHERE      (@P_Pay_Sheet_Id = Ps.Pay_sheet_id)
                             AND Tax.Is_deleted = 0
                             AND Tax.Is_employee_tax = 1
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))

                  GROUP      BY
                   Ps.Pay_sheet_id,
                   Tax.Tax_type_id,
                   Ig.Finalized_date) tax_ytd ON Tax_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN Capspay.Pr_tax_type tax_type ON Tax_type.Tax_type_id = Tax_ytd.Tax_type_id
                                                 AND Tax_type.Is_deleted = 0
      LEFT JOIN  (SELECT          Tch.Pay_sheet_id,
                                  isnull(Tcha.Is_void_check, 0) AS Is_void_check,
                                  Tax.Tax_type_id,
                                  SUM(Tax.Amount) AS Tax_amount
                  FROM            Capspay.Tc_timecard_header tch
                  INNER JOIN      Capspay.Ps_eor_tax tax ON Tch.Timecard_header_id = Tax.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tcha.Is_deleted = 0
                  WHERE           Tax.Is_deleted = 0
                                  AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                        OR @P_Pay_Sheet_Id = Tch.Pay_sheet_id)
                                  AND Tax.Is_employee_tax = 1
                  GROUP           BY
                   Tch.Pay_sheet_id,
                   Tax.Tax_type_id,
                   isnull(Tcha.Is_void_check, 0)
			    --Reissue check taxes as per redesign(above query covers old reissuechecks)
			    UNION		    
			    SELECT          Tch.Pay_sheet_id,
                                  isnull(Tcha.Is_void_check, 0) AS Is_void_check,
                                  Tax.Tax_type_id,
                                  SUM(Tax.Amount) AS Tax_amount
                  FROM            Capspay.Tc_timecard_header tch
                  INNER JOIN      Capspay.Ps_eor_tax tax ON Tch.Timecard_header_id = Tax.Timecard_header_id
                                                            AND Tch.Is_deleted = 0
                  INNER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tcha.Is_deleted = 0
                  WHERE           Tax.Is_deleted = 0
                                  AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                        OR @P_Pay_Sheet_Id = Tch.Pay_sheet_id)
                                  AND Tax.Is_employee_tax = 1
						    AND tcha.Is_Negative_Adjustment=0
						    AND tcha.Adjustment_Type='REISSUE_CHECK'
                  GROUP           BY
                   Tch.Pay_sheet_id,
                   Tax.Tax_type_id,
                   isnull(Tcha.Is_void_check, 0)) tax ON Tax.Pay_sheet_id = Sheet.Pay_sheet_id
                                                         AND Tax.Tax_type_id = Tax_ytd.Tax_type_id
      WHERE      (@P_Pay_Sheet_Id = Sheet.Pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Tax.Is_void_check, 0))                

      -- DEDUCTIONS
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT     2 AS Sort_order,
                 Sheet.Pay_sheet_id,
                 Pr_deduction_type.Description,
                 Ded.Deduction_amount AS Current_deduction_amount,
                 Ded_ytd.Deduction_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Ded.Deduction_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_pay_sheet sheet
      INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                      AND Sheet_ig.Is_deleted = 0
      LEFT JOIN  (SELECT     Ps.Pay_sheet_id,
                             Tc_ded.Deduction_type_id,
                             Ig.Finalized_date,
                             SUM(Tc_ded.Amount) AS Deduction_amount
                  FROM       Capspay.Tc_timecard_deduction tc_ded
                  INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tc_ded.Timecard_header_id
                                                               AND Tch.Is_deleted = 0
                                                               AND Tc_ded.Is_deleted = 0
                                                               AND Tc_ded.Is_not_taken = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Tch.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
                  WHERE      (@P_Pay_Sheet_Id = Ps.Pay_sheet_id
                               --OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Ps.Pay_sheet_id
						 )
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))
                  GROUP      BY
                   Ps.Pay_sheet_id,
                   Tc_ded.Deduction_type_id,
                   Ig.Finalized_date) ded_ytd ON Ded_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN Capspay.Pr_deduction_type ON Pr_deduction_type.Deduction_type_id = Ded_ytd.Deduction_type_id
                                      AND Pr_deduction_type.Is_deleted = 0
      LEFT JOIN  (SELECT          Tch.Pay_sheet_id,
                                  isnull(Tcha.Is_void_check, 0) AS Is_void_check,
                                  Tc_ded1.Deduction_type_id,
                                  SUM(Tc_ded1.Amount) AS Deduction_amount
                  FROM            Capspay.Tc_timecard_deduction tc_ded1
                  INNER JOIN      Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tc_ded1.Timecard_header_id
                                                                    AND Tch.Is_deleted = 0
                                                                    AND Tc_ded1.Is_deleted = 0
                                                                    AND Tc_ded1.Is_not_taken = 0
                  LEFT OUTER JOIN Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tcha.Is_deleted = 0
                  WHERE           (isnull(@P_Pay_Sheet_Id, '') = ''
                                    OR @P_Pay_Sheet_Id = Tch.Pay_sheet_id
                                    OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Tch.Pay_sheet_id)
                  GROUP           BY
                   Tch.Pay_sheet_id,
                   isnull(Tcha.Is_void_check, 0),
                   Tc_ded1.Deduction_type_id) ded ON Ded.Pay_sheet_id = Sheet.Pay_sheet_id
                                                     AND Ded.Deduction_type_id = Ded_ytd.Deduction_type_id
      WHERE      (@P_Pay_Sheet_Id = Sheet.Pay_sheet_id
                   OR COALESCE(@V_Pay_Sheet_Id_Reprint, 0) = Sheet.Pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Ded.Is_void_check, 0))

      -- GARNISHMENT
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT          3 AS Sort_order,
                      Sheet.Pay_sheet_id,
                      Garn_type.Garnishment_type + isnull(concat(' - ', COALESCE( CASE WHEN Eor_garn.Case_identifier = '' THEN NULL ELSE Eor_garn.Case_identifier END, CASE WHEN
                      Eor_garn.Order_identifier
                      =
                      '' THEN NULL ELSE
                      Eor_garn.Order_identifier END, CASE WHEN Eor_garn.Identifier = '' THEN NULL ELSE Eor_garn.Identifier END )), '') AS Deduction_description,
                      Ded.Garnishment_amount AS Current_deduction_amount,
                      Ded_ytd.Garnishment_amount AS Ytd_deduction_amount,
                      CASE
                        WHEN isnull(Ded.Garnishment_amount, 0) = 0 THEN
                          1
                        ELSE
                          0
                      END AS Is_ytd
      FROM            Capspay.Ps_pay_sheet sheet
      INNER JOIN      Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                           AND Sheet_ig.Is_deleted = 0
      LEFT JOIN       (SELECT     Ps.Pay_sheet_id,
                                  Ded.Eor_employee_garnishment_id,
                                  -- 			ps.pay_year,
                                  -- 			ps.pay_period_d,			
                                  Ig.Finalized_date,
                                  SUM(Ded.Amount) AS Garnishment_amount
                       FROM       Capspay.Ps_deduction ded
                       INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Ded.Pay_sheet_id
                                                                AND Sheet.Is_deleted = 0
                                                                AND Ded.Is_deleted = 0
                       INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                                       AND Sheet_ig.Is_deleted = 0
                       INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                             -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                             AND Ps.Is_deleted = 0
                       INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                                 AND Ig.Is_deleted = 0
                       WHERE      Ded.Eor_employee_garnishment_id IS NOT NULL
                                  AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                        OR @P_Pay_Sheet_Id = Ps.Pay_sheet_id)
                                  AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                        AND Sheet_ig.Is_finalized = 1
                                        AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                        AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                        AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                       )
                                        OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
								AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))
                       GROUP      BY
                        Ps.Pay_sheet_id,
                        Ded.Eor_employee_garnishment_id,
                        Ig.Finalized_date) ded_ytd ON Ded_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN      Capspay.Eo_eor_employee_garnishment eor_garn ON Eor_garn.Eor_employee_garnishment_id = Ded_ytd.Eor_employee_garnishment_id
      LEFT OUTER JOIN Capspay.Pr_garnishment_type garn_type ON Garn_type.Garnishment_type_id = Eor_garn.Garnishment_type_id
                                                               AND Garn_type.Is_deleted = 0
      LEFT JOIN       (SELECT          Ded.Pay_sheet_id,
                                       IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0) AS Is_void_check,
                                       Ded.Eor_employee_garnishment_id,
                                       SUM(Ded.Amount) AS Garnishment_amount
                       FROM            Capspay.Ps_deduction ded
                       WHERE           Ded.Is_deleted = 0
                                       AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                             OR @P_Pay_Sheet_Id = Ded.Pay_sheet_id)
                                       AND CAST(Ded.Eor_employee_garnishment_id AS BIT) <> 0
                       GROUP           BY
                        Ded.Pay_sheet_id,
                        IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0),
                        Ded.Eor_employee_garnishment_id) ded ON Ded.Pay_sheet_id = Sheet.Pay_sheet_id
                                                                AND Ded.Eor_employee_garnishment_id = Ded_ytd.Eor_employee_garnishment_id
      WHERE           (@P_Pay_Sheet_Id = Sheet.Pay_sheet_id)
                      AND (@P_Void_Status IS NULL
                            OR @P_Void_Status = isnull(Ded.Is_void_check, 0))

      -- TRUST FUND
      INSERT INTO #tworkingded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT     4 AS Sort_order,
                 Sheet.Pay_sheet_id,
                 concat('Trust Fund', isnull (concat(' - ', CASE
                                                              WHEN COALESCE(Vendor2.Vendor_name, Vendor.Vendor_name) = '' THEN
                                                                NULL
                                                              ELSE
                                                                COALESCE(Vendor2.Vendor_name, Vendor.Vendor_name)
                                                            END), '')) AS Deduction_description,
                 Ded.Trust_fund_amount AS Current_deduction_amount,
                 Ded_ytd.Trust_fund_amount AS Ytd_deduction_amount,
                 CASE
                   WHEN isnull(Ded.Trust_fund_amount, 0) = 0 THEN
                     1
                   ELSE
                     0
                 END AS Is_ytd
      FROM       Capspay.Ps_pay_sheet sheet
      INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                      AND Sheet_ig.Is_deleted = 0
      LEFT JOIN  (SELECT     Ps.Pay_sheet_id,
                             Ded.Eor_employee_minor_trust_fund_id,
                             -- 			ps.pay_year,
                             -- 			ps.pay_period_d,			
                             Ig.Finalized_date,
                             SUM(Ded.Amount) AS Trust_fund_amount
                  FROM       Capspay.Ps_deduction ded
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Pay_sheet_id = Ded.Pay_sheet_id
                                                           AND Sheet.Is_deleted = 0
                                                           AND Ded.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group sheet_ig ON Sheet_ig.Invoice_group_id = Sheet.Invoice_group_id
                                                                  AND Sheet_ig.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Eor_employee_id = Sheet.Eor_employee_id
                                                        -- 			AND ps.pay_date >= sheet.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                        AND Ps.Is_deleted = 0
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Ps.Invoice_group_id
                                                            AND Ig.Is_deleted = 0
                  WHERE      Ded.Eor_employee_minor_trust_fund_id IS NOT NULL
                             AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                   OR @P_Pay_Sheet_Id = Ps.Pay_sheet_id)
                             AND ((Ps.Pay_sheet_id <> Sheet.Pay_sheet_id
                                   AND Sheet_ig.Is_finalized = 1
                                   AND Ig.Finalized_date >= Sheet_ig.Finalized_date
                                   AND YEAR(Ig.Finalized_date) = YEAR(Sheet_ig.Finalized_date)
                                   AND Ps.Pay_date >= Sheet.Pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year
                                  )
                                   OR (Ps.Pay_sheet_id = Sheet.Pay_sheet_id)
							AND ISNULL(ps.Pay_Sheet_Reprint_Id,0)<>ISNULL(sheet.Pay_Sheet_Id,0))
                  GROUP      BY
                   Ps.Pay_sheet_id,
                   Ded.Eor_employee_minor_trust_fund_id,
                   -- 			ps.pay_year,
                   -- 			ps.pay_period_d
                   Ig.Finalized_date) ded_ytd ON Ded_ytd.Pay_sheet_id = Sheet.Pay_sheet_id
      INNER JOIN Capspay.Eo_eor_employee_minor_trust_fund eor_mtf ON Eor_mtf.Eor_employee_minor_trust_fund_id = Ded_ytd.Eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_vendor vendor ON Eor_mtf.Pr_vendor_id = Vendor.Pr_vendor_id
      LEFT JOIN  Capspay.Pr_vendor vendor2 ON Eor_mtf.Pr_vendor2_id = Vendor2.Pr_vendor_id

      LEFT JOIN  (SELECT    Ded.Pay_sheet_id,
                            IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0) AS Is_void_check,
                            Ded.Eor_employee_minor_trust_fund_id,
                            SUM(Ded.Amount) AS Trust_fund_amount
                       FROM            Capspay.Ps_deduction ded
                  WHERE     Ded.Is_deleted = 0
                            AND (isnull(@P_Pay_Sheet_Id, '') = ''
                                  OR @P_Pay_Sheet_Id = Ded.Pay_sheet_id)
                            AND Ded.Eor_employee_minor_trust_fund_id <> 0
                  GROUP     BY
                   Ded.Pay_sheet_id,
                   IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0),
                   Ded.Eor_employee_minor_trust_fund_id) ded ON Ded.Pay_sheet_id = Sheet.Pay_sheet_id
                                                                AND Ded.Eor_employee_minor_trust_fund_id = Ded_ytd.Eor_employee_minor_trust_fund_id
      WHERE      (@P_Pay_Sheet_Id = Sheet.Pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Ded.Is_void_check, 0))


	END

--/** Main part ends here **/--

	  UPDATE #tworkingded
	  SET    is_reissue_prior_year_check = 1
	  FROM   #tworkingded tw
	  	   JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = tw.pay_sheet_id
	  											  AND tch.is_deleted = 0
	  	   JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
	  														  AND tcha.is_deleted = 0
	  WHERE  tcha.adjustment_type = 'REISSUE_CHECK_PRIOR' 

      INSERT INTO #tresultded
                  (Sort_order,
                   Pay_sheet_id,
                   Deduction_description,
                   Current_deduction_amount,
                   Ytd_deduction_amount,
                   Is_ytd)
      SELECT Sort_order,
             Pay_sheet_id,
             Deduction_description,
             SUM(COALESCE(Current_deduction_amount, 0)) Current_deduction_amount,
             Ytd_deduction_amount,
             Is_ytd
      FROM   #tworkingded
      WHERE  ((isnull(@P_Display_Deductions, 1) = 1)
               OR (isnull(@P_Display_Deductions, 1) = 0
                   AND isnull(#tworkingded.Current_deduction_amount, 0) <> 0))
             AND ((COALESCE(Ytd_deduction_amount, 0) != 0 AND COALESCE(is_reissue_prior_year_check, 0) != 1)
                   OR (COALESCE(Current_deduction_amount, 0) < 0 AND COALESCE(is_reissue_prior_year_check, 0) != 1)
				   OR (COALESCE(is_reissue_prior_year_check, 0) = 1 AND COALESCE(Current_deduction_amount, 0) > 0))
             AND (@P_Is_Separate_Expense_Check IS NULL
                   OR @P_Is_Separate_Expense_Check = 0)-- Don't print any deductions if it is a seperate expense check
      GROUP  BY
        Pay_sheet_id,
        Deduction_description,
        Ytd_deduction_amount,
        Is_ytd,
        Sort_order

      UPDATE #tresultded
      SET    Is_ytd = 1
      WHERE  (Current_deduction_amount < 0
               OR Ytd_deduction_amount <= 0)

      SET @V_Check_Page = (CASE
                             WHEN @P_Check_Page IS NULL
                                   OR @P_Check_Page < 1 THEN
                               1
                             ELSE
                               @P_Check_Page
                           END)
      SET @V_Return_Rows =(CASE
                             WHEN @P_Return_Rows IS NULL THEN
                               1000
                             ELSE
                               @P_Return_Rows
                           END)
      SET @V_Column = (CASE
                         WHEN @P_Column IS NULL THEN
                           1
                         ELSE
                           @P_Column
                       END)
      SET @V_Offset = CASE
                        WHEN @V_Column = 2 THEN
                          (@V_Check_Page * @V_Return_Rows + (@V_Check_Page - 1) * @V_Return_Rows)
                        ELSE
                          CASE
                            WHEN @V_Check_Page = 1 THEN
                              0
                            WHEN @V_Check_Page = 2 THEN
                              (@V_Check_Page) * @V_Return_Rows
                            WHEN @V_Check_Page >= 3 THEN
                              (@V_Check_Page + 1) * @V_Return_Rows
                          END
                      END
PRINT @V_Offset
PRINT @V_Return_Rows

      SELECT Sort_order,
             Pay_sheet_id AS Idpay_sheet,
             Deduction_description,
             Current_deduction_amount,
             Ytd_deduction_amount
      FROM   #tresultded 
      ORDER  BY
        CASE
          WHEN Current_deduction_amount != 0 THEN
            1
          ELSE
            0
        END DESC,
        Sort_order,
        Deduction_description,
        Is_ytd
      Offset  @V_Offset Rows
      FETCH Next @V_Return_Rows Rows Only
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tworkingded') IS NOT NULL
        DROP TABLE #tworkingded

      IF OBJECT_ID('tempdb..#tresultded') IS NOT NULL
        DROP TABLE #tresultded
  ----------------------------------------------------------------------------------------------------
  END
GO


