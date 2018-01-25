SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [CapsPay].[fn_w4_state_tax_info]
(
	-- Add the parameters for the function here
	@p_ideor_employee int,
	@p_state VARCHAR,
	@p_date DATETIME
)
RETURNS varchar(MAX)
AS
BEGIN
	DECLARE @returnStr VARCHAR(100)

	SET @returnStr=(SELECT NULL -- GROUP_CONCAT(stateTaxItem SEPARATOR '    ')
    FROM (
        SELECT eor_emp.Eor_Employee_Id, w4_state.state, CONCAT(sym.description, ': ', ISNULL(w4_state.value,'')) AS stateTaxItem
        FROM CapsPay.Eo_Eor_Employee eor_emp
            LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state
                ON eor_emp.Eor_Employee_Id = w4_state.Eor_Employee_Id
                    AND w4_state.Is_Deleted = 0
            LEFT JOIN SymmetryTaxes.dbo.state_parms sym
                ON w4_state.state = sym.stateAbbrev 
                    AND w4_state.Internal_Param_Name = sym.internalParmName
        WHERE eor_emp.Eor_Employee_Id = @p_ideor_employee
            AND w4_state.state = @p_state
            AND w4_state.effective_date = @p_date) emp_state);
RETURN @returnStr;

	---- Add the T-SQL statements to compute the return value here
	--SELECT <@ResultVar, sysname, @Result> = <@Param1, sysname, @p1>

	---- Return the result of the function
	--RETURN <@ResultVar, sysname, @Result>

END





GO
