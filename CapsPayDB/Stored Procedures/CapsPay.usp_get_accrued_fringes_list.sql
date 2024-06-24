SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_accrued_fringes_list] (@P_Eor_Id               TINYINT,
                                                           @P_Show_All_Clients     BIT,
                                                           @P_Client_Id            INT,
                                                           @P_Fringe_Type_Id       SMALLINT,
                                                           @P_Show_Pending_Batches BIT,
                                                           @P_Filter               VARCHAR(250),
                                                           @P_Order_By             VARCHAR(100),
                                                           @P_Offset               INT,
                                                           @P_Pagelimit            INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      SELECT          cl.client_id AS clientId,
                      cl.client_name AS clientName,
                      proj.project_id AS projectId,
                      proj.proj_name AS projectName,
                      frt.fringe_type AS fringeType,
                      frl.pay_type_code AS payTypeCode,
                      NULL AS batchId,
                      SUM(tcf.fringe_amount) AS fringeAmount,
                      NULL AS totalCount,
                      '01-details' AS detailType
      INTO            #tmp_pre_results
      FROM            Capspay.Tc_Fringe tcf
	  INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
		   AND frl.Is_Deleted=0 AND frl.Is_Info_Only=0
      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                     AND tcd.is_deleted = 0
                                                     AND tcf.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tch.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tchf ON tchf.timecard_header_id = tcf.timecard_header_id
                                                         AND tchf.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tchf.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                              AND cl.is_deleted = 0
      INNER JOIN      Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
      INNER JOIN      Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
      LEFT OUTER JOIN (SELECT     pb.project_id,
                                  tcg.tc_fringe_payout_id
                       FROM       Capspay.Pa_Batch pb
                       INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                    AND tch.is_deleted = 0
                       INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                   AND tcg.is_deleted = 0
                       WHERE      pb.batch_type = 'Accr-Payout'
                                  AND tcg.tc_fringe_payout_id IS NOT NULL
                                  AND pb.is_deleted = 0) paid_out ON paid_out.project_id = proj.project_id
                                                                     AND tcf.tc_fringe_id = paid_out.tc_fringe_payout_id
      WHERE           cl.eor_id = @P_Eor_Id
                      AND paid_out.tc_fringe_payout_id IS NULL
                      AND pb.batch_status != 'Open'
                      AND (@P_Show_All_Clients = 1
                            OR cl.client_id = @P_Client_Id)
                      AND (@P_Fringe_Type_Id IS NULL
                            OR frt.fr_fringe_type_id = @P_Fringe_Type_Id)
                      AND frl.is_pay_to_employee = 0
                      AND frl.is_bill_to_client = 0
                      AND tcf.fringe_amount > 0
                      AND @P_Show_Pending_Batches = 0
      GROUP           BY
        cl.client_id,
        proj.project_id,
        frt.fringe_type,
        frl.pay_type_code,
        cl.client_name,
        proj.proj_name

      INSERT INTO #tmp_pre_results
      SELECT          cl.client_id AS clientId,
                      cl.client_name AS clientName,
                      proj.project_id AS projectId,
                      proj.proj_name AS projectName,
                      frt.fringe_type AS fringeType,
                      frl.pay_type_code AS payTypeCode,
                      NULL AS batchId,
                      SUM(tcf.fringe_amount) AS fringeAmount,
                      NULL AS totalCount,
                      '01-details' AS detailType
      FROM            Capspay.Tc_Fringe tcf
	  INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
		   AND frl.Is_Deleted=0 AND frl.Is_Info_Only=0
      INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                     AND tcd.is_deleted = 0
                                                     AND tcf.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tch.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tchf ON tchf.timecard_header_id = tcf.timecard_header_id
                                                         AND tchf.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tchf.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                              AND cl.is_deleted = 0
      INNER JOIN      Capspay.Fr_Fringe_Line frl ON tcf.fr_fringe_line_id = frl.fr_fringe_line_id
      INNER JOIN      Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
      LEFT OUTER JOIN (SELECT     pb.project_id,
                                  tcg.tc_fringe_payout_id
                       FROM       Capspay.Pa_Batch pb
                       INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                                    AND tch.is_deleted = 0
                       INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                                   AND tcg.is_deleted = 0
                       WHERE      pb.batch_type = 'Accr-Payout'
                                  AND tcg.tc_fringe_payout_id IS NOT NULL
                                  AND pb.is_deleted = 0) paid_out ON paid_out.project_id = proj.project_id
                                                                     AND tcf.tc_fringe_id = paid_out.tc_fringe_payout_id
      WHERE           cl.eor_id = @P_Eor_Id
                      AND paid_out.tc_fringe_payout_id IS NULL
                      AND pb.batch_status != 'Open'
                      AND (@P_Show_All_Clients = 1
                            OR cl.client_id = @P_Client_Id)
                      AND (@P_Fringe_Type_Id IS NULL
                            OR frt.fr_fringe_type_id = @P_Fringe_Type_Id)
                      AND frl.is_pay_to_employee = 0
                      AND frl.is_bill_to_client = 0
                      AND tcf.fringe_amount != 0
                      AND @P_Show_Pending_Batches = 1
      GROUP           BY
        cl.client_id,
        proj.project_id,
        frt.fringe_type,
        frl.pay_type_code,
        cl.client_name,
        proj.proj_name
      UNION
      SELECT     cl.client_id AS clientId,
                 cl.client_name AS clientName,
                 proj.project_id AS projectId,
                 proj.proj_name AS projectName,
                 frt.fringe_type AS fringeType,
                 frl.pay_type_code AS payTypeCode,
                 tch.batch_id AS batchId,
                 SUM(tcf.fringe_amount) AS fringeAmount,
                 NULL AS totalCount,
                 '01-details' AS detailType
      FROM       Capspay.Pa_Batch pb
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON tcf.tc_fringe_id = tcg.tc_fringe_payout_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                               --AND frl.is_deleted = 0 
											   AND frl.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                               AND frt.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      WHERE      cl.eor_id = @P_Eor_Id
                 AND pb.batch_type = 'Accr-Payout'
                 AND pb.batch_status = 'Open'
                 AND tcg.tc_fringe_payout_id IS NOT NULL
                 AND (@P_Show_All_Clients = 1
                       OR cl.client_id = @P_Client_Id)
                 AND (@P_Fringe_Type_Id IS NULL
                       OR frt.fr_fringe_type_id = @P_Fringe_Type_Id)
                 AND frl.is_pay_to_employee = 0
                 AND frl.is_bill_to_client = 0
                 AND tcf.fringe_amount <> 0
                 AND @P_Show_Pending_Batches = 1
      GROUP      BY
        cl.client_id,
        cl.client_name,
        proj.project_id,
        proj.proj_name,
        frt.fringe_type,
        frl.pay_type_code,
        tch.batch_id

      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tmp_pre_results;

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY;

      SET @Sql = 'Insert INTO #tmp_results SELECT * FROM   #tmp_pre_results WHERE 1 = 1'
                 + @P_Filter + ' ORDER BY '
                 + isnull(@P_Order_By, 'fringeType')
                 + ' Offset ' + CONVERT(VARCHAR, @P_Offset)
                 + ' Rows FETCH Next '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' Rows Only';

      EXECUTE sp_executesql
        @Sql;

      INSERT INTO #tmp_results
      SELECT 0 AS clientId,
             '' AS clientName,
             0 AS projectId,
             '' AS projectName,
             '' AS fringeType,
             '' AS payTypeCode,
             0 AS batchId,
             NULL AS fringeAmount,
             COUNT(*) AS totalCount,
             '02-Totals' AS detailType
      FROM   #tmp_pre_results;

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id;

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;
  END

GO
