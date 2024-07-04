SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE CapsPay.get_timeCard_header_status_data @P_Timecard_Header_Id VARCHAR(8000)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        CREATE TABLE #tmp_timecard_header_id
            (
                Timecard_Header_Id BIGINT
            );

        INSERT INTO #tmp_timecard_header_id
                    SELECT
                        value
                    FROM
                        STRING_SPLIT(@P_Timecard_Header_Id, ',');


        SELECT
            Timecard_Header_Id AS timecardHeaderId,
            Status             AS timecardStatus,
            Paid_Gross         AS paidGross,
            Total_Gross        AS totalGross,
			is_calc_error AS batchErrorCount
        FROM
            CapsPay.Tc_Timecard_Header tch
        WHERE
            tch.Is_Deleted = 0
            AND tch.Timecard_Header_Id IN
                    (
                        SELECT
                            Timecard_Header_Id
                        FROM
                            #tmp_timecard_header_id
                    );

    END;