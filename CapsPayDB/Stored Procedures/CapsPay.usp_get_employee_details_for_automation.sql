SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_employee_details_for_automation
( @P_Eor_Id           TINYINT,
  @P_Last_Name        VARCHAR(50),
  @P_First_Name       VARCHAR(50),
  @P_SSN              VARCHAR(10),
  @P_Employee_Type_Id SMALLINT,
  @P_Addr_Line_1      VARCHAR(50),
  @P_City             VARCHAR(50),
  @P_State            VARCHAR(2),
  @P_Zip              VARCHAR(10),
  @P_Country          VARCHAR(2)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

    DROP TABLE IF EXISTS #tmp_details;
    SELECT Emp_m.SSN,
           eo.Status,
           eo.Employee_Type_Id,
           eo.Eor_Employee_Id
      INTO #tmp_details
      FROM CapsPay.Eo_Eor_Employee_Master Emp_m
      JOIN CapsPay.Eo_Eor_Employee eo
        ON eo.Eor_Employee_Master_Id = Emp_m.Eor_Employee_Master_Id
       AND eo.Is_Direct_Deposit      = 0 
       AND eo.Is_Deleted = 0
     WHERE eo.Eor_Id = @P_Eor_Id
       AND Emp_m.SSN = @P_SSN 
       AND Emp_m.Is_Deleted =0;

    DROP TABLE IF EXISTS #tmp_address_details;
    SELECT Emp_m.SSN,
           eo.Status,
           eo.Employee_Type_Id,
           eo.Eor_Employee_Id
      INTO #tmp_address_details
      FROM CapsPay.Eo_Eor_Employee_Master Emp_m
      JOIN CapsPay.Eo_Eor_Employee eo
        ON eo.Eor_Employee_Master_Id = Emp_m.Eor_Employee_Master_Id
       AND eo.Is_Direct_Deposit      = 0
	     AND eo.Is_Deleted = 0
     WHERE Emp_m.Last_Name  = @P_Last_Name
       AND Emp_m.First_Name = @P_First_Name
       AND eo.Eor_Id        = @P_Eor_Id
	     AND Emp_m.Is_Deleted =0;
    IF (@P_Addr_Line_1 IS NULL)
    BEGIN
        SELECT DISTINCT SSN,
                        Status,
                        Employee_Type_Id
          FROM #tmp_details
          WHERE ((@P_Employee_Type_Id = 2 AND Employee_Type_Id = 2)
   OR (@P_Employee_Type_Id <> 2 AND Employee_Type_Id <> 2));
    END;
    ELSE IF (@P_Addr_Line_1 IS NOT NULL)
    BEGIN
        SELECT DISTINCT tmp_add.SSN
          FROM #tmp_address_details tmp_add
          JOIN CapsPay.Eo_Eor_Employee_Address emp_add
            ON emp_add.Eor_Employee_Id  = tmp_add.Eor_Employee_Id
           AND emp_add.Addr_Line_1      = @P_Addr_Line_1
           AND emp_add.City             = @P_City
           AND emp_add.State            = @P_State
           AND emp_add.Zip              = @P_Zip
           AND emp_add.Country          = @P_Country
           AND emp_add.Is_Deleted       = 0
           AND emp_add.Is_Latest        = 1
		   AND  ((@P_Employee_Type_Id = 2 AND tmp_add.Employee_Type_Id  = 2)
   OR (@P_Employee_Type_Id <> 2 AND tmp_add.Employee_Type_Id  <> 2));

    END;

END;
GO
