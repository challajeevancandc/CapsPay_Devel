SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_regex_replace_gl_posting](@P_Pattern VARCHAR(1000),@P_Replacement VARCHAR(1000),@P_Original VARCHAR(1000)) RETURNS VARCHAR(1000)
AS
BEGIN
--  example  SELECT CapsPay.fn_regex_replace_gl_posting('[0-9\-]','','00-000-0000-ER_RRTA1-000')
 DECLARE @ch VARCHAR(1); 
 DECLARE @i INT;
 SET @i = 1; 

 While PATINDEX('%'+@P_Pattern+'%',@P_Original)>=1
	Begin
		SET @ch = SUBSTRING(@P_Original,@i,1);

			IF PATINDEX('%'+@P_Pattern+'%',@ch)>=1			
				Begin
					SET @P_Original= Replace(@P_Original,@ch,@P_Replacement);
					SET @i=1;
				END
			Else
				Begin				 
					SET @i=@i+1;
				End
	End
	Return @P_Original;
END









GO
