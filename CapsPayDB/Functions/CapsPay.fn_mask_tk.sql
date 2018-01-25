SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_mask_tk] (@P_Tk   VARCHAR(25),
                                        @P_Mask VARCHAR(25))
Returns VARCHAR(55)
AS
  BEGIN
      DECLARE @Returnstr VARCHAR(25);
      DECLARE @Mask VARCHAR(25);
      DECLARE @Tk VARCHAR(25);

      SET @Mask = @P_Mask;
      SET @Tk = @P_Tk;
      SET @Returnstr = CASE
                         WHEN CHARINDEX('$', @Mask) > 0 THEN
                           REPLACE(@Mask, '$', @Tk)
                         ELSE
                           @Tk
                       END;
      SET @Mask = @Returnstr;
      SET @Returnstr = CASE
                         WHEN CHARINDEX('$', @Mask) > 0 THEN
                           REPLACE(@Mask, '$', @Tk)
                         ELSE
                           @Mask
                       END;
      SET @Mask = @Returnstr;
      SET @Returnstr = CASE
                         WHEN CHARINDEX('$', @Mask) > 0 THEN
                           REPLACE(@Mask, '$', @Tk)
                         ELSE
                           @Mask
                       END;
      SET @Mask = @Returnstr;
      SET @Returnstr = CASE
                         WHEN CHARINDEX('$', @Mask) > 0 THEN
                           REPLACE(@Mask, '$', @Tk)
                         ELSE
                           @Mask
                       END;
      SET @Mask = @Returnstr;
      SET @Returnstr = CASE
                         WHEN CHARINDEX('$', @Mask) > 0 THEN
                           REPLACE(@Mask, '$', @Tk)
                         ELSE
                           @Mask
                       END;

      RETURN @Returnstr;
  END






GO
