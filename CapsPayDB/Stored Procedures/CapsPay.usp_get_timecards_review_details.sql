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
																AND File_Type='TIMECARD_REVIEW'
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
		    expenseRate VARCHAR(15),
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
			   E.Expense_Amount AS expenseRate,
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
  
        SELECT  
            @count = COUNT(*)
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
				ISNULL(tch.Total_Gross,0)+ISNULL(tch.Total_Expenses,0)          AS actualTotal,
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
                AND tch.Is_Deleted = 0 AND pb.Payroll_Soruce_Id = 1;  
  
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
                       AND  tchtk.Is_Deleted           = 0
			JOIN  
                CapsPay.Pa_Batch               pb  
                    ON pb.Batch_Id                     = tch.Batch_Id  
                       AND  pb.Is_Deleted              = 0 
				WHERE pb.Payroll_Soruce_Id = 1;  
  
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


				IF 	EXISTS ( SELECT 1 FROM  CapsPay.Pa_Batch
                             WHERE Batch_Id   = @P_Batch_Id   AND Is_Deleted = 0 AND Payroll_Soruce_Id = 1

							)
							begin
                SET @timecardDetails  
                    = CONCAT(  
                                @timecardDetails, ',"isReworkRequired":2,"batchId":',  
                                CONVERT(VARCHAR(20), @P_Batch_Id), ',"projectId":', CONVERT(VARCHAR(20), @Project_Id),  
                                ',"clientId":', CONVERT(VARCHAR(20), @Client_Id),  
                                IIF(@count > 1 AND  @i != @count, '},{', '')  
                            ) 
							end
							ELSE
							begin
				SET @timecardDetails  
                    = ''
							end
        SELECT  
                    @timecards  
                    = CONCAT(@timecards, @timecardHeader, ',', REPLACE(@timecardDetails, '{,', '{'));  
  
                SET @timecardHeader = N'';  
                SET @timecardDetails = N'';  
                SET @i = @i + 1;  
            END;  
  
        
				  
				IF 	EXISTS ( SELECT 1 FROM  CapsPay.Pa_Batch
                             WHERE Batch_Id   = @P_Batch_Id   AND Is_Deleted = 0 AND Payroll_Soruce_Id = 1

							)
							begin
                SELECT  
            CONCAT(  
                      '{"capspayTimecards": [{', @timecards, '}],"capspayTrackingId":',  
                      CONVERT(VARCHAR(30), @P_Batch_Id), ',', @fileRefenceIds, '}'  
                  );  

							end
							ELSE
							begin
				SELECT  
            CONCAT(  
                      '{"capspayTimecards": [{', '', '}],"capspayTrackingId":',  
                      CONVERT(VARCHAR(30), @P_Batch_Id), ',', @fileRefenceIds, '}'  
                  );  

							end
    END;