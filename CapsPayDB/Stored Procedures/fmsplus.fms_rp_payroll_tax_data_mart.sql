SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [fmsplus].[fms_rp_payroll_tax_data_mart] (
 											       @P_Office_Id_From        INT = NULL,
                                                   @P_Client_Name_From      VARCHAR(100) = NULL,
                                                   @P_Client_Name_To        VARCHAR(100) = NULL,
                                                   @P_Proj_Name_From        VARCHAR(100) = NULL,
                                                   @P_Proj_Name_To          VARCHAR(100) = NULL,
                                                   @P_Invoice_Group_Id_From INT = NULL,
                                                   @P_Invoice_Group_Id_To   INT = NULL,
                                                   @P_Invoice_Number_From   BIGINT = NULL,
                                                   @P_Invoice_Number_To     BIGINT = NULL,
                                                   @P_Batch_Id_From         INT = NULL,
                                                   @P_Batch_Id_To           INT = NULL,
                                                   @P_Invoice_Date_From     DATE = NULL,
                                                   @P_Invoice_Date_To       DATE = NULL,
												   @P_Check_Date_From		DATE = NULL,
												   @P_Check_Date_To			DATE = NULL,
                                                   @P_Invoice_State         SMALLINT = NULL,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
                                                   @P_Order_By              VARCHAR(100) = NULL,
												   @P_Include_Header_Row    SMALLINT = NULL,
												   @P_Rpt_Format            VARCHAR(50) = NULL,
                                                   @P_Eor_Id                TINYINT = NULL,
                                                   @P_User_Id               INT = NULL
												   ) 
AS
   BEGIN
   SET NOCOUNT ON;
   SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
   EXEC [CapsPay].[rp_payroll_tax_data_mart] @P_Office_Id_From,
                                                   @P_Client_Name_From,
                                                   @P_Client_Name_To,
                                                   @P_Proj_Name_From,
                                                   @P_Proj_Name_To,
                                                   @P_Invoice_Group_Id_From,
                                                   @P_Invoice_Group_Id_To,
                                                   @P_Invoice_Number_From,
                                                   @P_Invoice_Number_To,
                                                   @P_Batch_Id_From,
                                                   @P_Batch_Id_To,
                                                   @P_Invoice_Date_From,
                                                   @P_Invoice_Date_To,
												   @P_Check_Date_From,
												   @P_Check_Date_To,
                                                   @P_Invoice_State,
                                                   @P_Order_By,
												   @P_Include_Header_Row,
												   @P_Rpt_Format,
                                                   @P_Eor_Id,
                                                   @P_User_Id;
  END
GO
