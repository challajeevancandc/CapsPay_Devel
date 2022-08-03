CREATE PROCEDURE CapsPay.usp_get_tax_type_by_search
(
    @P_Param_Type VARCHAR(20),
    @P_Param_Value VARCHAR(200),
    @P_Is_Federal BIT,
    @P_Is_Employer BIT,
    @P_State VARCHAR(10),
    @P_Is_State BIT,
    @P_Is_Local BIT,
    @P_Is_Exclude_Billing BIT,
    @P_Is_Exclude_Eor BIT
)
AS
BEGIN
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;

    SET @P_Param_Type = ISNULL(@P_Param_Type, '');
    SET @P_Param_Value = ISNULL(@P_Param_Value, '');
    SET @P_Is_Federal = ISNULL(@P_Is_Federal, 0);
    SET @P_Is_Employer = ISNULL(@P_Is_Employer, 0);
    SET @P_State = ISNULL(@P_State, '');
    SET @P_Is_State = ISNULL(@P_Is_State, 0);
    SET @P_Is_Local = ISNULL(@P_Is_Local, 0);
    SET @P_Is_Exclude_Billing = ISNULL(@P_Is_Exclude_Billing, 0);
    SET @P_Is_Exclude_Eor = ISNULL(@P_Is_Exclude_Eor, 0);

    SELECT t1.Tax_Type_Id AS taxTypeId,
           t1.Tax_Type AS taxType,
           t1.Description AS description,
           t1.Symmetry_Id AS symmetryId,
           t1.Overhead_Type AS overHeadType,
           t1.State AS state,
           t1.Is_Employer AS isEmployer,
           t1.Is_Fed AS isFederal,
           t1.Is_State AS isState,
           t1.Is_Local AS isLocal,
           t1.Is_Symmetry AS isSymmetry,
           t1.Is_Rate_Available AS isRateAvailable,
           t1.Is_Exclude_Billing AS excludeBilling,
           t1.Is_Exclude_Eor AS excludeEor,
           t1.Sort_Order AS sortOrder,
           t1.Rev_Gl_Acct AS revenueGlAccount,
           t1.Exp_Gl_Acct AS expenseGlAccount,
           t1.Lia_Gl_Acct AS liaGlAccount,
           t1.Is_Deleted AS deleted,
           t1.Update_Count AS updateCount,
           t1.Created_On AS createDatetime,
           t1.Updated_On AS updateDatetime,
           t1.Updated_By AS updateUser,
           t2.User_Id AS userId
    FROM CapsPay.Pr_Tax_Type t1
        LEFT JOIN CapsPay.Sys_Security_User t2
            ON t2.Security_User_Id = t1.Updated_By
    WHERE t1.Is_Deleted = 0
          AND
          (
              (
                  @P_Param_Type = 'tax_type'
                  AND t1.Tax_Type LIKE '%' + @P_Param_Value + '%'
              )
              OR
              (
                  @P_Param_Type = 'description'
                  AND t1.Description LIKE '%' + @P_Param_Value + '%'
              )
          )
          AND
          (
              @P_Is_Federal = 0
              OR t1.Is_Fed = @P_Is_Federal
          )
          AND
          (
              @P_Is_State = 0
              OR t1.Is_Fed = @P_Is_State
          )
          AND
          (
              @P_Is_Local = 0
              OR t1.Is_Fed = @P_Is_Local
          )
          AND
          (
              @P_Is_Employer = 0
              OR t1.Is_Fed = @P_Is_Employer
          )
          AND
          (
              @P_Is_Exclude_Billing = 0
              OR t1.Is_Fed = @P_Is_Exclude_Billing
          )
          AND
          (
              @P_Is_Exclude_Eor = 0
              OR t1.Is_Fed = @P_Is_Exclude_Eor
          )
    ORDER BY IIF(@P_Param_Type = 'tax_type', t1.Tax_Type, t1.Description)OFFSET 0 ROWS FETCH NEXT 100 ROWS ONLY;
END;

