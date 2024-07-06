SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE CapsPay.get_timecard_header_status_data @P_Timecard_Header_Id VARCHAR(MAX)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        CREATE TABLE #tmp_timecard_header_id
            (
                Timecard_Header_Id BIGINT primary key
            );

        INSERT INTO #tmp_timecard_header_id
                    SELECT
                        value
                    FROM
                        STRING_SPLIT(@P_Timecard_Header_Id, ',');
        
        SELECT
            tch.Timecard_Header_Id AS timecardHeaderId,
            tch.Status             AS timecardStatus,
            tch.Paid_Gross         AS paidGross,
            tch.Total_Gross        AS totalGross,
			tch.is_calc_error AS batchErrorCount
        FROM
            CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_timecard_header_id tmp
                ON tch.Timecard_Header_Id = tmp.Timecard_Header_Id
        WHERE
            tch.Is_Deleted = 0 AND (tch.Status = 3 OR tch.Status = 4) -- 1 = queue, 2 = running, 3 = processed, 4 = errored
    END;



