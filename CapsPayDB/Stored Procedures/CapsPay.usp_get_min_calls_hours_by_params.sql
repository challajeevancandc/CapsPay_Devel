SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_min_calls_hours_by_params
    (
        @P_Contract_Id    INT,
        @P_Union_Local_Id INT,
        @P_Schedule_Id    INT,
        @P_OCC_Code       VARCHAR(20),
        @P_Work_Date      DATE
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY

            DECLARE @day_of_week VARCHAR(1) = DATEPART(WEEKDAY, @P_Work_Date);

            DROP TABLE IF EXISTS #mincallhoursbyoccupation;

            CREATE TABLE #mincallhoursbyoccupation
                (
                    minCallHours DECIMAL(9, 2),
                    updatedOn    DATETIME
                );

            INSERT INTO #mincallhoursbyoccupation
                (
                    minCallHours,
                    updatedOn
                )
                        SELECT
                                mincallassign.Min_Call_Hours AS minCallHours,
                                mincallassign.Updated_On     AS updatedOn
                        FROM
                                CapsPay.Hg_Min_Call_Assignment mincallassign WITH (NOLOCK)
                            INNER JOIN
                                CapsPay.Hg_Union_Contract      unioncont WITH (NOLOCK)
                                    ON unioncont.Union_Contract_Id = mincallassign.Union_Contract_Id
                                       AND unioncont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ax_Union_Local         un WITH (NOLOCK)
                                    ON unioncont.Union_Local_Id = un.Union_Local_Id
                                       AND un.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule            sched WITH (NOLOCK)
                                    ON sched.Schedule_Id = mincallassign.Schedule_Id
                                       AND unioncont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                                    ON schedocc.Schedule_Occupation_Id = mincallassign.Schedule_Occupation_Id
                                       AND schedocc.Is_Deleted = 0
                        WHERE
                                mincallassign.Is_Deleted = 0
                                AND unioncont.Contract_Id = @P_Contract_Id
                                AND un.Union_Local_Id = @P_Union_Local_Id
                                AND sched.Schedule_Id = @P_Schedule_Id
                                AND schedocc.Occ_Code = @P_OCC_Code
                                AND
                                    (
                                        ISNULL(mincallassign.Day_Of_Week, '') = ''
                                        OR mincallassign.Day_Of_Week = @day_of_week
                                    )
                        ORDER BY
                                ISNULL(mincallassign.Day_Of_Week, '') DESC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;

            --contract,union,schedule

            INSERT INTO #mincallhoursbyoccupation
                (
                    minCallHours,
                    updatedOn
                )
                        SELECT
                                mincallassign.Min_Call_Hours AS minCallHours,
                                mincallassign.Updated_On     AS updatedOn
                        FROM
                                CapsPay.Hg_Min_Call_Assignment mincallassign WITH (NOLOCK)
                            INNER JOIN
                                CapsPay.Hg_Union_Contract      unioncont WITH (NOLOCK)
                                    ON unioncont.Union_Contract_Id = mincallassign.Union_Contract_Id
                                       AND unioncont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ax_Union_Local         un WITH (NOLOCK)
                                    ON unioncont.Union_Local_Id = un.Union_Local_Id
                                       AND un.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Hg_Schedule            sched WITH (NOLOCK)
                                    ON sched.Schedule_Id = mincallassign.Schedule_Id
                                       AND unioncont.Is_Deleted = 0
                            LEFT OUTER JOIN
                                CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                                    ON schedocc.Schedule_Occupation_Id = mincallassign.Schedule_Occupation_Id
                                       AND schedocc.Is_Deleted = 0
                        WHERE
                                mincallassign.Is_Deleted = 0
                                AND (unioncont.Contract_Id = @P_Contract_Id)
                                AND (un.Union_Local_Id = @P_Union_Local_Id)
                                AND (sched.Schedule_Id = @P_Schedule_Id)
                                AND
                                    (
                                        ISNULL(mincallassign.Day_Of_Week, '') = ''
                                        OR mincallassign.Day_Of_Week = @day_of_week
                                    )
                                AND (schedocc.Occ_Code IS NULL)
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #mincallhoursbyoccupation
                            )
                        ORDER BY
                                ISNULL(mincallassign.Day_Of_Week, '') DESC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;

            --contract,union

            INSERT INTO #mincallhoursbyoccupation
                (
                    minCallHours,
                    updatedOn
                )
                        SELECT
                                mincallassign.Min_Call_Hours AS minCallHours,
                                mincallassign.Updated_On     AS updatedOn
                        FROM
                                CapsPay.Hg_Min_Call_Assignment mincallassign WITH (NOLOCK)
                            INNER JOIN
                                CapsPay.Hg_Union_Contract      unioncont WITH (NOLOCK)
                                    ON unioncont.Union_Contract_Id = mincallassign.Union_Contract_Id
                                       AND unioncont.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ax_Union_Local         un WITH (NOLOCK)
                                    ON unioncont.Union_Local_Id = un.Union_Local_Id
                                       AND un.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Hg_Schedule            sched WITH (NOLOCK)
                                    ON sched.Schedule_Id = mincallassign.Schedule_Id
                                       AND unioncont.Is_Deleted = 0
                            LEFT OUTER JOIN
                                CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                                    ON schedocc.Schedule_Occupation_Id = mincallassign.Schedule_Occupation_Id
                                       AND schedocc.Is_Deleted = 0
                        WHERE
                                mincallassign.Is_Deleted = 0
                                AND (unioncont.Contract_Id = @P_Contract_Id)
                                AND (un.Union_Local_Id = @P_Union_Local_Id)
                                AND
                                    (
                                        ISNULL(mincallassign.Day_Of_Week, '') = ''
                                        OR mincallassign.Day_Of_Week = @day_of_week
                                    )
                                AND (sched.Schedule_Id IS NULL)
                                AND (schedocc.Occ_Code IS NULL)
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #mincallhoursbyoccupation
                            )
                        ORDER BY
                                ISNULL(mincallassign.Day_Of_Week, '') DESC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;

            --contract

            INSERT INTO #mincallhoursbyoccupation
                (
                    minCallHours,
                    updatedOn
                )
                        SELECT
                                mincallassign.Min_Call_Hours AS minCallHours,
                                mincallassign.Updated_On     AS updatedOn
                        FROM
                                CapsPay.Hg_Min_Call_Assignment mincallassign WITH (NOLOCK)
                            LEFT JOIN
                                CapsPay.Hg_Union_Contract      unioncont WITH (NOLOCK)
                                    ON unioncont.Union_Contract_Id = mincallassign.Union_Contract_Id
                                       AND unioncont.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Ax_Union_Local         un WITH (NOLOCK)
                                    ON unioncont.Union_Local_Id = un.Union_Local_Id
                                       AND un.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Hg_Schedule            sched WITH (NOLOCK)
                                    ON sched.Schedule_Id = mincallassign.Schedule_Id
                                       AND unioncont.Is_Deleted = 0
                            LEFT OUTER JOIN
                                CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                                    ON schedocc.Schedule_Occupation_Id = mincallassign.Schedule_Occupation_Id
                                       AND schedocc.Is_Deleted = 0
                        WHERE
                                mincallassign.Is_Deleted = 0
                                AND (mincallassign.Contract_Id = @P_Contract_Id)
                                AND
                                    (
                                        ISNULL(mincallassign.Day_Of_Week, '') = ''
                                        OR mincallassign.Day_Of_Week = @day_of_week
                                    )
                                AND (un.Union_Local_Id IS NULL)
                                AND (sched.Schedule_Id IS NULL)
                                AND (schedocc.Occ_Code IS NULL)
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #mincallhoursbyoccupation
                            )
                        ORDER BY
                                ISNULL(mincallassign.Day_Of_Week, '') DESC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;


            SELECT
                minCallHours,
                updatedOn
            FROM
                #mincallhoursbyoccupation;

        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;