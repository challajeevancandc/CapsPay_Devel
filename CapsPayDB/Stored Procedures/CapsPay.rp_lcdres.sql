SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_lcdres] @P_Tax_State       VARCHAR(2),-- Tax state    
                                       @P_Check_Date_From VARCHAR(50),-- Deposit Check date
                                       @P_Check_Date_To   VARCHAR(50),-- Deposit Check date
                                       @P_Year            VARCHAR(4),-- Tax year selection
                                       @P_Quarter         TINYINT,-- Quarter 1 through 4 or year to date
                                       @P_Print_Params    BIT,-- Report parameters
                                       @P_Eor             TINYINT,-- peor
                                       @P_User_Id         INT -- User running report
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_String VARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Check_Date_From = ''
            SET @P_Check_Date_To = ''
            SET @P_Year = ''
            SET @P_Quarter = 1
            --
            SET @P_Eor = 1
            SET @P_User_Id = 8
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @P_Year = CASE
                      WHEN isnull((@P_Check_Date_From), '') = '' THEN
                        YEAR(CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE))
                      ELSE
                        @P_Year
                    END
      SET @V_Param_String = ''

      IF @P_Eor IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Corp: ', (SELECT corp_name
                                                                 FROM   CapsPay.Aa_Eor
                                                                 WHERE  eor_id = @P_Eor), ';    ')

      IF @P_Tax_State IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Tax State: ', @P_Tax_State, ';    ')
      ELSE
        SET @V_Param_String = concat(@V_Param_String, ';    ')

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Year IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Tax Year: ', @P_Year, ';    ')
      ELSE
        SET @V_Param_String = concat(@V_Param_String, ';    ')

      IF @P_Quarter IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Quarter #: ', CASE
                                                                       WHEN @P_Quarter = 5 THEN
                                                                         'Year to Date. '
                                                                       ELSE
                                                                         CAST(@P_Quarter AS CHAR(1))
                                                                     END, ';    ')
      ELSE
        SET @V_Param_String = concat(@V_Param_String, ';    ')

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tfinal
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

      SELECT     DISTINCT
                 ig.eor_id,
                 ps.eor_employee_address_res_id,
                 ps.eor_employee_id,
                 tch.timecard_header_id
      INTO       #tmp_keys
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                          AND pp.is_deleted = 0
      WHERE      ps.pay_year BETWEEN isnull(@P_Year, ps.pay_year) AND isnull(@P_Year, ps.pay_year)
                 AND tch.is_deleted = 0
                 AND isnull(pp.payment_status, '') != 'V'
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

      CREATE INDEX Ix_#tmp_keys
        ON #tmp_keys(eor_id, eor_employee_address_res_id, eor_employee_id, timecard_header_id)

      INSERT INTO #tfinal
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
                 emp_m.ssn AS cempno,
                 concat('xxx', '-', 'xx', '-', isnull(RIGHT(emp_m.ssn, 4), 'xxxx')) AS cssn,
                 concat(emp_m.last_name, ', ', emp_m.first_name, ' ', emp_m.middle_initial) AS cempname,
                 concat(emp_addr.city, ', ', emp_addr.state, ' ', emp_addr.zip) AS ccity_state_zip,
                 emp_addr.state AS cstate_res,
                 CASE
                   WHEN emp_addr.state = eor_tax.state THEN
                     tax_type.description
                   ELSE
                     ''
                 END AS cltaxcd_res,
                 SUM(CASE
                       WHEN emp_addr.state = eor_tax.state THEN
                         eor_tax.Amount_Calculated_On
                       ELSE
                         0
                     END) AS nlwtgr_res,
                 SUM(CASE
                       WHEN emp_addr.state = eor_tax.state THEN
                         eor_tax.amount
                       ELSE
                         0
                     END) AS nlwt_res,
                 SUM(CASE
                       WHEN emp_addr.state != eor_tax.state THEN
                         eor_tax.Amount_Calculated_On
                       ELSE
                         0
                     END) AS nlwtgr_nonres,
                 SUM(CASE
                       WHEN emp_addr.state != eor_tax.state THEN
                         eor_tax.amount
                       ELSE
                         0
                     END) AS nlwt_nonres,
                 -- additional columns for AM variables
                 concat(isnull(ss_user.first_name, ''), ' ', isnull(ss_user.last_name, '')) AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 'Local Tax Deposit Residency Report' AS AM_cTitle,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @V_Param_String
                   ELSE
                     ''
                 END AS paramStr
      FROM       Capspay.Ps_Eor_Tax eor_tax
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_local = 1
                                                 AND tax_type.is_deleted = 0
                                                 AND eor_tax.is_deleted = 0
      INNER JOIN #tmp_keys ON #tmp_Keys.timecard_header_id = eor_tax.timecard_header_id
      INNER JOIN Capspay.Eo_Eor_Employee emp ON #tmp_Keys.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON #tmp_Keys.eor_employee_address_res_id = emp_addr.eor_employee_address_id
      INNER JOIN Capspay.Aa_Eor eor ON #tmp_Keys.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
                                       AND eor.eor_id = @P_Eor
      LEFT JOIN  Capspay.Sys_Security_User ss_user ON ss_user.security_user_id = @P_User_Id
                                                      AND ss_user.is_deleted = 0
      WHERE      tax_type.state = isnull(@P_Tax_State, tax_type.state)
      GROUP      BY
        eor_tax.state,
        tax_type.description,
        emp_m.ssn,
        concat('xxx', '-', 'xx', '-', isnull(RIGHT(emp_m.ssn, 4), 'xxxx')),
        concat(emp_m.last_name, ', ', emp_m.first_name, ' ', emp_m.middle_initial),
        concat(emp_addr.city, ', ', emp_addr.state, ' ', emp_addr.zip),
        emp_addr.state,
        CASE
          WHEN emp_addr.state = eor_tax.state THEN
            tax_type.description
          ELSE
            ''
        END,
        concat(isnull(ss_user.first_name, ''), ' ', isnull(ss_user.last_name, '')),
        eor.corp_name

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
      FROM   #tfinal
      ORDER  BY
        cltaxstate,
        cltaxcd,
        cempno

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal
  ----------------------------------------------------------------------------------------------------
  END

Go