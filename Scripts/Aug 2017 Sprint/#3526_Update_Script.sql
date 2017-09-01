IF EXISTS(SELECT pp.bank_route,
                 emp_dd.bank_route
          FROM   CapsPay.Ps_Payment pp
          JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                            AND ps.is_deleted = 0
          JOIN   CapsPay.Eo_Eor_Employee_Payment emp_dd ON emp_dd.eor_employee_id = ps.eor_employee_id
                                                           AND emp_dd.is_deleted = 0
          WHERE  ps.invoice_group_id IN (397519, 396160)
                 AND pp.bank_route IS NOT NULL
                 AND pp.bank_route != ''
                 AND LEN(pp.bank_route) < 9
                 AND pp.is_deleted = 0)
  UPDATE pp
  SET    pp.Bank_Route = emp_dd.bank_route
  FROM   CapsPay.Ps_Payment pp
         JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                         AND ps.is_deleted = 0
         JOIN CapsPay.Eo_Eor_Employee_Payment emp_dd ON emp_dd.eor_employee_id = ps.eor_employee_id
                                                        AND emp_dd.is_deleted = 0
  WHERE  ps.invoice_group_id IN (397519, 396160)
         AND pp.bank_route IS NOT NULL
         AND pp.bank_route != ''
         AND LEN(pp.bank_route) < 9
         AND pp.is_deleted = 0 
