DELETE FROM wageform;


INSERT INTO dbo.wageform
        ( wf_dm_dm_ssn,
          wf_dm_dm_num,
          state_code,
          receipt_status,
          receipt_date,
          special_options,
          entry_login_name,
          date_entered,
          time_entered,
          in_use
        )
SELECT DISTINCT
	     t1.ssn AS wf_dm_dm_ssn,
          t1.deal_memo_number AS wf_dm_dm_num,
          t3.work_state AS state_code,
          'V' AS receipt_status,
          '01/01/2017' AS receipt_date,
          '' AS special_options,
          'caps' AS entry_login_name,
          t1.date_entered AS date_entered,
          t1.time_entered AS time_entered,
          0 AS in_use
FROM dbo.dealmemo t1
INNER JOIN dbo.tcdist t2 ON t2.deal_memo_number = t1.deal_memo_number
INNER JOIN dbo.timecard_final t3 ON  t3.tc_row_number = t2.timecard_number
WHERE t3.work_state IN ('CA', 'NY', 'WA');


