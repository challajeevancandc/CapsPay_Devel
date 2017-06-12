CREATE  TABLE CapsPay.Client_Employee_Sick_Time_Accrual 
(
    Client_Employee_Sick_Time_Accrual_Id BIGINT PRIMARY KEY IDENTITY(1,1),	
    Sick_Time_Rule_Id BIGINT NOT NULL,
    Client_Id	BIGINT NOT NULL, 
    Eor_Employee_Id BIGINT NOT NULL,
    Max_Accrual_Per_Year INT,
    Is_Apply_Sick_Time BIT DEFAULT 1,
    Updated_On DATETIME DEFAULT GETDATE(),
    Updated_By INT DEFAULT 0,
    Update_Count INT DEFAULT 0, 
    Is_Deleted BIT DEFAULT 0
);

ALTER TABLE  CapsPay.Sick_Time_City_Zip_Code_Mapping
ADD zip_from varchar(10), zip_to varchar(10);



