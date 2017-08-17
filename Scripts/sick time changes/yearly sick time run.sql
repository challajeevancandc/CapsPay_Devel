
UPDATE CapsPay.sick_time_accrual_processed_data
SET last_run_date = '2017-01-01', last_worked_date = '2016-12-31', 
prev_year_sick_time_available =  CASE WHEN ((t1.total_sick_time_availble + t1.prev_year_sick_time_available - t1.total_sick_time_taken) >= t2.max_accrual_per_year) THEN 
		  t2.max_accrual_per_year 
	  ELSE (t1.total_sick_time_availble + t1.prev_year_sick_time_available - t1.total_sick_time_taken) END,

total_worked_hours = 0,
total_sick_time_availble = 0,
total_sick_time_taken = 0
FROM CapsPay.sick_time_accrual_processed_data t1
INNER JOIN CapsPay.sick_time_accrual_rule t2 ON t1.rule_id = t2.rule_id
AND YEAR(t1.Last_Run_Date) = 2017 AND t1.last_run_date != '2017-01-01';


UPDATE CapsPay.sick_time_accrual_processed_data
SET partial_hours =     CASE WHEN prev_year_sick_time_available >= t2.max_accrual_per_year THEN 
					   0
				ELSE  t1.partial_hours  END
FROM CapsPay.sick_time_accrual_processed_data t1
INNER JOIN CapsPay.sick_time_accrual_rule t2 ON t1.rule_id = t2.rule_id
WHERE last_run_date = '2017-01-01';



INSERT INTO CapsPay.sick_time_accrual_processed_history_data
( client_id,
    eor_employee_id,
    work_state,
    city,
    total_worked_hours,
    total_sick_time_availble,
    total_sick_time_taken,
    last_worked_date,
    last_paid_date,
    rehire_date,
    last_run_date,
    num_worked_days,
    is_eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id
)
SELECT 
client_id,
    eor_employee_id,
    work_state,
    city,
    total_worked_hours,
    total_sick_time_availble,
    total_sick_time_taken,
    last_worked_date,
    last_paid_date,
    rehire_date,
    last_run_date,
    num_worked_days,
    is_eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id
FROM CapsPay.sick_time_accrual_processed_data
WHERE last_run_date = '2017-01-01'