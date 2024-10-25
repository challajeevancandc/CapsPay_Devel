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
            WHERE ps.Invoice_Group_Id = 1207592
                  AND ps.Is_Deleted = 0;

            SELECT @pitcount = COUNT(*)
            FROM #tmpded
            WHERE Tax_Type LIKE '%-pit-%';

            SELECT @sitcount = COUNT(*)
            FROM #tmpded
            WHERE Tax_Type LIKE '%-sit-%';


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

            ELSE IF (@sitcount > 1 OR @pitcount > 1)
            BEGIN
                THROW 50000, 'multiple state or province taxes', 1;
            END;


        END TRY
        BEGIN CATCH
            SELECT ERROR_MESSAGE() AS ErrorMessage;
        END CATCH;
    END;
END;