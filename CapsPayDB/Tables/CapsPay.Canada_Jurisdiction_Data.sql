SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE CapsPay.Canada_Jurisdiction_Data
(
    Jurisdiction_Data_Id INT IDENTITY(1, 1) PRIMARY KEY,
    Regex_Type VARCHAR(255),
    Is_Optional BIT,
    Certificate_Line_No VARCHAR(255),
    Regex VARCHAR(255),
    Help_Text VARCHAR(MAX),
    Parameter_Name VARCHAR(255),
    Data_Type VARCHAR(255),
    Regex_Description VARCHAR(255),
    Default_Value VARCHAR(255),
    Description VARCHAR(255),
    Tax_Effective_Date DATE,
    Province_Code VARCHAR(255),
    Unique_Tax_Id VARCHAR(255),
    Province_Abbreviation VARCHAR(255),
    Canada_Tax_Item_Id INT,
    Updated_By INT,
	Updated_On DATETIME 
);

ALTER TABLE [CapsPay].[Jurisdiction_Data] WITH NOCHECK
ADD CONSTRAINT [FK_Jurisdiction_Data_Canada_Tax_Item_Id_Canada_Tax_Item]
    FOREIGN KEY ([Canada_Tax_Item_Id])
    REFERENCES [CapsPay].[Canada_Tax_Item] ([Canada_Tax_Item_Id]);
GO