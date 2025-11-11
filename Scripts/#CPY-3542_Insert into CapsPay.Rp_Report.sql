IF NOT EXISTS (
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Code = 'TJ_MPIPHP_MIDWEEK'
)
BEGIN
    INSERT INTO CapsPay.Rp_Report
    (
        Report_Code,
        Report_Name,
        Is_Usercol,
        Is_Kodak_Report,
        Export_Dir,
        Child_Report_Code,
        Is_Exportpdf,
        Is_Check,
        Is_Run_By_Invoice,
        Is_Run_By_Cpjn,
        Is_Generic_Disk_Export,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Crystal,
        File_Name,
        Output_File_Name_Style,
        Is_Database_Connection,
        Report_Formats,
        Sproc
    )
    SELECT 'TJ_MPIPHP_MIDWEEK',
           'MPIPHP Export Midweek',
           Is_Usercol,
           Is_Kodak_Report,
           Export_Dir,
           Child_Report_Code,
           Is_Exportpdf,
           Is_Check,
           Is_Run_By_Invoice,
           Is_Run_By_Cpjn,
           Is_Generic_Disk_Export,
           Is_Deleted,
           Update_Count,
           GETDATE(),
           30819,
           Is_Crystal,
           File_Name,
           Output_File_Name_Style,
           Is_Database_Connection,
           Report_Formats,
           'rp_mpiphp_midweek'
    FROM CapsPay.Rp_Report
    WHERE Report_Id = 1076;
END;


