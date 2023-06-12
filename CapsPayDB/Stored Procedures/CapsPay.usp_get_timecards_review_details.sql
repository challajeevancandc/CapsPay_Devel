SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecards_review_details 
@P_Batch_Id BIGINT

AS  
    BEGIN  
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	SET NOCOUNT ON;

	DECLARE @number_of_tc INT=(SELECT COUNT(*) FROM CapsPay.Tc_Timecard_Header WHERE Batch_Id=@P_Batch_Id
	AND Is_Deleted=0);
	DECLARE @j INT=1;
	DECLARE @timecard_header_id BIGINT;

 	DROP TABLE IF EXISTS #timecardHeaderIds;
	CREATE TABLE #timecardHeaderIds
	(id INT IDENTITY(1,1),
	 timecard_header_id BIGINT);

	 INSERT INTO #timecardHeaderIds(timecard_header_id)
	 SELECT Timecard_Header_Id
	 FROM CapsPay.Tc_Timecard_Header
	 WHERE Is_Deleted=0 AND Batch_Id=@P_Batch_Id
  
 DROP TABLE IF EXISTS #timecardGrossDetails  
 CREATE TABLE #timecardGrossDetails  
    (  
        date VARCHAR(20),  
        hours VARCHAR(100),  
        multiplier VARCHAR(100),  
        hourlyPayRate DECIMAL(10,2),  
        payTypeCode VARCHAR(100),  
        costCode VARCHAR(100),  
        gross DECIMAL(10,2),  
        workState VARCHAR(20),  
        jobTitle VARCHAR(100),  
        sortOrder VARCHAR(20),  
        isColor BIT,  
        timecardHeaderId BIGINT,  
        timecardDayId BIGINT  
    ); 
	
	WHILE(@j<=@number_of_tc)
	BEGIN

	SELECT @timecard_header_id=timecard_header_id
	FROM #timecardHeaderIds
	WHERE id=@j;

    INSERT INTO #timecardGrossDetails
    (
        date,
        hours,
        multiplier,
        hourlyPayRate,
        payTypeCode,
        costCode,
        gross,
        workState,
        jobTitle,
        sortOrder,
        isColor,
        timecardHeaderId,
        timecardDayId
    )

    EXEC [CapsPay].[usp_get_timecard_details_list] @timecard_header_id,0;  
	SET @j=@j+1;
	END
  
        DECLARE @Project_Id INT =  
                    (  
                        SELECT  
                            Project_Id  
                        FROM  
                            CapsPay.Pa_Batch  
                        WHERE  
                            Batch_Id       = @P_Batch_Id  
                            AND Is_Deleted = 0  
                    );  
        DECLARE @Client_Id INT =  
                    (  
                        SELECT  
                            Client_Id  
                        FROM  
                            CapsPay.Cl_Project  
                        WHERE  
                            Project_Id     = @Project_Id  
                            AND Is_Deleted = 0  
                    );  
        DECLARE @count INT;  
        DECLARE @i INT = 1;  
        DECLARE @timecardHeader NVARCHAR(MAX) = N'';  
        DECLARE @timecardDetails NVARCHAR(MAX) = N'';  
        DECLARE @timecards NVARCHAR(MAX) = N'';  
        DECLARE @fileRefenceIds NVARCHAR(MAX) = N'';  
  
        SET @fileRefenceIds = CONCAT(   '"fileKeys": [',  
                                  (  
                                      SELECT    DISTINCT  
                                                STUFF(  
                                                    (  
                                                        SELECT  DISTINCT  
                                                                ',' + CONCAT('"', File_Reference_Id, '"')  
                                                        FROM  
                                                                CapsPay.File_Input f2  
                                                        WHERE  
                                                                f2.Batch_Id        = @P_Batch_Id  
                                                                AND f2.Is_Deleted  = 0  
                                                                AND f2.Is_Reviewed = 0  
                                                                AND f2.File_Reference_Id IS NOT NULL  
                                                        FOR XML PATH('')  
                                                    ), 1, 1, ''  
                                                     ) AS fileRefernceId  
                                  ),    ']'  
                                    );  
  
        DROP TABLE IF EXISTS #timecards;  
        CREATE TABLE #timecards  
            (  
                id               INT IDENTITY(1, 1),  
                timecardHeaderId BIGINT  
            );  
        INSERT INTO #timecards  
            (  
                timecardHeaderId  
            )  
                    SELECT  
                        tch.Timecard_Header_Id  
                    FROM  
                        CapsPay.Tc_Timecard_Header tch  
                    WHERE  
                        tch.Is_Deleted   = 0  
                        AND tch.Batch_Id = @P_Batch_Id  
                    ORDER BY  
                        1;  

		DROP TABLE IF EXISTS #expenseDetails;
		CREATE TABLE #expenseDetails
		(
		    timecard_header_id BIGINT,
		    expenseName VARCHAR(45),
		    expenseId BIGINT,
		    expenseRate VARCHAR(10),
		    expenseDate DATE,
		    expenseAcct VARCHAR(20),
		);
		
		INSERT INTO #expenseDetails
		(
		    timecard_header_id,
		    expenseName,
		    expenseId,
		    expenseRate,
		    expenseDate,
		    expenseAcct
		)
		SELECT E.Timecard_Header_Id AS timecard_header_id,
		       expdef.Expense_Name AS expenseName,
		       E.Timecard_Expense_Id AS expenseId,
		       E.Expense_Rate AS expenseRate,
		       E.Expense_Date AS expenseDate,
		       ISNULL(E.Tk1_Val, '') AS expenseAcct
		FROM CapsPay.Tc_Timecard_Header tch
		    JOIN CapsPay.Tc_Expense E
		        ON E.Timecard_Header_Id = tch.Timecard_Header_Id
		           AND E.Is_Deleted = 0
		    JOIN CapsPay.As_Expense_Definition expdef
		        ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
		WHERE expdef.Is_Active = 1
		      AND tch.Is_Deleted = 0
		      AND tch.Batch_Id = @P_Batch_Id;

  
        DROP TABLE IF EXISTS #expenseList;  
        CREATE TABLE #expenseList  
            (  
                expenseCode        VARCHAR(10),  
                expenseDescription VARCHAR(300),  
                expenseCategory    VARCHAR(10)  
            );  
  
        INSERT INTO #expenseList  
            (  
                expenseCode,  
                expenseDescription,  
                expenseCategory  
            )  
                    SELECT  
                        'CAR'                     AS expenseCode,  
                        'Car Allowance - Taxable' AS expenseDescription,  
                        'CAR'                     AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'CARR'                   AS expenseCode,  
                        'CAR RENTAL NON-TAXABLE' AS expenseDescription,  
                        'CAR'                    AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'CARRT'                AS expenseCode,  
                        'CAR RENTAL - TAXABLE' AS expenseDescription,  
                        'CAR'                  AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'HAZ'        AS expenseCode,  
                        'Hazard Pay' AS expenseDescription,  
                        'HAZ'        AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'KIT'                  AS expenseCode,  
                        'KIT RENTAL - TAXABLE' AS expenseDescription,  
                        'KIT'                  AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'KITN'                     AS expenseCode,  
                        'KIT RENTAL - NON-TAXABLE' AS expenseDescription,  
                        'KITN'                      AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'LOD'                 AS expenseCode,  
                        'LODGING-NON-TAXABLE' AS expenseDescription,  
                        'LOD'                 AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'LODT'              AS expenseCode,  
                        'LODGING - TAXABLE' AS expenseDescription,  
                        'LODT'              AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MC'               AS expenseCode,  
                        'Multi-Camera Fee' AS expenseDescription,  
                        'MC'               AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MC'                                    AS expenseCode,  
                        'Script Supervisor Multiple Camera Fee' AS expenseDescription,  
                        'MC'                                    AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MEAL'                   AS expenseCode,  
                        'MEAL ALLOWANCE-TAXABLE' AS expenseDescription,  
                        'MEAL'                   AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MEALN'                  AS expenseCode,  
                        'MEAL ALLOW-NON TAXABLE' AS expenseDescription,  
                        'MEAL'					 AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MEALP'                              AS expenseCode,  
                        'MEAL ALLOWANCE-TAXABLE-PENSIONABLE' AS expenseDescription,  
                        'MEAL'                               AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MIL'               AS expenseCode,  
                        'MILEAGE - TAXABLE' AS expenseDescription,  
                        'MIL'               AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'MILN'                  AS expenseCode,  
                        'MILEAGE - NON-TAXABLE' AS expenseDescription,  
                        'MILN'                  AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'PD'                 AS expenseCode,  
                        'PER DIEM - TAXABLE' AS expenseDescription,  
                        'PD'                 AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'PD-P'                   AS expenseCode,  
                        'PER DIEM - PENSIONABLE' AS expenseDescription,  
                        'PD'                     AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'PD2'                         AS expenseCode,  
                        'PER DIEM- NON TAXABLE- IDLE' AS expenseDescription,  
                        'PDN'                         AS expenseCategory  
                    UNION ALL  
                    SELECT  
                        'PDN'                    AS expenseCode,  
                        'Per Diem - Non-Taxable' AS expenseDescription,  
                        'PDN'                    AS expenseCategory;  
  
        DROP TABLE IF EXISTS #pdn;  
        CREATE TABLE #pdn  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    perdiemNonTaxExpenseDt DATE NULL ,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #pdn  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    perdiemNonTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctPerdiemNonTax,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRatePerdiemNonTax,  
       e.Expense_Date                 AS perdiemNonTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpensePerNonTaxId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'PDN'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
			
        DROP TABLE IF EXISTS #pd;  
        CREATE TABLE #pd  
            (  
                timecardHeaderId  BIGINT,  
                acct			  VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
				perdiemTaxExpenseDt DATE ,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #pd  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    perdiemTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctPerdiemTax,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRatePerdiemTax,  
       e.Expense_Date                 AS perdiemTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpensePerTaxId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'PD'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #miln;  
        CREATE TABLE #miln  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    mileageNonTaxExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #miln  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    mileageNonTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctMileageNonTax,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateMileageNonTax,  
       E.Expense_Date                 AS mileageNonTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseMileageNonTaxId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'MILN'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #mil;  
        CREATE TABLE #mil  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    mileageTaxExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
          INSERT INTO #mil  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    mileageTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctMileageTax,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateMileageTax,  
       E.Expense_Date                 AS mileageTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseMileageTaxId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'MIL'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
        DROP TABLE IF EXISTS #kit;  
        CREATE TABLE #kit  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    acctKitRentalExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #kit  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    acctKitRentalExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctKitRental,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateKitRental,  
       E.Expense_Date                 AS acctKitRentalExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseKitRentalId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'KIT'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
           DROP TABLE IF EXISTS #kitNT;  
        CREATE TABLE #kitNT  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    acctKitRentalNonTaxExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #kitNT  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    acctKitRentalNonTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctKitRental,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateKitRental,  
       E.Expense_Date                 AS acctKitRentalNonTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseKitRentalId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                      #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'KITN'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #haz;  
        CREATE TABLE #haz  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    hazardExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
        INSERT INTO #haz  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    hazardExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctHazard,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateHazard,  
       e.Expense_Date                 AS hazardExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseHazardId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'HAZ'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #car;  
        CREATE TABLE #car  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    carAllowanceExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #car  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    carAllowanceExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
 ISNULL(E.Tk1_Val, '')          AS acctCarAllowance,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateCarAllowance,  
       E.Expense_Date                 AS carAllowanceExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseCarAllowanceId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'CAR'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #mc;  
        CREATE TABLE #mc  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    multiCamExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #mc  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    multiCamExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctMultiCam,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateMultiCam,  
       E.Expense_Date                 AS multiCamExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseMultiCamId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'MC'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #perdiemadv;  
        CREATE TABLE #perdiemadv  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    perdiemAdvExpenseDt DATE NULL,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #perdiemadv  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    perdiemAdvExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctPerdiemAdv,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRatePerdiemAdv,  
       E.Expense_Date                 AS perdiemAdvExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpensePerdiemAdvId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'PerdiemAdv'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #mileageadv;  
        CREATE TABLE #mileageadv  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    mileageAdvExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #mileageadv  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    mileageAdvExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctMileageAdv,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateMileageAdv,  
       E.Expense_Date                 AS mileageAdvExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseMileageAdvId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'MileageAdv'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #meal;  
        CREATE TABLE #meal  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    mealAllowanceExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #meal  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    mealAllowanceExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctMealAllowance,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateMealAllowance,  
       E.Expense_Date                 AS mealAllowanceExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseMealAllowanceId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'MEAL'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #saladv;  
        CREATE TABLE #saladv  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    salAdvExpenseDt  DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #saladv  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    salAdvExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctSalAdv,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateSalAdv,  
       E.Expense_Date                 AS salAdvExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseSalAdvId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'SalAdv'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #lod;  
        CREATE TABLE #lod  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    lodgingNonTaxExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #lod  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    lodgingNonTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctLodgingNonTax,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateLodgingNonTax,  
       E.Expense_Date                 AS lodgingNonTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseLodNonTaxId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'LOD'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #lodt;  
        CREATE TABLE #lodt  
            (  
                timecardHeaderId  BIGINT,  
                acct              VARCHAR(20),  
                payRate           DECIMAL(18, 4),  
    lodgingTaxExpenseDt DATE,  
                timecardExpenseId BIGINT  
            );  
  
        INSERT INTO #lodt  
            (  
                timecardHeaderId,  
                acct,  
                payRate,  
    lodgingTaxExpenseDt,  
                timecardExpenseId  
            )  
                    SELECT  
                            E.Timecard_Header_Id           AS timecardHeaderId,  
                            ISNULL(E.Tk1_Val, '')          AS acctLodgingTax,  
                            ISNULL(E.Expense_Amount, 0.00) AS payRateLodgingTax,  
       E.Expense_Date                 AS lodgingTaxExpenseDt,  
                            E.Timecard_Expense_Id          AS timecardExpenseLodTaxId  
                    FROM  
                            CapsPay.Tc_Timecard_Header    tch  
                        JOIN  
                            CapsPay.tc_expense            E  
                                ON E.Timecard_Header_Id         = tch.Timecard_Header_Id  
                                   AND  E.Is_Deleted            = 0  
                        JOIN  
                            CapsPay.As_Expense_Definition expdef  
                                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id  
                        JOIN  
                            #expenseList                  expl  
                                ON expdef.Expense_Code          = expl.expenseCategory  
                                   AND  expl.expenseCategory    = 'LODT'  
                    WHERE  
                            expdef.Is_Active   = 1  
                            AND tch.Is_Deleted = 0  
                            AND tch.Batch_Id   = @P_Batch_Id;  
  
        DROP TABLE IF EXISTS #covidStipenddetails;  
  DROP TABLE IF EXISTS #covidStipend;  
        SELECT  
                YEAR(tce.Expense_Date)           AS cvdYear,  
                ISNULL(tce.Expense_Amount, 0.00) AS cvdStipend,  
                tce.Expense_Date                 AS cvdTestDate,  
                ISNULL(tce.Tk1_Val, '')          AS cvdAICP,  
                tce.Timecard_Expense_Id          AS timecardExpenseCovidStipendId,  
                tc.timecardHeaderId  
        INTO  
                #covidStipenddetails  
        FROM  
                #timecards                    tc  
            JOIN  
                CapsPay.tc_expense            tce  
                    ON tce.Timecard_Header_Id       = tc.timecardHeaderId  
                       AND  tce.Is_Deleted          = 0  
            JOIN  
                CapsPay.As_Expense_Definition expdef  
                    ON expdef.Expense_Definition_Id = tce.Expense_Definition_Id  
                       AND  expdef.Is_Deleted       = 0  
        WHERE  
                expdef.Expense_Description LIKE '%covid%';  
  
  ;WITH maxExpense  
  AS(  
  SELECT timecardHeaderId,MAX(timecardExpenseCovidStipendId) AS maxExpenseId  
  FROM #covidStipenddetails  
  GROUP BY timecardHeaderId)  
  SELECT cd.timecardHeaderId,  
  cd.timecardExpenseCovidStipendId,  
  cd.cvdAICP,  
  cd.cvdTestDate,  
  cd.cvdStipend,  
  cd.cvdYear  
  INTO #covidStipend  
  FROM maxExpense me  
  JOIN #covidStipenddetails cd ON me.maxExpenseId=cd.timecardExpenseCovidStipendId  
  
        SELECT  
            @count = COUNT(*)---1  
        FROM  
            #timecards;  
  
        DROP TABLE IF EXISTS #capspayTimecardHeader;  
        SELECT  
                tch.Timecard_Header_Id											AS timecardHeaderId,  
                ''																AS tcDocumentPageNumbers,  
                cl.Client_Id													AS payrollCompany,  
                ISNULL(empm.SSN, clemp.Ssn)										AS empCode,  
                REPLACE(CONCAT(clemp.Last_Name, ', ', clemp.First_Name),'"','')	AS empName,  
                REPLACE(ISNULL(loc.Fed_Id, ''),'"','')							AS empTaxId,  
                REPLACE(ISNULL(loc.Corp_Name, ''),'"','')						AS empLoanOut,  
                ISNULL(empm.Gender, '')											AS empGender,  
                REPLACE(COALESCE(clemp.Email, empm.Email, ''),'"','')			AS empEmail,  
                tch.Start_Of_Week												AS weekStartDate,  
                DATEADD(DAY, 6, tch.Start_Of_Week)								AS weekEndingDate,  
                REPLACE(cl.Client_Name,'"','')									AS productionCompany,  
                REPLACE(proj.Proj_Name,'"','')									AS project,  
                unloc.Union_Id													AS "union",  
                REPLACE(schedocc.Occ_Code,'"','')								AS schedOccCode,  
                REPLACE(schedocc.Description,'"','')							AS schedOccDescription,  
                REPLACE(sched.Schedule_Code,'"','')								AS schedule,  
                tch.Pay_Rate													AS payRate,  
                REPLACE(contType.Contract_Type,'"','')							AS contractType,  
                REPLACE(cont.Contract_Name,'"','')								AS contCode,  
                REPLACE(cont.Description,'"','')								AS contName,  
                occ.Pay_Rate													AS dealMemoRate,  
                occ.Guarantee_Hours												AS dealMemoGuaranteeHours,  
                occ.Guarantee_Days												AS dealMemoGuaranteeDays,  
                0.00															AS dealMemoGuaranteeGross,  
                tch.Rate_Units													AS dealMemoFrequency,  
                ''																AS comment,  
                tch.Estimated_Gross												AS expectedTotal,
                tch.Total_Gross													AS actualTotal,  
                tchtk.Tk1_Val													AS account,  
                0.00															AS fringeAccount,  
                ''																AS location,  
                ''																AS onProd,  
                ''																AS offProd,  
                ''																AS workZoneStudio,  
                ''																AS workZoneDriveTo,  
                ''																AS workZoneBusTo,  
                ''																AS workZoneDistant   
        INTO  
                #capspayTimecardHeader  
        FROM  
                CapsPay.Tc_Timecard_Header     tch  
            LEFT JOIN  
                CapsPay.Tc_Timecard_Header_Tk  tchtk  
                    ON tchtk.Timecard_Header_Id        = tch.Timecard_Header_Id  
                       AND  tchtk.Is_Deleted           = 0  
            JOIN  
                CapsPay.Pa_Batch               pb  
                    ON pb.Batch_Id                     = tch.Batch_Id  
                       AND  pb.Is_Deleted              = 0  
            JOIN  
                CapsPay.Cl_Project             proj  
                    ON proj.Project_Id                 = pb.Project_Id  
                       AND  proj.Is_Deleted            = 0  
            JOIN  
                CapsPay.Cl_Client              cl  
                    ON cl.Client_Id                    = proj.Client_Id  
                       AND  cl.Is_Deleted              = 0  
            JOIN  
                CapsPay.Em_Project_Employee    projemp  
                    ON projemp.Project_Employee_Id     = tch.Project_Employee_Id  
                       AND  projemp.Is_Deleted         = 0  
            JOIN  
                CapsPay.Em_Employee            clemp  
                    ON clemp.Employee_Id               = projemp.Employee_Id  
                       AND  clemp.Is_Deleted           = 0  
            LEFT JOIN  
                CapsPay.Eo_Eor_Employee        emp  
                    ON emp.Eor_Employee_Id             = ISNULL(clemp.Eor_Employee_Id, tch.Eor_Employee_Id)  
                       AND  emp.Is_Deleted             = 0  
            LEFT JOIN  
                CapsPay.Eo_Eor_Employee_Master empm  
                    ON empm.Eor_Employee_Master_Id     = emp.Eor_Employee_Master_Id  
                       AND  empm.Is_Deleted            = 0  
            LEFT JOIN  
                CapsPay.Eo_Eor_Loan_Out_Corp   loc  
                    ON loc.Eor_Loan_Out_Corp_Id        = emp.Eor_Loan_Out_Corp_Id  
                       AND  loc.Is_Deleted             = 0  
            JOIN  
                CapsPay.Ax_Union_Local         unloc  
                    ON unloc.Union_Local_Id            = tch.Union_Local_Id  
                       AND  unloc.Is_Deleted           = 0  
            JOIN  
                CapsPay.Em_Occupation          occ  
                    ON occ.Occupation_Id               = tch.Occupation_Id  
                       AND  occ.Project_Employee_Id    = projemp.Project_Employee_Id  
                       AND  occ.Is_Deleted             = 0  
            JOIN  
                CapsPay.Hg_Schedule_Occupation schedocc  
                    ON schedocc.Schedule_Occupation_Id = occ.Schedule_Occupation_Id  
                       AND  schedocc.Is_Deleted        = 0  
            JOIN  
                CapsPay.Hg_Schedule            sched  
                    ON sched.Schedule_Id               = schedocc.Schedule_Id  
                       AND  sched.Is_Deleted           = 0  
            JOIN  
                CapsPay.Hg_Contract_Type       contType  
                    ON contType.Contract_Type_Id       = proj.Contract_Type_Id  
                       AND  contType.Is_Deleted        = 0  
            JOIN  
                CapsPay.Hg_Contract            cont  
                    ON cont.Contract_Id                = tch.Contract_Id  
                       AND  cont.Is_Deleted            = 0  
        WHERE  
                tch.Batch_Id       = @P_Batch_Id  
                AND tch.Is_Deleted = 0;  
  
        DROP TABLE IF EXISTS #timecardday;  
        SELECT  DISTINCT  
                tcd.Timecard_Header_Id                           AS timecardHeaderId,  
                tcd.Timecard_Day_Id                              AS timecardDayId,  
                0                                                AS timecardGrossId,  
                tcd.G_Date                                       AS earnedDate,  
      DATENAME(dw, tcd.G_Date)                         AS [weekDay],  
                schedocc.Occ_Code                                AS occCode,  
                schedocc.Description                             AS occName,  
                IIF(tcd.Work_Status = 'travel', 'true', 'false') AS travel,  
                tcd.G_Work_Zone                                  AS locationType,  
                tcd.Work_Status                                  AS dayType,  
                tcd.G_Time_In                                    AS callTime,  
                tcd.G_Time_M1_Out                                AS meal1Out,  
                tcd.G_Time_M1_In                                 AS meal1In,  
                tcd.G_Time_M2_Out                                AS meal2Out,  
                tcd.G_Time_M2_In                                 AS meal2In,  
                tcd.G_Time_Out                                   AS wrapTime,  
                IIF(  
                    (  
                        tch.Rate_Units = 'W'  
                        OR  tch.Rate_Units = 'D'  
                    ),  
                    IIF(tcd.Pay_Rate = 0, tch.Pay_Rate, tcd.Pay_Rate),  
                    tcd.Hourly_Pay_Rate)                         AS rate,  
                ISNULL(tcd.Tk1_Val, tchtk.Tk1_Val)               AS accountCode,  
                ISNULL(tcd.Tk3_Val, tchtk.Tk3_Val)               AS [location],  
                ISNULL(tcd.Tk2_Val, tchtk.Tk2_Val)               AS [set],  
                loc.Loc_State                                    AS workState,  
                CONCAT(loc.Loc_Code, ' - ', proj_loc.Zip)        AS workCity,  
                tcd.G_Is_Ndb                                     AS ndb  
        INTO  
                #timecardday  
        FROM  
                #timecards                     t  
            JOIN  
                CapsPay.Tc_Timecard_Header     tch  
                    ON t.timecardHeaderId              = tch.Timecard_Header_Id  
                       AND  tch.Is_Deleted             = 0  
            JOIN  
                CapsPay.Tc_Timecard_Day        tcd  
                    ON t.timecardHeaderId              = tcd.Timecard_Header_Id  
                       AND  tcd.Is_Deleted             = 0  
            INNER JOIN  
                CapsPay.Cl_Project_Location    proj_loc  
                    ON proj_loc.Project_Location_Id    = COALESCE(tcd.Project_Location_Id, tch.Project_Location_Id)  
            JOIN  
                CapsPay.Su_Location            loc  
                    ON loc.Location_Id                 = COALESCE(tcd.Location_Id, tch.Location_Id)  
                       AND  loc.Is_Deleted             = 0  
            JOIN  
                CapsPay.Em_Occupation          occ  
                    ON occ.Occupation_Id               = ISNULL(tcd.Occupation_Id, tch.Occupation_Id)  
            JOIN  
                CapsPay.Hg_Schedule_Occupation schedocc  
                    ON schedocc.Schedule_Occupation_Id = occ.Schedule_Occupation_Id  
                       AND  schedocc.Is_Deleted        = 0  
            LEFT JOIN  
                CapsPay.Tc_Timecard_Header_Tk  tchtk  
                    ON tchtk.Timecard_Header_Id        = tch.Timecard_Header_Id  
                       AND  tchtk.Is_Deleted           = 0;  
  
 					   DROP TABLE IF EXISTS #timecardgross;
 DROP TABLE IF EXISTS #timecardgross;
SELECT DISTINCT
       t.timecardHeaderId AS timecardHeaderId,
       t.timecardDayId AS timecardDayId,
       SUBSTRING(t.date, 1, 5) AS date,
       t.hours AS hoursWorked,
       t.multiplier AS multiplier,
       t.hourlyPayRate AS hourlyPayRate,
       t.payTypeCode AS payTypeCode,
       t.costCode AS costCode,
       t.gross AS gross,
       t.workState AS workState,
       t.jobTitle AS jobTitle,
       t.sortOrder AS sortOrder
INTO #timecardgross
FROM #timecardGrossDetails t
   
        DROP TABLE IF EXISTS #daySubSection;  
        SELECT  DISTINCT  
                timecardDayId,  
                0    AS gp_st,  
                0    AS gp_1_5G,  
                0    AS gp_1_5X,  
                0    AS gp_2X,  
                0    AS gp_2_5X,  
                0    AS gp_3X,  
                0    AS gp_4X,  
                0    AS gp_5X,  
                0    AS gp_6X,  
                0    AS gp_mps,  
                0    AS gp_turnAround,  
                0    AS gp_travel,  
                0    AS gp_other,  
                ''   AS account,  
                0.00 AS rate,  
                ''   AS [type],  
                0    AS [hours],  
                0.00 AS total  
        INTO  
                #daySubSection  
        FROM  
                #timecardday;  
  
  
        WHILE (@i <= @count)  
            BEGIN  
                SET @timecardHeader =  
                    (  
                        SELECT  DISTINCT  
                                t.timecardHeaderId,  
                                capspayTimecardHeader.payrollCompany,  
                                (  
                                    SELECT  DISTINCT  
                                            empCode    AS code,  
                                            empName    AS name,  
                                            empTaxId   AS taxId,  
                                            empLoanOut AS loanOut,  
                                            empGender  AS gender,  
                                            empEmail   AS email  
                                    FROM  
                                            #capspayTimecardHeader itch  
                                    WHERE  
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS employee,  
                                capspayTimecardHeader.weekStartDate,  
                                capspayTimecardHeader.weekEndingDate,  
                                capspayTimecardHeader.productionCompany,  
                                capspayTimecardHeader.project,  
                                capspayTimecardHeader.[union],  
                                (  
                                    SELECT  DISTINCT  
                                            itch.schedOccCode        AS code,  
                                            itch.schedOccDescription AS name  
                                    FROM  
                                            #capspayTimecardHeader itch  
                                    WHERE  
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS occupation,  
                                capspayTimecardHeader.schedule,  
                                capspayTimecardHeader.payRate,  
                                capspayTimecardHeader.contractType,  
                                (  
                                    SELECT  DISTINCT  
                                            itch.contCode AS code,  
                                            itch.contName AS name  
                                    FROM  
                                            #capspayTimecardHeader itch  
                                    WHERE  
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS contract,  
                                (  
                                    SELECT  DISTINCT  
                                            itch.dealMemoRate           AS rate,  
                                            itch.dealMemoGuaranteeHours AS guaranteedHours,  
                                            itch.dealMemoGuaranteeDays  AS guaranteedDays,  
                                            itch.dealMemoGuaranteeGross AS guaranteedGross,  
                                            itch.dealMemoFrequency      AS frequency  
                                    FROM  
                                            #capspayTimecardHeader itch  
                                    WHERE  
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS dealMemo,  
                                JSON_QUERY('[' + CONCAT('"', capspayTimecardHeader.comment, '"') + ']') AS comment,  
                                capspayTimecardHeader.expectedTotal,
                                capspayTimecardHeader.actualTotal,  
                                capspayTimecardHeader.account,  
                                capspayTimecardHeader.fringeAccount,  
                                capspayTimecardHeader.location,  
                                capspayTimecardHeader.onProd,  
                                capspayTimecardHeader.offProd,  
                                (  
                                    SELECT  DISTINCT  
                                            '' AS studio,  
                                            '' AS driveTo,  
                                            '' AS busTo,  
                                            '' AS distant  
                                    FROM  
                                            #capspayTimecardHeader itch  
                                    WHERE  
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS workZone,  
                                (  
                                    SELECT  DISTINCT  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #pdn pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpensePerNonTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #pdn pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctPerdiemNonTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #pdn pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRatePerdiemNonTax,  
                 ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.perdiemNonTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #pdn pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS perdiemNonTaxExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #pd pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpensePerTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #pd pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctPerdiemTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #pd pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRatePerdiemTax,  
                               ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.perdiemTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #pd pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                  ),''   
                                                  ) AS perdiemTaxExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #miln pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseMileageNonTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #miln pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctMileageNonTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #miln pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateMileageNonTax,  
                               ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.mileageNonTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #miln pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS mileageNonTaxExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #mil pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseMileageTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #mil pdn  
                                                    WHERE  
      pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctMileageTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #mil pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateMileageTax,  
                                    ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.mileageTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #mil pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS mileageTaxExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #kit pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseKitRentalId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #kit pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctKitRental,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #kit pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateKitRental,  
                                        ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.acctKitRentalExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #kit pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS acctKitRentalExpenseDt,  
              ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #kitNT pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseKitRentalNonTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #kitNT pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctKitRentalNonTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM #kitNT pdn   
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateKitRentalNonTax,  
                                           ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.acctKitRentalNonTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #kitNT pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS acctKitRentalNonTaxExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #haz pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseHazardId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #haz pdn  
      WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctHazard,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #haz pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateHazard,  
                                              ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.hazardExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #haz pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS hazardExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #car pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseCarAllowanceId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #car pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctCarAllowance,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #car pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateCarAllowance,  
                                                  ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.carAllowanceExpenseDt AS VARCHAR(50))  
                                                    FROM  
                #car pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS carAllowanceExpenseDt,  
												   ISNULL(
                              (
                                  SELECT TOP 1
                                         CAST(pdn.multiCamExpenseDt AS VARCHAR(50))
                                  FROM #mc pdn
                                  WHERE pdn.timecardHeaderId = it.timecardHeaderId
                              ),
                              ''
                                    ) AS multiCamExpenseDt,
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #mc pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseMultiCamId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #mc pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctMultiCam,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #mc pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateMultiCam,  
                                                     ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.carAllowanceExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #car pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS carAllowanceExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #perdiemadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpensePerdiemAdvId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                     FROM  
                                                            #perdiemadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctPerdiemAdv,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #perdiemadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRatePerdiemAdv,  
                                       ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.perdiemAdvExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #perdiemadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS perdiemAdvExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #mileageadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseMileageAdvId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #mileageadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctMileageAdv,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #mileageadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateMileageAdv,  
                                    ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                       CAST( pdn.mileageAdvExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #mileageadv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS mileageAdvExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #meal pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseMealAllowanceId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #meal pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctMealAllowance,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #meal pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateMealAllowance,  
                                  ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.mealAllowanceExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #meal pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS mealAllowanceExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #saladv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseSalAdvId,  
                                            ISNULL(  
   (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #saladv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctSalAdv,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #saladv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateSalAdv,  
                                    ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.salAdvExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #saladv pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS salAdvExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #lod pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseLodNonTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #lod pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctLodgingNonTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #lod pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateLodgingNonTax,  
                                         ISNULL(  
                          (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.lodgingNonTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #lod pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS lodgingNonTaxExpenseDt,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.timecardExpenseId  
                                                    FROM  
                                                            #lodt pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0  
                                                  ) AS timecardExpenseLodTaxId,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.acct  
                                                    FROM  
                                                            #lodt pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), ''  
                                                  ) AS acctLodgingTax,  
                                            ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                            pdn.payRate  
                                                    FROM  
                                                            #lodt pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ), 0.00  
                                                  ) AS payRateLodgingTax,  
                                            0       AS timecardExpenseOtherId,  
                                           ISNULL(  
                                                (  
                                                    SELECT  TOP 1  
                                                           CAST( pdn.lodgingTaxExpenseDt AS VARCHAR(50))  
                                                    FROM  
                                                            #lodt pdn  
                                                    WHERE  
                                                            pdn.timecardHeaderId = it.timecardHeaderId  
                                                ),''   
                                                  ) AS lodgingTaxExpenseDt,  
                                            ''      AS acctOther,  
                                            0.00    AS payRateOther,  
            '' AS otherExpenseDt ,  
                                            (  
                                                SELECT  DISTINCT  
                                                        itch.cvdYear                       AS year,  
                                                        itch.cvdStipend                    AS covidStipend,  
                                                        itch.cvdTestDate				   AS covidTestDate,  
                                                        itch.cvdAICP                       AS aicp,  
                                                        itch.timecardExpenseCovidStipendId AS timecardExpenseCovidStipendId  
                                                FROM  
                                                        #covidStipend itch  
                                                WHERE  
                                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                                FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                            )       AS covidStipend  
                                    FROM  
                                            #timecards it  
                                   
                                    WHERE  
                                            it.timecardHeaderId = t.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS reimbursement,  
  
                                     (  
          SELECT DISTINCT  
          tcd.timecardDayId,  

          tcd.date     AS date,  
          tcd.hoursWorked    AS hoursWorked,  
          tcd.multiplier    AS multiplier,  
          tcd.hourlyPayRate   AS hourlyPayRate,  
          tcd.payTypeCode    AS payTypeCode,  
          tcd.costCode    AS costCode,  
          tcd.gross     AS gross,  
          tcd.workState    AS workState,  
          tcd.jobTitle    AS jobTitle,  
          tcd.sortOrder    AS sortOrder  
          FROM #timecardgross tcd  
          WHERE tcd.timecardHeaderId = t.timecardHeaderId
          FOR JSON AUTO  
           ) AS grossDetails,

		   (  
          SELECT DISTINCT  
          expenseName,
          expenseId,
          expenseRate,
          expenseDate,
          expenseAcct FROM #expenseDetails two
          WHERE two.timecard_header_id = t.timecardHeaderId
		  ORDER BY two.expenseId
          FOR JSON AUTO  
           ) AS expenseDetails,
                                (  
                                    SELECT  DISTINCT  
                                            0.00 AS paidVacation,  
                                            0.00 AS paidHoliday,  
                                            0.00 AS otherFringeDetails,  
                                            0.00 AS productionFee,  
                                            0.00 AS accruedFringes  
                                    FROM  
                                            #capspayTimecardHeader itch  
                                    WHERE  
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId  
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                )                                                                       AS vacationDetails  
                        FROM  
                                #timecards             t  
                            JOIN  
                                #capspayTimecardHeader capspayTimecardHeader  
                                    ON capspayTimecardHeader.timecardHeaderId = t.timecardHeaderId  
                        WHERE  
                                t.id = @i  
                        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER  
                    );  
  
                SELECT  
                    @timecardHeader  
                    = CONCAT(  
                                '"capspayTimecardHeader" : ',  
                                REPLACE(  
                                           REPLACE(  
                                                      REPLACE(  
                                                                 REPLACE(  
                                                                            REPLACE(  
                                                                                       REPLACE(@timecardHeader, '\', ''),  
                                                                                       '"{"', '{"'  
                                                                                   ), '"}"', '"}'  
                                                                        ), '}"},"', '}},"'  
                                                             ), '}"}', '}}'  
                                                  ), '","vacationDetails"', ',"vacationDetails"'  
                                       )  
                            );  
  
                SET @timecardDetails =  
                    (  
                        SELECT  
                            *  
                        FROM  
                            (  
                                SELECT  
                                        tcd.timecardDayId,  
                                        tcd.timecardGrossId,  
                                        tcd.earnedDate,  
                                        tcd.[weekDay],  
                                        (  
                                            SELECT  
                                                itcd.occCode AS code,  
                                                itcd.occName AS [name]  
                                            FROM  
                                                #timecardday itcd  
                                            WHERE  
                                                itcd.timecardDayId = tcd.timecardDayId  
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                        )  AS occupation,  
                                        tcd.travel,  
                                        tcd.locationType,  
                                        tcd.dayType,  
                                        tcd.callTime,  
                                        tcd.meal1Out,  
                                        tcd.meal1In,  
                                        tcd.meal2Out,  
                                        tcd.meal2In,  
                                        tcd.wrapTime,  
                                        tcd.rate,  
                                        tcd.accountCode,  
                                        tcd.[location],  
                                        tcd.[set],  
                                        tcd.workState,  
                                        tcd.workCity,  
                                        tcd.ndb,  
                                        (  
                                            SELECT  DISTINCT  
                                                    itcd.gp_st,  
                                                    itcd.gp_1_5G,  
                                                    itcd.gp_1_5X,  
                                                    itcd.gp_2X,  
                                                    itcd.gp_2_5X,  
                                                    itcd.gp_3X,  
                                                    itcd.gp_4X,  
                                                    itcd.gp_5X,  
                                                    itcd.gp_6X,  
                                                    itcd.gp_mps,  
                                                    itcd.gp_turnAround,  
                                                    itcd.gp_travel,  
                                                    itcd.gp_other  
                                            FROM  
                                                    #daySubSection itcd  
                                            WHERE  
                                                    itcd.timecardDayId = tcd.timecardDayId  
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                        )  AS grossByPayType,  
                                        (  
   SELECT  DISTINCT  
                                                    ds.account,  
                                                    ds.rate,  
                                                    ds.[type],  
                                                    ds.[hours],  
                                                    ds.total  
                                            FROM  
                                                    #daySubSection ds  
                                            WHERE  
                                                    ds.timecardDayId = tcd.timecardDayId  
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER  
                                        )  AS summerizedTotal  
                                FROM  
                                        #timecards   t  
                                    JOIN  
                                        #timecardday tcd  
                                            ON tcd.timecardHeaderId = t.timecardHeaderId  
                                WHERE  
                                        t.id = @i  
                            ) AS capspayTimecardDetails  
                        FOR JSON AUTO, ROOT('capspayTimecardDetails')  
                    );  
  
                SELECT  
                    @timecardDetails  
                    = REPLACE(  
                                 REPLACE(  
                                            REPLACE(  
                                                       REPLACE(  
                                                                  REPLACE(  
                                                                             REPLACE(@timecardDetails, '\', ''), '"{"',  
                                                                             '{"'  
                                                                         ), '"}"', '"}'  
                                                              ), '}"},"', '}},"'  
                                                   ), '}"}', '}}'  
                                        ), '}",', '},'  
                             );  
                SET @timecardDetails = SUBSTRING(@timecardDetails, 2, LEN(@timecardDetails) - 2);  
  
                --SET @timecardHeader = CONCAT('{', @timecardHeader, '}');  
                SET @timecardDetails  
                    = CONCAT(  
                                --'{',  
                                @timecardDetails, ',"isReworkRequired":2,"batchId":',  
                                CONVERT(VARCHAR(20), @P_Batch_Id), ',"projectId":', CONVERT(VARCHAR(20), @Project_Id),  
                                ',"clientId":', CONVERT(VARCHAR(20), @Client_Id),  
                                IIF(@count > 1 AND  @i != @count, '},{', '')  
                            );  
        SELECT  
                    @timecards  
                    --IIF(LEN(@timecards) > 1, ',', '')  
                    = CONCAT(@timecards, @timecardHeader, ',', REPLACE(@timecardDetails, '{,', '{'));  
  
                SET @timecardHeader = N'';  
                SET @timecardDetails = N'';  
                SET @i = @i + 1;  
            END;  
  
        SELECT  
            CONCAT(  
                      '{"capspayTimecards": [{', @timecards, '}],"capspayTrackingId":',  
                      CONVERT(VARCHAR(30), @P_Batch_Id), ',', @fileRefenceIds, '}'  
                  );  
    END;  

	GO