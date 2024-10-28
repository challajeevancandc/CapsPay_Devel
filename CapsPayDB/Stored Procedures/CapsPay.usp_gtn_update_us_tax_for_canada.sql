SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_update_us_tax_for_canada]
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @sitcount SMALLINT,
            @pitcount SMALLINT;

    BEGIN
        BEGIN TRY

            DROP TABLE IF EXISTS #tmpded;
            SELECT pt.Description,
                   tax.Amount,
                   pt.Country,
                   pt.Tax_Type,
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
            WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
                  AND ps.Is_Deleted = 0;

            DROP TABLE IF EXISTS #tmptotalcanadastatetax;
            SELECT SUM(ISNULL(tax.Amount, 0)) AS totalcanadastatetax
            INTO #tmptotalcanadastatetax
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
                  AND pt.Tax_Type LIKE '%-pit-%'
                  AND ps.Is_Deleted = 0;

            DROP TABLE IF EXISTS #tmpusstatetax;
            SELECT tax.Amount,
                   tax.Ps_Eor_Tax_Id
            INTO #tmpusstatetax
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
                  AND pt.Tax_Type LIKE '%-sit-%'
                  AND tax.Amount > 0
                  AND ps.Is_Deleted = 0;


            DROP TABLE IF EXISTS #tmpcanadagreaterthanus;
            SELECT IIF(can.totalcanadastatetax > (SELECT SUM(us.Amount)FROM #tmpusstatetax us), 0, 1) AS ComparisonResult
            INTO #tmpcanadagreaterthanus
            FROM #tmptotalcanadastatetax can;



            SELECT @pitcount = COUNT(*)
            FROM #tmpded
            WHERE Tax_Type LIKE '%-pit-%'
                  AND Amount > 0;



            SELECT @sitcount = COUNT(*)
            FROM #tmpded
            WHERE Tax_Type LIKE '%-sit-%'
                  AND Amount > 0;


            UPDATE Tax
            SET Tax.Amount = IIF(a.diff < 0, 0, a.diff),
                Tax.Updated_By = ISNULL(@P_User_Id, Tax.Updated_By)
            FROM CapsPay.Ps_Eor_Tax Tax
                JOIN
                (
                    SELECT fit.Ps_Eor_Tax_Id,
                           (fit.Amount - cfit.Amount) AS diff
                    FROM #tmpded fit
                        JOIN #tmpded cfit
                            ON 1 = 1
                               AND cfit.Tax_Type = '80-000-0000-FIT-000'
                    WHERE fit.Tax_Type = '00-000-0000-FIT-000'
                ) AS a
                    ON a.Ps_Eor_Tax_Id = Tax.Ps_Eor_Tax_Id
                       AND Tax.Is_Deleted = 0;



            IF (@sitcount = 1 AND @pitcount = 1)
            BEGIN

                UPDATE Tax
                SET Tax.Amount = IIF(a.diff < 0, 0, a.diff),
                    Tax.Updated_By = ISNULL(@P_User_Id, Tax.Updated_By)
                FROM CapsPay.Ps_Eor_Tax Tax
                    JOIN
                    (
                        SELECT fit.Ps_Eor_Tax_Id,
                               (fit.Amount - cfit.Amount) AS diff
                        FROM #tmpded fit
                            JOIN #tmpded cfit
                                ON 1 = 1
                                   AND cfit.Tax_Type LIKE '%-pit-%'
                        WHERE fit.Tax_Type LIKE '%-sit-%'
                    ) AS a
                        ON a.Ps_Eor_Tax_Id = Tax.Ps_Eor_Tax_Id
                           AND Tax.Is_Deleted = 0;
            END;

            IF (@sitcount = 1 AND @pitcount > 1)
            BEGIN

                ;WITH cte
                 AS (SELECT ISNULL(fit.totalcanadastatetax, 0) / @sitcount AS diff
                     FROM #tmptotalcanadastatetax fit)
                UPDATE tax
                SET tax.Amount = IIF(cte.diff < 0, 0, (tax.Amount - cte.diff))
                FROM #tmpusstatetax tax
                    JOIN cte
                        ON 1 = 1;

                UPDATE Tax
                SET Tax.Amount = ustax.Amount,
                    Tax.Updated_By = ISNULL(@P_User_Id, Tax.Updated_By)
                FROM CapsPay.Ps_Eor_Tax Tax
                    JOIN #tmpusstatetax ustax
                        ON ustax.Ps_Eor_Tax_Id = Tax.Ps_Eor_Tax_Id;

            END;



            IF EXISTS
            (
                SELECT *
                FROM #tmpcanadagreaterthanus
                WHERE ComparisonResult = 1
                      AND @sitcount > 1
            )
            BEGIN
                DECLARE @total_canada_tax DECIMAL(18, 2),
                        @ideal_share DECIMAL(18, 2),
                        @remaining_to_deduct DECIMAL(18, 2),
                        @current_tax_id VARCHAR(50),
                        @current_amount DECIMAL(18, 2),
                        @current_deduction DECIMAL(18, 2);

                SELECT @total_canada_tax = ISNULL(fit.totalcanadastatetax, 0)
                FROM #tmptotalcanadastatetax fit;

                SET @ideal_share = @total_canada_tax / @sitcount;
                SET @remaining_to_deduct = @total_canada_tax;

                CREATE TABLE #tmpusstatetax_deduction
                (
                    Ps_Eor_Tax_Id VARCHAR(50),
                    Amount DECIMAL(18, 2),
                    AmountToDeduct DECIMAL(18, 2)
                );

                INSERT INTO #tmpusstatetax_deduction
                (
                    Ps_Eor_Tax_Id,
                    Amount,
                    AmountToDeduct
                )
                SELECT Ps_Eor_Tax_Id,
                       Amount,
                       CASE
                           WHEN Amount >= @ideal_share THEN
                               @ideal_share
                           ELSE
                               Amount
                       END AS AmountToDeduct
                FROM #tmpusstatetax;

                WHILE @remaining_to_deduct > 0
                BEGIN
                    SELECT TOP 1
                           @current_tax_id = Ps_Eor_Tax_Id,
                           @current_amount = Amount,
                           @current_deduction = AmountToDeduct
                    FROM #tmpusstatetax_deduction
                    WHERE AmountToDeduct > 0;

                    -- Deduct the amount
                    IF @current_deduction <= @remaining_to_deduct
                    BEGIN
                        UPDATE #tmpusstatetax_deduction
                        SET AmountToDeduct = 0,
                            Amount = Amount - @current_deduction
                        WHERE Ps_Eor_Tax_Id = @current_tax_id;

                        SET @remaining_to_deduct = @remaining_to_deduct - @current_deduction;
                    END;
                    ELSE
                    BEGIN
                        UPDATE #tmpusstatetax_deduction
                        SET AmountToDeduct = AmountToDeduct - @remaining_to_deduct,
                            Amount = Amount - @remaining_to_deduct
                        WHERE Ps_Eor_Tax_Id = @current_tax_id;

                        SET @remaining_to_deduct = 0;
                    END;
                END;

                UPDATE Tax
                SET Tax.Amount = ustax.Amount,
                    Tax.Updated_By = ISNULL(@P_User_Id, Tax.Updated_By)
                FROM CapsPay.Ps_Eor_Tax Tax
                    JOIN #tmpusstatetax_deduction ustax
                        ON ustax.Ps_Eor_Tax_Id = Tax.Ps_Eor_Tax_Id;

            END;

            IF EXISTS
            (
                SELECT 1
                FROM #tmpcanadagreaterthanus
                WHERE ComparisonResult = 0
            )
            BEGIN
                THROW 50000, 'CANADA PROVINCIAL TAX IS LESS THEN US STATE TAX', 1;
            END;

            IF (@pitcount < 1)
            BEGIN
                THROW 50000, 'THERE IS NO CANADA PROVINCIAL TAX', 1;
            END;

        END TRY
        BEGIN CATCH
            SELECT ERROR_MESSAGE() AS ErrorMessage;
        END CATCH;
    END;
END;