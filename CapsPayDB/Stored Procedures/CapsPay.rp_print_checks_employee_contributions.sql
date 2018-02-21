SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_print_checks_employee_contributions] @P_Pay_Sheet_Id              BIGINT,
                                                                    @P_Return_Rows               INT,
                                                                    @P_Check_Page                BIGINT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
	  DECLARE @V_Return_Rows INT
	  DECLARE @V_Offset BIGINT
	  DECLARE @V_Check_Page INT

	  IF OBJECT_ID('tempdb..#tresult') IS NOT NULL
	  DROP TABLE #tresult 

		CREATE TABLE #tresult
		  (
			 paysheet_id BIGINT,
			 pay_type_code     VARCHAR(50),
			 cur_amount     DECIMAL(18, 2),
			 ytd_fringe_amount DECIMAL(18, 2)
		  ) 

      SET @V_Check_Page = (CASE
                             WHEN @P_Check_Page IS NULL
                                   THEN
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
	  SET @V_Offset = CASE
	  				  WHEN @V_Check_Page = 1 THEN
	  					0
	  				  WHEN @V_Check_Page = 2 THEN
	  					@V_Return_Rows
	  				  WHEN @V_Check_Page >= 3 THEN
	  					(@V_Check_Page + 1) * @V_Return_Rows
	  				END

  INSERT INTO #tresult
          ( paysheet_id,
		    pay_type_code,
            cur_amount,
            ytd_fringe_amount
          )                   
	SELECT     DISTINCT
	           cur_fringe.Pay_Sheet_Id,
			   cur_fringe.pay_type_code,
			   cur_fringe.fringe_amount AS cur_amount,
			   ytd_fringe.ytd_fringe_amount AS ytd_Fringe_Amount

	FROM       CapsPay.Ps_Pay_Sheet ps

	INNER JOIN (SELECT frline.pay_type_code,
					   SUM(fr.fringe_amount) AS fringe_amount,
					   pst.pay_sheet_id
				FROM   CapsPay.Ps_Pay_Sheet pst
				JOIN   CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = pst.pay_sheet_id
														 AND tch.eor_employee_id = pst.eor_employee_id
														 AND tch.is_deleted = 0
				JOIN   CapsPay.Tc_Fringe fr ON fr.timecard_header_id = tch.timecard_header_id
											   AND fr.is_deleted = 0
				JOIN   CapsPay.Fr_Fringe_Line frline ON frline.fr_fringe_line_id = fr.fr_fringe_line_id
														AND frline.is_deleted = 0
				WHERE  pst.pay_sheet_id = @P_Pay_Sheet_Id
					   AND fr.is_deleted = 0
					   AND frline.is_bill_to_client = 1
			   GROUP BY frline.Pay_Type_Code,pst.Pay_Sheet_Id) cur_fringe ON cur_fringe.pay_sheet_id = ps.pay_sheet_id
	LEFT JOIN (SELECT DISTINCT
                      frline.pay_type_code,
                      SUM(tcf.fringe_amount) AS ytd_fringe_amount,
                      ps.pay_sheet_id
               FROM   CapsPay.Ps_Pay_Sheet ps
               JOIN   CapsPay.Pr_Invoice_Group ps_ig ON ps_ig.invoice_group_id = ps.invoice_group_id
                                                        AND ps_ig.is_deleted = 0
               JOIN   CapsPay.Tc_Timecard_Header tch ON tch.eor_employee_id = ps.eor_employee_id
                                                        AND tch.is_deleted = 0
               JOIN   CapsPay.Ps_Pay_Sheet tch_ps ON tch_ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND tch_ps.is_deleted = 0
               JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = tch_ps.invoice_group_id
                                                     AND ig.is_deleted = 0
                                                     AND ig.client_id = ps_ig.client_id
               JOIN   CapsPay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                               AND tcf.is_deleted = 0
               JOIN   CapsPay.Fr_Fringe_Line frline ON frline.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                       AND frline.is_deleted = 0
               WHERE  ps.pay_sheet_id = @P_Pay_Sheet_Id
                     --AND tch_ps.pay_sheet_id != @P_Pay_Sheet_Id
                      AND ps.is_deleted = 0
                      AND tcf.is_deleted = 0
                      AND frline.is_bill_to_client = 1
                      AND ((ps.pay_sheet_id <> tch_ps.pay_sheet_id
                            AND ig.is_finalized = 1
                            AND Ig.finalized_date >= ig.finalized_date
                            AND YEAR(Ig.finalized_date) = YEAR(ig.finalized_date)
                            AND ps.pay_date >= tch_ps.pay_date)
                            OR (ps.pay_sheet_id = tch_ps.pay_sheet_id)
                               AND isnull(ps.pay_sheet_reprint_id, 0) <> isnull(tch_ps.pay_sheet_id, 0))
               GROUP  BY
                 frline.pay_type_code,
                 ps.pay_sheet_id 
               )ytd_fringe ON ytd_fringe.pay_sheet_id = ps.pay_sheet_id AND ytd_fringe.pay_type_code = cur_fringe.pay_type_code
	WHERE      ps.pay_sheet_id = @P_Pay_Sheet_Id
			   AND ps.is_deleted = 0

			   SELECT paysheet_id,
			          pay_type_code,
                      cur_amount,
                      ytd_fringe_amount
               FROM   #tresult
    	       ORDER BY Pay_Type_Code DESC
    		   OFFSET  @V_Offset ROWS FETCH
    		   NEXT @V_Return_Rows Rows Only

      IF OBJECT_ID('tempdb..#tresult') IS NOT NULL
        DROP TABLE #tresult
 
  END
GO
