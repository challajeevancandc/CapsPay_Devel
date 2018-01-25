SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_client_batch_entry_audit] @P_Client_Id_From        VARCHAR(15),
                                                         @P_Client_Id_To          VARCHAR(15),
                                                         @P_Project_Id_From       VARCHAR(45),
                                                         @P_Project_Id_To         VARCHAR(45),
                                                         @P_Cpjn_From             VARCHAR(15),
                                                         @P_Cpjn_To               VARCHAR(15),
                                                         @P_Invoice_Group_Id_From BIGINT,
                                                         @P_Invoice_Group_Id_To   BIGINT,
                                                         @P_Invoice_Num_From      BIGINT,
                                                         @P_Invoice_Num_To        BIGINT,
                                                         @P_Batch_Id_From         BIGINT,
                                                         @P_Batch_Id_To           BIGINT,
                                                         @P_Ssn_From              VARCHAR(10),
                                                         @P_Ssn_To                VARCHAR(10),
                                                         @P_Invoice_Date_From     DATE,
                                                         @P_Invoice_Date_To       DATE,
                                                         @P_Aggregate_By          VARCHAR(50),
                                                         @P_Eor_Id                TINYINT,
                                                         @P_User_Id               INT,
                                                         @P_Report_Id             TINYINT,--1 - Batch Entry Audit, 2 - Features, 3 - BMP
                                                         @P_Is_Gtn_Process        BIT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  variables
      IF isnull(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Timecard'

      EXECUTE Capspay.rp_batch_entry_audit
        @P_Client_Id_From,
        @P_Client_Id_To,
        @P_Project_Id_From,
        @P_Project_Id_To,
        @P_Cpjn_From,
        @P_Cpjn_To,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Num_From,
        @P_Invoice_Num_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Ssn_From,
        @P_Ssn_To,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Aggregate_By,
        @P_Eor_Id,
        @P_User_Id,
        1,
        @P_Is_Gtn_Process
  END






GO
