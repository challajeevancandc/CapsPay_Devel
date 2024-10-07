
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TABLE CapsPay.Canada_Tax_Item
(
    Canada_Tax_Item_Id INT IDENTITY(1, 1) PRIMARY KEY,
    [Description] VARCHAR(255),
    Max_Contribution_Period INT,
    Rate INT,
    Lcp_Amount INT,
    Average_Assessment_Rate INT,
    Province_Name VARCHAR(255),
    Max_Contribution INT,
    Annual_Max INT,
    Lcp_Rate INT,
    Maximum_Insurable INT,
    Is_Resident BIT,
    Basic_Amount INT,
    Is_Employer_Tax BIT,
    Tax_Effective_Date DATE,
    V1_Rate INT,
    Country VARCHAR(255),
    Unique_Tax_Id VARCHAR(255),
    Province_Code VARCHAR(255),
    Province_Abbreviation VARCHAR(255),
    [Version] INT,
	Updated_BY INT,
	Updated_On DATETIME,
	Location_Code VARCHAR(20)
);

