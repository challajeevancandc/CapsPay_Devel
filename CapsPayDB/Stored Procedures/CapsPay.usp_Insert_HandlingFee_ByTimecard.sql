SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_Insert_HandlingFee_ByTimecard] @P_Invoice_Group_Id BIGINT
AS
BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_num_Of_Inv INT = 0

      SET @V_num_Of_Inv = (SELECT COUNT(*)
                           FROM   CapsPay.Pr_Invoice
                           WHERE  invoice_group_id = @P_Invoice_Group_Id
                                  AND is_deleted = 0)

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
           
            RETURN;

DROP TABLE IF EXISTS #handling_fee_Keys;

SELECT 
	   TAX.Timecard_Billing_Tax_Id,
       TAX.Timecard_Header_Id,
       TAX.Tax_Type_Id,
       TAX.Schedule_Occupation_Id,
       TAX.Work_Date,
       TAX.Work_State,
       TAX.Is_Flat,
       TAX.Amount_Billed_On,
       TAX.Taxable_Amount,
       TAX.Tax_Rate,
       TAX.Calc_By,
       TAX.Amount,
       TAX.Description,
       TAX.Country,
       TAX.State,
       TAX.Client_Prod_Job_Num_Id,
       TAX.Tk1_Val_Fringe,
       TAX.Tk1_Val,
       TAX.Tk2_Val,
       TAX.Tk3_Val,
       TAX.Tk4_Val,
       TAX.Tk5_Val,
       TAX.Tk6_Val,
       TAX.Tk7_Val,
       TAX.Tk8_Val,
       TAX.Tk9_Val,
       TAX.Tk10_Val,
       TAX.Tk_Work_State,
       TAX.Tax_Type,
       --TAX.Is_Deleted,
       --TAX.Update_Count,
       --TAX.Created_On,
       --TAX.Updated_On,
       TAX.Updated_By,
       TAX.Temp_Id,
       TAX.Is_Tax_Relief ,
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
		ON TAx.Tax_Type_Id = PTNS.Tax_Type_Id
		AND PTNS.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
      AND ps.Is_Deleted = 0
	  AND PTNS.Is_Active = 1
	  AND PTNS.Is_Calc_On_HF = 1
      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0


	/* Mark as Deleted 
	UPDATE TAX
	SET TAX.Is_deleted = 1 
	FROM CapsPay.Tc_Timecard_Billing_Tax TAX  	
	INNER JOIN #handling_fee_Keys keys 
		ON keys.Timecard_Billing_Tax_Id = TAX.Timecard_Billing_Tax_Id
	*/
		DROP TABLE IF EXISTS #HandlingFees
	SELECT  DISTINCT Tax.Timecard_Header_Id,Tax.Work_Date,(Tax.Amount_Billed_On) AS Amount_Billed_On,(Tax.Amount) AS Amount
	INTO #HandlingFees
	FROM CapsPay.Ps_Pay_Sheet ps
		JOIN CapsPay.Tc_Timecard_Header tch
			ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
			   AND tch.Is_Deleted = 0
		JOIN CapsPay.Tc_Timecard_Billing_Fee Tax
			ON Tax.Timecard_Header_Id = tch.Timecard_Header_Id
			   AND Tax.Is_Deleted = 0
			 JOIN CapsPay.Cf_Fee_Type cfty ON cfty.Fee_Type_Id = Tax.Fee_Type_Id
		 
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
			ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
			   AND tcha.Is_Deleted = 0
	WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
		  AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
		  AND (cfty.Description LIKE '%HANDLING FEE%'
			OR  cfty.Fee_Type LIKE 'HF%')
	--GROUP BY Tax.Timecard_Header_Id,Tax.Work_Date


	--DROP TABLE IF EXISTS #HandlingFees
	--SELECT  hf.Timecard_Header_Id,SUM(hf.Amount_Billed_On) AS Amount_Billed_On,SUM(hf.Amount) AS Amount
	--INTO #HandlingFees
	--FROM #HandlingFees_dist hf
	--GROUP BY hf.Timecard_Header_Id,hf.Work_Date

	--SELECT * FROM #HandlingFees

DROP TABLE IF EXISTS #GrossLocationid_dist;
SELECT DISTINCT tch.Timecard_Header_Id,
       tcg.Work_State,
       hf.Work_Date,
       tcg.Location_Id,
       pls.Tax_Type_Id,
       pls.Tax_Rate,
       (tcg.G_Gross) AS LocationTotalGross,
       (HF.Amount) AS HandlingFee
INTO #GrossLocationid_dist
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Non_Symmetry_Location PRTL
        ON PRTL.Location_Id = tcg.Location_Id
           AND PRTL.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Non_Symmetry pls
        ON pls.Tax_Non_Symmetry_Id = PRTL.Tax_Non_Symmetry_Id
           AND pls.Is_Deleted = 0
    JOIN #HandlingFees HF
        ON HF.Timecard_Header_Id = tcg.Timecard_Header_Id
    JOIN
    (
        SELECT DISTINCT
               ha.Timecard_Header_Id,
               ha.Tax_Non_Symmetry_Id
			   --ha.Work_Date
        FROM #handling_fee_Keys ha
    ) HFK
        ON HF.Timecard_Header_Id = HFK.Timecard_Header_Id
           AND HFK.Tax_Non_Symmetry_Id = pls.Tax_Non_Symmetry_Id
		   --AND tcg.Work_Start_Date=HFK.Work_Date
WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
      AND pls.Is_Calc_On_HF = 1

  
DROP TABLE IF EXISTS #GrossLocationid;
SELECT gl.Timecard_Header_Id,
       gl.Work_State,
       gl.Work_Date,
       gl.Location_Id,
       gl.Tax_Type_Id,
       gl.Tax_Rate,
       SUM(gl.LocationTotalGross) AS LocationTotalGross,
       SUM(gl.HandlingFee) AS HandlingFee
INTO #GrossLocationid
FROM #GrossLocationid_dist gl
GROUP BY gl.Timecard_Header_Id,
         gl.Work_State,
         gl.Location_Id,
         gl.Tax_Type_Id,
         gl.Tax_Rate,
         gl.Work_Date
								  



										  

	DROP TABLE IF EXISTS #TCGGRoss
	SELECT GL.Timecard_Header_Id ,SUM(GL.LocationTotalGross) AS TotalGross 
	INTO #TCGGRoss
	FROM #GrossLocationid GL
	GROUP BY GL.Timecard_Header_Id --, GL.Work_Date
	  


	DROP TABLE IF EXISTS #FinalGross
	SELECT 	DISTINCT GL.Timecard_Header_Id,
                    GL.Work_State,
                    --GL.Work_Date,
                    GL.Location_Id,
                    GL.Tax_Type_Id,
                    GL.Tax_Rate,
                    GL.LocationTotalGross,
                   -- GL.HandlingFee,
					TCG.TotalGross , 
		--CONVERT(DECIMAL(20, 6),GL.LocationTotalGross)/CONVERT(DECIMAL(20, 6) ,TCG.TotalGross ) AS Rate,
		--(CONVERT(DECIMAL(20, 6),GL.LocationTotalGross)/CONVERT(DECIMAL(20, 6) ,TCG.TotalGross )) * GL.HandlingFee AS Amount_billed_on,
		--(CONVERT(DECIMAL(20, 6),GL.LocationTotalGross)/CONVERT(DECIMAL(20, 6) ,TCG.TotalGross )) * GL.HandlingFee * (GL.Tax_Rate/100) AS Amount
			ROUND(CONVERT(DECIMAL(20, 6),GL.LocationTotalGross),2) * 0.02 AS Amount_billed_on, 
			ROUND(CONVERT(DECIMAL(20, 6),GL.LocationTotalGross) * 0.02 * (GL.Tax_Rate/100),2) AS Amount
	INTO #FinalGross
	FROM #GrossLocationid GL
	INNER JOIN #TCGGRoss TCG ON TCG.Timecard_Header_Id = GL.Timecard_Header_Id
								--AND TCG.Work_Date = GL.Work_Date


	/*
	OLD CODE

	SELECT * From #FinalGross

	SELECT hfk.*,tcg.*
	FROM #handling_fee_Keys hfk
	JOIN #FinalGross TCG ON TCG.Timecard_Header_Id = hfk.Timecard_Header_Id
							AND TCG.Work_State = hfk.Work_State
							AND tcg.Tax_Type_Id = hfk.Tax_Type_Id

	*/

	/* Calculate Handling Fees */

	--UPDATE hfk
	--SET hfk.Amount_Billed_On = CASE WHEN hfk.Amount_Billed_On <> CONVERT(DECIMAL(16, 2) ,Taxable_Amount * 0.02) -- 0.02 ph derive
	--								THEN CONVERT(DECIMAL(16, 2) ,Taxable_Amount * 0.02)
	--								ELSE hfk.Amount_Billed_On 
	--								END, 
	--				  Amount = CASE WHEN hfk.Amount <> CONVERT(DECIMAL(16, 2) ,Taxable_Amount * 0.02) * (PTNS1.Tax_Rate)/100 
	--								THEN CONVERT(DECIMAL(16, 2) ,Taxable_Amount * 0.02) * (PTNS1.Tax_Rate)/100 
	--								ELSE hfk.Amount 
	--								END

	--FROM #handling_fee_Keys hfk
	--JOIN CapsPay.Pr_Tax_Non_Symmetry PTNS1 ON PTNS1.Tax_Type_Id =hfk.Tax_Type_Id
	--	 AND PTNS1.Is_Deleted = 0
	--WHERE  PTNS1.Is_Active = 1
	--  AND PTNS1.Is_Calc_On_HF = 1
	--/*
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
	--*/
SELECT DISTINCT hfk.Timecard_Header_Id,
       hfk.Tax_Type_Id,
       hfk.Schedule_Occupation_Id,
       NULL AS  Work_Date,
       hfk.Work_State,
       hfk.Is_Flat,
       TCG.Amount_billed_on AS  Amount_Billed_On,
       TCG.TotalGross AS Taxable_Amount,
       TCG.Tax_Rate ,
       hfk.Calc_By,
       TCG.Amount  AS Amount,
       hfk.Description,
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
       0,
       0,
       GETDATE(),
       GETDATE(),
       hfk.Updated_By,
       hfk.Temp_Id,
	   hfk.Is_Tax_Relief
FROM #handling_fee_Keys hfk
	JOIN #FinalGross TCG ON TCG.Timecard_Header_Id = hfk.Timecard_Header_Id
							AND TCG.Work_State = hfk.Work_State
							AND tcg.Tax_Type_Id = hfk.Tax_Type_Id
							--AND hfk.Work_Date = TCG.Work_Date


	  	END TRY

    BEGIN CATCH
        THROW;
    END CATCH
END

GO