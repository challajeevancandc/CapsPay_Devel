SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[vi_interface_transfer_deduction_to_tc_timecard_deduction] (@Pidinterface_Batch BIGINT)
AS
  BEGIN
      DECLARE @Nbatchid BIGINT
  /*
  	call vi_interface_transfer_deduction_to_tc_timecard_deduction(8611);
  		exec vi_interface_transfer_deduction_to_tc_timecard_deduction 8611;
  	EXEC vi_interface_transfer_deduction_to_tc_timecard_deduction 10372;
  */
  --	DROP TEMPORARY TABLE IF EXISTS tmp_timecard_header;
  --	CREATE TEMPORARY TABLE tmp_timecard_header (INDEX (idTimecard_header, ssn, idinterface_batch))
  
  	SELECT e.ssn, pc.Timecard_header_id, vb.interface_batch_id, vb.Batch_id
  	INTO #tmp_timecard_header
  	FROM [CapsPay].tc_timecard_header tch
	JOIN [CapsPay].tc_timecard_gross pc
		ON tch.timecard_header_id = pc.timecard_header_id
			and tch.is_deleted = 0
			and pc.is_deleted = 0
  	JOIN [CapsPay].em_project_employee em ON pc.Project_employee_id = em.Project_employee_id
  		AND pc.Is_Deleted  = 0
  		AND em.Is_Deleted = 0
  	JOIN [CapsPay].em_employee e ON em.Employee_id = e.Employee_id
  		AND e.Is_Deleted = 0
  	JOIN [CapsPay].vi_interface_batch vb ON vb.batch_ID = tch.batch_ID
  		AND vb.Is_Deleted = 0
  		AND pc.Is_Deleted = 0
  		AND vb.interface_batch_id = @pidInterface_batch
  		
  	UPDATE [CapsPay].vi_interface_timecard 
  	SET vi_interface_timecard.Timecard_header_id = #tmp_timecard_header.Timecard_header_id
  	FROM [CapsPay].vi_interface_timecard
  	JOIN #tmp_timecard_header 
  		ON vi_interface_timecard.ssn = #tmp_timecard_header.ssn AND vi_interface_timecard.interface_batch_id = #tmp_timecard_header.interface_batch_id
		where vi_interface_timecard.Timecard_Header_Id IS NULL;
  
  /*       
  	UPDATE [CapsPay].vi_interface_timecard_deduction 
  	SET vi_interface_timecard_deduction.idTimecard_header = #tmp_timecard_header.idTimecard_header
  	FROM [CapsPay].vi_interface_timecard_deduction 
  	JOIN #tmp_timecard_header 
  		ON vi_interface_timecard_deduction.ssn = #tmp_timecard_header.ssn AND vi_interface_timecard_deduction.idinterface_batch = #tmp_timecard_header.idinterface_batch;
  	
  	
  	
  	
  	
  --	DROP TEMPORARY TABLE IF EXISTS tmp_deduction;
  --	CREATE TEMPORARY TABLE tmp_deduction (INDEX (idtimecard_header))
  	SELECT tcd.idtimecard_header, 
  		dt.idDeduction_type, 
  		tcd.paid_rate AS amount,
  		convert(decimal(18, 4), 0000000000000.00) AS calculated_on, 
  		0 AS is_not_taken, 
  		1 AS is_one_time_deduction,
  		0 AS zero_net, 
  		dt.calc_by, 
  		tcd.paid_rate AS calc_rate,
  		'' AS tk1_val,
  		'' AS tk2_val,
  		'' AS tk3_val,
  		'' AS tk4_val,
  		'' AS tk5_val,
  		'' AS tk6_val,
  		'' AS tk7_val,
  		'' AS tk8_val,
  		'' AS tk9_val,
  		'' AS tk10_val,
  		'' AS note,
  		'' AS bank_account,
  		'' AS bank_route,
  		0 AS Deleted,
  		0 AS update_count,
  		tcd.create_datetime,
  		tcd.update_datetime,
  		tcd.update_user
  	INTO #tmp_deduction
  	FROM vi_interface_timecard_deduction tcd
  		JOIN #tmp_timecard_header h ON tcd.idtimecard_header = h.idtimecard_header
  		AND tcd.Deleted = 0
  	JOIN pr_deduction_type dt ON tcd.earnings_code = dt.deduction_type
  		AND tcd.Deleted = 0
  		AND dt.Deleted = 0;
  		
  --	DROP TEMPORARY TABLE IF EXISTS tmpKeys;
  --	CREATE TEMPORARY TABLE tmpKeys (INDEX (idtimecard_header))
  
  	SELECT DISTINCT idtimecard_header INTO #tmpKeys FROM #tmp_deduction;
  --	DROP TEMPORARY TABLE IF EXISTS tmp_gross;
  --	CREATE TEMPORARY TABLE tmp_gross (INDEX (idtimecard_header))
  	SELECT tc.idtimecard_header, CONVERT(DECIMAL(18, 4), SUM(ISNULL(paid_rate, 0))) paid_amount
  	INTO #tmp_gross
  	FROM vi_interface_timecard tc
  	JOIN #tmpKeys ON tc.idtimecard_header = #tmpKeys.idtimecard_header
  	GROUP BY tc.idtimecard_header;
  
  
  	print 'UPDATE #tmp_deduction...'
  	IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmp_gross' AND TABLE_TYPE='BASE TABLE')
  		DROP TABLE zzz_tmp_gross;
  
      SELECT * INTO zzz_tmp_gross FROM #tmp_gross;
  
  	UPDATE #tmp_deduction 
  	SET #tmp_deduction.calculated_on = #tmp_gross.paid_amount
  	FROM #tmp_deduction
  	JOIN #tmp_gross ON #tmp_deduction.idtimecard_header = #tmp_gross.idtimecard_header;
  	
  	PRINT 'INSERT INTO tc_timecard_deduction...'
  	IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmp_deduction' AND TABLE_TYPE='BASE TABLE')
  		DROP TABLE zzz_tmp_deduction;
  
  	select * into zzz_tmp_deduction FROM #tmp_deduction;
  	INSERT INTO tc_timecard_deduction (
  			idtimecard_header, 
  		idDeduction_type, 
  		amount, 
  		calculated_on, 
  		is_not_taken,
  		is_one_time_deduction,
  		zero_net, 
  		calc_by, 
  		calc_rate,
  		tk1_val,
  		tk2_val,
  		tk3_val,
  		tk4_val,
  		tk5_val,
  		tk6_val,
  		tk7_val,
  		tk8_val,
  		tk9_val,
  		tk10_val,
  		note,
  		bank_account,
  		bank_route,
  		Deleted,
  		update_count,
  		create_datetime,
  		update_datetime,
  		update_user
  	)
  	SELECT
  		idtimecard_header, 
  		idDeduction_type, 
  		amount, 
  		calculated_on, 
  		is_not_taken,
  		is_one_time_deduction,
  		zero_net, 
  		calc_by, 
  		calc_rate,
  		tk1_val,
  		tk2_val,
  		tk3_val,
  		tk4_val,
  		tk5_val,
  		tk6_val,
  		tk7_val,
  		tk8_val,
  		tk9_val,
  		tk10_val,
  		note,
  		bank_account,
  		bank_route,
  		Deleted,
  		update_count,
  		create_datetime,
  		update_datetime,
  		update_user
  	FROM #tmp_deduction;
     
     
     
  	-- DROP TEMPORARY TABLE IF EXISTS tmp_pay_types_to_exclude;
  	-- CREATE TEMPORARY TABLE tmp_pay_types_to_exclude (INDEX (idpay_type))
  	SELECT idpay_type 
  	INTO #tmp_pay_types_to_exclude
  		FROM pr_pay_type 
  		WHERE Deleted = 0 
  			AND is_regular_pay = 0;
  
  --	DROP TEMPORARY TABLE IF EXISTS tmp_work_dates;
  --	CREATE TEMPORARY TABLE tmp_work_dates (INDEX (idtimecard_header))
  	SELECT pcg.idtimecard_header,
  		MIN(pcg.work_start_date) AS work_start_date , 
  		MAX(pcg.work_end_date) AS work_end_date
  	INTO #tmp_work_dates
  	FROM #tmpKeys
  	JOIN pc_pay_card_gross pcg
  		ON #tmpKeys.idtimecard_header = pcg.idtimecard_header
  		AND pcg.Deleted =  0
  	WHERE pcg.Deleted = 0
  		AND pcg.idpay_type NOT IN (SELECT idpay_type FROM #tmp_pay_types_to_exclude)
  	GROUP BY pcg.idTimecard_header;
  
  	UPDATE pc_pay_card_gross 
  	SET pc_pay_card_gross.work_start_date = #tmp_work_dates.work_start_date,
  		pc_pay_card_gross.work_end_date = #tmp_work_dates.work_end_date
  	FROM pc_pay_card_gross
  	JOIN #tmp_work_dates 
  	ON pc_pay_card_gross.idTimecard_header = #tmp_work_dates.idtimecard_header
  	JOIN #tmp_pay_types_to_exclude 
  		ON pc_pay_card_gross.idPay_type = #tmp_pay_types_to_exclude.idpay_type
  		AND pc_pay_card_gross.Deleted = 0
  		EXEC [CapsPay].vi_interface_fix_zip_codes @pidInterface_batch;
  */
  END 




GO
