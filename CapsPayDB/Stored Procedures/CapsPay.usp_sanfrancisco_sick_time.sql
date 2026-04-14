
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_sanfrancisco_sick_time] @P_Invoice_Group_Ids VARCHAR(MAX),
                                              @P_User_Id  INT,
										      @P_Is_Reversal BIT
AS
  SET NOCOUNT ON;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN

  BEGIN TRY

DROP TABLE IF EXISTS #tmp;
DECLARE @SickRuleFT INT =
            (
                SELECT
                    Rule_Id
                FROM
                    CapsPay.Sick_Time_Accrual_Rule
                WHERE
                    Is_Active      = 1
                    AND Rule_Name  = 'SF PUBLIC HEALTH EMERGENCY LEAVE'
                    AND Is_Deleted = 0
            );

SELECT cl.Client_Id,
        tch.Eor_Employee_Id,
        tcg.Work_State,
        'SAN FRANCISCO'                      AS City,
        0                                    AS Total_Worked_Hours,
        0                                    AS Total_Sick_Time_Available,
        SUM(CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE())
		THEN tcg.Sick_Time_Hours
		ELSE 0 END)                     AS Total_Sick_Time_Taken,
        MAX(tcg.Work_End_Date)               AS Last_Worked_Date,
        MAX(ps.Pay_Date)                     AS Last_Paid_Date,
        CONVERT(DATE, NULL)                  AS Rehire_Date,
        CONVERT(DATE, GETDATE())             AS last_run_date,
        0                                    AS Num_Worked_Days,
        1                                    AS Is_Eligible,
        SUM(CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE())
		THEN 0
		ELSE tcg.Sick_Time_Hours END)                                    AS Prev_Year_Sick_Time_Available,
        0                                    AS Partial_Hours,
        @SickRuleFT                          AS Rule_Id,
        0                                    AS Is_Deleted,
        0                                    AS Processed_Week_Number,
        NULL                                 AS tmp_Id,
        NULL                                 AS All_Years_Worked_Hours,
        CONVERT(DATE, NULL)                  AS First_Worked_Date,
        cl.Am_Customer_Num,
        0                                    AS Is_Covid_Sick_Time,
        tcg.Pay_Type_Id,
        ''                                   AS Employee_Work_Type,
        'Available SF Emergency Leave Hours' AS Verbiage
INTO
        #tmp
FROM
        CapsPay.Pa_Batch               pb
    JOIN
        CapsPay.Tc_Timecard_Header     tch
            ON tch.Batch_Id                    = pb.Batch_Id
               AND  tch.Is_Deleted             = 0
    JOIN
        CapsPay.Tc_Timecard_Gross      tcg
            ON tcg.Timecard_Header_Id          = tch.Timecard_Header_Id
               AND  tcg.Is_Deleted             = 0
    JOIN
        CapsPay.Cl_Project             proj
            ON proj.Project_Id                 = pb.Project_Id
               AND  proj.Is_Deleted            = 0
    JOIN
        CapsPay.Cl_Client              cl
            ON cl.Client_Id                    = proj.Client_Id
               AND  cl.Is_Deleted              = 0
    JOIN
        CapsPay.Ps_Pay_Sheet        ps
            ON ps.Pay_Sheet_Id              = tch.Pay_Sheet_Id
               AND  ps.Is_Deleted           = 0
    JOIN
        CapsPay.Pr_Invoice_Group    ig
            ON ig.Invoice_Group_Id          = ps.Invoice_Group_Id
               AND  ig.Is_Deleted           = 0
    JOIN
        CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
               AND  proj_loc.Is_Deleted     = 0
WHERE
        pb.Is_Deleted                = 0
		AND tch.Is_Sick_Time_Processed=0
        AND tcg.Work_State           = 'CA'
        AND tcg.Pay_Type IN (
                                '675'
                            )
        AND ig.Invoice_Group_Id = @P_Invoice_Group_Ids
        AND EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Sick_Time_City_Zip_Code_Mapping sick_zip
        WHERE
            sick_zip.State    = 'CA'
            AND sick_zip.City = 'SAN FRANCISCO'
            AND proj_loc.Zip
            BETWEEN sick_zip.zip_from
            AND     sick_zip.zip_to
    )
GROUP BY cl.Client_Id,
        tch.Eor_Employee_Id,
        tcg.Work_State,
        cl.Am_Customer_Num,
        --rule_id,
        tcg.Pay_Type_Id
HAVING 
    SUM(CASE 
            WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE()) 
            THEN tcg.Sick_Time_Hours 
            ELSE 0 
        END) != 0;

UPDATE
        sp
SET sp.Total_Sick_Time_Taken=ISNULL(sp.Total_Sick_Time_Taken,0)+ISNULL(a.Total_Sick_Time_Taken,0),
        sp.prev_year_sick_time_available=ISNULL(sp.prev_year_sick_time_available,0)-ISNULL(a.prev_year_sick_time_available,0),
        sp.Last_Worked_Date = a.Last_Worked_Date,
        sp.Last_Paid_Date = a.Last_Paid_Date,
        sp.Last_Run_Date = a.last_run_date,
        sp.Updated_By   = @P_User_Id,
        sp.Updated_On   = GETDATE()
FROM
        CapsPay.Sick_Time_Accrual_Processed_Data sp
    JOIN
        #tmp                                     a
            ON a.Client_Id            = sp.Client_Id
               AND  a.Eor_Employee_Id = sp.Eor_Employee_Id
               AND  sp.rule_id        = a.Rule_Id
               AND  a.Pay_Type_Id     = sp.Pay_Type_Id




INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        tmp_id,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage,
        Updated_By,
        Updated_On
    )
            SELECT
                Client_Id,
                Eor_Employee_Id,
                Work_State,
                City,
                Total_Worked_Hours,
                Total_Sick_Time_Available,
                Total_Sick_Time_Taken,
                Last_Worked_Date,
                Last_Paid_Date,
                Rehire_Date,
                last_run_date,
                Num_Worked_Days,
                Is_Eligible,
                Prev_Year_Sick_Time_Available,
                Partial_Hours,
                Rule_Id,
                Is_Deleted,
                Processed_Week_Number,
                tmp_Id,
                All_Years_Worked_Hours,
                First_Worked_Date,
                Am_Customer_Num,
                Is_Covid_Sick_Time,
                Pay_Type_Id,
                Employee_Work_Type,
                Verbiage,
                @P_User_Id,
                GETDATE()
            FROM
                #tmp a
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Sick_Time_Accrual_Processed_Data sp
                    WHERE
                        a.Client_Id           = sp.Client_Id
                        AND a.Eor_Employee_Id = sp.Eor_Employee_Id
                        AND a.Rule_Id         = sp.rule_id 
                        AND a.Pay_Type_Id     = sp.Pay_Type_Id
                        AND rule_id IN (
                                           @SickRuleFT
                                       )
                );


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage,
        Updated_By,
        Updated_On
    )
            SELECT
                    sp.Client_Id,
                    sp.Eor_Employee_Id,
                    sp.Work_State,
                    sp.City,
                    sp.Total_Worked_Hours,
                    sp.Total_Sick_Time_Availble,
                    sp.Total_Sick_Time_Taken,
                    sp.Last_Worked_Date,
                    sp.Last_Paid_Date,
                    sp.Rehire_Date,
                    sp.Last_Run_Date,
                    sp.Num_Worked_Days,
                    sp.Is_Eligible,
                    sp.prev_year_sick_time_available,
                    sp.partial_hours,
                    sp.rule_id,
                    sp.is_deleted,
                    sp.processed_week_number,
                    sp.All_Years_Worked_Hours,
                    sp.First_Worked_Date,
                    sp.Am_Customer_Num,
                    sp.Is_Covid_Sick_Time,
                    sp.Pay_Type_Id,
                    sp.Employee_Work_Type,
                    sp.Verbiage,
                    @P_User_Id,
                    GETDATE()
            FROM
                    CapsPay.Sick_Time_Accrual_Processed_Data sp
                JOIN
                    #tmp
                        ON #tmp.Client_Id            = sp.Client_Id
                           AND  #tmp.Eor_Employee_Id = sp.Eor_Employee_Id
            WHERE
                    sp.Last_Run_Date = CONVERT(DATE, GETDATE())
                    AND sp.rule_id IN (
                                       @SickRuleFT
                                   );
    END TRY

      BEGIN CATCH
            ROLLBACK TRAN;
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
        END CATCH;
  END;