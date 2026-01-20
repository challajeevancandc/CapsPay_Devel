SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_reduce_us_taxes_based_on_canada_taxes]
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Ps_Eor_Tax tax
                ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tax.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = tax.Tax_Type_Id
                   AND pt.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ps.Is_Deleted = 0
              AND tax.Is_Employee_Tax = 1
              AND pt.Country = 'CA'
    )
    BEGIN
        RETURN;
    END;



    DECLARE @V_Case TINYINT = 0,
            @V_Canada_PIT DECIMAL(20, 2) = 0,
            @V_US_SIT DECIMAL(20, 2) = 0,
            @i INT = 1,
            @V_Employee_Count INT = 0,
            @V_Eor_Employee_Id INT,
            @V_US_SIT_Count INT = 0,
            @j INT = 1,
            @V_Reduce_Amount DECIMAL(20, 2) = 0;


    DROP TABLE IF EXISTS #tmp_employees;
    CREATE TABLE #tmp_employees
    (
        id INT IDENTITY(1, 1),
        Eor_Employee_Id INT
    );


    INSERT INTO #tmp_employees
    (
        Eor_Employee_Id
    )
    SELECT DISTINCT
           ps.Eor_Employee_Id
    FROM CapsPay.Ps_Pay_Sheet ps
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ps.Is_Deleted = 0;

    SELECT @V_Employee_Count = COUNT(*)
    FROM #tmp_employees;


    WHILE (@i <= @V_Employee_Count)
    BEGIN
        SELECT @V_Eor_Employee_Id = t.Eor_Employee_Id
        FROM #tmp_employees t
        WHERE t.id = @i;

        DROP TABLE IF EXISTS #tmpded;
        SELECT pt.Description,
               tax.Amount,
               pt.Country,
               pt.Tax_Type_Id,
               pt.Tax_Type,
               ps.Eor_Employee_Id,
               tax.Ps_Eor_Tax_Id
        INTO #tmpded
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Ps_Eor_Tax tax
                ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tax.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_Type pt
                ON pt.Tax_Type_Id = tax.Tax_Type_Id
                   AND pt.Is_Deleted = 0
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
          LEFT JOIN CapsPay.Tc_Tax_Override tco ON tco.Timecard_Header_Id=tch.Timecard_Header_Id AND tco.Is_Deleted=0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ps.Is_Deleted = 0
              AND ps.Eor_Employee_Id = @V_Eor_Employee_Id
			  AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
              AND tax.Is_Employee_Tax = 1
              AND tco.Tc_Tax_Override_Id IS NULL; 

        DROP TABLE IF EXISTS #tmp_apilog;
        SELECT *
        INTO #tmp_apilog
        FROM #tmpded
        WHERE (
                  Tax_Type LIKE '%-SIT-%'
                  OR Tax_Type = '00-000-0000-FIT-000'
              );

        INSERT INTO CapsPay.API_Log
        (
            Method_Name,
            Step,
            Msg,
            Created_On,
            Created_By
        )
        SELECT 'usp_gtn_reduce_us_taxes_based_on_canada_taxes' AS Method_Name,
               'Invoice_Group_Id: ' + CAST(@P_Invoice_Group_Id AS VARCHAR(50)) AS Step,
               'Description: ' + Description + ', Amount: ' + CAST(Amount AS VARCHAR(50)) + +', Tax_Type_Id: '
               + CAST(Tax_Type_Id AS VARCHAR(50)) + ', Tax_Type: ' + Tax_Type + ', Eor_Employee_Id: '
               + CAST(Eor_Employee_Id AS VARCHAR(50)) + ', Ps_Eor_Tax_Id: ' + CAST(Ps_Eor_Tax_Id AS VARCHAR(50)) Msg,
               GETDATE() AS Created_On,
               @P_User_Id AS Created_By
        FROM #tmp_apilog;

        UPDATE tax
        SET tax.Amount = IIF(tax.Amount > canfed.Amount, tax.Amount - canfed.Amount, 0)
        FROM CapsPay.Ps_Eor_Tax tax
            JOIN #tmpded usfed
                ON usfed.Tax_Type_Id = tax.Tax_Type_Id
                   AND usfed.Ps_Eor_Tax_Id = tax.Ps_Eor_Tax_Id
            JOIN #tmpded canfed
                ON canfed.Tax_Type = '80-000-0000-FIT-000'
                   AND usfed.Tax_Type = '00-000-0000-FIT-000'
				   where tax.Amount!=0
				   AND NOT EXISTS(SELECT *
				   FROM CapsPay.Tc_Timecard_Header_Adjustment tcha
				   WHERE tax.Timecard_Header_Id=tcha.Timecard_Header_Id
				   AND tcha.Is_Negative_Adjustment=1 AND tcha.Is_Deleted=0)

        DROP TABLE IF EXISTS #canadapit;
        SELECT ISNULL(SUM(Amount),0.00) AS canadapitamount
        INTO #canadapit
        FROM #tmpded
        WHERE Country = 'CA'
              AND Tax_Type LIKE '%-PIT-%';

        DROP TABLE IF EXISTS #ussit;
        SELECT *,
               ROW_NUMBER() OVER (ORDER BY a.Tax_Type) AS rownum
        INTO #ussit
        FROM
        (
            SELECT Eor_Employee_Id,
                   Tax_Type,
                   Tax_Type_Id,
                   SUM(Amount) AS usasitamount
            FROM #tmpded
            WHERE Country = 'US'
                  AND Tax_Type LIKE '%-SIT-%'
            GROUP BY Eor_Employee_Id,
                     Tax_Type,
                     Tax_Type_Id
            HAVING SUM(Amount) > 0
        ) AS a;

        SELECT @V_Canada_PIT = canadapitamount
        FROM #canadapit;

        SELECT @V_US_SIT = SUM(usasitamount)
        FROM #ussit;

        SELECT @V_US_SIT_Count = COUNT(*)
        FROM #ussit;

        SELECT @V_Case = CASE
                             WHEN @V_US_SIT_Count = 1 THEN
                                 1
                             WHEN @V_US_SIT_Count > 1 THEN
                                 2
                             ELSE
                                 0
                         END;


        IF (@V_Case = 1)
        BEGIN
            UPDATE Tax
            SET Tax.Amount = IIF((@V_US_SIT - @V_Canada_PIT) < 0, 0, (@V_US_SIT - @V_Canada_PIT)),
                Tax.Updated_By = ISNULL(@P_User_Id, Tax.Updated_By)
            FROM CapsPay.Ps_Eor_Tax Tax
                JOIN #tmpded ded
                    ON ded.Ps_Eor_Tax_Id = Tax.Ps_Eor_Tax_Id
            WHERE Tax.Tax_Type LIKE '%-SIT%'
			  AND tax.Amount!=0
				   AND NOT EXISTS(SELECT *
				   FROM CapsPay.Tc_Timecard_Header_Adjustment tcha
				   WHERE tax.Timecard_Header_Id=tcha.Timecard_Header_Id
				   AND tcha.Is_Negative_Adjustment=1 AND tcha.Is_Deleted=0)
        END;
        ELSE IF (@V_Case = 2)
        BEGIN
            SELECT @V_Canada_PIT = canadapitamount
            FROM #canadapit;
            SET @j=1;   --resetting loop per each employee
            WHILE (@j <= @V_US_SIT_Count)
            BEGIN
                SELECT @V_Reduce_Amount = tax.Amount
                FROM CapsPay.Ps_Eor_Tax tax
                    JOIN #tmpded ded
                        ON ded.Ps_Eor_Tax_Id = tax.Ps_Eor_Tax_Id
                    JOIN #ussit sit
                        ON sit.Tax_Type = ded.Tax_Type
                WHERE sit.rownum = @j;

                UPDATE tax
                SET tax.Amount = IIF(tax.Amount - @V_Canada_PIT < 0, 0, tax.Amount - @V_Canada_PIT)
                FROM CapsPay.Ps_Eor_Tax tax
                    JOIN #tmpded ded
                        ON ded.Ps_Eor_Tax_Id = tax.Ps_Eor_Tax_Id
                    JOIN #ussit sit
                        ON sit.Tax_Type = ded.Tax_Type
                WHERE sit.rownum = @j
				and tax.Amount!=0
				   AND NOT EXISTS(SELECT *
				   FROM CapsPay.Tc_Timecard_Header_Adjustment tcha
				   WHERE tax.Timecard_Header_Id=tcha.Timecard_Header_Id
				   AND tcha.Is_Negative_Adjustment=1 AND tcha.Is_Deleted=0)

                SET @V_Canada_PIT = @V_Canada_PIT - @V_Reduce_Amount;
                SET @V_Reduce_Amount = 0;
                SET @j = @j + 1;

                IF @V_Canada_PIT <= 0
                    SET @j = @V_US_SIT_Count + 1;

            END;
        END;
        SET @i = @i + 1;
    END;

END;