CREATE TABLE CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data
(Migrated_Employees_Sick_Time_Eligibility_Data_Id INT IDENTITY(1,1),
 Client_Id INT  NULL,
 Client_Sick_Time_Pool_Id INT NULL,
 Eor_Employee_Id INT NOT NULL,
 Rule_Id INT NOT NULL,
 Client_Sick_Time_Accrual_Rule_Id INT NULL,
 Client_Employee_Sick_Time_Accrual_Id INT NULL,
 Pool_Sick_Time_Accrual_Rule_Id INT NULL,
 Work_State VARCHAR(2) NOT NULL DEFAULT (('')),
 City VARCHAR(50) NOT NULL DEFAULT (('')),
 Migrated_Total_Worked_Hours [decimal] (18, 6) NOT NULL DEFAULT((0.00)),
 Migrated_Total_Number_Of_Days INT NOT NULL DEFAULT((0)),
 Migrated_First_Work_Start_Date DATE NOT NULL,
 Migrated_Last_Worked_Date DATE NOT NULL,
 Migrated_Last_Paid_Date DATE NOT NULL,
 Total_Worked_Hours [decimal] (18, 6) NOT NULL DEFAULT((0.00)),
 Total_Number_Of_Days INT NOT NULL DEFAULT((0)),
 Last_Worked_Date DATE  NULL,
 Last_Paid_Date DATE NULL,
 Source VARCHAR(10) NOT NULL,
 Is_Rehire BIT NOT NULL DEFAULT((0)))

CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Client_Id_Eor_Employee_Id_Rule_Id] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Client_Id], [Eor_Employee_Id], [Rule_Id]) INCLUDE ([Migrated_Employees_Sick_Time_Eligibility_Data_Id], [Migrated_Last_Worked_Date]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Rule_Id_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Is_Rehire], [Rule_Id]) INCLUDE ([Total_Worked_Hours], [Total_Number_Of_Days], [Migrated_Employees_Sick_Time_Eligibility_Data_Id], [Migrated_Total_Worked_Hours], [Migrated_First_Work_Start_Date], [Migrated_Total_Number_Of_Days], [Eor_Employee_Id], [Client_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Client_Id_Eor_Employee_Id_Rule_Id_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Rule_Id], [Is_Rehire], [Eor_Employee_Id], [Client_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Is_Rehire]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Rule_Id], [Migrated_Total_Number_Of_Days], [Migrated_First_Work_Start_Date], [Migrated_Total_Worked_Hours], [Migrated_Employees_Sick_Time_Eligibility_Data_Id], [Total_Number_Of_Days], [Total_Worked_Hours]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Migrated_Employees_Sick_Time_Eligibility_Data_Eor_Employee_Id_Is_Rehire] ON [CapsPay].[Migrated_Employees_Sick_Time_Eligibility_Data] ([Eor_Employee_Id], [Is_Rehire]) INCLUDE ([Rule_Id], [Client_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO