UPDATE wdata
SET    first_worked_date = old.first_worked_date
FROM   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data wdata
       JOIN (SELECT cc.client_id,
                    ps.eor_employee_id,
                    loc.loc_state AS Work_State,
                    ISNULL(loc.city, '') AS city,
                    MIN(tcg.work_start_date) AS work_start_date,
                    MIN(ISNULL(tcg.work_start_date, tcd.g_date)) AS first_worked_date
             FROM   CapsPay.Tc_Timecard_Gross tcg
             JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                      AND tch.is_deleted = 0
             JOIN   CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                   AND tcd.is_deleted = 0
             JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                               AND ps.is_deleted = 0
             JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                   AND ig.is_deleted = 0
             JOIN   CapsPay.Cl_Project_Location projloc ON projloc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
             JOIN   CapsPay.Su_Location loc ON loc.location_id = projloc.location_id
             JOIN   CapsPay.Cl_Client cc ON cc.client_id = ig.client_id
                                            AND cc.is_deleted = 0
             JOIN   CapsPay.Cl_Project cp ON cp.project_id = ig.project_id
                                             AND cp.is_deleted = 0
             JOIN   CapsPay.Sick_Time_Accrual_Caps_Weekly_Data pdata ON pdata.client_id = cc.client_id
                                                                        AND pdata.eor_employee_id = ps.eor_employee_id
                                                                        AND pdata.work_state = loc.loc_state
                                                                        AND pdata.city = ISNULL(loc.city, '')
             WHERE  tcg.is_deleted = 0
                    AND ig.is_sent_to_accounting = 1
                    AND cc.is_sick_time_accrual = 1
                    AND cp.is_sick_time_accrual = 1
             GROUP  BY
              cc.client_id,
              ps.eor_employee_id,
              loc.location_id,
              loc.loc_state,
              loc.city) old ON old.client_id = wdata.client_id
                               AND old.city = wdata.city
                               AND old.eor_employee_id = wdata.eor_employee_id
                               AND old.work_state = wdata.work_state 
