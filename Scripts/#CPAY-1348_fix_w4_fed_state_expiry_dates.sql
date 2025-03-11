

/*

Please provide a list of employees with exempt status for both Federal and CA state, as this information is set to expire on Feb 15th, 2024.

The report should include the following details for each employee:

Employee Name
Email Address
Fed W4 status of exempt
CA W4 status of exempt

*/


DECLARE
    @Current_Effective_Date DATE = DATEFROMPARTS(YEAR(GETDATE()), 02, 01),
    @Current_Expiry_Date    DATE = DATEFROMPARTS(YEAR(GETDATE()), 02, 14),
    @Future_Expiry_Date     DATE = DATEFROMPARTS(YEAR(GETDATE()) + 1, 02, 15);
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY

	IF NOT(MONTH(GETDATE())=2 AND DAY(GETDATE())=15)

	BEGIN 
	RETURN;
    END;

        DROP TABLE IF EXISTS #W4Federal;
        WITH CTE
        AS (   SELECT  DISTINCT
                       eem.SSN,
                       W4S.Internal_Param_Name,
                       W4S.Value,
                       CAST(eem.First_Name AS VARCHAR(100)) + ', ' + CAST(eem.Last_Name AS VARCHAR(100)) AS NameofPerson,
                       ee.Eor_Id,
                       eem.Email,
                       ee.Eor_Employee_Id
               FROM
                       CapsPay.Eo_Eor_Employee          ee
                   JOIN
                       CapsPay.Eo_Eor_Employee_Master   eem
                           ON ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
                              AND ee.Is_Deleted = 0
                              AND eem.Is_Deleted = 0
                   INNER JOIN
                       CapsPay.Eo_Eor_Employee_W4_State W4S
                           ON ee.Eor_Employee_Id = W4S.Eor_Employee_Id
                              AND ee.Is_Deleted = 0
                              AND W4S.Is_Deleted = 0
               WHERE
                       W4S.Internal_Param_Name IN (
                                                      'EXEMPT'
                                                  )
                       AND W4S.Value = 'True'
                       AND W4S.State = 'CA'
                       AND ee.Status = 'A')
        SELECT  DISTINCT
                CTE.SSN,
                w4fed.Eor_Employee_W4_Fed_Id,
                CTE.NameofPerson,
                CTE.Eor_Employee_Id,
                CASE
                    WHEN CTE.Eor_Id = 1
                        THEN
                        'CAPS'
                    WHEN CTE.Eor_Id = 3
                        THEN
                        'PAI'
                END                   AS EOR,
                CTE.Email,
                --CTE.Effective_Date AS State_Effective_Date,
                w4fed.Effective_Date  AS Federal_Effective_Date,
                w4fed.Exempt_Expiry   AS Federal_Expiry_Date,
                w4fed.[Is_Fwt_Exempt] AS 'Fed W4 status of exempt',
                CASE
                    WHEN MAX(   CASE
                                    WHEN CTE.Internal_Param_Name = 'EXEMPT'
                                        THEN
                                        CTE.Value
                                END
                            ) = 'FALSE'
                        THEN
                        0
                    WHEN MAX(   CASE
                                    WHEN CTE.Internal_Param_Name = 'EXEMPT'
                                        THEN
                                        CTE.Value
                                END
                            ) = 'TRUE'
                        THEN
                        1
                    ELSE
                        MAX(   CASE
                                   WHEN CTE.Internal_Param_Name = 'EXEMPT'
                                       THEN
                                       CTE.Value
                               END
                           )
                END                   AS 'CA W4 status of exempt'
        INTO
                #W4Federal
        FROM
                CTE
            JOIN
                [CapsPay].[Eo_Eor_Employee_W4_Fed] w4fed (NOLOCK)
                    ON CTE.Eor_Employee_Id = w4fed.Eor_Employee_Id
                       AND w4fed.Is_Deleted = 0
                       AND w4fed.[Is_Fwt_Exempt] = 1
                       AND w4fed.[Is_Latest] = 1
                       AND w4fed.Is_Current_W4_Federal = 1
        GROUP BY
                CTE.SSN,
                CTE.NameofPerson,
                CTE.Eor_Id,
                CTE.Eor_Employee_Id,
                CTE.Email,
                w4fed.Exempt_Expiry,
                w4fed.Effective_Date,
                w4fed.[Is_Fwt_Exempt],
                w4fed.Eor_Employee_W4_Fed_Id;

        DROP TABLE IF EXISTS #finalset;
        SELECT  DISTINCT
                WF.SSN,
                ST.Eor_Employee_W4_State_Id,
                WF.NameofPerson,
                WF.Eor_Employee_Id,
                WF.Eor_Employee_W4_Fed_Id,
                WF.EOR,
                WF.Email,
                WF.Federal_Effective_Date,
                WF.Federal_Expiry_Date,
                ST.Value AS 'State_Expiry_Date',
                WF.[Fed W4 status of exempt],
                WF.[CA W4 status of exempt]
        INTO
                #finalset
        FROM
                #W4Federal                         WF
            INNER JOIN
                [CapsPay].Eo_Eor_Employee_W4_State ST
                    ON ST.Eor_Employee_Id = WF.Eor_Employee_Id
        WHERE
                ST.Internal_Param_Name IN (
                                              'EXEMPTEXPIRY'
                                          )
                AND ST.State = 'CA';

        -- update federal expiry 
        UPDATE
                Tgt
        SET
                Tgt.Exempt_Expiry = CASE
                                        WHEN CAST(Tgt.Effective_Date AS DATE) >= @Current_Effective_Date
                                            THEN
                                            @Future_Expiry_Date
                                        WHEN CAST(Tgt.Effective_Date AS DATE) < @Current_Effective_Date
                                            THEN
                                            @Current_Expiry_Date
                                    END,
                Tgt.Updated_On = GETDATE(),
                Tgt.Updated_By = 37600
        FROM
                #finalset                          Src
            INNER JOIN
                [CapsPay].[Eo_Eor_Employee_W4_Fed] Tgt
                    ON Tgt.Eor_Employee_Id = Src.Eor_Employee_Id
                       AND Tgt.Eor_Employee_W4_Fed_Id = Src.Eor_Employee_W4_Fed_Id
        WHERE
                Src.Federal_Expiry_Date IS NULL;



        -- update State expiry 

        UPDATE
                Tgt
        SET
                Tgt.Value = CASE
                                WHEN CAST(Src.Federal_Effective_Date AS DATE) >= @Current_Effective_Date
                                    THEN
                                    @Future_Expiry_Date
                                WHEN CAST(Src.Federal_Effective_Date AS DATE) < @Current_Effective_Date
                                    THEN
                                    @Current_Expiry_Date
                            END,
                Tgt.Updated_On = GETDATE(),
                Tgt.Updated_By = 37600
        FROM
                #finalset                            Src
            INNER JOIN
                [CapsPay].[Eo_Eor_Employee_W4_State] Tgt
                    ON Tgt.Eor_Employee_Id = Src.Eor_Employee_Id
                       AND Tgt.Eor_Employee_W4_State_Id = Src.Eor_Employee_W4_State_Id
        WHERE
                Src.Federal_Expiry_Date IS NULL
                AND Src.State_Expiry_Date IS NULL;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;

        SET @ErrorMessage
            = CONCAT(
                        'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                        ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                    );
        SET @ErrorSeverity = ERROR_SEVERITY();
        SET @ErrorState = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);


    END CATCH;

END;