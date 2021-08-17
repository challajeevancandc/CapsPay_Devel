SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_mtd_list] @P_Eor_Id           TINYINT,
                                                               @P_Invoice_Group_Id BIGINT,
                                                               @P_Pay_Date         DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

		  ;with empList
		  AS
		  (Select eor_employee_id
		   From CapsPay.Ps_Pay_Sheet ps
		   Where ps.Invoice_Group_Id=@P_Invoice_Group_Id
		   AND ps.is_deleted=0)

          SELECT          ps.Eor_Employee_Id as eorEmployeeId, 
		                  eor_tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          eor_tax.is_employee_tax AS isEmployeeTax,
                          eor_tax.country AS country,
                          eor_tax.state AS state,
                          eor_tax.geocode AS geocode,
                          SUM(eor_tax.amount) AS amount,
                          SUM(eor_tax.amount_calculated_on) AS calculatedOn,
                          SUM(eor_tax.taxable_amount) AS taxable
          FROM          empList
		  INNER JOIN  Capspay.Ps_Pay_Sheet ps on empList.Eor_Employee_Id=ps.Eor_Employee_Id and ps.Is_Deleted=0
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND MONTH(ps.pay_date) = MONTH(@P_Pay_Date)
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
          INNER JOIN  Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND tch.Is_Deleted=0
          INNER JOIN Capspay.Ps_Eor_Tax eor_tax      ON tch.timecard_header_id = eor_tax.timecard_header_id
													 AND eor_tax.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND ig.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          WHERE           eor_tax.is_deleted = 0
                          AND (ig.is_finalized = 1
                                OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                    AND eor_tax.taxable_amount < 0.00))
          GROUP           BY
            ps.Eor_Employee_Id,
			eor_tax.tax_type_id,
            tax_type.[description],
            tax_type.tax_type,
            eor_tax.is_employee_tax,
            eor_tax.country,
            eor_tax.[state],
            eor_tax.geocode
          ORDER           BY
			ps.Eor_Employee_Id,
            eor_tax.tax_type_id,
            tax_type.[description],
            country,
            [state],
            geocode,
            is_employee_tax DESC
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
