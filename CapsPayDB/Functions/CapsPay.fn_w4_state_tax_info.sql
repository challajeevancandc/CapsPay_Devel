SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE FUNCTION [CapsPay].[fn_w4_state_tax_info] (
-- Add the parameters for the function here
@p_ideor_employee INT,
@p_state          VARCHAR,
@p_date           DATETIME)
RETURNS VARCHAR(MAX)
AS
  BEGIN
      DECLARE @returnStr VARCHAR(100);
      DECLARE @state_parms TABLE
        (
           stateabbrev      VARCHAR(10),
           internalparmname VARCHAR(1000),
           description      VARCHAR(3000)
        );

      INSERT INTO @state_parms
      SELECT st.stateabbrev,
             st.internalparmname,
             st.description
      FROM   SymmetryTaxes.dbo.State_Parms st
      UNION
      SELECT stp.stateabbrev,
             stp.internalparmname,
             stp.description
      FROM   dbo.Symmetry_Taxes_State_Parms stp
      WHERE  NOT EXISTS (SELECT 1
                         FROM   SymmetryTaxes.dbo.State_Parms st
                         WHERE  stp.stateabbrev = st.stateabbrev
                                AND stp.internalparmname = st.internalparmname);

      SET @returnStr = (SELECT NULL -- GROUP_CONCAT(stateTaxItem SEPARATOR '    ')
                        FROM   (SELECT    eor_emp.eor_employee_id,
                                          w4_state.state,
                                          concat(sym.description, ': ', isnull(w4_state.value, '')) AS stateTaxItem
                                FROM      CapsPay.Eo_Eor_Employee eor_emp
                                LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                                       AND w4_state.is_deleted = 0
                                LEFT JOIN @state_parms sym ON w4_state.state = sym.stateabbrev
                                                              AND w4_state.internal_param_name = sym.internalparmname
                                WHERE     eor_emp.eor_employee_id = @p_ideor_employee
                                          AND w4_state.state = @p_state
                                          AND w4_state.effective_date = @p_date) emp_state);

      RETURN @returnStr;
  ---- Add the T-SQL statements to compute the return value here
  --SELECT <@ResultVar, sysname, @Result> = <@Param1, sysname, @p1>
  ---- Return the result of the function
  --RETURN <@ResultVar, sysname, @Result>
  END;

GO 
