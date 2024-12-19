CREATE PROCEDURE CapsPay.usp_get_home_plan_contract
    (
        @P_Eor_Employee_Id INT,
        @P_Union_Local_Id  INT
    )
AS
    BEGIN
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET NOCOUNT ON;

		DECLARE @isHomePlanContract BIT;

        SELECT
            @isHomePlanContract=1
        WHERE
            EXISTS
            (
                SELECT
                        1
                FROM
                        CapsPay.Ps_Pay_Sheet       ps WITH (NOLOCK)
                    JOIN
                        CapsPay.Pr_Invoice_Group   ig WITH (NOLOCK)
                            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                               AND ig.Is_Deleted = 0
                    JOIN
                        CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                               AND tch.Is_Deleted = 0
                    JOIN
                        CapsPay.Tc_Timecard_Gross  tcg WITH (NOLOCK)
                            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                               AND tcg.Is_Deleted = 0
                    JOIN
                        CapsPay.Hg_Contract        cont WITH (NOLOCK)
                            ON cont.Contract_Id = tcg.Contract_Id
                               AND cont.Is_Deleted = 0
                WHERE
                        ig.Is_Sent_To_Accounting = 1
                        AND ISNULL(cont.Is_Home_Plan, 0) = 1
                        AND ps.Is_Deleted = 0
                        AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
                        AND tcg.Union_Local_Id = @P_Union_Local_Id
            );

			SELECT ISNULL( @isHomePlanContract,0) AS isHomePlanContract
    END;