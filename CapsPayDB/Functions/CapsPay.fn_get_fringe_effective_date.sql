SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Name
-- Create date: 2016-08-27
-- Description:	
-- =============================================
CREATE FUNCTION [CapsPay].[fn_get_fringe_effective_date] 
(
	@pidfr_fringe_line INT,
	@pwork_date DATETIME
)
RETURNS DATETIME
AS
BEGIN
	-- Declare the return variable here
	/*
	select dbo.fn_get_fringe_effective_date (918, '2015-08-02');

	*/
	DECLARE @Result DATETIME


	SELECT @Result = MAX(fld.effective_date)
	FROM 
	[CapsPay].fr_fringe_line fl
	JOIN
	(
	SELECT fr_fringe_rule_id
	FROM [CapsPay].fr_fringe_line WHERE fr_fringe_line_id = @pidfr_fringe_line
	AND Is_Deleted = 0
	) fl1
	on fl.fr_fringe_rule_id = fl1.fr_fringe_rule_id
	join [CapsPay].fr_fringe_line_detail fld on fl.fr_fringe_line_id = fld.fr_fringe_line_id
		AND fld.Is_Deleted = 0
		AND @pwork_date >= fld.effective_date
--		AND @pwork_date < fld.effective_date;


-- select * from fr_fringe_line where idfr_fringe_rule = 108 And Deleted = 0;
-- select * from fr_fringe_line_detail where idfr_fringe_line = 654 and Deleted = 0;


	RETURN @Result

END




GO
