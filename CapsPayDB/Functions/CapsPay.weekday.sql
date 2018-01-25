SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[weekday](@Firstvalue DATE)
Returns INT
AS
  BEGIN
      RETURN ((DATEPART(Dw, @Firstvalue)) - 2)
  END 





GO
