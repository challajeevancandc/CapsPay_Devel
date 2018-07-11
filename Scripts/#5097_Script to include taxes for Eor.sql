UPDATE tax
SET    tax.is_exclude_eor = 0
FROM   CapsPay.Pr_Tax_Type tax
WHERE  tax.is_exclude_billing = 1
       AND tax.is_exclude_eor = 1
       AND tax.is_deleted = 0
       AND description LIKE '%COUNTY%'