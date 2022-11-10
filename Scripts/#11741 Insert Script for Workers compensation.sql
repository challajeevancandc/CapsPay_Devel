IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Name IN ( 'Workers Comp Billing Breakdown' )
          AND Is_Deleted = 0
)
BEGIN

    INSERT INTO [CapsPay].[Rp_Report]
    (
        [Report_Code],
        [Report_Name],
        [Is_Usercol],
        [Is_Kodak_Report],
        [Export_Dir],
        [Child_Report_Code],
        [Is_Exportpdf],
        [Is_Check],
        [Is_Run_By_Invoice],
        [Is_Run_By_Cpjn],
        [Is_Generic_Disk_Export],
        [Is_Deleted],
        [Update_Count],
        [Updated_On],
        [Updated_By],
        [Is_Crystal],
        [File_Name],
        [Output_File_Name_Style],
        [Is_Database_Connection],
        [Report_Formats],
        [Sproc]
    )
    VALUES
    ('TJ_WORK_COMP', 'Workers Comp Billing Breakdown', 0, 0, NULL, NULL, 0, 0, 0, 0, 0, 0, 0, GETDATE(), 10347, 0,
     'work_compenstion.jasper', 0, 0, 'PDF,CSV', NULL);



    INSERT INTO [CapsPay].[Rp_Report_Param]
    (
        [Report_Id],
        [Param_Id],
        [Display_Order],
        [Param_Code],
        [Param_Prompt],
        [Source_Sql],
        [Default_Sql],
        [Is_Required],
        [Is_Ignore_If_Empty],
        [Is_Deleted],
        [Update_Count],
        [Updated_On],
        [Updated_By]
    )
    SELECT
        (
            SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Code = 'TJ_WORK_COMP'
        ),
        [Param_Id],
        [Display_Order],
        [Param_Code],
        [Param_Prompt],
        [Source_Sql],
        [Default_Sql],
        [Is_Required],
        [Is_Ignore_If_Empty],
        0,
        0,
        GETDATE(),
        '10347'
    FROM CapsPay.Rp_Report_Param
    WHERE Report_Id =
    (
        SELECT Report_Id
        FROM CapsPay.Rp_Report
        WHERE Report_Code = 'TJ_INVEMPDTL'
              AND Is_Deleted = 0
    )
          AND Is_Deleted = 0;
END;

