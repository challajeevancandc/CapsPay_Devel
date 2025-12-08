SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_timecard_list]
    (
        @P_Batch_Id       BIGINT,
        @P_Last_Name      VARCHAR(45),
        @P_Show_Flagged   BIT,
        @P_Show_Errors    BIT,
        @P_Show_Notes     BIT,
        @P_Order_By       VARCHAR(100),
        @P_Is_Client_User BIT,
        @P_Pageoffset     SMALLINT,
        @P_Pagelimit      SMALLINT,
        @P_Filter_Param   VARCHAR(200)
    )
AS

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN

	/*
	--enable only for troubleshooting

	INSERT INTO CapsPay.API_Log
	    (
	        Method_Name,
	        Step,
	        Msg,
	        Created_On,
	        Created_By
	    )
	VALUES
	    (
	        'usp_get_timecard_list', -- Method_Name - varchar(1000)
	        'start', -- Step - varchar(1000)
	        CONCAT(CONVERT(VARCHAR(100),@P_Batch_Id)       ,'|',
        CONVERT(VARCHAR(100),@P_Last_Name),      '|',
        CONVERT(VARCHAR(100),@P_Show_Flagged) ,  '|',
        CONVERT(VARCHAR(100),@P_Show_Errors) ,   '|',
        CONVERT(VARCHAR(100),@P_Show_Notes) ,    '|',
        CONVERT(VARCHAR(100),@P_Order_By) ,      '|',
        CONVERT(VARCHAR(100),@P_Is_Client_User), '|',
        CONVERT(VARCHAR(100),@P_Pageoffset) ,    '|',
        CONVERT(VARCHAR(100),@P_Pagelimit),      '|',
        CONVERT(VARCHAR(100),@P_Filter_Param),   '|'),
	        GETDATE(), -- Created_On - datetime
	        10347  -- Created_By - varchar(50)
	    )

		*/
        DECLARE @Sql NVARCHAR(4000);
        DECLARE @payroll_source VARCHAR(100);
        DROP TABLE IF EXISTS #tmp_scale_rate_exists;
        DROP TABLE IF EXISTS #tmp_eff_scale_rate_msg;
        DROP TABLE IF EXISTS #tc_list;
        DROP TABLE IF EXISTS #tmp_results;
		DROP TABLE IF EXISTS #tmp_results_fnl

		SET @P_Pageoffset=ISNULL(@P_Pageoffset,0);
		SET @P_Pagelimit=ISNULL(@P_Pagelimit,200);
		SET @P_Filter_Param=ISNULL(@P_Filter_Param,'');
	BEGIN TRY
        SELECT
            @payroll_source = Payroll_Soruce_Id
        FROM
            CapsPay.Pa_Batch
        WHERE
            Batch_Id       = @P_Batch_Id
            AND Is_Deleted = 0;


		IF (@P_Is_Client_User = 1 OR @payroll_source is NULL)
		BEGIN
		SET @payroll_source = 1
		END 

 DECLARE @tc_count INT = (SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Header WHERE Batch_Id=@P_Batch_Id AND Is_Deleted=0)

        CREATE TABLE #tc_list
            (
                lastName                        VARCHAR(100)   NULL,
                firstName                       VARCHAR(100)   NULL,
                ssn                             VARCHAR(20)    NULL,
                startOfWeek                     DATE           NULL,
                occupationCode                  VARCHAR(100),
                jobTitle                        VARCHAR(500),
                totalGross                      DECIMAL(32, 6) NULL,
                estimatedGross                  DECIMAL(32, 6) NULL,
				PaidGross						DECIMAL(32,6)  NULL,
                timecardType                    VARCHAR(20)    NULL,
                previousTimecardType            VARCHAR(20)    NULL,
                batchId                         BIGINT,
                projectEmployeeId               INT            NULL,
                occupationId                    INT            NULL,
                timecardHeaderId                BIGINT,
                deleted                         INT,
                updateCount                     INT            NULL,
                updateUser                      INT            NULL,
                isFlagged                       INT            NULL,
                checkMemo                       VARCHAR(1000)  NULL,
                batchAdjustedFrom               INT            NULL,
                batchAdjustedTo                 INT            NULL,
                notes                           INT            NULL,
                eorEmployeeId                   INT            NULL,
                payFrequency                    VARCHAR(10)    NULL,
                workPeriod                      VARCHAR(100)   NULL,
                adjustmentType                  VARCHAR(20)    NULL,
                voidType                        VARCHAR(20)    NULL,
                unions                          VARCHAR(200)   NULL,
                offsetRecordCount               INT            NULL,
                batchType                       VARCHAR(20),
                isChecksPrinted                 INT            NULL,
                batchStatus                     VARCHAR(20)    NULL,
                invoiceGroupId                  BIGINT         NULL,
                isScaleRateExists               INT            NULL,
                effectiveScaleRateMessage       VARCHAR(1000)  NULL,
                detail_type                     VARCHAR(20),
                clientEmployeeId                INT            NULL,
                workLocation                    VARCHAR(50)    NULL,
                isDoNotReCalculateEmployerTaxes BIT            NULL,
                isDoNotReCalculateEmployeeTaxes BIT            NULL,
                isDoNotReCalculateWorkersComp   BIT            NULL,
                isDoNotReCalculateHandlingFees  BIT            NULL,
                isReduceFWT                     BIT            NULL,
                isReduceSWT                     BIT            NULL,
                isResidentAddress               BIT            NULL,
                isFederalStateW4s               BIT            NULL,
                isForceMTFRefund                BIT            NULL,
                isForceGarnRefund               BIT            NULL,
                adjustmentReason                VARCHAR(100)   NULL,
                isErrored                       INT            NULL,
                payrollSourceId                 TINYINT,
				isBatchDefault 					BIT            NULL,
				timecardStatus					VARCHAR(100)   NULL,
				corpName                        VARCHAR(50)   NULL,
				eorStatus                       VARCHAR (20)   NULL,
				timecardPayrollSource 			VARCHAR (150)   NULL,
				clientEmployeeAlternateID       INT            NULL
            );

        --scale rate check for schedule occupation based on effective date
        SELECT
                Timecard_Header_Id,
                MAX(scale_rate.Effective_Date) AS effective_date
        INTO
                #tmp_scale_rate_exists
        FROM
                CapsPay.Hg_Scale_Rate scale_rate
            INNER JOIN
                (
                    SELECT  DISTINCT
                            tch.Timecard_Header_Id,
                            occ.Schedule_Occupation_Id AS Schedule_occupation_id,
                            tch.Start_Of_Week
                    FROM
                            CapsPay.Tc_Timecard_Header tch
                        INNER JOIN
                            CapsPay.Em_Occupation      occ
                                ON occ.Occupation_Id   = tch.Occupation_Id
                                   AND  occ.Is_Deleted = 0
                    WHERE
                            tch.Batch_Id       = @P_Batch_Id
                            AND tch.Is_Deleted = 0
                            AND occ.Schedule_Occupation_Id IS NOT NULL
                )                     AS Sched_occ
                    ON Sched_occ.Schedule_occupation_id = scale_rate.Schedule_Occupation_Id
                       AND  scale_rate.Is_Deleted       = 0
        WHERE
                scale_rate.Effective_Date <= Start_Of_Week
        GROUP BY
                Sched_occ.Timecard_Header_Id;

        SELECT
                tch.Timecard_Header_Id,
                CONCAT(
                          'EFFECTIVE SCALE RATE NOT FOUND FOR CONTRACT - ', MAX(cont.Contract_Name), ', UNION - ',
                          MAX(un.Union_Id), ', CONTRACT TYPE - ', MAX(cont_type.Contract_Type), ', SCHEDULE - ',
                          MAX(sched.Schedule_Name), ', OCC - ', MAX(sched_occ.Occ_Code)
                      ) AS eff_scale_rate_msg
        INTO
                #tmp_eff_scale_rate_msg
        FROM
                CapsPay.Tc_Timecard_Header     tch
            INNER JOIN
                CapsPay.Hg_Contract            cont
                    ON cont.Contract_Id                 = tch.Contract_Id
                       AND  cont.Is_Deleted             = 0
            INNER JOIN
                CapsPay.Ax_Union_Local         un
                    ON un.Union_Local_Id                = tch.Union_Local_Id
                       AND  un.Is_Deleted               = 0
            INNER JOIN
                CapsPay.Hg_Contract_Type       cont_type
                    ON cont_type.Contract_Type_Id       = cont.Contract_Type_Id
                       AND  cont_type.Is_Deleted        = 0
            INNER JOIN
                CapsPay.Em_Occupation          occ
                    ON occ.Occupation_Id                = tch.Occupation_Id
                       AND  occ.Is_Deleted              = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation sched_occ
                    ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                       AND  sched_occ.Is_Deleted        = 0
            INNER JOIN
                CapsPay.Hg_Schedule            sched
                    ON sched.Schedule_Id                = sched_occ.Schedule_Id
                       AND  sched.Is_Deleted            = 0
        WHERE
                tch.Batch_Id = @P_Batch_Id
        GROUP BY
                tch.Timecard_Header_Id;

				DROP TABLE IF EXISTS  #Tc_occ_code

        SELECT  DISTINCT
                tch.Timecard_Header_Id,
                Sched_occ.Occ_Code AS occ_code
        INTO
                #Tc_occ_code
        FROM
                CapsPay.Tc_Timecard_Header     tch
            INNER JOIN
                CapsPay.Em_Occupation          Occ
                    ON Occ.Occupation_Id                = tch.Occupation_Id
                       AND  Occ.Is_Deleted              = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation Sched_occ
                    ON Sched_occ.Schedule_Occupation_Id = Occ.Schedule_Occupation_Id
                       AND  Sched_occ.Is_Deleted        = 0
        WHERE
                tch.Is_Deleted   = 0
                AND tch.Batch_Id = @P_Batch_Id;
               
				DROP TABLE IF EXISTS  #Tc_occ_desc

        SELECT  DISTINCT
                tch.Timecard_Header_Id,
                Sched_occ.Description AS occ_desc
        INTO
                #Tc_occ_desc
        FROM
                CapsPay.Tc_Timecard_Header     tch
            INNER JOIN
                CapsPay.Em_Occupation          Occ
                    ON Occ.Occupation_Id                = tch.Occupation_Id
                       AND  Occ.Is_Deleted              = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation Sched_occ
                    ON Sched_occ.Schedule_Occupation_Id = Occ.Schedule_Occupation_Id
                       AND  Sched_occ.Is_Deleted        = 0
        WHERE
                tch.Is_Deleted   = 0
                AND tch.Batch_Id = @P_Batch_Id;

        --WITH Tcd_union_id(timecard_header_id, union_local_id)
        --     AS (
		DROP TABLE IF EXISTS #Tcd_union_id

        SELECT  DISTINCT
                itch.Timecard_Header_Id,
                ISNULL(tcg.Union_Local_Id, itch.Union_Local_Id) AS union_local_id
        INTO
                #Tcd_union_id
        FROM
                CapsPay.Tc_Timecard_Header itch
            LEFT JOIN
                CapsPay.tc_timecard_gross  tcg
                    ON itch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND  tcg.Is_Deleted     = 0
        WHERE
                itch.Is_Deleted   = 0
                AND itch.Batch_Id = @P_Batch_Id;
        --Tc_unions(timecard_header_id, unions)
        --AS (

		DROP TABLE IF EXISTS  #Tc_unions
        SELECT  DISTINCT
                tcdu.Timecard_Header_Id,
                STUFF(
                    (
                        SELECT  DISTINCT
                                CONCAT(',', un.Union_Id)
                        FROM
                                #Tcd_union_id          itcdu
                            JOIN
                                CapsPay.Ax_Union_Local un
                                    ON itcdu.union_local_id = un.Union_Local_Id
                        WHERE
                                itcdu.Timecard_Header_Id = tcdu.Timecard_Header_Id
                        FOR XML PATH('')
                    ), 1, 1, ''
                     ) AS unions
        INTO
                #Tc_unions
        FROM
                #Tcd_union_id tcdu;

        --;WITH Tc_notes
        --    (timecard_header_id, nt_count)
        --AS (  
		DROP TABLE IF EXISTS #Tc_notes
		SELECT
                        Parent_Key AS Timecard_Header_Id,
                        COUNT(*)   AS notes

               INTO #Tc_notes
			   
			   FROM
                        CapsPay.Su_Text            txt
                   JOIN
                        CapsPay.Tc_Timecard_Header tch
                            ON tch.Timecard_Header_Id = txt.Parent_Key
                               AND  txt.Parent_Table  = 'TCH'
                               AND  tch.Batch_Id      = @P_Batch_Id
               WHERE
                        txt.Is_Deleted  = 0
                        AND txt.Comment IS NOT NULL
                        AND txt.Comment <> ''
               GROUP BY
                        txt.Parent_Key

		UNION ALL

		 SELECT
                        tch.Timecard_Header_Id AS Timecard_Header_Id,
                        COUNT(*)   AS notes
			   
			   FROM
                        CapsPay.Su_Text            txt
				   JOIN 
						CapsPay.Tc_Timecard_Day tcd
							ON tcd.Timecard_Day_Id = txt.Parent_Key
							AND  txt.Parent_Table  = 'TCD'
                   JOIN
                        CapsPay.Tc_Timecard_Header tch
                            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                               AND  tch.Batch_Id      = @P_Batch_Id
               WHERE
                        txt.Is_Deleted  = 0
                        AND txt.Comment IS NOT NULL
                        AND txt.Comment <> ''
               GROUP BY
                        tch.Timecard_Header_Id
						
        --      Tc_work_loc
        --    (timecard_header_id, work_loc)
        --AS (  
		DROP TABLE IF EXISTS #Tc_work_loc

		SELECT   DISTINCT
                        tch.Timecard_Header_Id,
                        loc.Loc_Code AS work_loc
                    INTO
						#Tc_work_loc
               FROM
                        CapsPay.Tc_Timecard_Header tch
                   JOIN
                        CapsPay.Su_Location        loc
                            ON loc.Location_Id     = tch.Location_Id
                               AND  loc.Is_Deleted = 0
               WHERE
                        tch.Is_Deleted   = 0
                        AND tch.Batch_Id = @P_Batch_Id
        --------------------------------------------------------------------------------------

        INSERT INTO #tc_list
                    SELECT  DISTINCT
                            cl_emp.Last_Name                                                                           AS lastName,
                            cl_emp.First_Name                                                                          AS firstName,
                            cl_emp.Ssn                                                                                 AS ssn,
                            ISNULL(tch.Start_Of_Week, pb.Work_Start_Date)                                              AS startOfWeek,
                            ISNULL(Tc_occ_code.occ_code, '***')                                                        AS occupationCode,
                            ISNULL(Tc_occ_desc.occ_desc, '***')                                                        AS jobTitle,
                            ISNULL(tch.Total_Gross, 0) + ISNULL(tch.Total_Expenses, 0) + ISNULL(tch.Total_Otherpay, 0) AS totalGross,
                            ISNULL(tch.Estimated_Gross, 0)                                                             AS estimatedGross,
							ISNULL(tch.Paid_Gross,0)																   AS PaidGross,
                            ISNULL(tc_type.Timecard_Type, '')                                                          AS timecardType,
                            ISNULL(prev_tc_type.Timecard_Type, '')                                                     AS previousTimecardType,
                            tch.Batch_Id                                                                               AS batchId,
                            tch.Project_Employee_Id                                                                    AS projectEmployeeId,
                            tch.Occupation_Id                                                                          AS occupationId,
                            tch.Timecard_Header_Id                                                                     AS timecardHeaderId,
                            tch.Is_Deleted                                                                             AS deleted,
                            tch.Update_Count                                                                           AS updateCount,
                            tch.Updated_By                                                                             AS updateUser,
                            tch.Is_Flagged                                                                             AS isFlagged,
                            tch.Check_Memo                                                                             AS checkMemo,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch_adj_from.Batch_Id, ''))                        AS batchAdjustedFrom,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch_adj_to.Batch_Id, ''))                          AS batchAdjustedTo,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tc_n.notes, 0))                                 AS notes,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch.Eor_Employee_Id, ''))                          AS eorEmployeeId,
                            IIF(@P_Is_Client_User = 1,
                                NULL,
                                COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency), emp.Pay_Frequency, ''
                                        ))                                                                             AS payFrequency,
                            IIF(@P_Is_Client_User = 1,
                                NULL,
                                CASE
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'W'
                                        THEN
                                        ISNULL(tch.Work_Period_W, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'BW'
                                        THEN
                                        ISNULL(tch.Work_Period_Bw, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'M'
                                        THEN
                                        ISNULL(tch.Work_Period_M, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'SM'
                                        THEN
                                        ISNULL(tch.Work_Period_Sm, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'D'
                                        THEN
                                        ISNULL(tch.Work_Period_D, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'Q'
                                        THEN
                                        ISNULL(tch.Work_Period_Q, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'A'
                                        THEN
                                        ISNULL(tch.Work_Period_A, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'SA'
                                        THEN
                                        ISNULL(tch.Work_Period_Sa, 0)
                                    ELSE
                                        0
                                END)                                                                                   AS workPeriod,
                            IIF(@P_Is_Client_User = 1, NULL, tch_adj.Adjustment_Type)                                  AS adjustmentType,
                            IIF(@P_Is_Client_User = 1, NULL, tch_adj.Void_Type)                                        AS voidType,
                            tc_u.unions                                                                                AS unions,
                            NULL                                                                                       AS offsetRecordCount,
                            pb.Batch_Type                                                                              AS batchType,
                            ig.Is_Checks_Printed                                                                       AS isChecksPrinted,
                            CASE
                                WHEN @P_Is_Client_User = 1
                                     AND pb.Is_Rxd_From_Client = 1
                                     AND pb.Batch_Status = 'Open'
                                    THEN
                                    'Submitted'
                                WHEN ig.Is_Finalized IS NULL
                                    THEN
                                    pb.Batch_Status
                                WHEN ig.Is_Finalized = 0
                                    THEN
                                    'Pre-Invoiced'
                                WHEN ig.Is_Sent_To_Accounting = 1
                                    THEN
                                    'Sent to GL'
                                WHEN ig.Is_Check_Numbers_Assigned = 1
                                    THEN
                                    'Invoiced-cp'
                                WHEN ig.Is_Finalized = 1
                                    THEN
                                    'Invoiced'
                                ELSE
                                    ig.Status
                            END                                                                                        AS batchStatus,
                            ig.Invoice_Group_Id                                                                        AS invoiceGroupId,
                            IIF(
                                ISNULL(pb.Batch_Status, '') NOT IN (
                                                                       'Open', 'InReview', 'Submitted'
                                                                   ),
                                1,
                                IIF(#tmp_scale_rate_exists.Timecard_Header_Id IS NULL, 0, 1))                          AS isScaleRateExists,
                            IIF(
                                ISNULL(pb.Batch_Status, '') NOT IN (
                                                                       'Open', 'InReview', 'Submitted'
                                                                   ),
                                NULL,
                                #tmp_eff_scale_rate_msg.eff_scale_rate_msg)                                            AS effectiveScaleRateMessage,
                            '01-details'                                                                               AS detail_type,
                            cl_emp.Employee_Id                                                                         AS clientEmployeeId,
                            Tc_work_loc.work_loc                                                                       AS workLocation,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employer_Taxes, 0)                                    AS isDoNotReCalculateEmployerTaxes,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employee_Taxes, 0)                                    AS isDoNotReCalculateEmployeeTaxes,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Workers_Comp, 0)                                      AS isDoNotReCalculateWorkersComp,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Handling_Fees, 0)                                     AS isDoNotReCalculateHandlingFees,
                            ISNULL(tch.Is_Reduce_Fwt_To_Avoid_Recoup, 0)                                               AS isReduceFWT,
                            ISNULL(tch.Is_Reduce_Swt_To_Avoid_Recoup, 0)                                               AS isReduceSWT,
                            ISNULL(tch_adj.Is_Adjust_Orig_Geocode, 0)                                                  AS isResidentAddress,
                            ISNULL(tch_adj.Is_Adjust_Orig_Fed_State_W4, 0)                                             AS isFederalStateW4s,
                            ISNULL(tch_adj.Is_Force_Mtf_Refund, 0)                                                     AS isForceMTFRefund,
                            ISNULL(tch_adj.Is_Force_Garnishments_Refund, 0)                                            AS isForceGarnRefund,
                            ISNULL(tch_adj.Adjustment_Reason, '')                                                      AS adjustmentReason,
                            ISNULL(tch.Is_Calc_Error, 0)                                                               AS isErrored,
                            ISNULL(pb.Payroll_Soruce_Id, 0)                                                            AS payrollSourceId,
							tch.Is_Batch_Default 														   			   AS isBatchDefault,
							IIF(ISNULL(tch.status,0)=0,'',IIF(tch.Status=1,'QUEUE',
							IIF(tch.Status=2,'RUNNING', IIF(tch.Status=3,'PROCESSED',
							IIF(tch.Status=4,'ERRORED',''))))) AS status,
							ISNULL(eorcorp.corp_name,'') AS corpName,
							 CASE
                                WHEN emp.[Status] = 'A'
                                    THEN
                                    'Active'
                                WHEN emp.[Status] = 'N'
                                    THEN
                                    'Do not use'
                                WHEN emp.[Status] = 'I'
                                    THEN
                                    'Inactive'
                                WHEN emp.[Status]='T'
                                    THEN
                                    'Terminated'
                                WHEN  emp.[Status]='D'
                                    THEN
                                    'Draft'
                                WHEN emp.[Status]='P'
                                    THEN
                                    'Pending'
							    WHEN emp.[Status]='E'
                                    THEN
                                    'Deceased'
							    WHEN emp.[Status]='X'
                                    THEN
                                    'SSN Invalid'
								WHEN emp.[Status]='M'
                                    THEN
                                    'SSN Mismatch'
                                ELSE
                                    ''
                            END    ,
							tch.Payroll_Source AS timecardPayrollSource,
							ISNULL(cl_emp.Client_Employee_Alternate_Id, eo_emp_cl.Client_Employee_Alternate_Id) AS   clientEmployeeAlternateID
                    FROM
                            CapsPay.Tc_Timecard_Header            tch
                       INNER JOIN
                            CapsPay.Em_Project_Employee           proj_emp
                                ON proj_emp.Project_Employee_Id                = tch.Project_Employee_Id
                                   AND  proj_emp.Is_Deleted                    = 0
                        INNER JOIN
                            CapsPay.Em_Employee                   cl_emp
                                ON cl_emp.Employee_Id                          = proj_emp.Employee_Id
                                   AND  cl_emp.Is_Deleted                      = 0
                        INNER JOIN
                            CapsPay.Pa_Batch                      pb
                                ON pb.Batch_Id                                 = tch.Batch_Id
                                   AND  pb.Is_Deleted                          = 0
                        INNER JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id                               = proj.Project_Id
                                   AND  proj.Is_Deleted                        = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header            tch_adj_from
                                ON tch_adj_from.Timecard_Header_Id             = tch.Timecard_Header_Adjusted_From_Id
                                   AND  tch_adj_from.Is_Deleted                = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header            tch_adj_to
                                ON tch_adj_to.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                   AND  tch_adj_to.Is_Deleted                  = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tch_adj
                                ON tch_adj.Timecard_Header_Id                  = tch.Timecard_Header_Id
                                   AND  tch_adj.Is_Deleted                     = 0
                        LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee               emp
                                ON emp.Eor_Employee_Id                         = cl_emp.Eor_Employee_Id
                                   AND  emp.Is_Deleted                         = 0
                      LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Loan_Out_Corp               eorcorp
                                ON eorcorp.Eor_Loan_Out_Corp_Id                         = emp.Eor_Loan_Out_Corp_Id
                                   AND  eorcorp.Is_Deleted                         = 0
                      LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                                ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
								AND eo_emp_cl.client_id                   = cl_emp.client_id
                                   AND  eo_emp_cl.Is_Deleted                     = 0

                        LEFT OUTER JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON inv.Invoice_Id                              = pb.Invoice_Id
                                   AND  inv.Is_Deleted                         = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Type              prev_tc_type
                                ON prev_tc_type.Timecard_Type_Id               = tch.Prev_Timecard_Type_Id
                                   AND  prev_tc_type.Is_Deleted                = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Type              tc_type
                                ON tc_type.Timecard_Type_Id                    = tch.Timecard_Type_Id
                                   AND  tc_type.Is_Deleted                     = 0
                        LEFT OUTER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON ig.Invoice_Group_Id                         = inv.Invoice_Group_Id
                                   AND  ig.Is_Deleted                          = 0
                        LEFT OUTER JOIN
                            #Tc_notes                              tc_n
                                ON tc_n.timecard_header_id                     = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_unions                            tc_u
                                ON tc_u.Timecard_Header_Id                     = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_occ_code                          Tc_occ_code
                                ON Tc_occ_code.Timecard_Header_Id              = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_occ_desc                          Tc_occ_desc
                                ON Tc_occ_desc.Timecard_Header_Id              = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #tmp_scale_rate_exists
                                ON #tmp_scale_rate_exists.Timecard_Header_Id   = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #tmp_eff_scale_rate_msg
                                ON #tmp_eff_scale_rate_msg.Timecard_Header_Id  = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_work_loc AS Tc_work_loc
                                ON Tc_work_loc.timecard_header_id              = tch.Timecard_Header_Id
                    WHERE
                            tch.Batch_Id                                  = @P_Batch_Id
                            AND
                                (
                                    @P_Last_Name IS NULL
                                    OR  cl_emp.Last_Name LIKE '%' + @P_Last_Name + '%'
                                )
                            AND tch.Is_Deleted                            = 0
                            AND
                                (
                                    @P_Show_Notes IS NULL
                                    OR
                                        (
                                            @P_Show_Notes                 = 1
                                            AND tc_n.notes            >= 1
                                        )
                                )
                            AND
                                (
                                    @P_Show_Errors IS NULL
                                    OR  tch.Is_Calc_Error                 = @P_Show_Errors
                                )
                            AND
                                (
                                    @P_Show_Flagged IS NULL
                                    OR  tch.Is_Flagged                    = @P_Show_Flagged
                                )
                            AND
                                (
                                    @P_Is_Client_User                     = 0
                                    OR  @P_Is_Client_User IS NULL
                                    OR  pb.Is_Internal_Use                <> @P_Is_Client_User
                                )
                            AND
                                (
                                    @P_Is_Client_User                     = 0
                                    OR
                                        (
                                            @P_Is_Client_User             = 1
                                            AND (tc_type.Timecard_Type_Id != 5)
                                        )
                                )
                            AND IIF(@payroll_source = 10 AND ISNULL(tch.Is_Calc_Error, 0) = 0,
                                1,
                                IIF(@payroll_source != 10, 1, 0))         = 1;



        INSERT INTO #tc_list
                    SELECT  DISTINCT
                            ISNULL(cl_emp.Last_Name, '')                                                               AS lastName,
                            ISNULL(cl_emp.First_Name, '')                                                              AS firstName,
                            ISNULL(cl_emp.Ssn, '')                                                                     AS ssn,
                            ISNULL(tch.Start_Of_Week, pb.Work_Start_Date)                                              AS startOfWeek,
                            ISNULL(Tc_occ_code.occ_code, '***')                                                        AS occupationCode,
                            ISNULL(Tc_occ_desc.occ_desc, '***')                                                        AS jobTitle,
                            ISNULL(tch.Total_Gross, 0) + ISNULL(tch.Total_Expenses, 0) + ISNULL(tch.Total_Otherpay, 0) AS totalGross,
                            ISNULL(tch.Estimated_Gross, 0)                                                             AS estimatedGross,
							ISNULL(tch.Paid_Gross,0)																   AS PaidGross,
                            ISNULL(tc_type.Timecard_Type, '')                                                          AS timecardType,
                            ISNULL(prev_tc_type.Timecard_Type, '')                                                     AS previousTimecardType,
                            tch.Batch_Id                                                                               AS batchId,
                            ISNULL(tch.Project_Employee_Id, 0)                                                         AS projectEmployeeId,
                            ISNULL(tch.Occupation_Id, 0)                                                               AS occupationId,
                            tch.Timecard_Header_Id                                                                     AS timecardHeaderId,
                            tch.Is_Deleted                                                                             AS deleted,
                            tch.Update_Count                                                                           AS updateCount,
                            tch.Updated_By                                                                             AS updateUser,
                            tch.Is_Flagged                                                                             AS isFlagged,
                            ISNULL(tch.Check_Memo, '')                                                                 AS checkMemo,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch_adj_from.Batch_Id, ''))                        AS batchAdjustedFrom,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch_adj_to.Batch_Id, ''))                          AS batchAdjustedTo,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tc_n.notes, 0))                                          AS notes,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch.Eor_Employee_Id, ''))                          AS eorEmployeeId,
                            IIF(@P_Is_Client_User = 1,
                                NULL,
                                COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency), emp.Pay_Frequency, ''
                                        ))                                                                             AS payFrequency,
                            IIF(@P_Is_Client_User = 1,
                                NULL,
                                CASE
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'W'
                                        THEN
                                        ISNULL(tch.Work_Period_W, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'BW'
                                        THEN
                                        ISNULL(tch.Work_Period_Bw, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'M'
                                        THEN
                                        ISNULL(tch.Work_Period_M, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'SM'
                                        THEN
                                        ISNULL(tch.Work_Period_Sm, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'D'
                                        THEN
                                        ISNULL(tch.Work_Period_D, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'Q'
                                        THEN
                                        ISNULL(tch.Work_Period_Q, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'A'
                                        THEN
                                        ISNULL(tch.Work_Period_A, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'SA'
                                        THEN
                                        ISNULL(tch.Work_Period_Sa, 0)
                                    ELSE
                                        0
                                END)                                                                                   AS workPeriod,
                            IIF(@P_Is_Client_User = 1,
                            NULL,
                            IIF(tch_adj.Adjustment_Type IS NULL, '', tch_adj.Adjustment_Type))                         AS adjustmentType,
                            IIF(@P_Is_Client_User = 1, NULL, IIF(tch_adj.Void_Type IS NULL, '', tch_adj.Void_Type))    AS voidType,
                            tc_u.unions                                                                                AS unions,
                            0                                                                                          AS offsetRecordCount,
                            pb.Batch_Type                                                                              AS batchType,
                            0                                                                                          AS isChecksPrinted,
                            CASE
                                WHEN @P_Is_Client_User = 1
                                     AND pb.Is_Rxd_From_Client = 1
                                     AND pb.Batch_Status = 'Open'
                                    THEN
                                    'Submitted'
                                WHEN ig.Is_Finalized IS NULL
                                    THEN
                                    pb.Batch_Status
                                WHEN ig.Is_Finalized = 0
                                    THEN
                                    'Pre-Invoiced'
                                WHEN ig.Is_Sent_To_Accounting = 1
                                    THEN
                                    'Sent to GL'
                                WHEN ig.Is_Check_Numbers_Assigned = 1
                                    THEN
                                    'Invoiced-cp'
                                WHEN ig.Is_Finalized = 1
                                    THEN
                                    'Invoiced'
                                ELSE
                                    ig.Status
                            END                                                                                        AS batchStatus,
                            0                                                                                          AS invoiceGroupId,
                            IIF(
                                ISNULL(pb.Batch_Status, '') NOT IN (
                                                                       'Open', 'InReview', 'Submitted'
                                                                   ),
                                1,
                                IIF(#tmp_scale_rate_exists.Timecard_Header_Id IS NULL, 0, 1))                          AS isScaleRateExists,
                            IIF(
                                ISNULL(pb.Batch_Status, '') NOT IN (
                                                                       'Open', 'InReview', 'Submitted'
                                                                   ),
                                NULL,
                                IIF(#tmp_eff_scale_rate_msg.eff_scale_rate_msg IS NULL,
                                '',
                                #tmp_eff_scale_rate_msg.eff_scale_rate_msg))                                           AS effectiveScaleRateMessage,
                            '01-details'                                                                               AS detail_type,
                            ISNULL(cl_emp.Employee_Id, 0)                                                              AS clientEmployeeId,
                            ''                                                                                         AS workLocation,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employer_Taxes, 0)                                    AS isDoNotReCalculateEmployerTaxes,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employee_Taxes, 0)                                    AS isDoNotReCalculateEmployeeTaxes,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Workers_Comp, 0)                                      AS isDoNotReCalculateWorkersComp,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Handling_Fees, 0)                                     AS isDoNotReCalculateHandlingFees,
                            ISNULL(tch.Is_Reduce_Fwt_To_Avoid_Recoup, 0)                                               AS isReduceFWT,
                            ISNULL(tch.Is_Reduce_Swt_To_Avoid_Recoup, 0)                                               AS isReduceSWT,
                            ISNULL(tch_adj.Is_Adjust_Orig_Geocode, 0)                                                  AS isResidentAddress,
                            ISNULL(tch_adj.Is_Adjust_Orig_Fed_State_W4, 0)                                             AS isFederalStateW4s,
                            ISNULL(tch_adj.Is_Force_Mtf_Refund, 0)                                                     AS isForceMTFRefund,
                            ISNULL(tch_adj.Is_Force_Garnishments_Refund, 0)                                            AS isForceGarnRefund,
                            ISNULL(tch_adj.Adjustment_Reason, '')                                                      AS adjustmentReason,
                            ISNULL(tch.Is_Calc_Error, 0)                                                               AS isErrored,
                            ISNULL(pb.Payroll_Soruce_Id, 0)                                                            AS payrollSourceId,
							tch.Is_Batch_Default 														               AS isBatchDefault,
							IIF(ISNULL(tch.status,0)=0,'',IIF(tch.Status=1,'QUEUE',
							IIF(tch.Status=2,'Running', IIF(tch.Status=3,'Processed',
							IIF(tch.Status=4,'Errored',''))))) AS status,
							ISNULL(eorcorp.corp_name,'') AS corpName,
							CASE
                                WHEN emp.[Status] = 'A'
                                    THEN
                                    'Active'
                                WHEN emp.[Status] = 'N'
                                    THEN
                                    'Do not use'
                                WHEN emp.[Status] = 'I'
                                    THEN
                                    'Inactive'
                                WHEN emp.[Status]='T'
                                    THEN
                                    'Terminated'
                                WHEN  emp.[Status]='D'
                                    THEN
                                    'Draft'
                                WHEN emp.[Status]='P'
                                    THEN
                                    'Pending'
							    WHEN emp.[Status]='E'
                                    THEN
                                    'Deceased'
							    WHEN emp.[Status]='X'
                                    THEN
                                    'SSN Invalid'
								WHEN emp.[Status]='M'
                                    THEN
                                    'SSN Mismatch'
                                ELSE
                                    ''
                            END  ,
							tch.Payroll_Source AS timecardPayrollSource,
							ISNULL(cl_emp.Client_Employee_Alternate_Id, eo_emp_cl.Client_Employee_Alternate_Id)                        AS   clientEmployeeAlternateID
                    FROM
                            CapsPay.Tc_Timecard_Header            tch
                      LEFT JOIN
                            CapsPay.Em_Project_Employee           proj_emp
                                ON proj_emp.Project_Employee_Id                = tch.Project_Employee_Id
                                   AND  proj_emp.Is_Deleted                    = 0
                       LEFT JOIN
                            CapsPay.Em_Employee                   cl_emp
                                ON cl_emp.Employee_Id                          = proj_emp.Employee_Id
                                   AND  cl_emp.Is_Deleted                      = 0
                        INNER JOIN
                            CapsPay.Pa_Batch                      pb
                                ON pb.Batch_Id                                 = tch.Batch_Id
                                   AND  pb.Is_Deleted                          = 0
                        INNER JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id                               = proj.Project_Id
                                   AND  proj.Is_Deleted                        = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header            tch_adj_from
                                ON tch_adj_from.Timecard_Header_Id             = tch.Timecard_Header_Adjusted_From_Id
                                   AND  tch_adj_from.Is_Deleted                = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header            tch_adj_to
                                ON tch_adj_to.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                   AND  tch_adj_to.Is_Deleted                  = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tch_adj
                                ON tch_adj.Timecard_Header_Id                  = tch.Timecard_Header_Id
                                   AND  tch_adj.Is_Deleted                     = 0
                        LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee               emp
                                ON emp.Eor_Employee_Id                         = cl_emp.Eor_Employee_Id
                                   AND  emp.Is_Deleted                         = 0
                                 --  AND  emp.[Status]                           = 'A'
						LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee_Client      eo_emp_cl
                                ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
								AND eo_emp_cl.client_id                   = cl_emp.client_id
                                   AND  eo_emp_cl.Is_Deleted                     = 0

                        LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Loan_Out_Corp               eorcorp
                                ON eorcorp.Eor_Loan_Out_Corp_Id                         = emp.Eor_Loan_Out_Corp_Id
                                   AND  eorcorp.Is_Deleted                         = 0
                                  

                        LEFT OUTER JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON inv.Invoice_Id                              = pb.Invoice_Id
                                   AND  inv.Is_Deleted                         = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Type              prev_tc_type
                                ON prev_tc_type.Timecard_Type_Id               = tch.Prev_Timecard_Type_Id
                                   AND  prev_tc_type.Is_Deleted                = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Type              tc_type
                                ON tc_type.Timecard_Type_Id                    = tch.Timecard_Type_Id
                                   AND  tc_type.Is_Deleted                     = 0
                        LEFT OUTER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON ig.Invoice_Group_Id                         = inv.Invoice_Group_Id
                                   AND  ig.Is_Deleted                          = 0
                        LEFT OUTER JOIN #Tc_notes tc_n ON tc_n.timecard_header_id = tch.timecard_header_id
                        LEFT OUTER JOIN
                            #Tc_unions                            tc_u
                                ON tc_u.Timecard_Header_Id                     = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_occ_code                          Tc_occ_code
                                ON Tc_occ_code.Timecard_Header_Id              = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_occ_desc                          Tc_occ_desc
                                ON Tc_occ_desc.Timecard_Header_Id              = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #tmp_scale_rate_exists
                                ON #tmp_scale_rate_exists.Timecard_Header_Id   = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #tmp_eff_scale_rate_msg
                                ON #tmp_eff_scale_rate_msg.Timecard_Header_Id  = tch.Timecard_Header_Id
                    LEFT OUTER JOIN #Tc_work_loc AS Tc_work_loc ON Tc_work_loc.timecard_header_id = tch.Timecard_Header_Id
                    WHERE
                            tch.Batch_Id                                  = @P_Batch_Id
                            AND @payroll_source                           = 10
                            AND ISNULL(tch.Is_Calc_Error, 0)              = 1
                            AND
                                (
                                    @P_Last_Name IS NULL
                                    OR  @P_Last_Name                      = '%'
                                    OR  cl_emp.Last_Name LIKE '%' + @P_Last_Name + '%'
                                )
                            AND tch.Is_Deleted                            = 0
                            --AND (@P_Show_Notes IS NULL
                            --      OR (@P_Show_Notes = 1
                            --          AND tc_n.nt_count >= 1))
                            AND
                                (
                                    @P_Show_Errors IS NULL
                                    OR  tch.Is_Calc_Error                 = @P_Show_Errors
                                )
                            AND
                                (
                                    @P_Show_Flagged IS NULL
                                    OR  tch.Is_Flagged                    = @P_Show_Flagged
                                )
                            AND
                                (
                                    @P_Is_Client_User                     = 0
                                    OR  @P_Is_Client_User IS NULL
                                    OR  pb.Is_Internal_Use                <> @P_Is_Client_User
                                )
                            AND
                                (
                                    @P_Is_Client_User                     = 0
                                    OR
                                        (
                                            @P_Is_Client_User             = 1
                                            AND (tc_type.Timecard_Type_Id != 5)
                                        )
                                );

DECLARE @tclistcont INT=(SELECT COUNT(*) FROM #tc_list)
IF (@tc_count<> @tclistcont)
begin

INSERT INTO #tc_list
                    SELECT  distinct
                            ISNULL(cl_emp.Last_Name,tch.Last_Name)                                                     AS lastName,
                            ISNULL(cl_emp.First_Name,tch.First_Name)                                                   AS firstName,
                            ISNULL(cl_emp.Ssn,tch.Ssn)                                                                 AS ssn,
                            ISNULL(tch.Start_Of_Week, pb.Work_Start_Date)                                              AS startOfWeek,
                            ISNULL(Tc_occ_code.occ_code, '***')                                                        AS occupationCode,
                            ISNULL(Tc_occ_desc.occ_desc, '***')                                                        AS jobTitle,
                            ISNULL(tch.Total_Gross, 0) + ISNULL(tch.Total_Expenses, 0) + ISNULL(tch.Total_Otherpay, 0) AS totalGross,
                            ISNULL(tch.Estimated_Gross, 0)                                                             AS estimatedGross,
							ISNULL(tch.Paid_Gross,0)																   AS PaidGross,
                            ISNULL(tc_type.Timecard_Type, '')                                                          AS timecardType,
                            ISNULL(prev_tc_type.Timecard_Type, '')                                                     AS previousTimecardType,
                            tch.Batch_Id                                                                               AS batchId,
                            tch.Project_Employee_Id                                                                    AS projectEmployeeId,
                            tch.Occupation_Id                                                                          AS occupationId,
                            tch.Timecard_Header_Id                                                                     AS timecardHeaderId,
                            tch.Is_Deleted                                                                             AS deleted,
                            tch.Update_Count                                                                           AS updateCount,
                            tch.Updated_By                                                                             AS updateUser,
                            tch.Is_Flagged                                                                             AS isFlagged,
                            tch.Check_Memo                                                                             AS checkMemo,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch_adj_from.Batch_Id, ''))                        AS batchAdjustedFrom,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch_adj_to.Batch_Id, ''))                          AS batchAdjustedTo,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tc_n.notes, 0))                                 AS notes,
                            IIF(@P_Is_Client_User = 1, NULL, ISNULL(tch.Eor_Employee_Id, ''))                          AS eorEmployeeId,
                            IIF(@P_Is_Client_User = 1,
                                NULL,
                                COALESCE(
                                            IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                            IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency), emp.Pay_Frequency, ''
                                        ))                                                                             AS payFrequency,
                            IIF(@P_Is_Client_User = 1,
                                NULL,
                                CASE
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'W'
                                        THEN
                                        ISNULL(tch.Work_Period_W, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'BW'
                                        THEN
                                        ISNULL(tch.Work_Period_Bw, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'M'
                                        THEN
                                        ISNULL(tch.Work_Period_M, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'SM'
                                        THEN
                                        ISNULL(tch.Work_Period_Sm, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'D'
                                        THEN
                                        ISNULL(tch.Work_Period_D, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'Q'
                                        THEN
                                        ISNULL(tch.Work_Period_Q, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'A'
                                        THEN
                                        ISNULL(tch.Work_Period_A, 0)
                                    WHEN COALESCE(
                                                     IIF(ISNULL(tch.Pay_Freq, '') = '', NULL, tch.Pay_Freq),
                                                     IIF(tch.Timecard_Type_Id = 5, NULL, proj.Pay_Frequency),
                                                     emp.Pay_Frequency, ''
                                                 ) = 'SA'
                                        THEN
                                        ISNULL(tch.Work_Period_Sa, 0)
                                    ELSE
                                        0
                                END)                                                                                   AS workPeriod,
                            IIF(@P_Is_Client_User = 1, NULL, tch_adj.Adjustment_Type)                                  AS adjustmentType,
                            IIF(@P_Is_Client_User = 1, NULL, tch_adj.Void_Type)                                        AS voidType,
                            tc_u.unions                                                                                AS unions,
                            NULL                                                                                       AS offsetRecordCount,
                            pb.Batch_Type                                                                              AS batchType,
                            ig.Is_Checks_Printed                                                                       AS isChecksPrinted,
                            CASE
                                WHEN @P_Is_Client_User = 1
                                     AND pb.Is_Rxd_From_Client = 1
                                     AND pb.Batch_Status = 'Open'
                                    THEN
                                    'Submitted'
                                WHEN ig.Is_Finalized IS NULL
                                    THEN
                                    pb.Batch_Status
                                WHEN ig.Is_Finalized = 0
                                    THEN
                                    'Pre-Invoiced'
                                WHEN ig.Is_Sent_To_Accounting = 1
                                    THEN
                                    'Sent to GL'
                                WHEN ig.Is_Check_Numbers_Assigned = 1
                                    THEN
                                    'Invoiced-cp'
                                WHEN ig.Is_Finalized = 1
                                    THEN
                                    'Invoiced'
                                ELSE
                                    ig.Status
                            END                                                                                        AS batchStatus,
                            ig.Invoice_Group_Id                                                                        AS invoiceGroupId,
                            IIF(
                                ISNULL(pb.Batch_Status, '') NOT IN (
                                                                       'Open', 'InReview', 'Submitted'
                                                                   ),
                                1,
                                IIF(#tmp_scale_rate_exists.Timecard_Header_Id IS NULL, 0, 1))                          AS isScaleRateExists,
                            IIF(
                                ISNULL(pb.Batch_Status, '') NOT IN (
                                                                       'Open', 'InReview', 'Submitted'
                                                                   ),
                                NULL,
                                #tmp_eff_scale_rate_msg.eff_scale_rate_msg)                                            AS effectiveScaleRateMessage,
                            '02-details'                                                                               AS detail_type,
                            cl_emp.Employee_Id                                                                         AS clientEmployeeId,
                            Tc_work_loc.work_loc                                                                       AS workLocation,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employer_Taxes, 0)                                    AS isDoNotReCalculateEmployerTaxes,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employee_Taxes, 0)                                    AS isDoNotReCalculateEmployeeTaxes,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Workers_Comp, 0)                                      AS isDoNotReCalculateWorkersComp,
                            ISNULL(tch_adj.Is_Do_Not_ReCalculate_Handling_Fees, 0)                                     AS isDoNotReCalculateHandlingFees,
                            ISNULL(tch.Is_Reduce_Fwt_To_Avoid_Recoup, 0)                                               AS isReduceFWT,
                            ISNULL(tch.Is_Reduce_Swt_To_Avoid_Recoup, 0)                                               AS isReduceSWT,
                            ISNULL(tch_adj.Is_Adjust_Orig_Geocode, 0)                                                  AS isResidentAddress,
                            ISNULL(tch_adj.Is_Adjust_Orig_Fed_State_W4, 0)                                             AS isFederalStateW4s,
                            ISNULL(tch_adj.Is_Force_Mtf_Refund, 0)                                                     AS isForceMTFRefund,
                            ISNULL(tch_adj.Is_Force_Garnishments_Refund, 0)                                            AS isForceGarnRefund,
                            ISNULL(tch_adj.Adjustment_Reason, '')                                                      AS adjustmentReason,
                            ISNULL(tch.Is_Calc_Error, 0)                                                               AS isErrored,
                            ISNULL(pb.Payroll_Soruce_Id, 0)                                                            AS payrollSourceId,
							tch.Is_Batch_Default 														   			   AS isBatchDefault,
							IIF(ISNULL(tch.status,0)=0,'',IIF(tch.Status=1,'QUEUE',
							IIF(tch.Status=2,'RUNNING', IIF(tch.Status=3,'PROCESSED',
							IIF(tch.Status=4,'ERRORED',''))))) AS status,
							ISNULL(eorcorp.corp_name,'') AS corpName,
							 CASE
                                WHEN emp.[Status] = 'A'
                                    THEN
                                    'Active'
                                WHEN emp.[Status] = 'N'
                                    THEN
                                    'Do not use'
                                WHEN emp.[Status] = 'I'
                                    THEN
                                    'Inactive'
                                WHEN emp.[Status]='T'
                                    THEN
                                    'Terminated'
                                WHEN  emp.[Status]='D'
                                    THEN
                                    'Draft'
                                WHEN emp.[Status]='P'
                                    THEN
                                    'Pending'
							    WHEN emp.[Status]='E'
                                    THEN
                                    'Deceased'
							    WHEN emp.[Status]='X'
                                    THEN
                                    'SSN Invalid'
								WHEN emp.[Status]='M'
                                    THEN
                                    'SSN Mismatch'
                                ELSE
                                    ''
                            END    ,
							tch.Payroll_Source AS timecardPayrollSource,
							ISNULL(cl_emp.Client_Employee_Alternate_Id, eo_emp_cl.Client_Employee_Alternate_Id)  AS   clientEmployeeAlternateID
                  
                    FROM
                            CapsPay.Tc_Timecard_Header            tch
                        LEFT OUTER JOIN
                            CapsPay.Em_Project_Employee           proj_emp
                                ON proj_emp.Project_Employee_Id                = tch.Project_Employee_Id
                                   AND  proj_emp.Is_Deleted                    = 0
                        LEFT OUTER JOIN
                            CapsPay.Em_Employee                   cl_emp
                                ON cl_emp.Employee_Id                          = proj_emp.Employee_Id
                                   AND  cl_emp.Is_Deleted                      = 0
                        INNER  JOIN
                            CapsPay.Pa_Batch                      pb
                                ON pb.Batch_Id                                 = tch.Batch_Id
                                   AND  pb.Is_Deleted                          = 0
                        INNER  JOIN
                            CapsPay.Cl_Project                    proj
                                ON pb.Project_Id                               = proj.Project_Id
                                   AND  proj.Is_Deleted                        = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header            tch_adj_from
                                ON tch_adj_from.Timecard_Header_Id             = tch.Timecard_Header_Adjusted_From_Id
                                   AND  tch_adj_from.Is_Deleted                = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header            tch_adj_to
                                ON tch_adj_to.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                   AND  tch_adj_to.Is_Deleted                  = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Header_Adjustment tch_adj
                                ON tch_adj.Timecard_Header_Id                  = tch.Timecard_Header_Id
                                   AND  tch_adj.Is_Deleted                     = 0
                        LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee               emp
                                ON emp.Eor_Employee_Id                         = cl_emp.Eor_Employee_Id
                                   AND  emp.Is_Deleted                         = 0
                                   AND  emp.[Status]                           = 'A'
                         LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Loan_Out_Corp               eorcorp
                                ON eorcorp.Eor_Loan_Out_Corp_Id                         = emp.Eor_Loan_Out_Corp_Id
                                   AND  eorcorp.Is_Deleted                         = 0
                         LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                                ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
								AND eo_emp_cl.client_id                   = cl_emp.client_id
                                   AND  eo_emp_cl.Is_Deleted                     = 0

                        LEFT OUTER JOIN
                            CapsPay.Pr_Invoice                    inv
                                ON inv.Invoice_Id                              = pb.Invoice_Id
                                   AND  inv.Is_Deleted                         = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Type              prev_tc_type
                                ON prev_tc_type.Timecard_Type_Id               = tch.Prev_Timecard_Type_Id
                                   AND  prev_tc_type.Is_Deleted                = 0
                        LEFT OUTER JOIN
                            CapsPay.Tc_Timecard_Type              tc_type
                                ON tc_type.Timecard_Type_Id                    = tch.Timecard_Type_Id
                                   AND  tc_type.Is_Deleted                     = 0
                        LEFT OUTER JOIN
                            CapsPay.Pr_Invoice_Group              ig
                                ON ig.Invoice_Group_Id                         = inv.Invoice_Group_Id
                                   AND  ig.Is_Deleted                          = 0
                        LEFT OUTER JOIN
                            #Tc_notes                              tc_n
                                ON tc_n.timecard_header_id                     = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_unions                            tc_u
                                ON tc_u.Timecard_Header_Id                     = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_occ_code                          Tc_occ_code
                                ON Tc_occ_code.Timecard_Header_Id              = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_occ_desc                          Tc_occ_desc
                                ON Tc_occ_desc.Timecard_Header_Id              = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #tmp_scale_rate_exists
                                ON #tmp_scale_rate_exists.Timecard_Header_Id   = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #tmp_eff_scale_rate_msg
                                ON #tmp_eff_scale_rate_msg.Timecard_Header_Id  = tch.Timecard_Header_Id
                        LEFT OUTER JOIN
                            #Tc_work_loc AS Tc_work_loc
                                ON Tc_work_loc.timecard_header_id              = tch.Timecard_Header_Id
                    WHERE
                            tch.Batch_Id                                  = @P_Batch_Id
                            AND
                                (
                                    @P_Last_Name IS NULL
									OR  @P_Last_Name                      = '%'
                                    OR  cl_emp.Last_Name LIKE '%' + @P_Last_Name + '%'
                                )
                            AND tch.Is_Deleted                            = 0
                            AND
                                (
                                    @P_Show_Notes IS NULL
                                    OR
                                        (
                                            @P_Show_Notes                 = 1
                                            AND tc_n.notes            >= 1
                                        )
                                )
                            AND
                                (
                                    @P_Show_Errors IS NULL
                                    OR  tch.Is_Calc_Error                 = @P_Show_Errors
                                )
                            AND
                                (
                                    @P_Show_Flagged IS NULL
                                    OR  tch.Is_Flagged                    = @P_Show_Flagged
                                )
                            AND
                                (
                                    @P_Is_Client_User                     = 0
                                    OR  @P_Is_Client_User IS NULL
                                    OR  pb.Is_Internal_Use                <> @P_Is_Client_User
                                )
                            AND
                                (
                                    @P_Is_Client_User                     = 0
                                    OR
                                        (
                                            @P_Is_Client_User             = 1
                                            AND (tc_type.Timecard_Type_Id != 5)
                                        )
                                )
                            AND IIF(@payroll_source = 10 AND ISNULL(tch.Is_Calc_Error, 0) = 0,
                                1,
                                IIF(@payroll_source != 10, 1, 0))         = 1
								AND NOT EXISTS(SELECT 1
								FROM #tc_list it
								WHERE it.timecardHeaderId=tch.Timecard_Header_Id)



 
END

--isTimecardWarnings
DROP TABLE IF EXISTS #temp_iswarnings

CREATE TABLE #temp_iswarnings
(
Timecard_Header_Id BIGINT,
final_severity VARCHAR(50),
isTimecardWarnings INT
)

INSERT INTO #temp_iswarnings
(
Timecard_Header_Id,
final_severity
)
SELECT 
A.timecardHeaderId, 
STRING_AGG(A.Severity,',') AS final_severity
FROM 
(
SELECT DISTINCT
tch.timecardHeaderId, ie.Severity   
FROM #tc_list tch
LEFT JOIN CapsPay.Import_Errors ie ON tch.timecardHeaderId = ie.Source_Id
													AND ie.Source_Type = 'TIMECARD_HEADER'
													AND ie.Msg IS NOT NULL
													AND ie.Is_Deleted = 0
													AND ie.Is_Resolved = 0

UNION

SELECT DISTINCT
tch.timecardHeaderId, ie.Severity  
FROM #tc_list tch
LEFT JOIN CapsPay.Tc_Timecard_Day tcd ON tch.timecardHeaderId = tcd.Timecard_Header_Id AND tcd.Is_Deleted = 0
LEFT JOIN CapsPay.Import_Errors ie ON tcd.Timecard_Day_Id = ie.Source_Id
													AND ie.Source_Type = 'TIMECARD_DAY'
													AND ie.Msg IS NOT NULL
													AND ie.Is_Deleted = 0
													AND ie.Is_Resolved = 0

UNION

SELECT DISTINCT
tch.timecardHeaderId , tc_msg.Severity
FROM #tc_list tch
LEFT JOIN CapsPay.Tc_Timecard_Msgs tc_msg ON tch.timecardHeaderId = tc_msg.Timecard_Header_Id
														   AND ISNULL(tc_msg.Compute_Msg,'') != ''
														   AND tc_msg.Is_Deleted = 0
														   AND tc_msg.Is_Resolved = 0
														   AND tc_msg.Severity IN ('E','W')
) A
GROUP BY A.timecardHeaderId

--update isTimecardWarnings flag in #temp_iswarnings table
UPDATE #temp_iswarnings 
SET isTimecardWarnings = CASE WHEN final_severity = 'W' THEN 1
						 ELSE 0
						 END

--add new column as isTimecardWarnings in #tc_list table
ALTER TABLE #tc_list ADD isTimecardWarnings INT

--update isTimecardWarnings flag in #tc_list table
UPDATE tcl
SET tcl.isTimecardWarnings = tw.isTimecardWarnings
FROM #tc_list tcl
INNER JOIN #temp_iswarnings tw ON tcl.timecardHeaderId = tw.Timecard_Header_Id

-- ===============================================
-- Add Errors & Warnings Count per Timecard Header
-- ===============================================

	DROP TABLE IF EXISTS #temp_errors_warnings;

	CREATE TABLE #temp_errors_warnings
	(
		Timecard_Header_Id BIGINT,
		errorsCount INT DEFAULT 0,
		warningsCount INT DEFAULT 0
	);

	INSERT INTO #temp_errors_warnings (Timecard_Header_Id, errorsCount, warningsCount)
	SELECT 
		A.timecardHeaderId,
		SUM(CASE WHEN A.Severity = 'E' THEN 1 ELSE 0 END) AS errorsCount,
		SUM(CASE WHEN A.Severity = 'W' THEN 1 ELSE 0 END) AS warningsCount
	FROM (
		-- HEADER LEVEL IMPORT ERRORS
		SELECT tch.timecardHeaderId, ie.Severity
		FROM #tc_list tch
		INNER JOIN CapsPay.Import_Errors ie 
			ON tch.timecardHeaderId = ie.Source_Id
			AND ie.Source_Type = 'TIMECARD_HEADER'
			AND ie.Is_Deleted = 0
			AND ie.Is_Resolved = 0
			AND ie.Severity IN ('E','W')

		UNION ALL

		-- DAY LEVEL IMPORT ERRORS
		SELECT tch.timecardHeaderId, ie.Severity
		FROM #tc_list tch
		INNER JOIN CapsPay.Tc_Timecard_Day tcd 
			ON tch.timecardHeaderId = tcd.Timecard_Header_Id AND tcd.Is_Deleted = 0
		INNER JOIN CapsPay.Import_Errors ie 
			ON tcd.Timecard_Day_Id = ie.Source_Id
			AND ie.Source_Type = 'TIMECARD_DAY'
			AND ie.Is_Deleted = 0
			AND ie.Is_Resolved = 0
			AND ie.Severity IN ('E','W')

		UNION ALL

		-- GROSS LEVEL IMPORT ERRORS
		SELECT tch.timecardHeaderId, ie.Severity
		FROM #tc_list tch
		INNER JOIN CapsPay.Tc_Timecard_Gross tcg 
			ON tch.timecardHeaderId = tcg.Timecard_Header_Id AND tcg.Is_Deleted = 0
		INNER JOIN CapsPay.Import_Errors ie 
			ON tcg.Timecard_Gross_Id = ie.Source_Id
			AND ie.Source_Type = 'TIMECARD_DAY'
			AND ie.Is_Deleted = 0
			AND ie.Is_Resolved = 0
			AND ie.Severity IN ('E','W')

		UNION ALL

		-- NORMAL SYSTEM MESSAGES
		SELECT tch.timecardHeaderId, tc_msg.Severity
		FROM #tc_list tch
		INNER JOIN CapsPay.Tc_Timecard_Msgs tc_msg
			ON tch.timecardHeaderId = tc_msg.Timecard_Header_Id
			AND tc_msg.Is_Deleted = 0
			AND tc_msg.Is_Resolved = 0
			AND tc_msg.Severity IN ('E','W')
	) A
	GROUP BY A.timecardHeaderId;	

	-- Add new columns in #tc_list
	ALTER TABLE #tc_list 
	ADD errorsCount INT NULL, 
		warningsCount INT NULL;
		
	-- Initialize to 0 to avoid NULLs
	UPDATE #tc_list
	SET errorsCount = 0,
		warningsCount = 0;

	-- Update counts into #tc_list
	UPDATE tcl
	SET 
		tcl.errorsCount = ISNULL(ew.errorsCount, 0),
		tcl.warningsCount = ISNULL(ew.warningsCount, 0)
	FROM #tc_list tcl
	INNER JOIN #temp_errors_warnings ew 
		ON tcl.timecardHeaderId = ew.Timecard_Header_Id;

  SELECT  TOP 0
                *
        INTO
                #tmp_results
				FROM #tc_list

        ALTER TABLE #tmp_results
        ADD
            id INT IDENTITY;


         SET @Sql
            = N'INSERT INTO #tmp_results Select * From #tc_list Where 1=1 ' + @P_Filter_Param + N' ORDER BY '
              + ISNULL(@P_Order_By, 'timecardHeaderId') + N' OFFSET ' + CONVERT(VARCHAR, @P_Pageoffset)
              + N' ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Pagelimit) + N' ROWS ONLY';
      
        EXEC sp_executesql
            @Sql;


        INSERT INTO #tmp_results
					(
						lastName,
						firstName,
						ssn,
						startOfWeek,
						occupationCode,
						jobTitle,
						totalGross,
						estimatedGross,
						PaidGross,
						timecardType,
						previousTimecardType,
						batchId,
						projectEmployeeId,
						occupationId,
						timecardHeaderId,
						deleted,
						updateCount,
						updateUser,
						isFlagged,
						checkMemo,
						batchAdjustedFrom,
						batchAdjustedTo,
						notes,
						eorEmployeeId,
						payFrequency,
						workPeriod,
						adjustmentType,
						voidType,
						unions,
						offsetRecordCount,
						batchType,
						isChecksPrinted,
						batchStatus,
						invoiceGroupId,
						isScaleRateExists,
						effectiveScaleRateMessage,
						detail_type,
						clientEmployeeId,
						workLocation,
						isDoNotReCalculateEmployerTaxes,
						isDoNotReCalculateEmployeeTaxes,
						isDoNotReCalculateWorkersComp,
						isDoNotReCalculateHandlingFees,
						isReduceFWT,
						isReduceSWT,
						isResidentAddress,
						isFederalStateW4s,
						isForceMTFRefund,
						isForceGarnRefund,
						adjustmentReason,
						isErrored,
						payrollSourceId,
						isBatchDefault,
						timecardStatus,
						corpName,
						eorStatus,
						timecardPayrollSource,
						clientEmployeeAlternateID,
						isTimecardWarnings,
						errorsCount,
						warningsCount
					)
                    SELECT
                        ''          AS lastName,
                        ''          AS firstName,
                        ''          AS ssn,
                        ''          AS startOfWeek,
                        ''          AS occupationCode,
                        ''          AS jobTitle,
                        0.00        AS totalGross,
                        0.00        AS estimatedGross,
						0.00		AS PaidGross,
                        ''          AS timecardType,
                        ''          AS previousTimecardType,
                        ''          AS batchId,
                        ''          AS projectEmployeeId,
                        ''          AS occupationId,
                        ''          AS timecardHeaderId,
                        ''          AS deleted,
                        ''          AS updateCount,
                        ''          AS updateUser,
                        ''          AS isFlagged,
                        ''          AS checkMemo,
                        ''          AS batchAdjustedFrom,
                        ''          AS batchAdjustedTo,
                        ''          AS notes,
                        ''          AS eorEmployeeId,
                        ''          AS payFrequency,
                        ''          AS workPeriod,
                        ''          AS adjustmentType,
                        ''          AS voidType,
                        ''          AS unions,
                        COUNT(*)    AS offsetRecordCount,
                        ''          AS batchType,
                        0           AS isChecksPrinted,
                        ''          AS batchStatus,
                        ''          AS invoiceGroupId,
                        0           AS isScaleRateExists,
                        ''          AS effectiveScaleRateMessage,
                        '02-Totals' AS detail_type,
                        0           AS clientEmployeeId,
                        ''          AS workLocation,
                        0           AS isDoNotReCalculateEmployerTaxes,
                        0           AS isDoNotReCalculateEmployeeTaxes,
                        0           AS isDoNotReCalculateWorkersComp,
                        0           AS isDoNotReCalculateHandlingFees,
                        0           AS isReduceFWT,
                        0           AS isReduceSWT,
                        0           AS isResidentAddress,
                        0           AS isFederalStateW4s,
                        0           AS isForceMTFRefund,
                        0           AS isForceGarnRefund,
                        ''          AS adjustmentReason,
                        0           AS isErrored,
                        0           AS payrollSourceId,
						0 			AS isBatchDefault,
						''          AS status,
						''          AS corpName,
						''          AS eorStatus,
						''  		AS timecardPayrollSource,
						''          AS clientEmployeeAlternateID,
						0           AS isTimecardWarnings,
						0			AS errorsCount,
						0			AS warningsCount
                    FROM
                        #tc_list;

						UPDATE #tmp_results
						SET firstName=ISNULL(firstName,''),
						lastName=ISNULL(lastName,''),
						ssn=ISNULL(ssn,'')
	
        SELECT
            *
        FROM
            #tmp_results
        ORDER BY
            id;

		END TRY
		BEGIN CATCH
		            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
		END CATCH
    END;


GO