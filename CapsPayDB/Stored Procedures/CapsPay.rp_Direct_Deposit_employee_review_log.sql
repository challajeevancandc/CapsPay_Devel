SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE CapsPay.rp_Direct_Deposit_employee_review_log
  @P_Batch_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN


    DROP TABLE IF EXISTS #payroll_list;
    CREATE TABLE #payroll_list
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        Batch_Id BIGINT,
        Payroll_Input_Id INT,
        Payroll_Input VARCHAR(MAX),
        Payroll_Input_Type VARCHAR(50)
    );

    DROP TABLE IF EXISTS #emp_list;
    CREATE TABLE #emp_list
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        ssn VARCHAR(30),
        employeeStatus VARCHAR(10),
        lastName VARCHAR(50),
        firstName VARCHAR(50),
        middleInitial VARCHAR(50),
        eorEmployeeId VARCHAR(100),
        isReviewRequired BIT,
        isSkipped BIT
    );
    DROP TABLE IF EXISTS #pdfPageNumber;
    CREATE TABLE #pdfPageNumber
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        pdfPageNumber VARCHAR(15)
    );

    INSERT INTO #payroll_list
    (
        Batch_Id,
        Payroll_Input_Id,
        Payroll_Input,
        Payroll_Input_Type
    )
    SELECT pb.Batch_Id,
           cpinp.Payroll_Input_Id,
           cpinp.Payroll_Input,
           cpinp.Payroll_Input_Type
    FROM CapsPay.Pa_Batch pb
        JOIN CapsPay.Payroll_Input pinp
            ON pinp.Payroll_Input_Id = pb.Payroll_Input_Id
               AND pinp.Is_Deleted = 0
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Payroll_Input cpinp
            ON pinp.Package_Tracking_Id = cpinp.Package_Tracking_Id
               AND cpinp.Is_Deleted = 0
    WHERE pb.Batch_Id = @P_Batch_Id
          AND cpinp.Payroll_Input IS NOT NULL;
		
    DECLARE @count INT =
            (
                SELECT COUNT(1)FROM #payroll_list
            );

    DECLARE @j INT = 1;
    WHILE (@j <= @count)
    BEGIN
        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input FROM #payroll_list WHERE Id = @j
                );
        INSERT INTO #emp_list
        (
            ssn,
            lastName,
            firstName,
            middleInitial,
            isReviewRequired,
            isSkipped
        )
        SELECT ssn,
               lastName,
               firstName,
               middleInitial,
               isReviewRequired,
               isSkipped
        FROM
            OPENJSON(@json, '$.ddFormDto')
            WITH
            (
                ssn VARCHAR(20) '$.ssn',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                isReviewRequired INT '$.isDDReviewRequired',
                isSkipped INT '$.isDDSkipped'
            )
       

        SET @j = @j + 1;

    END;
	DECLARE @DDsuccessfully_ingested INT
    DECLARE @totalcount int
	DECLARE @DDskipped INT;
	DECLARE @DDreviewRequired INT;

	SELECT @DDsuccessfully_ingested=COUNT(Source_Id) FROM CapsPay.File_Review_Log 
	WHERE Source_Id=@P_Batch_Id
	AND Process_Type='DD Completed'

	SELECT @totalcount = COUNT(DISTINCT ssn)
        FROM #emp_list ;

	SELECT @DDskipped = COUNT(DISTINCT ssn)
        FROM #emp_list WHERE isSkipped=1;

		
	SELECT @DDreviewRequired = COUNT(DISTINCT ssn)
        FROM #emp_list WHERE isReviewRequired=1;

		SELECT @totalcount AS Total_Employees,
		@DDsuccessfully_ingested AS successfully_ingested,
		@DDskipped AS skipped_Employees,
		@DDreviewRequired AS reviewRequired

  
END;
GO