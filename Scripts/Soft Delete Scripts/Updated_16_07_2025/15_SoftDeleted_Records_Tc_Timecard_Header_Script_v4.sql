/*
1) rename default constraints
2) rename primary and Fk key constaint
3) rename table
4) create table with primary key constaint and default constaint(no indexes)
5) insert data from backup table joined with temp table on id column
6) verify records count
7) create remaining indexes on the table
8) perform smoke testing
*/

-- 1.) provide a screen shot of below query results before running the script in reespetive instance (Line no 22 to 30)
-- 2.) Run step 1 to 5 in one go (Line no 36 to 705 )
-- 3.) if step 2 is sucess , please run 6 and 7 steps (Line no 712 to 1614 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance
*/

SELECT
    YEAR(ISNULL(Created_On, Updated_On)) AS Created_Year,
    Is_Deleted,
    COUNT(*)                             AS Record_Counts
FROM
    CapsPay.Tc_Timecard_Header WITH (NOLOCK)
GROUP BY
    YEAR(ISNULL(Created_On, Updated_On)),
    Is_Deleted;

/*
2.) Run step 1 to 5 in one go
*/

BEGIN TRY


    BEGIN TRAN movetablerecords;

    --1) rename default constraints
    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Day'))
    AND type IN ('TR','SQ','FN','TT','S', 'D', 'IT','SO','F', 'PK','P', 'U', 'TF','UQ','V')
    
    */

    --DF__Tc_Timeca__Is_Au__24A2230A
    EXEC sp_rename
        'CapsPay.DF__Tc_Timeca__Is_Au__24A2230A',
        'DF__Tc_Timeca__Bkp_Is_Au__24A2230A';

    --DF__tc_timeca__Is_Re__07B0134A
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Is_Re__07B0134A',
        'DF__tc_timeca__Bkp_Is_Re__07B0134A';

    --DF__tc_timeca__Is_Re__08A43783
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Is_Re__08A43783',
        'DF__tc_timeca__Bkp_Is_Re__08A43783';

    --DF__tc_timeca__Work___09985BBC
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___09985BBC',
        'DF__tc_timeca__Bkp_Work___09985BBC';

    --DF_Tc_Timecard_Header_Estimated_Gross
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Estimated_Gross',
        'DF_Tc_Timecard_Header_Bkp_Estimated_Gross';

    --DF__tc_timeca__Work___0A8C7FF5
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___0A8C7FF5',
        'DF__tc_timeca__Bkp_Work___0A8C7FF5';

    --DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week',
        'DF_Tc_Timecard_Header_Bkp_Is_Allow_Partial_Work_Week';

    --DF__tc_timeca__Work___0B80A42E
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___0B80A42E',
        'DF__tc_timeca__Bkp_Work___0B80A42E';

    --DF_Tc_Timecard_Header_Is_Deductions_Calced
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_Deductions_Calced',
        'DF_Tc_Timecard_Header_Bkp_Is_Deductions_Calced';

    --DF__tc_timeca__Work___0C74C867
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___0C74C867',
        'DF__tc_timeca__Bkp_Work___0C74C867';

    --DF_Tc_Timecard_Header_Is_Fringes_Calced
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_Fringes_Calced',
        'DF_Tc_Timecard_Header_Bkp_Is_Fringes_Calced';

    --DF__tc_timeca__Work___0D68ECA0
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___0D68ECA0',
        'DF__tc_timeca__Bkp_Work___0D68ECA0';

    --DF_Tc_Timecard_Header_Is_New_Commercial
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_New_Commercial',
        'DF_Tc_Timecard_Header_Bkp_Is_New_Commercial';

    --DF__tc_timeca__Work___0E5D10D9
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___0E5D10D9',
        'DF__tc_timeca__Bkp_Work___0E5D10D9';

    --DF_Tc_Timecard_Header_Is_No_Pension
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_No_Pension',
        'DF_Tc_Timecard_Header_Bkp_Is_No_Pension';

    --DF__tc_timeca__Work___0F513512
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___0F513512',
        'DF__tc_timeca__Bkp_Work___0F513512';

    --DF_Tc_Timecard_Header_Is_Pay_Premium_Ot
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_Pay_Premium_Ot',
        'DF_Tc_Timecard_Header_Bkp_Is_Pay_Premium_Ot';

    --DF__tc_timeca__Work___1045594B
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Work___1045594B',
        'DF__tc_timeca__Bkp_Work___1045594B';

    --DF_Tc_Timecard_Header_Ot_Premium_Based_On
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Ot_Premium_Based_On',
        'DF_Tc_Timecard_Header_Bkp_Ot_Premium_Based_On';

    --DF__tc_timeca__Is_Cf__11397D84
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Is_Cf__11397D84',
        'DF__tc_timeca__Bkp_Is_Cf__11397D84';

    --DF_Tc_Timecard_Header_Total_Expenses
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Total_Expenses',
        'DF_Tc_Timecard_Header_Bkp_Total_Expenses';

    --DF__tc_timeca__Is_Si__122DA1BD
    EXEC sp_rename
        'CapsPay.DF__tc_timeca__Is_Si__122DA1BD',
        'DF__tc_timeca__Bkp_Is_Si__122DA1BD';

    --DF_Tc_Timecard_Header_Total_Gross
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Total_Gross',
        'DF_Tc_Timecard_Header_Bkp_Total_Gross';

    --DF__Tc_Timeca__Is_Si__3A716898
    EXEC sp_rename
        'CapsPay.DF__Tc_Timeca__Is_Si__3A716898',
        'DF__Tc_Timeca__Bkp_Is_Si__3A716898';

    --DF_Tc_Timecard_Header_Rounded_Gross
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Rounded_Gross',
        'DF_Tc_Timecard_Header_Bkp_Rounded_Gross';

    --DF_Tc_Timecard_Header_Is_Rework_Required
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Is_Rework_Required',
        'DF_Tc_Timecard_Header_Bkp_Is_Rework_Required';

    --DF_Tc_Timecard_Header_Paid_Gross
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Header_Paid_Gross',
        'DF_Tc_Timecard_Header_Bkp_Paid_Gross';


    --2) rename primary key and Fk constraints

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    --FK_Tc_Timecard_Header_Prev_Timecard_Type_Id_Tc_Timecard_Type
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Prev_Timecard_Type_Id_Tc_Timecard_Type',
        'FK_Tc_Timecard_Header_Bkp_Prev_Timecard_Type_Id_Tc_Timecard_Type';

    --FK_Tc_Timecard_Header_Timecard_Type_Id_Tc_Timecard_Type
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Timecard_Type_Id_Tc_Timecard_Type',
        'FK_Tc_Timecard_Header_Bkp_Timecard_Type_Id_Tc_Timecard_Type';

    --FK_Tc_Timecard_Header_Union_Local_Id_Ax_Union_Local
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Union_Local_Id_Ax_Union_Local',
        'FK_Tc_Timecard_Header_Bkp_Union_Local_Id_Ax_Union_Local';

    --FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header',
        'FK_Tc_Timecard_Header_Bkp_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header';

    --FK_Tc_Timecard_Header_Batch_Id_Pa_Batch
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Batch_Id_Pa_Batch',
        'FK_Tc_Timecard_Header_Bkp_Batch_Id_Pa_Batch';

    --FK_Tc_Timecard_Header_Contract_Id_Hg_Contract
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Contract_Id_Hg_Contract',
        'FK_Tc_Timecard_Header_Bkp_Contract_Id_Hg_Contract';

    --FK_Tc_Timecard_Header_Eor_Employee_Id_Eo_Eor_Employee
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Eor_Employee_Id_Eo_Eor_Employee',
        'FK_Tc_Timecard_Header_Bkp_Eor_Employee_Id_Eo_Eor_Employee';

    --FK_Tc_Timecard_Header_Hire_Location_Id_Su_Hire_Location
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Hire_Location_Id_Su_Hire_Location',
        'FK_Tc_Timecard_Header_Bkp_Hire_Location_Id_Su_Hire_Location';


    --FK_Tc_Timecard_Header_Occupation_Id_Em_Occupation
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Occupation_Id_Em_Occupation',
        'FK_Tc_Timecard_Header_Bkp_Occupation_Id_Em_Occupation';

    --FK_Tc_Timecard_Header_Project_Employee_Id_Em_Project_Employee
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Project_Employee_Id_Em_Project_Employee',
        'FK_Tc_Timecard_Header_Bkp_Project_Employee_Id_Em_Project_Employee';

    --FK_Tc_Timecard_Header_Project_Location_Id_Cl_Project_Location
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Project_Location_Id_Cl_Project_Location',
        'FK_Tc_Timecard_Header_Bkp_Project_Location_Id_Cl_Project_Location';

    --FK_Tc_Timecard_Header_Location_Id_Su_Location
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Location_Id_Su_Location',
        'FK_Tc_Timecard_Header_Bkp_Location_Id_Su_Location';

    --FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet
    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet',
        'FK_Tc_Timecard_Header_Bkp_Pay_Sheet_Id_Ps_Pay_Sheet';

    --PK_Tc_Timecard_Header
    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Header',
        'PK_Tc_Timecard_Header_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Header',
        'Tc_Timecard_Header_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Header]
        (
            [Timecard_Header_Id]                [BIGINT]         NOT NULL IDENTITY(2631009, 1)NOT FOR REPLICATION,
            [Location_Id]                       [SMALLINT]       NULL,
            [Project_Location_Id]               [INT]            NULL,
            [Client_Prod_Job_Num_Id]            [INT]            NULL,
            [Created_By]                        [INT]            NULL,
            [Start_Of_Week]                     [DATE]           NULL,
            [Contract_Id]                       [INT]            NULL,
            [Is_No_Pension]                     [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_No_Pension]
                    DEFAULT ((0)),
            [Occupation_Id]                     [INT]            NULL,
            [Pay_Rate]                          [DECIMAL](16, 6) NULL,
            [Rate_Units]                        [VARCHAR](3)     COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Hourly_Pay_Rate]                   [DECIMAL](16, 6) NULL,
            [Is_Pay_Premium_Ot]                 [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_Pay_Premium_Ot]
                    DEFAULT ((0)),
            [Ot_Premium_Based_On]               [DECIMAL](6, 4)  NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Ot_Premium_Based_On]
                    DEFAULT ((0.0000)),
            [Hourly_Ot_Rate]                    [DECIMAL](16, 6) NULL,
            [Prior_Period_Work_Days]            [INT]            NULL,
            [Is_Override_Consec_Days]           [BIT]            NULL,
            [Guarantee_Hours]                   [DECIMAL](5, 2)  NULL,
            [Guarantee_Days]                    [SMALLINT]       NULL,
            [Min_Call_Hrs]                      [DECIMAL](5, 2)  NULL,
            [Is_Payout_Holiday]                 [BIT]            NULL,
            [Is_Payout_Vacation]                [BIT]            NULL,
            [Is_Payout_Ot_Only]                 [BIT]            NULL,
            [Is_Payout_St_Only]                 [BIT]            NULL,
            [Total_Gross]                       [DECIMAL](20, 2) NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Total_Gross]
                    DEFAULT ((0.00)),
            [Total_Expenses]                    [DECIMAL](20, 2) NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Total_Expenses]
                    DEFAULT ((0.00)),
            [Total_Otherpay]                    [DECIMAL](20, 2) NULL,
            [Estimated_Gross]                   [DECIMAL](20, 2) NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Estimated_Gross]
                    DEFAULT ((0.00)),
            [Pay_Freq]                          [VARCHAR](10)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Voucher_Number]                    [VARCHAR](15)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_New_Commercial]                 [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_New_Commercial]
                    DEFAULT ((0)),
            [Hire_Location_Id]                  [SMALLINT]       NULL,
            [Is_Allow_Partial_Work_Week]        [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week]
                    DEFAULT ((0)),
            [Pay_Sheet_Id]                      [BIGINT]         NULL,
            [Is_Deductions_Calced]              [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_Deductions_Calced]
                    DEFAULT ((0)),
            [Is_Fringes_Calced]                 [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_Fringes_Calced]
                    DEFAULT ((0)),
            [Temp_Id]                           [BIGINT]         NULL,
            [Is_Deleted]                        [SMALLINT]       NULL,
            [Update_Count]                      [INT]            NULL,
            [Updated_On]                        [DATETIME]       NULL,
            [Updated_By]                        [INT]            NULL,
            [Batch_Id]                          [BIGINT]         NULL,
            [Project_Employee_Id]               [INT]            NULL,
            [Eor_Employee_Id]                   [INT]            NULL,
            [Timecard_Header_Adjusted_From_Id]  [BIGINT]         NULL,
            [Is_Reduce_Fwt_To_Avoid_Recoup]     [BIT]            NULL
                CONSTRAINT [DF__tc_timeca__Is_Re__07B0134A]
                    DEFAULT ((1)),
            [Is_Reduce_Swt_To_Avoid_Recoup]     [BIT]            NULL
                CONSTRAINT [DF__tc_timeca__Is_Re__08A43783]
                    DEFAULT ((1)),
            [Resident_Geocode]                  [VARCHAR](40)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Work_Period_D]                     [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___09985BBC]
                    DEFAULT ((0)),
            [Work_Period_W]                     [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___0A8C7FF5]
                    DEFAULT ((0)),
            [Work_Period_Bw]                    [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___0B80A42E]
                    DEFAULT ((0)),
            [Work_Period_Sm]                    [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___0C74C867]
                    DEFAULT ((0)),
            [Work_Period_M]                     [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___0D68ECA0]
                    DEFAULT ((0)),
            [Work_Period_Q]                     [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___0E5D10D9]
                    DEFAULT ((0)),
            [Work_Period_Sa]                    [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___0F513512]
                    DEFAULT ((0)),
            [Work_Period_A]                     [INT]            NULL
                CONSTRAINT [DF__tc_timeca__Work___1045594B]
                    DEFAULT ((0)),
            [Check_Memo]                        [VARCHAR](45)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Is_Flagged]                        [BIT]            NULL,
            [Is_Cfwt_Exempt]                    [BIT]            NULL
                CONSTRAINT [DF__tc_timeca__Is_Cf__11397D84]
                    DEFAULT ((0)),
            [Is_Sick_Time_Accrual]              [BIT]            NULL
                CONSTRAINT [DF__tc_timeca__Is_Si__122DA1BD]
                    DEFAULT ((1)),
            [Union_Local_Id]                    [INT]            NULL,
            [Timecard_Type_Id]                  [TINYINT]        NULL,
            [Prev_Timecard_Type_Id]             [TINYINT]        NULL,
            [Is_Calc_Error]                     [BIT]            NULL,
            [Timecard_Header_Overriden_From_Id] [BIGINT]         NULL,
            [Is_Sick_Time_Processed]            [BIT]            NOT NULL
                CONSTRAINT [DF__Tc_Timeca__Is_Si__3A716898]
                    DEFAULT ((0)),
            [Created_On]                        [DATETIME]       NULL,
            [Is_Auto]                           [BIT]            NOT NULL
                CONSTRAINT [DF__Tc_Timeca__Is_Au__24A2230A]
                    DEFAULT ((0)),
            [Tc_Automation_Tracking_Id]         VARCHAR(100)     NULL,
            [Tc_Doc_Page_Num]                   VARCHAR(20)      NULL,
            [Is_Rework_Required]                TINYINT          NOT NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Is_Rework_Required]
                    DEFAULT ((0)),
            [Total_Weekly_Mps]                  INT              NULL,
            [Rounded_Gross]                     DECIMAL(2, 2)    NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Rounded_Gross]
                    DEFAULT ((0.00)),
            [Last_Name]                         [VARCHAR](50)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [First_Name]                        [VARCHAR](50)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Ssn]                               [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Coi_Expire_Email_Sent_On]          [DATETIME]       NULL,
            [Source]                            VARCHAR(50)      NULL,
            [Paid_Gross]                        DECIMAL(20, 2)   NULL
                CONSTRAINT [DF_Tc_Timecard_Header_Paid_Gross]
                    DEFAULT ((0.00)),
            [Status]                            TINYINT          NULL,
            [Is_Batch_Default]                  BIT              NULL
        ) ON [PRIMARY];

   

    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Header ON;
    INSERT INTO CapsPay.Tc_Timecard_Header
        (
            Timecard_Header_Id,
            Location_Id,
            Project_Location_Id,
            Client_Prod_Job_Num_Id,
            Created_By,
            Start_Of_Week,
            Contract_Id,
            Is_No_Pension,
            Occupation_Id,
            Pay_Rate,
            Rate_Units,
            Hourly_Pay_Rate,
            Is_Pay_Premium_Ot,
            Ot_Premium_Based_On,
            Hourly_Ot_Rate,
            Prior_Period_Work_Days,
            Is_Override_Consec_Days,
            Guarantee_Hours,
            Guarantee_Days,
            Min_Call_Hrs,
            Is_Payout_Holiday,
            Is_Payout_Vacation,
            Is_Payout_Ot_Only,
            Is_Payout_St_Only,
            Total_Gross,
            Total_Expenses,
            Total_Otherpay,
            Estimated_Gross,
            Pay_Freq,
            Voucher_Number,
            Is_New_Commercial,
            Hire_Location_Id,
            Is_Allow_Partial_Work_Week,
            Pay_Sheet_Id,
            Is_Deductions_Calced,
            Is_Fringes_Calced,
            Temp_Id,
            Is_Deleted,
            Update_Count,
            Updated_On,
            Updated_By,
            Batch_Id,
            Project_Employee_Id,
            Eor_Employee_Id,
            Timecard_Header_Adjusted_From_Id,
            Is_Reduce_Fwt_To_Avoid_Recoup,
            Is_Reduce_Swt_To_Avoid_Recoup,
            Resident_Geocode,
            Work_Period_D,
            Work_Period_W,
            Work_Period_Bw,
            Work_Period_Sm,
            Work_Period_M,
            Work_Period_Q,
            Work_Period_Sa,
            Work_Period_A,
            Check_Memo,
            Is_Flagged,
            Is_Cfwt_Exempt,
            Is_Sick_Time_Accrual,
            Union_Local_Id,
            Timecard_Type_Id,
            Prev_Timecard_Type_Id,
            Is_Calc_Error,
            Timecard_Header_Overriden_From_Id,
            Is_Sick_Time_Processed,
            Created_On,
            Is_Auto,
            Tc_Automation_Tracking_Id,
            Tc_Doc_Page_Num,
            Is_Rework_Required,
            Total_Weekly_Mps,
            Rounded_Gross,
            Last_Name,
            First_Name,
            Ssn,
            Coi_Expire_Email_Sent_On,
            Source,
            Paid_Gross,
            Status,
            Is_Batch_Default
        )
                SELECT
                    thd.Timecard_Header_Id,
                    thd.Location_Id,
                    thd.Project_Location_Id,
                    thd.Client_Prod_Job_Num_Id,
                    thd.Created_By,
                    thd.Start_Of_Week,
                    thd.Contract_Id,
                    thd.Is_No_Pension,
                    thd.Occupation_Id,
                    thd.Pay_Rate,
                    thd.Rate_Units,
                    thd.Hourly_Pay_Rate,
                    thd.Is_Pay_Premium_Ot,
                    thd.Ot_Premium_Based_On,
                    thd.Hourly_Ot_Rate,
                    thd.Prior_Period_Work_Days,
                    thd.Is_Override_Consec_Days,
                    thd.Guarantee_Hours,
                    thd.Guarantee_Days,
                    thd.Min_Call_Hrs,
                    thd.Is_Payout_Holiday,
                    thd.Is_Payout_Vacation,
                    thd.Is_Payout_Ot_Only,
                    thd.Is_Payout_St_Only,
                    thd.Total_Gross,
                    thd.Total_Expenses,
                    thd.Total_Otherpay,
                    thd.Estimated_Gross,
                    thd.Pay_Freq,
                    thd.Voucher_Number,
                    thd.Is_New_Commercial,
                    thd.Hire_Location_Id,
                    thd.Is_Allow_Partial_Work_Week,
                    thd.Pay_Sheet_Id,
                    thd.Is_Deductions_Calced,
                    thd.Is_Fringes_Calced,
                    thd.Temp_Id,
                    thd.Is_Deleted,
                    thd.Update_Count,
                    thd.Updated_On,
                    thd.Updated_By,
                    thd.Batch_Id,
                    thd.Project_Employee_Id,
                    thd.Eor_Employee_Id,
                    thd.Timecard_Header_Adjusted_From_Id,
                    thd.Is_Reduce_Fwt_To_Avoid_Recoup,
                    thd.Is_Reduce_Swt_To_Avoid_Recoup,
                    thd.Resident_Geocode,
                    thd.Work_Period_D,
                    thd.Work_Period_W,
                    thd.Work_Period_Bw,
                    thd.Work_Period_Sm,
                    thd.Work_Period_M,
                    thd.Work_Period_Q,
                    thd.Work_Period_Sa,
                    thd.Work_Period_A,
                    thd.Check_Memo,
                    thd.Is_Flagged,
                    thd.Is_Cfwt_Exempt,
                    thd.Is_Sick_Time_Accrual,
                    thd.Union_Local_Id,
                    thd.Timecard_Type_Id,
                    thd.Prev_Timecard_Type_Id,
                    thd.Is_Calc_Error,
                    thd.Timecard_Header_Overriden_From_Id,
                    thd.Is_Sick_Time_Processed,
                    thd.Created_On,
                    thd.Is_Auto,
                    thd.Tc_Automation_Tracking_Id,
                    thd.Tc_Doc_Page_Num,
                    thd.Is_Rework_Required,
                    thd.Total_Weekly_Mps,
                    thd.Rounded_Gross,
                    thd.Last_Name,
                    thd.First_Name,
                    thd.Ssn,
                    thd.Coi_Expire_Email_Sent_On,
                    thd.Source,
                    thd.Paid_Gross,
                    thd.Status,
                    thd.Is_Batch_Default
                FROM
                    CapsPay.Tc_Timecard_Header_Bkp thd WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(thd.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(thd.Is_Deleted, 0) = 1
                                AND ISNULL(thd.Created_On, thd.Updated_On) >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Header OFF;

    COMMIT TRAN movetablerecords;
END TRY
BEGIN CATCH

    ROLLBACK TRAN movetablerecords;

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

/*
3.) if step 2 is sucess , please run 6 and 7 steps
*/
--6) verify records count

SELECT
    'query1' AS queryType,
    CASE
        WHEN Is_Deleted = 1
             AND ISNULL(Created_On, Updated_On) < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Tc_Timecard_Header_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND ISNULL(Created_On, Updated_On) < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END
UNION ALL
SELECT
    'query2' AS queryType,
    'Moved Records',
    COUNT(*)
FROM
    CapsPay.Tc_Timecard_Header WITH (NOLOCK);

--7) creating constraints

 ALTER TABLE [CapsPay].[Tc_Timecard_Header]
    ADD
        CONSTRAINT [PK_Tc_Timecard_Header]
        PRIMARY KEY CLUSTERED ([Timecard_Header_Id]) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Batch_Id_Pa_Batch]
        FOREIGN KEY ([Batch_Id])
        REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Contract_Id_Hg_Contract]
        FOREIGN KEY ([Contract_Id])
        REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Eor_Employee_Id_Eo_Eor_Employee]
        FOREIGN KEY ([Eor_Employee_Id])
        REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Hire_Location_Id_Su_Hire_Location]
        FOREIGN KEY ([Hire_Location_Id])
        REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Location_Id_Su_Location]
        FOREIGN KEY ([Location_Id])
        REFERENCES [CapsPay].[Su_Location] ([Location_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Occupation_Id_Em_Occupation]
        FOREIGN KEY ([Occupation_Id])
        REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet]
        FOREIGN KEY ([Pay_Sheet_Id])
        REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Prev_Timecard_Type_Id_Tc_Timecard_Type]
        FOREIGN KEY ([Prev_Timecard_Type_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Type] ([Timecard_Type_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Project_Employee_Id_Em_Project_Employee]
        FOREIGN KEY ([Project_Employee_Id])
        REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Project_Location_Id_Cl_Project_Location]
        FOREIGN KEY ([Project_Location_Id])
        REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header]
        FOREIGN KEY ([Timecard_Header_Adjusted_From_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Type_Id_Tc_Timecard_Type]
        FOREIGN KEY ([Timecard_Type_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Type] ([Timecard_Type_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Header_Union_Local_Id_Ax_Union_Local]
        FOREIGN KEY ([Union_Local_Id])
        REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id]);


--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON

GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Batch_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id], [Is_Deleted])
    INCLUDE
    ([Check_Memo],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Eor_Employee_Id],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Total_Expenses],
     [Total_Gross],
     [Total_Otherpay],
     [Union_Local_Id],
     [Update_Count],
     [Updated_By],
     [Project_Location_Id],
     [Rate_Units],
     [Start_Of_Week],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id],
     [Location_Id],
     [Occupation_Id],
     [Pay_Rate],
     [Pay_Sheet_Id],
     [Prev_Timecard_Type_Id],
     [Project_Employee_Id],
     [Estimated_Gross],
     [Hire_Location_Id],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Is_Calc_Error],
     [Is_Flagged],
     [Is_No_Pension],
     [Pay_Freq],
     Created_By,
     Is_Pay_Premium_Ot,
     Ot_Premium_Based_On,
     Prior_Period_Work_Days,
     Is_Override_Consec_Days,
     Guarantee_Hours,
     Guarantee_Days,
     Min_Call_Hrs,
     Is_Payout_Holiday,
     Is_Payout_Vacation,
     Is_Payout_Ot_Only,
     Is_Payout_St_Only,
     Is_New_Commercial,
     Is_Allow_Partial_Work_Week,
     Is_Deductions_Calced,
     Updated_On,
     Is_Cfwt_Exempt,
     Is_Sick_Time_Accrual,
     Created_On,
     Is_Auto,
     Tc_Automation_Tracking_Id
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Eor_Employee_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Eor_Employee_Id])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_is_deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted])
    INCLUDE
    ([Batch_Id],
     [Client_Prod_Job_Num_Id],
     [Eor_Employee_Id],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W],
     [Contract_Id],
     [Union_Local_Id],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Resident_Geocode],
     [Start_Of_Week],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Type_Id],
     [Hire_Location_Id],
     [Is_Cfwt_Exempt],
     [Is_No_Pension],
     [Location_Id],
     [Occupation_Id],
     [Pay_Sheet_Id],
     [Timecard_Header_Overriden_From_Id]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Eor_Employee_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Eor_Employee_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Is_Calc_Error]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Is_Calc_Error])
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Timecard_Type_Id_Is_Auto]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Timecard_Type_Id], [Is_Auto])
    INCLUDE ([Contract_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_is_deleted_eor_employee_id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Eor_Employee_Id])
    INCLUDE
    ([Batch_Id],
     [Check_Memo],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Created_By],
     [Estimated_Gross],
     [Guarantee_Days],
     [Guarantee_Hours],
     [Hire_Location_Id],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Is_Allow_Partial_Work_Week],
     [Is_Calc_Error],
     [Is_Cfwt_Exempt],
     [Is_Deductions_Calced],
     [Is_Flagged],
     [Is_Fringes_Calced],
     [Is_New_Commercial],
     [Is_No_Pension],
     [Is_Override_Consec_Days],
     [Is_Pay_Premium_Ot],
     [Is_Payout_Holiday],
     [Is_Payout_Ot_Only],
     [Is_Payout_St_Only],
     [Is_Payout_Vacation],
     [Is_Reduce_Fwt_To_Avoid_Recoup],
     [Is_Reduce_Swt_To_Avoid_Recoup],
     [Is_Sick_Time_Accrual],
     [Location_Id],
     [Min_Call_Hrs],
     [Occupation_Id],
     [Ot_Premium_Based_On],
     [Pay_Freq],
     [Pay_Rate],
     [Pay_Sheet_Id],
     [Prev_Timecard_Type_Id],
     [Prior_Period_Work_Days],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Rate_Units],
     [Resident_Geocode],
     [Start_Of_Week],
     [Temp_Id],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id],
     [Total_Expenses],
     [Total_Gross],
     [Total_Otherpay],
     [Union_Local_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id]
    ON [CapsPay].[Tc_Timecard_Header]
    ([Is_Deleted],
     [Eor_Employee_Id],
     [Pay_Sheet_Id],
     [Start_Of_Week],
     [Batch_Id],
     [Project_Employee_Id],
     [Timecard_Header_Adjusted_From_Id],
     [Work_Period_D],
     [Work_Period_W],
     [Work_Period_Bw],
     [Work_Period_Sm],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_A]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Is_Calc_Error]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Is_Calc_Error])
    INCLUDE ([Batch_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Is_Sick_Time_Processed]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Is_Sick_Time_Processed])
    INCLUDE
    ([Batch_Id],
     [Location_Id],
     [Occupation_Id],
     [Pay_Sheet_Id],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Prev_Timecard_Type_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Prev_Timecard_Type_Id])
    INCLUDE ([Batch_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Project_Employee_Id])
    INCLUDE
    ([Batch_Id],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Eor_Employee_Id],
     [Location_Id],
     [Occupation_Id],
     [Pay_Rate],
     [Pay_Sheet_Id],
     [Start_Of_Week],
     [Union_Local_Id],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Tc_Automation_Tracking_Id])
    INCLUDE
    ([Location_Id],
     [Project_Location_Id],
     [Client_Prod_Job_Num_Id],
     [Created_By],
     [Start_Of_Week],
     [Contract_Id],
     [Occupation_Id],
     [Pay_Rate],
     [Rate_Units],
     [Hourly_Pay_Rate],
     [Is_Pay_Premium_Ot],
     [Ot_Premium_Based_On],
     [Hourly_Ot_Rate],
     [Prior_Period_Work_Days],
     [Is_Override_Consec_Days],
     [Guarantee_Hours],
     [Guarantee_Days],
     [Min_Call_Hrs],
     [Is_Payout_Holiday],
     [Is_Payout_Vacation],
     [Is_Payout_Ot_Only],
     [Is_Payout_St_Only],
     [Total_Gross],
     [Total_Expenses],
     [Total_Otherpay],
     [Estimated_Gross],
     [Pay_Freq],
     [Voucher_Number],
     [Is_New_Commercial],
     [Hire_Location_Id],
     [Is_Allow_Partial_Work_Week],
     [Is_Deductions_Calced],
     [Update_Count],
     [Updated_On],
     [Updated_By],
     [Batch_Id],
     [Project_Employee_Id],
     [Eor_Employee_Id],
     [Timecard_Header_Adjusted_From_Id],
     [Is_Flagged],
     [Is_Cfwt_Exempt],
     [Is_Sick_Time_Accrual],
     [Timecard_Type_Id],
     [Prev_Timecard_Type_Id],
     [Is_Calc_Error],
     [Created_On],
     [Is_Auto],
     [Rounded_Gross]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id])
    INCLUDE
    ([Batch_Id],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Eor_Employee_Id],
     [Location_Id],
     [Occupation_Id],
     [Pay_Sheet_Id],
     [Project_Employee_Id],
     [Timecard_Header_Id],
     [Union_Local_Id],
     [Voucher_Number]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [Ix_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Is_Sick_Time_Processed]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id], [Is_Sick_Time_Processed])
    INCLUDE
    ([Timecard_Header_Id],
     [Location_Id],
     [Project_Location_Id],
     [Occupation_Id],
     [Pay_Sheet_Id],
     [Batch_Id],
     [Project_Employee_Id],
     [Rate_Units]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Prev_Timecard_Type_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id], [Prev_Timecard_Type_Id])
    INCLUDE ([Batch_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Sick_Time_Processed]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Sick_Time_Processed])
    INCLUDE ([Pay_Sheet_Id], [Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Occupation_Id], [Is_Deleted])
    INCLUDE
    ([Batch_Id],
     [Check_Memo],
     [Client_Prod_Job_Num_Id],
     [Hourly_Pay_Rate],
     [Is_Cfwt_Exempt],
     [Is_Flagged],
     [Is_Sick_Time_Accrual],
     [Location_Id],
     [Pay_Rate],
     [Prev_Timecard_Type_Id],
     [Project_Employee_Id],
     [Rate_Units],
     [Resident_Geocode],
     [Start_Of_Week],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Pay_Sheet_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Pay_Sheet_Id], [Is_Deleted])
    INCLUDE
    ([Batch_Id],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Eor_Employee_Id],
     [Hourly_Pay_Rate],
     [Is_Cfwt_Exempt],
     [Is_Reduce_Fwt_To_Avoid_Recoup],
     [Is_Reduce_Swt_To_Avoid_Recoup],
     [Location_Id],
     [Occupation_Id],
     [Pay_Rate],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Rate_Units],
     [Resident_Geocode],
     [Start_Of_Week],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id],
     [Total_Gross],
     [Union_Local_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Prev_Timecard_Type_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Prev_Timecard_Type_Id])
    INCLUDE ([Timecard_Header_Id], [Timecard_Type_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Employee_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Project_Employee_Id])
    INCLUDE ([Batch_Id], [Pay_Sheet_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Voucher_Number])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Project_Location_Id], [Is_Deleted])
    INCLUDE ([Batch_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Temp_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Temp_Id])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_timecard_header_adjusted_from_id_is_deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Adjusted_From_Id], [Is_Deleted])
    INCLUDE
    ([Batch_Id],
     [Check_Memo],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Created_By],
     [Estimated_Gross],
     [Guarantee_Days],
     [Guarantee_Hours],
     [Hire_Location_Id],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Is_Allow_Partial_Work_Week],
     [Is_Calc_Error],
     [Is_Cfwt_Exempt],
     [Is_Deductions_Calced],
     [Is_Flagged],
     [Is_Fringes_Calced],
     [Is_New_Commercial],
     [Is_No_Pension],
     [Is_Override_Consec_Days],
     [Is_Pay_Premium_Ot],
     [Is_Payout_Holiday],
     [Is_Payout_Ot_Only],
     [Is_Payout_St_Only],
     [Is_Payout_Vacation],
     [Is_Reduce_Fwt_To_Avoid_Recoup],
     [Is_Reduce_Swt_To_Avoid_Recoup],
     [Is_Sick_Time_Accrual],
     [Location_Id],
     [Min_Call_Hrs],
     [Occupation_Id],
     [Ot_Premium_Based_On],
     [Pay_Freq],
     [Pay_Rate],
     [Pay_Sheet_Id],
     [Prev_Timecard_Type_Id],
     [Prior_Period_Work_Days],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Rate_Units],
     [Resident_Geocode],
     [Start_Of_Week],
     [Temp_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id],
     [Total_Expenses],
     [Total_Gross],
     [Total_Otherpay],
     [Union_Local_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Timecard_Type_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Timecard_Type_Id])
    INCLUDE
    ([Batch_Id],
     [Check_Memo],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Created_By],
     [Eor_Employee_Id],
     [Estimated_Gross],
     [Guarantee_Days],
     [Guarantee_Hours],
     [Hire_Location_Id],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Is_Allow_Partial_Work_Week],
     [Is_Calc_Error],
     [Is_Cfwt_Exempt],
     [Is_Deductions_Calced],
     [Is_Deleted],
     [Is_Flagged],
     [Is_Fringes_Calced],
     [Is_New_Commercial],
     [Is_No_Pension],
     [Is_Override_Consec_Days],
     [Is_Pay_Premium_Ot],
     [Is_Payout_Holiday],
     [Is_Payout_Ot_Only],
     [Is_Payout_St_Only],
     [Is_Payout_Vacation],
     [Is_Reduce_Fwt_To_Avoid_Recoup],
     [Is_Reduce_Swt_To_Avoid_Recoup],
     [Is_Sick_Time_Accrual],
     [Location_Id],
     [Min_Call_Hrs],
     [Occupation_Id],
     [Ot_Premium_Based_On],
     [Pay_Freq],
     [Pay_Rate],
     [Pay_Sheet_Id],
     [Prev_Timecard_Type_Id],
     [Prior_Period_Work_Days],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Rate_Units],
     [Resident_Geocode],
     [Start_Of_Week],
     [Temp_Id],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Header_Id],
     [Total_Expenses],
     [Total_Gross],
     [Total_Otherpay],
     [Union_Local_Id],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Updated_By]
    ON [CapsPay].[Tc_Timecard_Header] ([Updated_By])
    INCLUDE
    ([Batch_Id],
     [Check_Memo],
     [Client_Prod_Job_Num_Id],
     [Contract_Id],
     [Created_By],
     [Eor_Employee_Id],
     [Estimated_Gross],
     [Guarantee_Days],
     [Guarantee_Hours],
     [Hire_Location_Id],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Is_Allow_Partial_Work_Week],
     [Is_Calc_Error],
     [Is_Cfwt_Exempt],
     [Is_Deductions_Calced],
     [Is_Deleted],
     [Is_Flagged],
     [Is_Fringes_Calced],
     [Is_New_Commercial],
     [Is_No_Pension],
     [Is_Override_Consec_Days],
     [Is_Pay_Premium_Ot],
     [Is_Payout_Holiday],
     [Is_Payout_Ot_Only],
     [Is_Payout_St_Only],
     [Is_Payout_Vacation],
     [Is_Reduce_Fwt_To_Avoid_Recoup],
     [Is_Reduce_Swt_To_Avoid_Recoup],
     [Is_Sick_Time_Accrual],
     [Location_Id],
     [Min_Call_Hrs],
     [Occupation_Id],
     [Ot_Premium_Based_On],
     [Pay_Freq],
     [Pay_Rate],
     [Pay_Sheet_Id],
     [Prev_Timecard_Type_Id],
     [Prior_Period_Work_Days],
     [Project_Employee_Id],
     [Project_Location_Id],
     [Rate_Units],
     [Resident_Geocode],
     [Start_Of_Week],
     [Temp_Id],
     [Timecard_Header_Adjusted_From_Id],
     [Timecard_Header_Id],
     [Timecard_Type_Id],
     [Total_Expenses],
     [Total_Gross],
     [Total_Otherpay],
     [Union_Local_Id],
     [Update_Count],
     [Updated_On],
     [Voucher_Number],
     [Work_Period_A],
     [Work_Period_Bw],
     [Work_Period_D],
     [Work_Period_M],
     [Work_Period_Q],
     [Work_Period_Sa],
     [Work_Period_Sm],
     [Work_Period_W]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Tc_Automation_Tracking_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Tc_Automation_Tracking_Id])
    INCLUDE ([Location_Id], [Project_Location_Id], [Occupation_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX ix_Tc_Timecard_Header_Temp_Id_Is_Deleted
    ON CapsPay.Tc_Timecard_Header (Temp_Id ASC, Is_Deleted ASC)
    INCLUDE (Timecard_Header_Id)
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id_Location_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Tc_Automation_Tracking_Id])
    INCLUDE
    ([Location_Id],
     [Project_Location_Id],
     [Client_Prod_Job_Num_Id],
     [Created_By],
     [Start_Of_Week],
     [Contract_Id],
     [Occupation_Id],
     [Pay_Rate],
     [Rate_Units],
     [Hourly_Pay_Rate],
     [Is_Pay_Premium_Ot],
     [Ot_Premium_Based_On],
     [Hourly_Ot_Rate],
     [Prior_Period_Work_Days],
     [Is_Override_Consec_Days],
     [Guarantee_Hours],
     [Guarantee_Days],
     [Min_Call_Hrs],
     [Is_Payout_Holiday],
     [Is_Payout_Vacation],
     [Is_Payout_Ot_Only],
     [Is_Payout_St_Only],
     [Total_Gross],
     [Total_Expenses],
     [Total_Otherpay],
     [Estimated_Gross],
     [Pay_Freq],
     [Voucher_Number],
     [Is_New_Commercial],
     [Hire_Location_Id],
     [Is_Allow_Partial_Work_Week],
     [Is_Deductions_Calced],
     [Update_Count],
     [Updated_On],
     [Updated_By],
     [Batch_Id],
     [Project_Employee_Id],
     [Eor_Employee_Id],
     [Timecard_Header_Adjusted_From_Id],
     [Is_Flagged],
     [Is_Cfwt_Exempt],
     [Is_Sick_Time_Accrual],
     [Timecard_Type_Id],
     [Prev_Timecard_Type_Id],
     [Is_Calc_Error],
     [Created_On],
     [Is_Auto],
     [Rounded_Gross],
     [Ssn],
     [First_Name],
     [Last_Name]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Batch_Id_Coi_Expire_Email_Sent_On]
    ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id], [Coi_Expire_Email_Sent_On])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Header_Overriden_From_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Header_Overriden_From_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Batch_Id]
    ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id])
    INCLUDE ([Pay_Sheet_Id], [Temp_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Location_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Header] ([Location_Id], [Is_Deleted])
    INCLUDE ([Pay_Sheet_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Created_On]
    ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Created_On])
    INCLUDE ([Created_By], [Batch_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

-- Rollback plan

/*

	 DROP TABLE  CapsPay.PK_Tc_Timecard_Header

	--3) rename table

    EXEC sp_rename
        
        'CapsPay.Tc_Timecard_Header_Bkp',
		'Tc_Timecard_Header';

	--1) rename default constraints

    --DF__Tc_Timeca__Is_Au__24A2230A
    EXEC sp_rename
        
        'CapsPay.DF__Tc_Timeca__Bkp_Is_Au__24A2230A',
		'DF__Tc_Timeca__Is_Au__24A2230A';

    --DF__tc_timeca__Is_Re__07B0134A
    EXEC sp_rename
       
        'CapsPay.DF__tc_timeca__Bkp_Is_Re__07B0134A',
		 'DF__tc_timeca__Is_Re__07B0134A';

    --DF__tc_timeca__Is_Re__08A43783
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Is_Re__08A43783',
		'DF__tc_timeca__Is_Re__08A43783';

    --DF__tc_timeca__Work___09985BBC
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Work___09985BBC',
		'DF__tc_timeca__Work___09985BBC';

    --DF_Tc_Timecard_Header_Estimated_Gross
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Estimated_Gross',
		'DF_Tc_Timecard_Header_Estimated_Gross';

    --DF__tc_timeca__Work___0A8C7FF5
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Work___0A8C7FF5',
		'DF__tc_timeca__Work___0A8C7FF5';

    --DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_Allow_Partial_Work_Week',
		'DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week';

    --DF__tc_timeca__Work___0B80A42E
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Work___0B80A42E',
		'DF__tc_timeca__Work___0B80A42E';

    --DF_Tc_Timecard_Header_Is_Deductions_Calced
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_Deductions_Calced',
		'DF_Tc_Timecard_Header_Is_Deductions_Calced';

    --DF__tc_timeca__Work___0C74C867
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Work___0C74C867',
		'DF__tc_timeca__Work___0C74C867';

    --DF_Tc_Timecard_Header_Is_Fringes_Calced
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_Fringes_Calced',
		'DF_Tc_Timecard_Header_Is_Fringes_Calced';

    --DF__tc_timeca__Work___0D68ECA0
    EXEC sp_rename
       
        'CapsPay.DF__tc_timeca__Bkp_Work___0D68ECA0',
		 'DF__tc_timeca__Work___0D68ECA0';

    --DF_Tc_Timecard_Header_Is_New_Commercial
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_New_Commercial',
		'DF_Tc_Timecard_Header_Is_New_Commercial';

    --DF__tc_timeca__Work___0E5D10D9
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Work___0E5D10D9',
		'DF__tc_timeca__Work___0E5D10D9';

    --DF_Tc_Timecard_Header_Is_No_Pension
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_No_Pension',
		'DF_Tc_Timecard_Header_Is_No_Pension';

    --DF__tc_timeca__Work___0F513512
    EXEC sp_rename
       
        'CapsPay.DF__tc_timeca__Bkp_Work___0F513512',
		 'DF__tc_timeca__Work___0F513512';

    --DF_Tc_Timecard_Header_Is_Pay_Premium_Ot
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_Pay_Premium_Ot',
		'DF_Tc_Timecard_Header_Is_Pay_Premium_Ot';

    --DF__tc_timeca__Work___1045594B
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Work___1045594B',
		'DF__tc_timeca__Work___1045594B';

    --DF_Tc_Timecard_Header_Ot_Premium_Based_On
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Ot_Premium_Based_On',
		'DF_Tc_Timecard_Header_Ot_Premium_Based_On';

    --DF__tc_timeca__Is_Cf__11397D84
    EXEC sp_rename
       
        'CapsPay.DF__tc_timeca__Bkp_Is_Cf__11397D84',
		 'DF__tc_timeca__Is_Cf__11397D84';

    --DF_Tc_Timecard_Header_Total_Expenses
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Total_Expenses',
		'DF_Tc_Timecard_Header_Total_Expenses';

    --DF__tc_timeca__Is_Si__122DA1BD
    EXEC sp_rename
        
        'CapsPay.DF__tc_timeca__Bkp_Is_Si__122DA1BD',
		'DF__tc_timeca__Is_Si__122DA1BD';

    --DF_Tc_Timecard_Header_Total_Gross
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Total_Gross',
		'DF_Tc_Timecard_Header_Total_Gross';

    --DF__Tc_Timeca__Is_Si__3A716898
    EXEC sp_rename
        
        'CapsPay.DF__Tc_Timeca__Bkp_Is_Si__3A716898',
		'DF__Tc_Timeca__Is_Si__3A716898';

    --DF_Tc_Timecard_Header_Rounded_Gross
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Rounded_Gross',
		'DF_Tc_Timecard_Header_Rounded_Gross';

    --DF_Tc_Timecard_Header_Is_Rework_Required
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Is_Rework_Required',
		'DF_Tc_Timecard_Header_Is_Rework_Required';

    --DF_Tc_Timecard_Header_Paid_Gross
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Header_Bkp_Paid_Gross',
		'DF_Tc_Timecard_Header_Paid_Gross';


    --2) rename primary key and Fk constraints

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    --FK_Tc_Timecard_Header_Prev_Timecard_Type_Id_Tc_Timecard_Type
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Prev_Timecard_Type_Id_Tc_Timecard_Type',
		'FK_Tc_Timecard_Header_Prev_Timecard_Type_Id_Tc_Timecard_Type';

    --FK_Tc_Timecard_Header_Timecard_Type_Id_Tc_Timecard_Type
    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Timecard_Type_Id_Tc_Timecard_Type',
		 'FK_Tc_Timecard_Header_Timecard_Type_Id_Tc_Timecard_Type';

    --FK_Tc_Timecard_Header_Union_Local_Id_Ax_Union_Local
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Union_Local_Id_Ax_Union_Local',
		'FK_Tc_Timecard_Header_Union_Local_Id_Ax_Union_Local';

    --FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header
    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header',
		 'FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header';

    --FK_Tc_Timecard_Header_Batch_Id_Pa_Batch
    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Batch_Id_Pa_Batch',
		 'FK_Tc_Timecard_Header_Batch_Id_Pa_Batch';

    --FK_Tc_Timecard_Header_Contract_Id_Hg_Contract
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Contract_Id_Hg_Contract',
		'FK_Tc_Timecard_Header_Contract_Id_Hg_Contract';

    --FK_Tc_Timecard_Header_Eor_Employee_Id_Eo_Eor_Employee
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Eor_Employee_Id_Eo_Eor_Employee',
		'FK_Tc_Timecard_Header_Eor_Employee_Id_Eo_Eor_Employee';

    --FK_Tc_Timecard_Header_Hire_Location_Id_Su_Hire_Location
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Hire_Location_Id_Su_Hire_Location',
		'FK_Tc_Timecard_Header_Hire_Location_Id_Su_Hire_Location';


    --FK_Tc_Timecard_Header_Occupation_Id_Em_Occupation
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Occupation_Id_Em_Occupation',
		'FK_Tc_Timecard_Header_Occupation_Id_Em_Occupation';

    --FK_Tc_Timecard_Header_Project_Employee_Id_Em_Project_Employee
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Project_Employee_Id_Em_Project_Employee',
		'FK_Tc_Timecard_Header_Project_Employee_Id_Em_Project_Employee';

    --FK_Tc_Timecard_Header_Project_Location_Id_Cl_Project_Location
    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Project_Location_Id_Cl_Project_Location',
		 'FK_Tc_Timecard_Header_Project_Location_Id_Cl_Project_Location';

    --FK_Tc_Timecard_Header_Location_Id_Su_Location
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Location_Id_Su_Location',
		'FK_Tc_Timecard_Header_Location_Id_Su_Location';

    --FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet
    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Header_Bkp_Pay_Sheet_Id_Ps_Pay_Sheet',
		'FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet';

    --PK_Tc_Timecard_Header
    EXEC sp_rename
       
        'CapsPay.PK_Tc_Timecard_Header_Bkp',
		 'PK_Tc_Timecard_Header';

*/
   