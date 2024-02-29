SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_caps_tc_batch_multiple_inputs]
(
    @P_Only_Flagged BIT = 0,
    @P_Only_Having_Notes BIT = 0,
    @P_json VARCHAR(MAX) = NULL
)
WITH RECOMPILE
AS
--DECLARE @P_Only_Flagged BIT
--    = 0,
--        @P_Only_Having_Notes BIT = 0,
--        @P_json NVARCHAR(MAX) = N'{
--	"source": "CapsPayOne",
--	"updateUser": 1234,
--	"parameters": [
--		{
--			"batchId": 1477475,
--			"timecardHeaderIds": [9639973,9639981]
--		},
--		{
--			"batchId": 1477474,
--			"timecardHeaderIds": [9639983]
--		},
--		{
--			"batchId": 1477480,
--			"timecardHeaderIds": [9639993,9640003]
--		}
--	]
--}';
--DECLARE @P_Only_Flagged BIT
--    = 0,
--        @P_Only_Having_Notes BIT = 0,
--        @P_json NVARCHAR(MAX) = N'{
--	"source": "CapsPayOne",
--	"updateUser": 1234,
--	"parameters": [
--		{
--			"batchId": 1477475,
--			"timecardHeaderIds": []

--		},
--		{
--			"batchId": 1477474,
--			"timecardHeaderIds": []
--		},
--		{
--			"batchId": 1477480,
--			"timecardHeaderIds": []
--		}
--	]
--}';
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DROP TABLE IF EXISTS #jsondata;
        SELECT DISTINCT
               batchId,
               timecardHeaderIds
        INTO #jsondata
        FROM
            OPENJSON(@P_json, '$.parameters')
            WITH
            (
                batchId INT '$.batchId',
                timecardHeaderIds NVARCHAR(MAX) '$.timecardHeaderIds' AS JSON
            );

        DROP TABLE IF EXISTS #jsondata2rows;
        SELECT DISTINCT
               batchId,
               TRIM(REPLACE(REPLACE((cs.value), '[', ''), ']', '')) AS timecardHeaderIds
        INTO #jsondata2rows
        FROM #jsondata
            CROSS APPLY STRING_SPLIT((timecardHeaderIds), ',') cs;


        DROP TABLE IF EXISTS #tmp_timecard_header_id;
        CREATE TABLE #tmp_timecard_header_id
        (
            Timecard_Header_Id BIGINT
        );

        INSERT INTO #tmp_timecard_header_id
        (
            Timecard_Header_Id
        )
        SELECT timecardHeaderIds AS Timecard_Header_Id
        FROM #jsondata2rows
        WHERE ISNULL(timecardHeaderIds, 0) != 0;

        DROP TABLE IF EXISTS #tmp_batch_id;
        CREATE TABLE #tmp_batch_id
        (
            Batch_Id INT
        );
        INSERT INTO #tmp_batch_id
        (
            Batch_Id
        )
        SELECT batchId
        FROM #jsondata2rows
        WHERE ISNULL(batchId, 0) != 0;


        ---- if else condition to eliminate left join for tmp_timecard_header_id table--------

		  IF NOT EXISTS (SELECT 1
		FROM CapsPay.Pa_Batch pb
		JOIN  #tmp_batch_id tmp
		ON tmp.Batch_Id = pb.Batch_Id
		AND pb.Is_Deleted =0)
		RETURN;

        IF EXISTS (SELECT 1 FROM #tmp_timecard_header_id)
        BEGIN
            ;WITH pfGross
             AS (SELECT tch.Timecard_Header_Id AS fringe_PF_timecard_header_id,
                        tcg.Pay_Type_Code AS fringe_pay_type_code_PF,
                        CONCAT(
                                  COALESCE(tcg.Tk1_Val, ''),
                                  CASE
                                      WHEN (COALESCE(tcg.Tk2_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk2_Val, ''))
                                  END,
                                  CASE
                                      WHEN (COALESCE(tcg.Tk3_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk3_Val, ''))
                                  END,
                                  CASE
                                      WHEN (COALESCE(tcg.Tk4_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk4_Val, ''))
                                  END,
                                  CASE
                                      WHEN (COALESCE(tcg.Tk5_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk5_Val, ''))
                                  END
                              ) AS fringe_costcode_PF,
                        SUM(tcg.G_Gross) AS fringe_gross_PF
                 FROM CapsPay.Pa_Batch pb
                     INNER JOIN CapsPay.Tc_Timecard_Header tch
                         ON pb.Batch_Id = tch.Batch_Id
                            AND tch.Is_Deleted = 0
                     INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                         ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                            AND 0 = tcg.Is_Deleted
                     INNER JOIN #tmp_batch_id tmp_pb
                         ON tmp_pb.Batch_Id = pb.Batch_Id
                     INNER JOIN #tmp_timecard_header_id tmp_h
                         ON tmp_h.Timecard_Header_Id = tch.Timecard_Header_Id
                 WHERE pb.Is_Deleted = 0
                       AND tcg.Pay_Type_Code = 'PF'
                 GROUP BY tch.Timecard_Header_Id,
                          tcg.Pay_Type_Code,
                          CONCAT(
                                    COALESCE(tcg.Tk1_Val, ''),
                                    CASE
                                        WHEN (COALESCE(tcg.Tk2_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk2_Val, ''))
                                    END,
                                    CASE
                                        WHEN (COALESCE(tcg.Tk3_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk3_Val, ''))
                                    END,
                                    CASE
                                        WHEN (COALESCE(tcg.Tk4_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk4_Val, ''))
                                    END,
                                    CASE
                                        WHEN (COALESCE(tcg.Tk5_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk5_Val, ''))
                                    END
                                )),
                  locCnt
             AS (SELECT tch.Timecard_Header_Id AS loc_cnttimecard_header_id,
                        COUNT(DISTINCT tcd.Location_Id) AS num_locs
                 FROM CapsPay.Pa_Batch pb
                     INNER JOIN CapsPay.Tc_Timecard_Header tch
                         ON pb.Batch_Id = tch.Batch_Id
                            AND tch.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Day tcd
                         ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                            AND 0 = tcd.Is_Deleted
                     INNER JOIN #tmp_batch_id tmp_pb
                         ON tmp_pb.Batch_Id = pb.Batch_Id
                     INNER JOIN #tmp_timecard_header_id tmp_h
                         ON tmp_h.Timecard_Header_Id = tch.Timecard_Header_Id
                 WHERE pb.Is_Deleted = 0
                 GROUP BY tch.Timecard_Header_Id),
                  expense
             AS (SELECT Timecard_Header_Id,
                        CASE
                            WHEN (Expense_Code = 'CAR') THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS CAR_Code,
                        CASE
                            WHEN (Expense_Code = 'CAR') THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS CAR_Amount,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 1 THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS KIT1_Code,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 1 THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS KIT1_Amount,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 2 THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS KIT2_Code,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 2 THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS KIT2_Amount,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber >= 3 THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS KIT3_Code,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber >= 3 THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS KIT3_Amount,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'PD'
                                OR Expense_Code = 'PDN'
                            ) THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS PD_Code,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'PD'
                                OR Expense_Code = 'PDN'
                            ) THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS PD_Amount,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'MIL'
                                OR Expense_Code = 'MILN'
                            ) THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS MIL_Code,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'MIL'
                                OR Expense_Code = 'MILN'
                            ) THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS MIL_Amount,
                        CASE
                            WHEN NOT (Expense_Code IN ( 'CAR', 'KIT', 'KITN', 'PD', 'PDN', 'MIL', 'MILN' )) THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS OT_Code,
                        CASE
                            WHEN NOT (Expense_Code IN ( 'CAR', 'KIT', 'KITN', 'PD', 'PDN', 'MIL', 'MILN' )) THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS OT_Amount
                 FROM
                 (
                     SELECT IIF(
                                NOT (
                                        exp_def.Expense_Code = 'KIT'
                                        OR exp_def.Expense_Code = 'KITN'
                                    ),
                                1,
                                ROW_NUMBER() OVER (PARTITION BY tch.Timecard_Header_Id ORDER BY exp_def.Expense_Code)) AS RowNumber,
                            tch.Timecard_Header_Id,
                            exp_def.Expense_Code,
                            COALESCE(tce.Tk1_Val, '') AS AICP_Code,
                            SUM(ISNULL(tce.Expense_Amount, 0)) AS Expense_Amount,
                            NULL AS prev_value
                     FROM CapsPay.Pa_Batch pb
                         INNER JOIN CapsPay.Tc_Timecard_Header tch
                             ON pb.Batch_Id = tch.Batch_Id
                                AND tch.Is_Deleted = 0
                         INNER JOIN CapsPay.vw_Tc_Expense tce
                             ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                                AND 0 = tce.Is_Deleted
                         INNER JOIN CapsPay.As_Expense_Definition exp_def
                             ON tce.Expense_Definition_Id = exp_def.Expense_Definition_Id
                                AND 0 = exp_def.Is_Deleted
                         INNER JOIN #tmp_batch_id tmp_pb
                             ON tmp_pb.Batch_Id = pb.Batch_Id
                         INNER JOIN #tmp_timecard_header_id tmp_h
                             ON tmp_h.Timecard_Header_Id = tch.Timecard_Header_Id
                     WHERE pb.Is_Deleted = 0
                     GROUP BY tch.Timecard_Header_Id,
                              exp_def.Expense_Code,
                              COALESCE(tce.Tk1_Val, '')
                 ) exp_agg
                 GROUP BY Timecard_Header_Id,
                          RowNumber,
                          AICP_Code,
                          Expense_Code)
            SELECT DISTINCT
                   tch.Timecard_Header_Id AS idtimecard_header,
                   cl.Client_Name,
                   cl.Am_Customer_Num,
                   CONCAT(   proj.Proj_Name,
                             (CASE
                                  WHEN ISNULL(proj.Job_Number, '') = '' THEN
                                      ''
                                  ELSE
                                      ' / '
                              END
                             ),
                             proj.Job_Number
                         ) AS Proj_Name,
                   proj.Description,
                   proj.Am_Job_Num,
                   pb.Batch_Id AS idbatch,
                   pb.Batch_Type,
                   pb.Batch_Description,
                   pb.Batch_Status,
                   pb.Pay_Date,
                   pb.Work_Start_Date,
                   pb.Am_Transaction_Num,
                   CONCAT(
                             (ISNULL(CONCAT(cl_emp.Last_Name, ', '), '')),
                             ISNULL(cl_emp.First_Name, ''),
                             IIF(corp.Eor_Loan_Out_Corp_Id IS NOT NULL,
                                 CONCAT(
                                           CHAR(10),
                                           corp.Corp_Name,
                                           ' - ',
                                           CASE
                                               WHEN corp.Fed_Id IS NULL THEN
                                                   ''
                                               ELSE
                                                   CONCAT('xxxxx', SUBSTRING(corp.Fed_Id, 6, 4))
                                           END
                                       ),
                                 ' ')
                         ) AS EmployeeName,
                   CONCAT('xxx-xx-', SUBSTRING(cl_emp.Ssn, 6, 4)) AS SSN,
                   cl_emp.Is_Corp_Ind,
                   proj_emp.Wcomp_Type_Code AS wcomp_type_code,
                   dept.Department_Name AS am_dept,
                   un.Union_Id AS union_id,
                   COALESCE(hire_loc.Hire_Location_Code, '') AS uj_code,
                   COALESCE(hire_loc.Hire_Location_Name, '') AS uj_name,
                   loc.Loc_Code,
                   CASE
                       WHEN loc_cnt.num_locs > 1 THEN
                           'Multiple'
                       ELSE
                           CONCAT(loc.Loc_Name, '-', proj_loc.Zip)
                   END AS loc_name,
                   loc.Loc_State,
                   COALESCE(tch.Pay_Rate, occ.Pay_Rate) AS pay_rate,
                   COALESCE(tch.Rate_Units, occ.Rate_Units) AS rate_units,
                   occ.Hourly_Pay_Rate,
                   occ.Hourly_Ot_Rate,
                   COALESCE(tch.Guarantee_Hours, occ.Guarantee_Hours) AS guarantee_hours,
                   COALESCE(tch.Guarantee_Days, occ.Guarantee_Days) AS guarantee_days,
                   tch.Start_Of_Week AS startOFWeek,
                   cont.[Contract_Name],
                   sched_occ.Occ_Code,
                   sched_occ.[Description] AS occ_description,
                   tch.Pay_Rate,
                   tch.Rate_Units,
                   tch.Hourly_Pay_Rate,
                   tch.Hourly_Ot_Rate,
                   tch.Total_Gross,
                   expense.CAR_Code,
                   ISNULL(CAR_Amount, 0) AS CAR_Amount,
                   expense.KIT1_Code,
                   ISNULL(KIT1_Amount, 0) AS KIT1_Amount,
                   expense.KIT2_Code,
                   ISNULL(KIT2_Amount, 0) AS KIT2_Amount,
                   expense.KIT3_Code,
                   ISNULL(KIT3_Amount, 0) AS KIT3_Amount,
                   expense.PD_Code,
                   ISNULL(PD_Amount, 0) AS PD_Amount,
                   expense.MIL_Code,
                   ISNULL(MIL_Amount, 0) AS MIL_Amount,
                   expense.OT_Code,
                   ISNULL(OT_Amount, 0) AS OT_Amount,
                   COALESCE(txt.comment, '') AS notesText,
                   '' AS fringe_pay_type_code_VAC,
                   '' AS fringe_costcode_VAC,
                   0.00 AS fringe_gross_VAC,
                   '' AS fringe_pay_type_code_HOL,
                   '' AS fringe_costcode_HOL,
                   0.00 AS fringe_gross_HOL,
                   '' AS fringe_pay_type_code_OTH,
                   '' AS fringe_costcode_OTH,
                   0.00 AS fringe_gross_OTH,
                   COALESCE(fringe_pay_type_code_PF, '') AS fringe_pay_type_code_PF,
                   COALESCE(fringe_costcode_PF, '') AS fringe_costcode_PF,
                   COALESCE(fringe_gross_PF, 0.00) AS fringe_gross_PF,
                   0.00 AS fringe_gross_ER,
                   CONCAT(
                             'Ref: Batch(',
                             RTRIM(LTRIM(CONVERT(VARCHAR(50), pb.Batch_Id))),
                             '),TC(',
                             RTRIM(LTRIM(CONVERT(VARCHAR(50), tch.Timecard_Header_Id))),
                             ')'
                         ) AS ID_Ref,
                   ISNULL(eor.Logo_Path, '') AS logo_path,
                   eor.Corp_Name AS eor_name,
                   eor.Fed_Id,
                   LA.Process_Center_Name AS LA_Process_Center_Name,
                   LA.Addr_Line_1 AS LA_Addr_Line_1,
                   LA.Addr_Line_2 AS LA_Addr_Line_2,
                   LA.Addr_City AS LA_Addr_City,
                   LA.Addr_State AS LA_Addr_State,
                   LA.Addr_Zip AS LA_Addr_Zip,
                   LA.Phone AS LA_phone,
                   CH.Process_Center_Name AS CH_Process_Center_Name,
                   CH.Addr_Line_1 AS CH_Addr_Line_1,
                   CH.Addr_Line_2 AS CH_Addr_Line_2,
                   CH.Addr_City AS CH_Addr_City,
                   CH.Addr_State AS CH_Addr_State,
                   CH.Addr_Zip AS CH_Addr_Zip,
                   CH.Phone AS CH_phone,
                   NY.Process_Center_Name AS NY_Process_Center_Name,
                   NY.Addr_Line_1 AS NY_Addr_Line_1,
                   NY.Addr_Line_2 AS NY_Addr_Line_2,
                   NY.Addr_City AS NY_Addr_City,
                   NY.Addr_State AS NY_Addr_State,
                   NY.Addr_Zip AS NY_Addr_Zip,
                   NY.Phone AS NY_phone,
                   IIF(expense.exp_timecard_header_id IS NOT NULL, 1, 0) AS Has_Expense
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND 0 = pb.Is_Deleted
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND 0 = proj.Is_Deleted
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND 0 = cl.Is_Deleted
                INNER JOIN CapsPay.Em_Project_Employee proj_emp
                    ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                       AND 0 = proj_emp.Is_Deleted
                INNER JOIN CapsPay.Em_Employee cl_emp
                    ON proj_emp.Employee_Id = cl_emp.Employee_Id
                       AND 0 = cl_emp.Is_Deleted
                INNER JOIN CapsPay.Em_Occupation occ
                    ON tch.Occupation_Id = occ.Occupation_Id
                       AND 0 = occ.Is_Deleted
                INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                    ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                       AND sched_occ.Is_Deleted = 0
                LEFT JOIN CapsPay.Su_Hire_Location hire_loc
                    ON proj_emp.Hire_Location_Id = hire_loc.Hire_Location_Id
                       AND 0 = hire_loc.Is_Deleted
                INNER JOIN CapsPay.Cl_Project_Location proj_loc
                    ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                       AND proj_loc.Is_Deleted = 0
                INNER JOIN CapsPay.Su_Location loc
                    ON tch.Location_Id = loc.Location_Id
                       AND 0 = loc.Is_Deleted
                INNER JOIN CapsPay.Hg_Schedule sched
                    ON proj_emp.Schedule_Id = sched.Schedule_Id
                       AND 0 = sched.Is_Deleted
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON sched.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND 0 = un_cont.Is_Deleted
                INNER JOIN CapsPay.Hg_Contract cont
                    ON cont.Contract_Id = un_cont.Contract_Id
                       AND cont.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un
                    ON un_cont.Union_Local_Id = un.Union_Local_Id
                       AND 0 = un.Is_Deleted
                LEFT OUTER JOIN CapsPay.Cl_Department dept
                    ON dept.Department_Id = proj_emp.Department_Id
                       AND dept.Is_Deleted = 0
                INNER JOIN #tmp_batch_id tmp_pb
                    ON tmp_pb.Batch_Id = pb.Batch_Id
                INNER JOIN #tmp_timecard_header_id tmp_h
                    ON tmp_h.Timecard_Header_Id = tch.Timecard_Header_Id
                LEFT JOIN
                (
                    SELECT st.Parent_Key AS timecard_header_id,
                           max_text_id.notes AS notes,
                           st.Comment AS comment
                    FROM CapsPay.Su_Text st
                        JOIN
                        (
                            SELECT st.Parent_Key,
                                   COUNT(*) AS notes,
                                   MAX(st.Text_Id) AS Text_Id
                            FROM CapsPay.Su_Text st
                                JOIN CapsPay.Tc_Timecard_Header tch
                                    ON st.Parent_Key = tch.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            WHERE st.Is_Deleted = 0
                                  AND (st.Parent_Table = 'TCH')
                                  AND LEN(RTRIM(LTRIM(st.Comment))) > 0
                                  AND CASE
                                          WHEN
                                          (
                                              (
                                                  st.Comment LIKE '%Timecard page number%'
                                                  AND st.Comment LIKE '%in payroll file'
                                              )
                                              OR st.Comment LIKE '%Timecard Review Notes:%'
                                          ) THEN
                                              1
                                          ELSE
                                              0
                                      END = 0
                            GROUP BY st.Parent_Key
                        ) AS max_text_id
                            ON max_text_id.Text_Id = st.Text_Id
                               AND max_text_id.Parent_Key = st.Parent_Key
                ) txt
                    ON txt.timecard_header_id = tch.Timecard_Header_Id
                LEFT JOIN
                (
                    SELECT Timecard_Header_Id AS exp_timecard_header_id,
                           MAX(CAR_Code) AS CAR_Code,
                           SUM(ISNULL(CAR_Amount, 0)) AS CAR_Amount,
                           MAX(KIT1_Code) AS KIT1_Code,
                           SUM(ISNULL(KIT1_Amount, 0)) AS KIT1_Amount,
                           MAX(KIT2_Code) AS KIT2_Code,
                           SUM(ISNULL(KIT2_Amount, 0)) AS KIT2_Amount,
                           MAX(KIT3_Code) AS KIT3_Code,
                           SUM(ISNULL(KIT3_Amount, 0)) AS KIT3_Amount,
                           MAX(PD_Code) AS PD_Code,
                           SUM(ISNULL(PD_Amount, 0)) AS PD_Amount,
                           MAX(MIL_Code) AS MIL_Code,
                           SUM(ISNULL(MIL_Amount, 0)) AS MIL_Amount,
                           MAX(OT_Code) AS OT_Code,
                           SUM(ISNULL(OT_Amount, 0)) AS OT_Amount
                    FROM expense
                    GROUP BY Timecard_Header_Id
                ) expense
                    ON tch.Timecard_Header_Id = expense.exp_timecard_header_id
                LEFT JOIN locCnt loc_cnt
                    ON tch.Timecard_Header_Id = loc_cnt.loc_cnttimecard_header_id
                LEFT JOIN pfGross fringe_PF
                    ON tch.Timecard_Header_Id = fringe_PF.fringe_PF_timecard_header_id
                INNER JOIN CapsPay.Aa_Eor eor
                    ON cl.Eor_Id = eor.Eor_Id
                       AND eor.Is_Deleted = 0
                LEFT JOIN CapsPay.Ax_Office LA
                    ON LA.Office_Id = 1 --office_abrev='LA'
                       AND LA.Is_Deleted = 0
                LEFT JOIN CapsPay.Ax_Office CH
                    ON CH.Office_Id = 6 --office_abrev'CH'
                       AND CH.Is_Deleted = 0
                LEFT JOIN CapsPay.Ax_Office NY
                    ON NY.Office_Id = 3 --office_abrev'NY'
                       AND NY.Is_Deleted = 0
                LEFT JOIN CapsPay.Eo_Eor_Employee emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
                    ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                       AND corp.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND pb.Is_Deleted = 0
                  AND
                  (
                      ((CASE
                            WHEN ISNULL(@P_Only_Flagged, 0) = 0 THEN
                                1
                            WHEN tch.Is_Flagged = @P_Only_Flagged THEN
                                1
                            ELSE
                                0
                        END
                       ) = 1
                      )
                      AND ((CASE
                                WHEN ISNULL(@P_Only_Having_Notes, 0) = 0 THEN
                                    1
                                WHEN txt.notes = @P_Only_Having_Notes THEN
                                    1
                                ELSE
                                    0
                            END
                           ) = 1
                          )
                      OR
                      (
                          IIF(@P_Only_Having_Notes = 1 AND txt.notes IS NOT NULL, 1, 0) = 1
                          OR IIF(@P_Only_Flagged = 1 AND tch.Is_Flagged = 1, 1, 0) = 1
                      )
                  )
                  AND ISNULL(tch.Timecard_Type_Id, '') <> 5
            ORDER BY EmployeeName,
                     tch.Start_Of_Week,
                     tch.Timecard_Header_Id;
        END;
        ELSE
        BEGIN

            ;WITH pfGross
             AS (SELECT tch.Timecard_Header_Id AS fringe_PF_timecard_header_id,
                        tcg.Pay_Type_Code AS fringe_pay_type_code_PF,
                        CONCAT(
                                  COALESCE(tcg.Tk1_Val, ''),
                                  CASE
                                      WHEN (COALESCE(tcg.Tk2_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk2_Val, ''))
                                  END,
                                  CASE
                                      WHEN (COALESCE(tcg.Tk3_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk3_Val, ''))
                                  END,
                                  CASE
                                      WHEN (COALESCE(tcg.Tk4_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk4_Val, ''))
                                  END,
                                  CASE
                                      WHEN (COALESCE(tcg.Tk5_Val, '') = '') THEN
                                          ''
                                      ELSE
                                          CONCAT('.', COALESCE(tcg.Tk5_Val, ''))
                                  END
                              ) AS fringe_costcode_PF,
                        SUM(tcg.G_Gross) AS fringe_gross_PF
                 FROM CapsPay.Pa_Batch pb
                     INNER JOIN CapsPay.Tc_Timecard_Header tch
                         ON pb.Batch_Id = tch.Batch_Id
                            AND tch.Is_Deleted = 0
                     INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                         ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                            AND 0 = tcg.Is_Deleted
                     INNER JOIN #tmp_batch_id tmp_pb
                         ON tmp_pb.Batch_Id = pb.Batch_Id
                 WHERE pb.Is_Deleted = 0
                       AND tcg.Pay_Type_Code = 'PF'
                 GROUP BY tch.Timecard_Header_Id,
                          tcg.Pay_Type_Code,
                          CONCAT(
                                    COALESCE(tcg.Tk1_Val, ''),
                                    CASE
                                        WHEN (COALESCE(tcg.Tk2_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk2_Val, ''))
                                    END,
                                    CASE
                                        WHEN (COALESCE(tcg.Tk3_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk3_Val, ''))
                                    END,
                                    CASE
                                        WHEN (COALESCE(tcg.Tk4_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk4_Val, ''))
                                    END,
                                    CASE
                                        WHEN (COALESCE(tcg.Tk5_Val, '') = '') THEN
                                            ''
                                        ELSE
                                            CONCAT('.', COALESCE(tcg.Tk5_Val, ''))
                                    END
                                )),
                  locCnt
             AS (SELECT tch.Timecard_Header_Id AS loc_cnttimecard_header_id,
                        COUNT(DISTINCT tcd.Location_Id) AS num_locs
                 FROM CapsPay.Pa_Batch pb
                     INNER JOIN CapsPay.Tc_Timecard_Header tch
                         ON pb.Batch_Id = tch.Batch_Id
                            AND tch.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Day tcd
                         ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                            AND 0 = tcd.Is_Deleted
                     INNER JOIN #tmp_batch_id tmp_pb
                         ON tmp_pb.Batch_Id = pb.Batch_Id
                 WHERE pb.Is_Deleted = 0
                 GROUP BY tch.Timecard_Header_Id),
                  expense
             AS (SELECT Timecard_Header_Id,
                        CASE
                            WHEN (Expense_Code = 'CAR') THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS CAR_Code,
                        CASE
                            WHEN (Expense_Code = 'CAR') THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS CAR_Amount,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 1 THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS KIT1_Code,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 1 THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS KIT1_Amount,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 2 THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS KIT2_Code,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber = 2 THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS KIT2_Amount,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber >= 3 THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS KIT3_Code,
                        CASE
                            WHEN (
                                     Expense_Code = 'KIT'
                                     OR Expense_Code = 'KITN'
                                 )
                                 AND RowNumber >= 3 THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS KIT3_Amount,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'PD'
                                OR Expense_Code = 'PDN'
                            ) THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS PD_Code,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'PD'
                                OR Expense_Code = 'PDN'
                            ) THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS PD_Amount,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'MIL'
                                OR Expense_Code = 'MILN'
                            ) THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS MIL_Code,
                        CASE
                            WHEN
                            (
                                Expense_Code = 'MIL'
                                OR Expense_Code = 'MILN'
                            ) THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS MIL_Amount,
                        CASE
                            WHEN NOT (Expense_Code IN ( 'CAR', 'KIT', 'KITN', 'PD', 'PDN', 'MIL', 'MILN' )) THEN
                                AICP_Code
                            ELSE
                                ''
                        END AS OT_Code,
                        CASE
                            WHEN NOT (Expense_Code IN ( 'CAR', 'KIT', 'KITN', 'PD', 'PDN', 'MIL', 'MILN' )) THEN
                                SUM(ISNULL(Expense_Amount, 0))
                            ELSE
                                0
                        END AS OT_Amount
                 FROM
                 (
                     SELECT IIF(
                                NOT (
                                        exp_def.Expense_Code = 'KIT'
                                        OR exp_def.Expense_Code = 'KITN'
                                    ),
                                1,
                                ROW_NUMBER() OVER (PARTITION BY tch.Timecard_Header_Id ORDER BY exp_def.Expense_Code)) AS RowNumber,
                            tch.Timecard_Header_Id,
                            exp_def.Expense_Code,
                            COALESCE(tce.Tk1_Val, '') AS AICP_Code,
                            SUM(ISNULL(tce.Expense_Amount, 0)) AS Expense_Amount,
                            NULL AS prev_value
                     FROM CapsPay.Pa_Batch pb
                         INNER JOIN CapsPay.Tc_Timecard_Header tch
                             ON pb.Batch_Id = tch.Batch_Id
                                AND tch.Is_Deleted = 0
                         INNER JOIN CapsPay.vw_Tc_Expense tce
                             ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                                AND 0 = tce.Is_Deleted
                         INNER JOIN CapsPay.As_Expense_Definition exp_def
                             ON tce.Expense_Definition_Id = exp_def.Expense_Definition_Id
                                AND 0 = exp_def.Is_Deleted
                         INNER JOIN #tmp_batch_id tmp_pb
                             ON tmp_pb.Batch_Id = pb.Batch_Id
                     WHERE pb.Is_Deleted = 0
                     GROUP BY tch.Timecard_Header_Id,
                              exp_def.Expense_Code,
                              COALESCE(tce.Tk1_Val, '')
                 ) exp_agg
                 GROUP BY Timecard_Header_Id,
                          RowNumber,
                          AICP_Code,
                          Expense_Code)
            SELECT DISTINCT
                   tch.Timecard_Header_Id AS idtimecard_header,
                   cl.Client_Name,
                   cl.Am_Customer_Num,
                   CONCAT(   proj.Proj_Name,
                             (CASE
                                  WHEN ISNULL(proj.Job_Number, '') = '' THEN
                                      ''
                                  ELSE
                                      ' / '
                              END
                             ),
                             proj.Job_Number
                         ) AS Proj_Name,
                   proj.Description,
                   proj.Am_Job_Num,
                   pb.Batch_Id AS idbatch,
                   pb.Batch_Type,
                   pb.Batch_Description,
                   pb.Batch_Status,
                   pb.Pay_Date,
                   pb.Work_Start_Date,
                   pb.Am_Transaction_Num,
                   CONCAT(
                             (ISNULL(CONCAT(cl_emp.Last_Name, ', '), '')),
                             ISNULL(cl_emp.First_Name, ''),
                             IIF(corp.Eor_Loan_Out_Corp_Id IS NOT NULL,
                                 CONCAT(
                                           CHAR(10),
                                           corp.Corp_Name,
                                           ' - ',
                                           CASE
                                               WHEN corp.Fed_Id IS NULL THEN
                                                   ''
                                               ELSE
                                                   CONCAT('xxxxx', SUBSTRING(corp.Fed_Id, 6, 4))
                                           END
                                       ),
                                 ' ')
                         ) AS EmployeeName,
                   CONCAT('xxx-xx-', SUBSTRING(cl_emp.Ssn, 6, 4)) AS SSN,
                   cl_emp.Is_Corp_Ind,
                   proj_emp.Wcomp_Type_Code AS wcomp_type_code,
                   dept.Department_Name AS am_dept,
                   un.Union_Id AS union_id,
                   COALESCE(hire_loc.Hire_Location_Code, '') AS uj_code,
                   COALESCE(hire_loc.Hire_Location_Name, '') AS uj_name,
                   loc.Loc_Code,
                   CASE
                       WHEN loc_cnt.num_locs > 1 THEN
                           'Multiple'
                       ELSE
                           CONCAT(loc.Loc_Name, '-', proj_loc.Zip)
                   END AS loc_name,
                   loc.Loc_State,
                   COALESCE(tch.Pay_Rate, occ.Pay_Rate) AS pay_rate,
                   COALESCE(tch.Rate_Units, occ.Rate_Units) AS rate_units,
                   occ.Hourly_Pay_Rate,
                   occ.Hourly_Ot_Rate,
                   COALESCE(tch.Guarantee_Hours, occ.Guarantee_Hours) AS guarantee_hours,
                   COALESCE(tch.Guarantee_Days, occ.Guarantee_Days) AS guarantee_days,
                   tch.Start_Of_Week AS startOFWeek,
                   cont.[Contract_Name],
                   sched_occ.Occ_Code,
                   sched_occ.[Description] AS occ_description,
                   tch.Pay_Rate,
                   tch.Rate_Units,
                   tch.Hourly_Pay_Rate,
                   tch.Hourly_Ot_Rate,
                   tch.Total_Gross,
                   expense.CAR_Code,
                   ISNULL(CAR_Amount, 0) AS CAR_Amount,
                   expense.KIT1_Code,
                   ISNULL(KIT1_Amount, 0) AS KIT1_Amount,
                   expense.KIT2_Code,
                   ISNULL(KIT2_Amount, 0) AS KIT2_Amount,
                   expense.KIT3_Code,
                   ISNULL(KIT3_Amount, 0) AS KIT3_Amount,
                   expense.PD_Code,
                   ISNULL(PD_Amount, 0) AS PD_Amount,
                   expense.MIL_Code,
                   ISNULL(MIL_Amount, 0) AS MIL_Amount,
                   expense.OT_Code,
                   ISNULL(OT_Amount, 0) AS OT_Amount,
                   COALESCE(txt.comment, '') AS notesText,
                   '' AS fringe_pay_type_code_VAC,
                   '' AS fringe_costcode_VAC,
                   0.00 AS fringe_gross_VAC,
                   '' AS fringe_pay_type_code_HOL,
                   '' AS fringe_costcode_HOL,
                   0.00 AS fringe_gross_HOL,
                   '' AS fringe_pay_type_code_OTH,
                   '' AS fringe_costcode_OTH,
                   0.00 AS fringe_gross_OTH,
                   COALESCE(fringe_pay_type_code_PF, '') AS fringe_pay_type_code_PF,
                   COALESCE(fringe_costcode_PF, '') AS fringe_costcode_PF,
                   COALESCE(fringe_gross_PF, 0.00) AS fringe_gross_PF,
                   0.00 AS fringe_gross_ER,
                   CONCAT(
                             'Ref: Batch(',
                             RTRIM(LTRIM(CONVERT(VARCHAR(50), pb.Batch_Id))),
                             '),TC(',
                             RTRIM(LTRIM(CONVERT(VARCHAR(50), tch.Timecard_Header_Id))),
                             ')'
                         ) AS ID_Ref,
                   ISNULL(eor.Logo_Path, '') AS logo_path,
                   eor.Corp_Name AS eor_name,
                   eor.Fed_Id,
                   LA.Process_Center_Name AS LA_Process_Center_Name,
                   LA.Addr_Line_1 AS LA_Addr_Line_1,
                   LA.Addr_Line_2 AS LA_Addr_Line_2,
                   LA.Addr_City AS LA_Addr_City,
                   LA.Addr_State AS LA_Addr_State,
                   LA.Addr_Zip AS LA_Addr_Zip,
                   LA.Phone AS LA_phone,
                   CH.Process_Center_Name AS CH_Process_Center_Name,
                   CH.Addr_Line_1 AS CH_Addr_Line_1,
                   CH.Addr_Line_2 AS CH_Addr_Line_2,
                   CH.Addr_City AS CH_Addr_City,
                   CH.Addr_State AS CH_Addr_State,
                   CH.Addr_Zip AS CH_Addr_Zip,
                   CH.Phone AS CH_phone,
                   NY.Process_Center_Name AS NY_Process_Center_Name,
                   NY.Addr_Line_1 AS NY_Addr_Line_1,
                   NY.Addr_Line_2 AS NY_Addr_Line_2,
                   NY.Addr_City AS NY_Addr_City,
                   NY.Addr_State AS NY_Addr_State,
                   NY.Addr_Zip AS NY_Addr_Zip,
                   NY.Phone AS NY_phone,
                   IIF(expense.exp_timecard_header_id IS NOT NULL, 1, 0) AS Has_Expense
            FROM CapsPay.Tc_Timecard_Header tch
                INNER JOIN CapsPay.Pa_Batch pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND 0 = pb.Is_Deleted
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND 0 = proj.Is_Deleted
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND 0 = cl.Is_Deleted
                INNER JOIN CapsPay.Em_Project_Employee proj_emp
                    ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                       AND 0 = proj_emp.Is_Deleted
                INNER JOIN CapsPay.Em_Employee cl_emp
                    ON proj_emp.Employee_Id = cl_emp.Employee_Id
                       AND 0 = cl_emp.Is_Deleted
                INNER JOIN CapsPay.Em_Occupation occ
                    ON tch.Occupation_Id = occ.Occupation_Id
                       AND 0 = occ.Is_Deleted
                INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                    ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                       AND sched_occ.Is_Deleted = 0
                LEFT JOIN CapsPay.Su_Hire_Location hire_loc
                    ON proj_emp.Hire_Location_Id = hire_loc.Hire_Location_Id
                       AND 0 = hire_loc.Is_Deleted
                INNER JOIN CapsPay.Cl_Project_Location proj_loc
                    ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                       AND proj_loc.Is_Deleted = 0
                INNER JOIN CapsPay.Su_Location loc
                    ON tch.Location_Id = loc.Location_Id
                       AND 0 = loc.Is_Deleted
                INNER JOIN CapsPay.Hg_Schedule sched
                    ON proj_emp.Schedule_Id = sched.Schedule_Id
                       AND 0 = sched.Is_Deleted
                INNER JOIN CapsPay.Hg_Union_Contract un_cont
                    ON sched.Union_Contract_Id = un_cont.Union_Contract_Id
                       AND 0 = un_cont.Is_Deleted
                INNER JOIN CapsPay.Hg_Contract cont
                    ON cont.Contract_Id = un_cont.Contract_Id
                       AND cont.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Union_Local un
                    ON un_cont.Union_Local_Id = un.Union_Local_Id
                       AND 0 = un.Is_Deleted
                LEFT OUTER JOIN CapsPay.Cl_Department dept
                    ON dept.Department_Id = proj_emp.Department_Id
                       AND dept.Is_Deleted = 0
                INNER JOIN #tmp_batch_id tmp_pb
                    ON tmp_pb.Batch_Id = pb.Batch_Id
                LEFT JOIN
                (
                    SELECT st.Parent_Key AS timecard_header_id,
                           max_text_id.notes AS notes,
                           st.Comment AS comment
                    FROM CapsPay.Su_Text st
                        JOIN
                        (
                            SELECT st.Parent_Key,
                                   COUNT(*) AS notes,
                                   MAX(st.Text_Id) AS Text_Id
                            FROM CapsPay.Su_Text st
                                JOIN CapsPay.Tc_Timecard_Header tch
                                    ON st.Parent_Key = tch.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            WHERE st.Is_Deleted = 0
                                  AND (st.Parent_Table = 'TCH')
                                  AND LEN(RTRIM(LTRIM(st.Comment))) > 0
                                  AND CASE
                                          WHEN
                                          (
                                              (
                                                  st.Comment LIKE '%Timecard page number%'
                                                  AND st.Comment LIKE '%in payroll file'
                                              )
                                              OR st.Comment LIKE '%Timecard Review Notes:%'
                                          ) THEN
                                              1
                                          ELSE
                                              0
                                      END = 0
                            GROUP BY st.Parent_Key
                        ) AS max_text_id
                            ON max_text_id.Text_Id = st.Text_Id
                               AND max_text_id.Parent_Key = st.Parent_Key
                ) txt
                    ON txt.timecard_header_id = tch.Timecard_Header_Id
                LEFT JOIN
                (
                    SELECT Timecard_Header_Id AS exp_timecard_header_id,
                           MAX(CAR_Code) AS CAR_Code,
                           SUM(ISNULL(CAR_Amount, 0)) AS CAR_Amount,
                           MAX(KIT1_Code) AS KIT1_Code,
                           SUM(ISNULL(KIT1_Amount, 0)) AS KIT1_Amount,
                           MAX(KIT2_Code) AS KIT2_Code,
                           SUM(ISNULL(KIT2_Amount, 0)) AS KIT2_Amount,
                           MAX(KIT3_Code) AS KIT3_Code,
                           SUM(ISNULL(KIT3_Amount, 0)) AS KIT3_Amount,
                           MAX(PD_Code) AS PD_Code,
                           SUM(ISNULL(PD_Amount, 0)) AS PD_Amount,
                           MAX(MIL_Code) AS MIL_Code,
                           SUM(ISNULL(MIL_Amount, 0)) AS MIL_Amount,
                           MAX(OT_Code) AS OT_Code,
                           SUM(ISNULL(OT_Amount, 0)) AS OT_Amount
                    FROM expense
                    GROUP BY Timecard_Header_Id
                ) expense
                    ON tch.Timecard_Header_Id = expense.exp_timecard_header_id
                LEFT JOIN locCnt loc_cnt
                    ON tch.Timecard_Header_Id = loc_cnt.loc_cnttimecard_header_id
                LEFT JOIN pfGross fringe_PF
                    ON tch.Timecard_Header_Id = fringe_PF.fringe_PF_timecard_header_id
                INNER JOIN CapsPay.Aa_Eor eor
                    ON cl.Eor_Id = eor.Eor_Id
                       AND eor.Is_Deleted = 0
                LEFT JOIN CapsPay.Ax_Office LA
                    ON LA.Office_Id = 1 --office_abrev='LA'
                       AND LA.Is_Deleted = 0
                LEFT JOIN CapsPay.Ax_Office CH
                    ON CH.Office_Id = 6 --office_abrev'CH'
                       AND CH.Is_Deleted = 0
                LEFT JOIN CapsPay.Ax_Office NY
                    ON NY.Office_Id = 3 --office_abrev'NY'
                       AND NY.Is_Deleted = 0
                LEFT JOIN CapsPay.Eo_Eor_Employee emp
                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                       AND emp.Is_Deleted = 0
                LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
                    ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                       AND corp.Is_Deleted = 0
            WHERE tch.Is_Deleted = 0
                  AND pb.Is_Deleted = 0
                  AND
                  (
                      ((CASE
                            WHEN ISNULL(@P_Only_Flagged, 0) = 0 THEN
                                1
                            WHEN tch.Is_Flagged = @P_Only_Flagged THEN
                                1
                            ELSE
                                0
                        END
                       ) = 1
                      )
                      AND ((CASE
                                WHEN ISNULL(@P_Only_Having_Notes, 0) = 0 THEN
                                    1
                                WHEN txt.notes = @P_Only_Having_Notes THEN
                                    1
                                ELSE
                                    0
                            END
                           ) = 1
                          )
                      OR
                      (
                          IIF(@P_Only_Having_Notes = 1 AND txt.notes IS NOT NULL, 1, 0) = 1
                          OR IIF(@P_Only_Flagged = 1 AND tch.Is_Flagged = 1, 1, 0) = 1
                      )
                  )
                  AND ISNULL(tch.Timecard_Type_Id, '') <> 5
            ORDER BY EmployeeName,
                     tch.Start_Of_Week,
                     tch.Timecard_Header_Id;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO