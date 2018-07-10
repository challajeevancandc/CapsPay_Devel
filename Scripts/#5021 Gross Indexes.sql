CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id]
    ON CapsPay.[Tc_Timecard_Gross] ( Timecard_Header_Id ASC )
    INCLUDE
    (
        Actual_Work_Hours ,
        Exp_Mask ,
        Exp_Mask_Corp ,
        G_Gross ,
        G_Hours ,
        Geocode ,
        Is_Commissionable ,
        Is_Compable ,
        Is_Deleted ,
        Is_Expense ,
        Is_Feesable ,
        Is_From_Calc ,
        Is_Holidayable ,
        Is_Misc ,
        Is_Multiple ,
        Is_Other_Pay ,
        Is_Pensionable ,
        Is_Supplemental_Pay ,
        Is_Taxable ,
        Is_Usage ,
        Is_Vacationable ,
        is_worked_hours ,
        Location_Id ,
        Pay_Type ,
        Pay_Type_Code ,
        Pay_Type_Id ,
        Project_Employee_Id ,
        Project_Location_Id ,
        Rev_Mask ,
        Rev_Mask_Corp ,
        Schedule_Occupation_Id ,
        Timecard_Gross_Id ,
        Updated_By ,
        Updated_On ,
        Work_End_Date ,
        Work_Start_Date
    )
    WITH DROP_EXISTING;



CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted
ON [CapsPay].[Tc_Timecard_Gross] ([Is_Taxable],[Is_Deleted])
INCLUDE ([Timecard_Header_Id],[G_Hours],[G_Gross],[Schedule_Occupation_Id],[Actual_Work_Hours],[Is_Supplemental_Pay],[Work_Start_Date],[Work_End_Date],[Geocode],[Project_Employee_Id],[Project_Location_Id],[Location_Id],[is_worked_hours])
GO