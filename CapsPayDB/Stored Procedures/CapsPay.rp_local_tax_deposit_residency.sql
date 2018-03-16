CREATE PROCEDURE [CapsPay].[rp_local_tax_deposit_residency] @P_Tax_State       VARCHAR(2),
                                                            @P_Check_Date_From DATE,
                                                            @P_Check_Date_To   DATE,
                                                            @P_Year            VARCHAR(4),
                                                            @P_Quarter         SMALLINT,
                                                            @P_Print_Params    BIT,
                                                            @P_Eor_Id          SMALLINT,
                                                            @P_User_Id         INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Paramstr VARCHAR(MAX)

      IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Check_Date_From = ''
            SET @P_Check_Date_To = ''
            SET @P_Year = ''
            SET @P_Quarter = 1
            --
            SET @P_Eor_Id = 1
            SET @P_User_Id = 8
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @P_Year = CASE
                      WHEN ISNULL((@P_Check_Date_From), '') = '' THEN
                        YEAR(CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE))
                      ELSE
                        @P_Year
                    END
      SET @Swgv_Paramstr = ''

      IF @P_Eor_Id IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Corp: ', (SELECT corp_name
                                                               FROM   Capspay.Aa_Eor
                                                               WHERE  eor_id = @P_Eor_Id), ';    ')

      IF @P_Tax_State IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Tax State: ', @P_Tax_State, ';    ')
      ELSE
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Check Date: ', FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Year IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Tax Year: ', @P_Year, ';    ')
      ELSE
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')

      IF @P_Quarter IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Quarter #: ', CASE
                                                                     WHEN @P_Quarter = 5 THEN
                                                                       'Year to Date. '
                                                                     ELSE
                                                                       CAST(@P_Quarter AS CHAR(1))
                                                                   END, ';    ')
      ELSE
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_tFinal') IS NOT NULL
        DROP TABLE #tmp_tfinal

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_tfinal
        (
           cltaxstate      VARCHAR(2),
           cltaxcd         VARCHAR(100),
           cempno          VARCHAR(50),-- Unused in this report
           cssn            VARCHAR(25),
           cempname        VARCHAR(100),
           ccity_state_zip VARCHAR(100),
           cstate_res      VARCHAR(25),-- Unused in this report
           cltaxcd_res     VARCHAR(100),
           nlwtgr_res      DECIMAL(16, 2),
           nlwt_res        DECIMAL(16, 2),
           nlwtgr_nonres   DECIMAL(16, 2),
           nlwt_nonres     DECIMAL(16, 2),
           -- additional columns for AM variables    
           am_creportuser  VARCHAR(50),
           am_ccompany     VARCHAR(50),
           am_ctitle       VARCHAR(50),
           paramstr        VARCHAR(255)
        )

      INSERT INTO #tmp_tfinal
                  (cltaxstate,
                   cltaxcd,
                   cempno,-- Unused in this report
                   cssn,
                   cempname,
                   ccity_state_zip,
                   cstate_res,
                   cltaxcd_res,
                   nlwtgr_res,
                   nlwt_res,
                   nlwtgr_nonres,
                   nlwt_nonres,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     eor_tax.state AS cltaxstate,
                 tax_type.description AS cltaxcd,
                 MIN(emp_master.ssn) AS cempno,
                 CONCAT('xxx', '-', 'xx', '-', ISNULL(MAX(SUBSTRING(emp_master.ssn, 6, 4)), 'xxxx')) AS cssn,
                 CONCAT(MAX(emp_master.last_name), ', ', MAX(emp_master.first_name), ' ', MAX(emp_master.middle_initial)) AS cempname,
                 CONCAT(MAX(emp_addr.city), ', ', MAX(emp_addr.state), ' ', MAX(emp_addr.zip)) AS ccity_state_zip,
                 MAX(emp_addr.state) AS cstate_res,
                 CASE
                   WHEN MAX(emp_addr.state) = eor_tax.state THEN
                     tax_type.description
                   ELSE
                     ''
                 END AS cltaxcd_res,
                 CASE
                   WHEN MAX(emp_addr.state) = eor_tax.state THEN
                     SUM(eor_tax.amount_calculated_on)
                   ELSE
                     0
                 END AS nlwtgr_res,
                 CASE
                   WHEN MAX(emp_addr.state) = eor_tax.state THEN
                     SUM(eor_tax.amount)
                   ELSE
                     0
                 END AS nlwt_res,
                 CASE
                   WHEN MAX(emp_addr.state) != eor_tax.state THEN
                     SUM(eor_tax.amount_calculated_on)
                   ELSE
                     0
                 END AS nlwtgr_nonres,
                 CASE
                   WHEN MAX(emp_addr.state) != eor_tax.state THEN
                     SUM(eor_tax.amount)
                   ELSE
                     0
                 END AS nlwt_nonres,
                 -- additional columns for AM variables
                 CONCAT(ISNULL(MAX(sys_user.first_name), ''), ' ', ISNULL(MAX(sys_user.last_name), '')) AS AM_cReportUser,
                 MAX(eor.corp_name) AS AM_cCompany,
                 'Local Tax Deposit Residency Report' AS AM_cTitle,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END AS paramStr
      FROM       Capspay.Ps_Eor_Tax eor_tax
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_local = 1
                                                 AND tax_type.is_deleted = 0
                                                 AND eor_tax.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_address_res_id = emp_addr.eor_employee_address_id
      INNER JOIN Capspay.Pr_Invoice_Group invg ON ps.invoice_group_id = invg.invoice_group_id
                                                  AND invg.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pay ON pay.pay_sheet_id = ps.pay_sheet_id
                                           AND pay.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Bank bank ON bank.bank_id = COALESCE(invg.bank_id, pay.bank_id)
      INNER JOIN Capspay.Aa_Eor eor ON invg.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
                                       AND eor.eor_id = @P_Eor_Id
      LEFT JOIN  Capspay.Sys_Security_User sys_user ON sys_user.security_user_id = @P_User_Id
                                                       AND sys_user.is_deleted = 0
      WHERE      ps.pay_year BETWEEN ISNULL(@P_Year, ps.pay_year) AND ISNULL(@P_Year, ps.pay_year)
                 AND tax_type.state = ISNULL(@P_Tax_State, tax_type.state)
				 AND (@P_Check_Date_From IS NULL
                       OR (Invg.Pay_date >= @P_Check_Date_From
                           AND Invg.Pay_date <= @P_Check_Date_To))
                 AND pay.payment_status != 'V'
                 AND RIGHT(ps.pay_period_q, 1) = CASE @P_Quarter
                                                   WHEN 1 THEN
                                                     1
                                                   WHEN 2 THEN
                                                     2
                                                   WHEN 3 THEN
                                                     3
                                                   WHEN 4 THEN
                                                     4
                                                   WHEN 5 THEN
                                                     RIGHT(ps.pay_period_q, 1)
                                                   ELSE
                                                     RIGHT(ps.pay_period_q, 1)
                                                 END
      GROUP      BY
        eor_tax.state,
        tax_type.description,
        ps.eor_employee_id

      SELECT cltaxstate,
             cltaxcd,
             cempno,-- Unused in this report
             cssn,
             cempname,
             ccity_state_zip,
             cstate_res,-- Unused in this report
             cltaxcd_res,
             nlwtgr_res,
             nlwt_res,
             nlwtgr_nonres,
             nlwt_nonres,
             -- additional columns for AM variables    
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmp_tfinal
      ORDER  BY
        cltaxstate,
        cltaxcd,
        cempno

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_tFinal') IS NOT NULL
        DROP TABLE #tmp_tfinal
  ----------------------------------------------------------------------------------------------------
  END

GO 
