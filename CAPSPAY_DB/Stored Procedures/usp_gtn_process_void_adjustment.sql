SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_process_void_adjustment](@P_Invoice_Group_Id BIGINT,
                                                        @P_User_Id          INT,
                                                        @P_Void_Type        VARCHAR(20),
                                                        @P_Net_Returned     BIT)
AS
  BEGIN    

      -- Get all invoice sheets
      SELECT     sheet.pay_sheet_id,
                 origSheet.pay_sheet_id AS orig_pay_sheet_id,
                 origSheet.net_amount,
			  tcha.Is_Force_Mtf_Refund,
			  tcha.Is_Force_Garnishments_Refund
      INTO       #zz_pay_sheets
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Tc_Timecard_Header origTch ON origTch.timecard_header_id = tch.timecard_header_adjusted_from_id
      INNER JOIN Capspay.Ps_Pay_Sheet origSheet ON origSheet.pay_sheet_id = origTch.pay_sheet_id
      WHERE      sheet.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcha.is_deleted = 0
                 AND origTch.is_deleted = 0
                 AND origSheet.is_deleted = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id;

	 -- Update netgetive amount
	 UPDATE CapsPay.Ps_Pay_Sheet
	 SET Net_Amount = -t1.Net_Amount
	 FROM CapsPay.Ps_Pay_Sheet sheet
	 INNER JOIN #zz_pay_sheets t1 ON t1.Pay_Sheet_Id = sheet.Pay_Sheet_Id
	 WHERE sheet.Is_Deleted = 0 AND sheet.Invoice_Group_Id = @P_Invoice_Group_Id;
  END 




