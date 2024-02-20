SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_Insert_HandlingFee_ByTimecard] 
   @P_Invoice_Group_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @V_num_Of_Inv INT = 0;

    SET @V_num_Of_Inv =
    (
        SELECT COUNT(*)
        FROM CapsPay.Pr_Invoice
        WHERE Invoice_Group_Id = @P_Invoice_Group_Id
              AND Is_Deleted = 0
    );

    DECLARE @V_user_id INT =
            (
                SELECT Updated_By
                FROM CapsPay.Pr_Invoice_Group
                WHERE Invoice_Group_Id = @P_Invoice_Group_Id
					and Is_Deleted = 0
            );
    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
            RETURN;

        DROP TABLE IF EXISTS #nonsymlistcalconhf;
        SELECT DISTINCT
               ptns.Tax_Type_Id,
               ptnsloc.Location_Id,
               pt.Description,
               pt.Tax_Type,
               ptns.Tax_Rate,
               ptns.Is_Tax_Relief,
			   nonemp.Employee_Type_Id
        INTO #nonsymlistcalconhf
        FROM CapsPay.Pr_Tax_Non_Symmetry ptns
            LEFT JOIN CapsPay.Pr_Tax_Non_Symmetry_Location ptnsloc
                ON ptnsloc.Tax_Non_Symmetry_Id = ptns.Tax_Non_Symmetry_Id
                   AND ptnsloc.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = ptns.Tax_Type_Id
                   AND pt.Is_Deleted = 0
			JOIN CapsPay.Pr_Tax_Non_Symmetry_Employee_Type  nonemp
				ON nonemp.Tax_Non_Symmetry_Id = ptns.Tax_Non_Symmetry_Id 
					AND nonemp.Is_Deleted=0
        WHERE ptns.Is_Calc_On_HF = 1
              AND ptns.Is_Deleted = 0;

        DROP TABLE IF EXISTS #missingtimecardsgross;
        SELECT tch.Timecard_Header_Id,
               tcg.Schedule_Occupation_Id,
               tcg.Work_Start_Date,
               tcg.Work_State,
               tcg.Location_Id,
               SUM(tcg.G_Gross) AS Amount_Billed_On,
               tch.Client_Prod_Job_Num_Id,
               tcg.Temp_Id,
               empadd.State,
               empadd.Country,
			   emp.Employee_Type_Id
        INTO #missingtimecardsgross
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
                   AND tcg.Is_Taxable = 1
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
                   AND emp.Is_Deleted = 0 
            JOIN CapsPay.Eo_Eor_Employee_Address empadd
                ON empadd.Eor_Employee_Id = ps.Eor_Employee_Id
                   AND empadd.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ps.Is_Deleted = 0
              AND NOT EXISTS
        (
            SELECT 1
            FROM CapsPay.Ps_Pay_Sheet ips
                JOIN CapsPay.Tc_Timecard_Header itch
                    ON itch.Pay_Sheet_Id = ips.Pay_Sheet_Id
                       AND itch.Is_Deleted = 0
                       AND itch.Timecard_Header_Id = tch.Timecard_Header_Id
                JOIN CapsPay.Tc_Timecard_Billing_Tax Tax
                    ON Tax.Timecard_Header_Id = itch.Timecard_Header_Id
                       AND Tax.Is_Deleted = 0
                JOIN CapsPay.Pr_Tax_Non_Symmetry PTNS
                    ON Tax.Tax_Type_Id = PTNS.Tax_Type_Id
                       AND PTNS.Is_Deleted = 0
                LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id = itch.Timecard_Header_Id
                       AND tcha.Is_Deleted = 0
            WHERE ips.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND ips.Is_Deleted = 0
				  AND ips.Employee_Type_Id!=2
                  AND PTNS.Is_Active = 1
                  AND PTNS.Is_Calc_On_HF = 1
                  --AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
        )
        GROUP BY tch.Timecard_Header_Id,
                 tcg.Schedule_Occupation_Id,
                 tcg.Work_Start_Date,
                 tcg.Work_State,
                 tcg.Location_Id,
                 tch.Client_Prod_Job_Num_Id,
                 tcg.Temp_Id,
                 empadd.State,
                 empadd.Country,
				 emp.Employee_Type_Id;

        INSERT INTO CapsPay.Tc_Timecard_Billing_Tax
        (
            Timecard_Header_Id,
            Tax_Type_Id,
            Schedule_Occupation_Id,
            Work_Date,
            Work_State,
            Is_Flat,
            Amount_Billed_On,
            Taxable_Amount,
            Tax_Rate,
            Calc_By,
            Amount,
            Description,
            Country,
            State,
            Client_Prod_Job_Num_Id,
            Tk1_Val_Fringe,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val,
            Tk_Work_State,
            Tax_Type,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By,
            Temp_Id,
            Is_Tax_Relief
        )
        SELECT DISTINCT
               msg.Timecard_Header_Id,
               nsf.Tax_Type_Id,
               msg.Schedule_Occupation_Id,
               msg.Work_Start_Date AS Work_Date,
               msg.Work_State AS Work_State,
               0 AS Is_Flat,
               msg.Amount_Billed_On AS Amount_Billed_On,
               msg.Amount_Billed_On AS Taxable_Amount,
               nsf.Tax_Rate AS Tax_Rate,
               NULL AS Calc_By,
               0 AS Amount,
               nsf.Description AS Description,
               msg.Country AS Country,
               msg.State AS State,
               msg.Client_Prod_Job_Num_Id AS Client_Prod_Job_Num_Id,
               NULL AS Tk1_Val_Fringe,
               NULL AS Tk1_Val,
               NULL AS Tk2_Val,
               NULL AS Tk3_Val,
               NULL AS Tk4_Val,
               NULL AS Tk5_Val,
               NULL AS Tk6_Val,
               NULL AS Tk7_Val,
               NULL AS Tk8_Val,
               NULL AS Tk9_Val,
               NULL AS Tk10_Val,
               msg.Work_State AS Tk_Work_State,
               nsf.Tax_Type AS Tax_Type,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Created_On,
               GETDATE() AS Updated_On,
               @V_user_id AS Updated_By,
               NULL AS Temp_Id,
               nsf.Is_Tax_Relief AS Is_Tax_Relief
        FROM #missingtimecardsgross msg
            JOIN #nonsymlistcalconhf nsf
                ON msg.Location_Id = nsf.Location_Id
					 AND nsf.Employee_Type_Id = msg.Employee_Type_Id;

        DROP TABLE IF EXISTS #handling_fee_Keys;

        SELECT DISTINCT
               Tax.Timecard_Billing_Tax_Id,
               Tax.Timecard_Header_Id,
               Tax.Tax_Type_Id,
               Tax.Schedule_Occupation_Id,
               Tax.Work_Date,
               Tax.Work_State,
               Tax.Is_Flat,
               Tax.Amount_Billed_On,
               Tax.Taxable_Amount,
               Tax.Tax_Rate,
               Tax.Calc_By,
               Tax.Amount,
               Tax.Description,
               Tax.Country,
               Tax.State,
               Tax.Client_Prod_Job_Num_Id,
               Tax.Tk1_Val_Fringe,
               Tax.Tk1_Val,
               Tax.Tk2_Val,
               Tax.Tk3_Val,
               Tax.Tk4_Val,
               Tax.Tk5_Val,
               Tax.Tk6_Val,
               Tax.Tk7_Val,
               Tax.Tk8_Val,
               Tax.Tk9_Val,
               Tax.Tk10_Val,
               Tax.Tk_Work_State,
               Tax.Tax_Type,
               Tax.Updated_By,
               Tax.Temp_Id,
               Tax.Is_Tax_Relief,
               PTNS.Tax_Non_Symmetry_Id,
			   tch.Batch_Id,
			   loc.Location_Id
        INTO #handling_fee_Keys
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Billing_Tax Tax
                ON Tax.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND Tax.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Non_Symmetry PTNS
                ON Tax.Tax_Type_Id = PTNS.Tax_Type_Id
                   AND PTNS.Is_Deleted = 0
			JOIN CapsPay.Pr_Tax_Non_Symmetry_Location loc
				ON loc.Tax_Non_Symmetry_Id = PTNS.Tax_Non_Symmetry_Id 
					AND loc.Is_Deleted=0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ps.Is_Deleted = 0
              AND PTNS.Is_Active = 1
              AND PTNS.Is_Calc_On_HF = 1;
              --AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0;

        /* Mark as Deleted */
        UPDATE TAX
        SET TAX.Is_Deleted = 1
        FROM CapsPay.Tc_Timecard_Billing_Tax TAX
            INNER JOIN #handling_fee_Keys keys
                ON keys.Timecard_Billing_Tax_Id = TAX.Timecard_Billing_Tax_Id
				and tax.Is_Deleted = 0;

        DROP TABLE IF EXISTS #HandlingFees;
        SELECT Tax.Timecard_Header_Id,
               ps.Invoice_Group_Id,
               Tax.Work_Date,
               SUM(ISNULL(Tax.Amount, 0)) AS amount,
               SUM(ISNULL(Tax.Amount_Billed_On, 0)) AS billed_on,
			   tch.Batch_Id
        INTO #HandlingFees
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Billing_Fee Tax
                ON Tax.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND Tax.Is_Deleted = 0
            JOIN CapsPay.Cf_Fee_Type cfty
                ON cfty.Fee_Type_Id = Tax.Fee_Type_Id
					and cfty.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              --AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
			  and ps.Is_Deleted = 0
              AND
              (
                  cfty.Description LIKE '%HANDLING FEE%'
                  OR cfty.Fee_Type LIKE 'HF%'
              )
        GROUP BY Tax.Timecard_Header_Id,
                 Tax.Work_Date,
                 cfty.Fee_Type_Id,
                 tch.Batch_Id,
                 cfty.Rate,
                 cfty.Rate_Type,
                 ps.Invoice_Group_Id;

 
        DROP TABLE IF EXISTS #calculatedAmount;
        SELECT DISTINCT hf.Timecard_Header_Id,
               tcg.Work_State,
               tcg.Work_Start_Date,
               tcg.Location_Id,
               hfk.Tax_Type_Id,
               nonsym.Tax_Rate,
               tcg.G_Gross AS gross,
               tcg.Schedule_Occupation_Id,
               hf.Invoice_Group_Id,
               CONVERT(DECIMAL(18, 2), 0.000) AS handling_fee, --SUM(tcg.G_Gross) AS LocationTotalGross,
               CONVERT(DECIMAL(18, 2), 0.000) AS amount,
			   tcg.Tk1_Val,
			   tcg.Tk2_Val,
			   tcg.Tk3_Val,
			   tcg.Tk4_Val,
			   tcg.Tk5_Val,
			   tcg.Tk6_Val,
			   tcg.Tk7_Val,
			   tcg.Tk8_Val,
			   tcg.Tk9_Val,
			   tcg.Tk10_Val,
			   hf.Batch_Id
        INTO #calculatedAmount
       FROM
        (
            SELECT DISTINCT
                   Timecard_Header_Id,
                   Tax_Type_Id,
				   Location_Id
            FROM #handling_fee_Keys
        ) hfk
            JOIN
            (
               SELECT tcg.Timecard_Header_Id,
			       SUM(tcg.G_Gross) AS G_Gross,
			       tcg.Work_State,
			       tcg.Work_Start_Date,
			       tcg.Location_Id,
				   tcg.Schedule_Occupation_Id,
				   tcg.Tk1_Val,
				   tcg.Tk2_Val,
				   tcg.Tk3_Val,
				   tcg.Tk4_Val,
				   tcg.Tk5_Val,
				   tcg.Tk6_Val,
				   tcg.Tk7_Val,
				   tcg.Tk8_Val,
				   tcg.Tk9_Val,
				   tcg.Tk10_Val
			FROM CapsPay.Tc_Timecard_Header tch
			    JOIN CapsPay.Tc_Timecard_Gross tcg
			        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
			           AND tcg.Is_Deleted = 0
				 JOIN CapsPay.Ps_Pay_Sheet ps
				  ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
			WHERE ps.Invoice_Group_Id=@P_Invoice_Group_Id   
			      AND tch.Is_Deleted = 0
			      AND tcg.Is_Taxable = 1 
			GROUP BY tcg.Timecard_Header_Id,
			         tcg.Work_State,
			         tcg.Work_Start_Date,
			         tcg.Location_Id,
					 tcg.Schedule_Occupation_Id,
					 tcg.Tk1_Val,
				     tcg.Tk2_Val,
				     tcg.Tk3_Val,
				     tcg.Tk4_Val,
				     tcg.Tk5_Val,
				     tcg.Tk6_Val,
				     tcg.Tk7_Val,
				     tcg.Tk8_Val,
				     tcg.Tk9_Val,
				     tcg.Tk10_Val
            ) tcg
                ON tcg.Timecard_Header_Id = hfk.Timecard_Header_Id
					AND tcg.Location_Id = hfk.Location_Id
            JOIN CapsPay.Pr_Tax_Non_Symmetry nonsym
                ON nonsym.Tax_Type_Id = hfk.Tax_Type_Id
                   AND nonsym.Is_Deleted = 0
                   AND nonsym.Is_Active = 1
            JOIN CapsPay.Pr_Tax_Non_Symmetry_Location nonsymloc
                ON nonsymloc.Tax_Non_Symmetry_Id = nonsym.Tax_Non_Symmetry_Id
                   AND nonsymloc.Is_Deleted = 0
                   AND tcg.Location_Id = nonsymloc.Location_Id
            JOIN #HandlingFees hf
                ON hf.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tcg.Work_Start_Date = hf.Work_Date;

        DROP TABLE IF EXISTS #fee_rate;
        SELECT Invoice_Group_Id,Batch_Id,
               ROUND((SUM(ISNULL(amount, 0)) / NULLIF(SUM(ISNULL(billed_on, 0)),0) * 100), 2) AS rate
        INTO #fee_rate
        FROM #HandlingFees
        GROUP BY Invoice_Group_Id,Batch_Id;


        UPDATE calcamt
        SET calcamt.handling_fee = CONVERT(
                                              DECIMAL(18, 2),
                                              CONVERT(DECIMAL(18, 2), calcamt.gross) * (CONVERT(DECIMAL(18, 2), rate))
                                              / 100
                                          )
        FROM #calculatedAmount calcamt
            JOIN #fee_rate fee
                ON fee.Invoice_Group_Id = calcamt.Invoice_Group_Id
				AND fee.Batch_Id = calcamt.Batch_Id;


        UPDATE calcamt
        SET calcamt.amount = CONVERT(
                                        DECIMAL(18, 2),
                                        CONVERT(DECIMAL(18, 2), calcamt.handling_fee)
                                        * (CONVERT(DECIMAL(18, 2), calcamt.Tax_Rate) / 100)
                                    )
        FROM #calculatedAmount calcamt;


        /* Insert Final Records into Billing Tax */

        INSERT INTO CapsPay.Tc_Timecard_Billing_Tax
        (
            Timecard_Header_Id,
            Tax_Type_Id,
            Schedule_Occupation_Id,
            Work_Date,
            Work_State,
            Is_Flat,
            Amount_Billed_On,
            Taxable_Amount,
            Tax_Rate,
            Calc_By,
            Amount,
            Description,
            Country,
            State,
            Client_Prod_Job_Num_Id,
            Tk1_Val_Fringe,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val,
            Tk_Work_State,
            Tax_Type,
            Is_Deleted,
            Update_Count,
            Created_On,
            Updated_On,
            Updated_By,
            Temp_Id,
            Is_Tax_Relief
        )
        SELECT DISTINCT
               hfk.Timecard_Header_Id AS Timecard_Header_Id,
               hfk.Tax_Type_Id,
               hfk.Schedule_Occupation_Id,
               TCG.Work_Start_Date AS Work_Date,
               hfk.Work_State,
               hfk.Is_Flat,
               TCG.handling_fee AS Amount_Billed_On,
               TCG.gross AS Taxable_Amount,
               TCG.Tax_Rate,
               hfk.Calc_By,
               TCG.amount,
               hfk.Description AS Description,
               hfk.Country,
               hfk.State,
               hfk.Client_Prod_Job_Num_Id,
               tcg.Tk1_Val AS Tk1_Val_Fringe,
               TCG.Tk1_Val,
               TCG.Tk2_Val,
               TCG.Tk3_Val,
               TCG.Tk4_Val,
               TCG.Tk5_Val,
               TCG.Tk6_Val,
               TCG.Tk7_Val,
               TCG.Tk8_Val,
               TCG.Tk9_Val,
               TCG.Tk10_Val,
               hfk.Tk_Work_State,
               hfk.Tax_Type,
               0 AS IS_Deleted,
               0 AS Update_Count,
               GETDATE(),
               GETDATE(),
               hfk.Updated_By,
               NULL AS Temp_Id,
               hfk.Is_Tax_Relief
        FROM #handling_fee_Keys hfk
            JOIN #calculatedAmount TCG
                ON TCG.Timecard_Header_Id = hfk.Timecard_Header_Id
                   AND TCG.Work_State = hfk.Tk_Work_State
                   AND TCG.Tax_Type_Id = hfk.Tax_Type_Id
                   AND hfk.Work_Date = TCG.Work_Start_Date
                   AND TCG.Schedule_Occupation_Id = hfk.Schedule_Occupation_Id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
 
GO