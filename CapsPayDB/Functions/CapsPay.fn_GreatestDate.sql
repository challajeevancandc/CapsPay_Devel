SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE function [CapsPay].[fn_GreatestDate](@firstDate date, @secondDate date)
returns date
as
begin
  if ((@firstDate IS NULL) OR (@secondDate IS NULL))
	return NULL; 
  if @firstDate > @secondDate
    return @firstDate
  return @secondDate
end




















GO
