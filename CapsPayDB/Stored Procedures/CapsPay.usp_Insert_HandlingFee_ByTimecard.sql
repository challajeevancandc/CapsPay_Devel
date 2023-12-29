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

    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
            RETURN;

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
               PTNS.Tax_Non_Symmetry_Id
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
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ps.Is_Deleted = 0
              AND PTNS.Is_Active = 1
              AND PTNS.Is_Calc_On_HF = 1
              AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0;


        /* Mark as Deleted */
        UPDATE TAX
        SET TAX.Is_deleted = 1 
        FROM CapsPay.Tc_Timecard_Billing_Tax TAX  	
        INNER JOIN #handling_fee_Keys keys 
        	ON keys.Timecard_Billing_Tax_Id = TAX.Timecard_Billing_Tax_Id

        DROP TABLE IF EXISTS #HandlingFees;
        SELECT DISTINCT Tax.Timecard_Header_Id,
               Tax.Work_Date,
			   cfty.Fee_Type_Id,tch.Batch_Id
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
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
              AND
              (
                  cfty.Description LIKE '%HANDLING FEE%'
                  OR cfty.Fee_Type LIKE 'HF%'
              )
			  
			  
			 
        DROP TABLE IF EXISTS #calculatedAmount;
        SELECT  hf.Timecard_Header_Id,
               tcg.Work_State,
               tcg.Work_Start_Date,
               tcg.Location_Id,
               hfk.Tax_Type_Id,
               nonsym.Tax_Rate,
			   SUM(tcg.G_Gross) AS gross,
			   tcg.Schedule_Occupation_Id,
               CONVERT(DECIMAL(18,6),0.000) AS handling_fee, --SUM(tcg.G_Gross) AS LocationTotalGross,
               CONVERT(DECIMAL(18,6),0.000) AS amount
        INTO #calculatedAmount
FROM
        (
            SELECT DISTINCT
                   Timecard_Header_Id,
                   Tax_Type_Id
            FROM #handling_fee_Keys
        ) hfk
            JOIN
            (
                SELECT DISTINCT tcg.Timecard_Header_Id,
                       tcg.Location_Id,
                       tcg.Work_State,
                       tcg.Work_Start_Date,
					   tcg.G_Gross AS G_Gross,
					   tcg.Schedule_Occupation_Id
                FROM CapsPay.Tc_Timecard_Gross tcg
                    JOIN #handling_fee_Keys hf
                        ON hf.Timecard_Header_Id = tcg.Timecard_Header_Id
                WHERE tcg.Is_Deleted = 0
                      AND tcg.Is_Taxable = 1
				
            ) tcg
                ON tcg.Timecard_Header_Id = hfk.Timecard_Header_Id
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
                   AND tcg.Work_Start_Date = hf.Work_Date
				   GROUP BY hf.Timecard_Header_Id,
               tcg.Work_State,
               tcg.Work_Start_Date,
               tcg.Location_Id,
               hfk.Tax_Type_Id,
			   tcg.Schedule_Occupation_Id,
               nonsym.Tax_Rate;

				   
				  DROP TABLE IF EXISTS #fee_rate
				  SELECT hf.Timecard_Header_Id,clfee.Fee_Type_Id,
						 COALESCE(bfee.Rate, pbfee.Rate, clfee.Rate) AS rate
				INTO #fee_rate
				FROM #HandlingFees hf
				    JOIN CapsPay.Pa_Batch pb
				        ON pb.Batch_Id = hf.Batch_Id
				           AND pb.Is_Deleted = 0
				    LEFT JOIN CapsPay.Pa_Batch_Fee bfee
				        ON bfee.Fee_Type_Id = hf.Fee_Type_Id
				           AND bfee.Batch_Id = pb.Batch_Id
				           AND bfee.Is_Deleted = 0
				    JOIN CapsPay.Cl_Project proj
				        ON proj.Project_Id = pb.Project_Id
				           AND proj.Is_Deleted = 0
				    LEFT JOIN CapsPay.Cl_Project_Batch_Fee pbfee
				        ON pbfee.Fee_Type_Id = hf.Fee_Type_Id
				           AND pbfee.Is_Deleted = 0
				           AND pbfee.Project_Id = proj.Project_Id
				    LEFT JOIN CapsPay.Cl_Client_Fee clfee
				        ON clfee.Fee_Type_Id = hf.Fee_Type_Id
				           AND clfee.Is_Deleted = 0
				           AND clfee.Client_Id = proj.Client_Id;

				UPDATE calcamt
				SET calcamt.handling_fee=  CONVERT(DECIMAL(18,6),CONVERT(DECIMAL(18,6),calcamt.gross)*(CONVERT(DECIMAL(18,6),fee.rate)/100))
				FROM #calculatedAmount calcamt 
				JOIN #fee_rate fee ON fee.Timecard_Header_Id = calcamt.Timecard_Header_Id 
				
				
				 UPDATE 	calcamt 
			   SET calcamt.amount= convert(DECIMAL(18,6),CONVERT(DECIMAL(18,6),calcamt.handling_fee)* (CONVERT(DECIMAL(18,6),calcamt.Tax_Rate) / 100))
			   FROM #calculatedAmount calcamt 
				
			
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
        SELECT DISTINCT hfk.Timecard_Header_Id AS Timecard_Header_Id,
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
               hfk.Tk1_Val_Fringe,
               hfk.Tk1_Val,
               hfk.Tk2_Val,
               hfk.Tk3_Val,
               hfk.Tk4_Val,
               hfk.Tk5_Val,
               hfk.Tk6_Val,
               hfk.Tk7_Val,
               hfk.Tk8_Val,
               hfk.Tk9_Val,
               hfk.Tk10_Val,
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
                   AND TCG.Work_State = hfk.Work_State
                   AND TCG.Tax_Type_Id = hfk.Tax_Type_Id
                   AND hfk.Work_Date = TCG.Work_Start_Date
				   AND TCG.Schedule_Occupation_Id = hfk.Schedule_Occupation_Id
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO


