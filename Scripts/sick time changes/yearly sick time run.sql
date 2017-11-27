UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
SET    last_run_date = '2018-01-01',
       last_worked_date = '2017-12-31',
       prev_year_sick_time_available = iif(t2.is_balance_carry_over = 1
                                           AND t2.balance_carry_over_cap > 0, (CASE
                                                                                 WHEN (t1.total_sick_time_availble
                                                                                       + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year THEN
                                                                                   iif(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap, t2.max_accrual_per_year)
                                                                                 WHEN (t1.total_sick_time_availble
                                                                                       + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.balance_carry_over_cap THEN
                                                                                   iif(t2.max_accrual_per_year >= t2.balance_carry_over_cap, t2.balance_carry_over_cap, t2.max_accrual_per_year)
                                                                                 ELSE
                                                                                   (t1.total_sick_time_availble
                                                                                    + t1.prev_year_sick_time_available - t1.total_sick_time_taken)
                                                                               END), 0),
       total_worked_hours = 0,
       total_sick_time_availble = 0,
       total_sick_time_taken = 0
FROM   CapsPay.Sick_Time_Accrual_Processed_Data t1
       INNER JOIN CapsPay.Sick_Time_Accrual_Rule t2 ON t1.rule_id = t2.rule_id
                                                       AND YEAR(t1.last_run_date) = 2018
                                                       AND t1.last_run_date != '2018-01-01';
--INSERT INTO CapsPay.sick_time_accrual_processed_history_data
--( client_id,
--    eor_employee_id,
--    work_state,
--    city,
--    total_worked_hours,
--    total_sick_time_availble,
--    total_sick_time_taken,
--    last_worked_date,
--    last_paid_date,
--    rehire_date,
--    last_run_date,
--    num_worked_days,
--    is_eligible,
--    prev_year_sick_time_available,
--    partial_hours,
--    rule_id
--)
--SELECT 
--client_id,
--    eor_employee_id,
--    work_state,
--    city,
--    total_worked_hours,
--    total_sick_time_availble,
--    total_sick_time_taken,
--    last_worked_date,
--    last_paid_date,
--    rehire_date,
--    last_run_date,
--    num_worked_days,
--    is_eligible,
--    prev_year_sick_time_available,
--    partial_hours,
--    rule_id
--FROM CapsPay.sick_time_accrual_processed_data
--WHERE last_run_date = '2017-01-01'
