SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_qtd_list] @P_Eor_Id           TINYINT,
                                                               @P_Invoice_Group_Id BIGINT,
                                                               @P_Eor_Employee_Id  INT,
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
		                  tax.tax_type_id AS taxtypeId,
                          tax_type.tax_type AS taxType,
                          tax.is_employee_tax AS isEmployeeTax,
                          tax.country AS country,
                          tax.[state] AS state,
                          tax.geocode AS geoCode,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_calculated_on) AS calculatedOn,
                          SUM(tax.taxable_amount) AS taxable
          FROM            empList emplist
		  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON empList.eor_employee_id=ps.eor_employee_id and ps.Is_deleted=0
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND DATEPART(Quarter, ps.pay_date) = DATEPART(Quarter, @P_Pay_Date)
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
		  INNER JOIN Capspay.Tc_Timecard_Header tch on tch.Pay_Sheet_Id=ps.Pay_Sheet_Id and tch.Is_Deleted=0
          INNER JOIN Capspay.Ps_Eor_Tax tax      ON tch.timecard_header_id = tax.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND ig.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          AND (ig.is_finalized = 1
                                OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                    AND tax.taxable_amount < 0.00))
          GROUP           BY
            ps.Eor_Employee_Id,
			tax.tax_type_id,
            tax_type.[description],
            tax_type.tax_type,
            tax.is_employee_tax,
            tax.country,
            tax.[state],
            tax.geocode
          ORDER           BY
            ps.Eor_Employee_Id,
			tax.tax_type_id,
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
