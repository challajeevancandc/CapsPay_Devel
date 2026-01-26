SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [CapsPay].[fn_paysheet_days_worked] 
(
	@p_idPay_sheet int
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	DECLARE @days_worked VARCHAR(MAX)
	DECLARE @vMth VARCHAR(40) , @vDay VARCHAR(40), @vYear VARCHAR(40);
	DECLARE @returnStr VARCHAR(100), @mthTrack VARCHAR(100), @yrTrack VARCHAR(100);
	DECLARE @iter INT;

/*
select capspay.fn_days_worked (2203091);
*/

DECLARE workDays CURSOR FOR 
SELECT DATEPART(MONTH,work_date) cMth,
	DATEPART(DAY, work_date) cDay,
	DATEPART(YEAR, work_date) cYear
FROM (	
	SELECT DISTINCT(work_start_date) AS work_date
	FROM CapsPay.Tc_Timecard_Gross tcGross WITH (NOLOCK)
	INNER JOIN CapsPay.Tc_Timecard_Header tcHed		on tcGross.Timecard_Header_Id = tcHed.Timecard_Header_Id
													and tcHed.Is_Deleted = 0
	WHERE Pay_Sheet_Id = @p_idPay_sheet
		AND tcGross.Is_Deleted = 0
	GROUP BY work_start_date
	UNION SELECT DISTINCT(work_date) AS work_date
FROM CapsPay.Tc_Timecard_Gross tcGross WITH (NOLOCK) 
		INNER JOIN CapsPay.Tc_Timecard_Header tcHed		on tcGross.Timecard_Header_Id = tcHed.Timecard_Header_Id
														and tcGross.Is_Deleted = 0
		INNER JOIN (SELECT DATEADD(DD, (a.a + (10 * b.a)), th.Start_Of_Week) AS work_date
		FROM CapsPay.Tc_Timecard_Header th WITH (NOLOCK)
			CROSS JOIN (SELECT 0 AS a UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) as a
			CROSS JOIN (SELECT 0 AS a UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) as b
		INNER JOIN CapsPay.Tc_Timecard_Type tcType	on th.Timecard_Type_Id = tcType.Timecard_Type_Id
		WHERE th.Pay_Sheet_Id = @p_idPay_sheet
			AND th.Is_Deleted = 0
			AND tcType.timecard_type = 'HRC'
		) wd ON wd.work_date BETWEEN tcGross.work_start_date AND tcGross.work_end_date
	WHERE tcHed.Pay_Sheet_Id = @p_idPay_sheet
		AND tcGross.Is_Deleted = 0 
		AND tcGross.work_start_date != tcGross.work_end_date
	GROUP BY wd.work_date) worDays
ORDER BY work_date;


SET @returnStr = '';
SET @mthTrack = '';
SET @yrTrack = '';
SET @iter = 1;

	OPEN workDays;
    FETCH NEXT FROM workDays INTO @vMth, @vDay, @vYear;
	WHILE (@@FETCH_STATUS = 0)
		BEGIN
			IF @yrTrack != @vYear AND @iter != 1 
				BEGIN
					SET @returnStr = CONCAT(@returnStr,'/',@yrTrack);
					SET @yrTrack = @vYear;
				END 
			IF @mthTrack != @vMth 
				BEGIN
					IF @iter != 1 
						BEGIN
							SET @returnStr = CONCAT(@returnStr,',',@vMth,'/',@vDay);
						END
					ELSE
						BEGIN 
							SET @returnStr = CONCAT(@returnStr,@vMth,'/',@vDay);
						END
				END 
			ELSE 
				BEGIN
					SET @returnStr = CONCAT(@returnStr,',',@vDay);
				END 

			IF @iter = 1 
				BEGIN
					SET @yrTrack = @vYear;
				END 
       
			SET @mthTrack = @vMth;
			SET @iter = @iter + 1;
			FETCH NEXT FROM workDays INTO @vMth, @vDay, @vYear;
		END
		CLOSE workDays;
		DEALLOCATE workDays;
		IF @yrTrack = @vYear 
			SET @returnStr = CONCAT(@returnStr,'/',@vYear);

	RETURN @returnStr;
END








GO
