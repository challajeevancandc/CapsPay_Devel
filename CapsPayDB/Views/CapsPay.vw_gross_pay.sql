SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[vw_gross_pay] ( Pay_type_id, [is_other_pay], [is_taxable_pay], [is_non_taxable_pay], [is_taxable_pay_INV], [is_misc_pay_INV])
AS
  (SELECT payType.pay_type_id AS Pay_type_id,
          (CASE
             WHEN (payType.is_other_pay = 1) THEN
               1
             ELSE
               0
           END) AS is_other_pay,
          (CASE
             WHEN (payType.is_taxable = 1) THEN
               1
             ELSE
               0
           END) AS is_taxable_pay,
          (CASE
             WHEN (payType.is_taxable = 0) THEN
               1
             ELSE
               0
           END) AS is_non_taxable_pay,
          (CASE
             WHEN ((payType.is_misc = 0)
                   AND (payType.is_taxable = 1)) THEN
               1
             ELSE
               0
           END) AS is_taxable_pay_INV,
          (CASE
             WHEN ((payType.is_misc = 1)
                    OR (payType.is_taxable = 0)) THEN
               1
             ELSE
               0
           END) AS is_misc_pay_INV
   FROM   Capspay.Pr_Pay_Type AS payType) 






GO
