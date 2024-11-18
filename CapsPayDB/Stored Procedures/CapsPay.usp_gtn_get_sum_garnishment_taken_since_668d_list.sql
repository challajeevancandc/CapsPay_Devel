SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_sum_garnishment_taken_since_668d_list] @P_Eor_Employee_Garnishment_Id INT,
                                                                               @P_Received_668d               DATE,
                                                                               @P_Pay_Date                    DATE
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN Try
          IF @P_Eor_Employee_Garnishment_Id IS NULL
              OR @P_Received_668d IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT          COALESCE(SUM(COALESCE(gar.amount, 0.00)), 0.00) AS amountTakenSince668D
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          -- This gets amounts on same Frequency  
          INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment egar ON ps.eor_employee_id = egar.eor_employee_id
                                                                      AND egar.eor_employee_garnishment_id = @P_Eor_Employee_Garnishment_Id
                                                                      AND egar.is_deleted = 0
          -- This gets amounts on different Frequencies  
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Garnishment egar2 ON ps.eor_employee_id = egar2.eor_employee_id
                                                                       AND egar2.eor_employee_garnishment_id != @P_Eor_Employee_Garnishment_Id
                                                                       AND COALESCE(egar.case_identifier, '') = COALESCE(egar2.case_identifier, '')
                                                                       AND COALESCE(egar.identifier, '') = COALESCE(egar2.identifier, '')
                                                                       AND COALESCE(egar.order_identifier, '') = COALESCE(egar2.order_identifier, '')
                                                                       AND egar2.is_deleted = 0
          INNER JOIN      Capspay.Ps_Deduction gar ON (egar.eor_employee_garnishment_id = gar.eor_employee_garnishment_id
                                                        OR egar2.eor_employee_garnishment_id = gar.eor_employee_garnishment_id)
                                                      AND ps.pay_sheet_id = gar.pay_sheet_id
                                                      AND gar.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.is_finalized = 1
                          AND ig.pay_date >= @P_Received_668d
                          AND ig.pay_date <= @P_Pay_Date
                          AND ig.is_deleted = 0
          GROUP           BY
            gar.eor_employee_garnishment_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
