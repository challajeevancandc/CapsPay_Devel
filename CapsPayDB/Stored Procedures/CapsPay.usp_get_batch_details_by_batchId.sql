SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_batch_details_by_batchId]
    @P_Batch_Id  BIGINT,
    @P_Output_Id TINYINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



        IF ISNULL(@P_Batch_Id, 0) = 0
            RETURN;
        IF (@P_Output_Id = 1)
            BEGIN

                ;WITH batchTotals
                 AS (   SELECT
                            @P_Batch_Id AS batch_Id,
                            SUM(COALESCE(pb.Total_Gross, 0) + COALESCE(pb.Total_Expenses, 0)
                                + COALESCE(pb.Total_Otherpay, 0)
                               )        AS batchTotal
                        FROM
                            CapsPay.Tc_Timecard_Header pb WITH (NOLOCK)
                        WHERE
                            pb.Batch_Id = @P_Batch_Id
							and Is_Deleted=0)
                SELECT  DISTINCT
                        pb.Batch_Description        AS batchDescription,
                        pb.Project_Location_Id      AS projectLocationId,
                        pb.Work_Start_Date          AS workStartDate,
                        CASE
                            WHEN pb.Batch_Status LIKE '%-ING'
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
                            WHEN ig.Is_Ready_To_Print = 1
                                THEN
                                'READY TO PRINT'
                            WHEN ig.Is_Checks_Printed = 1
                                THEN
                                'Invoiced-cp'
                            WHEN ig.Is_Finalized = 1
                                THEN
                                'Invoiced'
                            ELSE
                                ig.Status
                        END                         AS Batchstatus,
                        pb.Is_Deleted               AS isDeleted,
                        pb.Project_Id               AS projectId,
                        ISNULL(bt.batchTotal, 0.00) AS batchTotal,
						ISNULL(pb.Estimated_Gross, 0) AS estimatedGross,
						ISNULL(pb.Expected_Timecard_Count, 0) AS expectedTimecardCount,
						fi.File_Reference_Id        AS importFileReference,
						pb.Source                   AS source
                FROM
                        CapsPay.Pa_Batch         pb
                    LEFT JOIN
                        batchTotals              bt
                            ON pb.Batch_Id = bt.batch_Id
                    LEFT OUTER JOIN
                        CapsPay.Pr_Invoice       inv
                            ON pb.Invoice_Id = inv.Invoice_Id
                               AND inv.Is_Deleted = 0
                    LEFT OUTER JOIN
                        CapsPay.Pr_Invoice_Group ig
                            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                               AND ig.Is_Deleted = 0
                    OUTER APPLY (
                        SELECT TOP 1 File_Reference_Id
                        FROM CapsPay.File_Input
                        WHERE Batch_Id = pb.Batch_Id
                          AND Is_Deleted = 0
                          AND File_Reference_Id IS NOT NULL
                        ORDER BY Created_On DESC
                    ) fi
                WHERE
                        pb.Batch_Id = @P_Batch_Id;
            END;

        IF (@P_Output_Id = 2)
            BEGIN
                SELECT DISTINCT
                       Shoot_Date      AS shootDate,
                       Work_Zone       AS workZone,
                       Crew_Call_Time  AS crewCallTime,
                       Is_Ndb_Flag     AS isNdbFlag,
                       Is_Walking_Meal AS isWalkingMeal,
                       Is_Grace_Meal1  AS isGraceMeal1,
                       Is_Grace_Meal2  AS isGraceMeal2,
                       Is_Grace_Wrap   AS isGraceWrap
                FROM
                       CapsPay.Pa_Batch_Defaults
                WHERE
                       Batch_Id = @P_Batch_Id
                       AND Is_Deleted = 0
                ORDER BY
                       Shoot_Date;
            END;


    END;

GO


