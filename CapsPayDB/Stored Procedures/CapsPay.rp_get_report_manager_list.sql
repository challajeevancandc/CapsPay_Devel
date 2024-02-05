SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_get_report_manager_list] (@P_Report_Inteval SMALLINT,-- 0-Today, 5-Last 5 Days, 30-Last month, 90-Last 3 months, 365-Last year,1-All time,
                                                         @P_Based_On       VARCHAR(15),
                                                         @P_Based_On_Id    BIGINT,
                                                         @P_Report_Types   VARCHAR(45),
                                                         @P_Program_Types  BIT,-- 1-Crystal, 0-Jasper, NULL-All,
                                                         @P_User_Id        INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SELECT    rp.report_audit_id AS reportAuditId,
                rp.report_name_id AS reportNameId,
                rp.file_ext AS fileType,
                rp.created_on AS createDatetime,
                rp.file_name AS fileName,
                rp.report_submit_type AS reportSubmitType,
                iif(rp.is_crystal = 1, 'Crystal', 'Jasper') AS program,
                rp.report_params AS params,
			 IIF(rp.Report_Complete_Datetime IS NULL,'Running','Completed') AS reportStatus
      FROM      Capspay.rp_submit_Report_audit rp WITH ( Nolock )
      LEFT JOIN Capspay.Pr_Invoice_Group invGrp WITH ( Nolock ) ON invGrp.invoice_group_id = rp.invoice_group_id
      LEFT JOIN Capspay.Pa_Batch paBch WITH ( Nolock ) ON paBch.batch_id = rp.batch_id
      WHERE     rp.security_user_id = @P_User_Id
                AND rp.is_user_viewable = 1
                AND rp.remove_datetime IS NULL
                AND (@P_Report_Inteval = 1
                      OR rp.created_on >= iif(@P_Report_Inteval = 5, DATEADD(Day, -5, CONVERT(DATE, GETDATE())), iif(@P_Report_Inteval = 15, DATEADD(Day, -15, CONVERT(DATE, GETDATE())),IIF(@P_Report_Inteval = 30, DATEADD(Month, -1, CONVERT(DATE, GETDATE())),
                                                                                                                                      iif(@P_Report_Inteval = 90, DATEADD(Quarter, -1,
                                                                                                                                                                  CONVERT(DATE, GETDATE()
                                                                                                                                                                  )), iif(
                                                                                                                                      @P_Report_Inteval = 365,
                                                                                                                                      DATEADD(Year, -1,
                                                                                                                                      CONVERT(DATE, GETDATE())), CONVERT(DATE, GETDATE())))))))
                AND (@P_Based_On_Id IS NULL
                      OR iif(@P_Based_On = 'Batch', rp.batch_id, iif(@P_Based_On = 'Invoice Group', rp.invoice_group_id, iif(@P_Based_On = 'Client', invGrp.client_id, @P_Based_On_Id))) =
                         @P_Based_On_Id)
                AND (@P_Report_Types IS NULL OR @P_Report_Types='ALL'
                      OR (@P_Report_Types='User Submitted' AND (rp.report_submit_type = 'UserSubmitted' OR rp.report_submit_type = 'User Submitted'))
					  OR (@P_Report_Types != 'User Submitted' AND rp.report_submit_type = @P_Report_Types)) 
                AND (@P_Program_Types IS NULL
                      OR rp.is_crystal = @P_Program_Types)
      ORDER     BY
        rp.created_on DESC
  END

GO
