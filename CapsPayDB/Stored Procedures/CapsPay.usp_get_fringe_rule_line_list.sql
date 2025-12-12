CREATE PROCEDURE CapsPay.usp_get_fringe_rule_line_list (@P_Fringe_Rule_Id INT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          SELECT          DISTINCT
                          t1.fr_fringe_line_id AS fringeLineId,
                          t1.fr_fringe_rule_id AS fringeRuleId,
                          t1.fr_fringe_type_id AS fringeTypeId,
                          t1.overhead_type AS overheadType,
                          t1.is_pay_to_employee AS payToEmployee,
                          t1.is_bill_to_client AS billToClient,
                          t1.is_send_to_am AS sentToAm,
                          t1.pay_type_code AS payTypeCode,
                          t1.is_include_mp AS includeMp,
                          t1.is_include_np AS includeNp,
                          t1.is_include_ld AS includeLd,
                          t1.is_include_rv AS includeRv,
                          t1.is_include_pf AS includePf,
                          t1.is_incl_gross AS includeGross,
						  t1.Is_Include_Pension_Gross AS isIncludePensionGross,
		                  t1.Is_Include_Pension_Units AS isIncludePensionUnits,
						  t1.Is_Training_Trust AS isTrainingTrust,
                          t1.is_incl_holiday AS includeHoliday,
                          t1.is_incl_vacation AS includeVacation,
                          t1.is_incl_travel_day AS includeTravelday,
                          t1.is_incl_idle_day AS includeIdleDay,
                          t1.is_include_expenses AS includeExpense,
                          t3.fr_fringe_line_detail_id AS fringeLineDetailId,
                          (SELECT TOP 1 frd.amount
                           FROM   CapsPay.Fr_Fringe_Line_Detail frd
                           WHERE  frd.Fr_Fringe_Line_Id=t1.Fr_Fringe_Line_Id
						   AND frd.Effective_Date = (SELECT MAX(maxfrd.Effective_Date)
                                                                  FROM   CapsPay.Fr_Fringe_Line_Detail maxfrd
                                                                  WHERE  t1.fr_fringe_line_id = maxfrd.fr_fringe_line_id
                                                                         AND maxfrd.effective_date <= GETDATE())) AS amount,
                          t3.multiplier_code AS multiplierCode,
                          t3.rounding_code AS roundingCode,
                          t3.min_units AS minimumUnits,
                          t3.max_units AS maximumUnits,
                          t3.min_units_daily AS minimumUnitsDaily,
                          t3.max_units_daily AS maximumUnitsDaily,
                          t3.cap_daily AS capDaily,
                          t3.cap_episode AS capEpisode,
                          t3.cap_project AS capProject,
                          t3.cap_annual AS capAnnual,
                          t3.cap_annual_per_client AS capAnnualPerClient,
						  t3.er_match_max_percent AS erMatchMaxPercent,
                          t1.is_deleted AS deleted,
                          t1.update_count AS updateCount,
                          t1.updated_on AS updateDatetime,
                          t1.updated_by AS updateUser,
                          COALESCE(t4.user_id, '') AS userId,
                          t2.fringe_type AS fringeType,
                          t2.fringe_sub_type AS fringeSubType,
						  t2.is_401K as  is401K,
                          CASE
                            WHEN EXISTS(SELECT 1
                                        FROM   CapsPay.Tc_Fringe tcf
                                        WHERE  t1.fr_fringe_line_id = tcf.fr_fringe_line_id
                                               AND tcf.is_deleted = 0) THEN
                              1
                            ELSE
                              0
                          END AS inUse,
						 t3.Min_Amt_Daily AS minAmtDaily,
						 t1.Is_HNW_Do_Not_Calculate AS IsHNWDoNotCalculate,
						 t3.max_units_weekly AS maxUnitsPerWeek,
						 t1.Is_Info_Only AS isInfoOnly,
                         t3.is_show_on_check_stub AS isShowOnCheckStub,
						 t3.Is_Shift AS isShift
          FROM            CapsPay.Fr_Fringe_Line t1 WITH (NOLOCK)
          INNER JOIN      CapsPay.Fr_Fringe_Type t2 WITH (NOLOCK) ON t1.fr_fringe_type_id = t2.fr_fringe_type_id
          INNER JOIN      CapsPay.Fr_Fringe_Line_Detail t3 WITH (NOLOCK) ON t3.fr_fringe_line_id = t1.fr_fringe_line_id
                                                              AND t3.is_deleted = 0
          LEFT OUTER JOIN capspay.Sys_Security_User t4 WITH (NOLOCK) ON t1.updated_by = t4.security_user_id
          WHERE           t1.is_deleted = 0
                          AND t2.is_deleted = 0
                          AND t1.fr_fringe_rule_id = @P_Fringe_Rule_Id;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END