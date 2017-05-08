SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_htg_update_gross_line_pay_type_flags] @P_Timecard_Header_Id BIGINT,
                                                                      @P_Batch_Id           BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
	  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      IF @P_Timecard_Header_Id = 0
         AND @P_Batch_Id  = 0
        BEGIN
            RETURN;
        END;

      BEGIN TRY
          --Update pay_type in tc gross table using gross mapping;
          UPDATE Capspay.Tc_timecard_gross
          SET    Tc_timecard_gross.Pay_type = Pay.Sugm_pay_type
          FROM   (SELECT          Tcg.Timecard_gross_id,
                                  ISNULL(Sugm.Pay_type_code, '') AS Sugm_pay_type
                  FROM            Capspay.Tc_timecard_header tch
                  INNER JOIN      Capspay.Pa_batch pb ON Tch.Batch_id = Pb.Batch_id
                                                         AND 0 = Pb.Is_deleted
                  INNER JOIN      Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                             AND 0 = Proj.Is_deleted
                  INNER JOIN      Capspay.Cl_client cl ON Proj.Client_id = Cl.Client_id
                                                          AND 0 = Cl.Is_deleted
                  INNER JOIN      Capspay.Tc_timecard_day tcd ON Tch.Timecard_header_id = Tcd.Timecard_header_id
                                                                 AND 0 = Tcd.Is_deleted
                  INNER JOIN      Capspay.Tc_timecard_gross tcg ON Tcd.Timecard_day_id = Tcg.Timecard_day_id
                                                                   AND Tcg.Is_deleted = 0
													  /*added project_employee_id for hourcard fringes*/
                  INNER JOIN      Capspay.Em_project_employee proj_emp ON ISNULL(Tcg.Project_employee_id,Tch.Project_employee_id) = Proj_emp.Project_employee_id
                                                                          AND 0 = Proj_emp.Is_deleted
                  INNER JOIN      Capspay.Hg_schedule sched ON Proj_emp.Schedule_id = Sched.Schedule_id
                                                               AND 0 = Sched.Is_deleted
                  LEFT JOIN       Capspay.Em_occupation occ ON Tcd.Occupation_id = Occ.Occupation_id
                                                               AND 0 = Occ.Is_deleted
                  LEFT JOIN       Capspay.Hg_schedule_occupation sched_occ ON Occ.Schedule_occupation_id = Sched_occ.Schedule_occupation_id
                                                                              AND 0 = Sched_occ.Is_deleted
                  INNER JOIN      Capspay.Hg_union_contract un_cont ON Un_cont.Union_contract_id = Sched.Union_contract_id
                                                                       AND 0 = Un_cont.Is_deleted
                  INNER JOIN      Capspay.Hg_contract cont ON Cont.Contract_id = Un_cont.Contract_id
                                                              AND 0 = Cont.Is_deleted
                  LEFT OUTER JOIN Capspay.Su_paytype_mapping sugm ON Sugm.Gross_mapping_id = (SELECT Gm.Gross_mapping_id
                                                                                              FROM   Capspay.Su_paytype_mapping gm
                                                                                              WHERE  Gm.G_mult = Tcg.G_mult
                                                                                                     AND Gm.Is_deleted = 0
                                                                                                     AND (Gm.Htg_pay_code = '*'
                                                                                                           OR Gm.Htg_pay_code = Tcg.Pay_type_code)
                                                                                                     AND (ISNULL(Gm.Day_number,'') =''
                                                                                                           OR (Gm.Day_number = '5'
                                                                                                               AND Tcd.G_work_day_num < 6)
                                                                                                           OR (Gm.Day_number = '6'
                                                                                                               AND Tcd.G_work_day_num = 6)
                                                                                                           OR (Gm.Day_number = '7'
                                                                                                               AND Tcd.G_work_day_num = 7))
                                                                                                     AND (COALESCE(Gm.Work_status_desc, '') = ''
                                                                                                           OR Gm.Work_status_desc = Tcd.Work_status)
                                                                                                     AND (Gm.Contract_id IS NULL
                                                                                                           OR Gm.Contract_id = Cont.Contract_id)
                                                                                                     AND (Gm.Union_contract_id IS NULL
                                                                                                           OR Gm.Union_contract_id = Un_cont.Union_contract_id)
                                                                                                     AND (Gm.Schedule_id IS NULL
                                                                                                           OR Gm.Schedule_id = Sched.Schedule_id)
                                                                                                     AND (Gm.Schedule_occupation_id IS NULL
                                                                                                           OR Gm.Schedule_occupation_id = Sched_occ.Schedule_occupation_id)
                                                                                                     AND (Gm.Incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                           OR Gm.Incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                           OR (Gm.Incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                               AND Cl.Incl_gold_hrs_in_weekly_gty = 1)
                                                                                                           OR (Gm.Incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                               AND Cl.Incl_gold_hrs_in_weekly_gty = 0))
                                                                                              ORDER  BY
                                                                                               CASE
                                                                                                 WHEN Gm.Htg_pay_code != '*' THEN
                                                                                                   Not_null_count + 2000000
                                                                                                 ELSE
                                                                                                   Not_null_count
                                                                                               END DESC,
                                                                                               Sort_order DESC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
                                                                                             )
                  WHERE           Tch.Batch_id = @P_Batch_Id
                                  AND Tch.Timecard_header_id = @P_Timecard_Header_Id
                                  AND Tch.Is_deleted = 0) Pay
          WHERE  Tc_timecard_gross.Timecard_gross_id = Pay.Timecard_gross_id
                 AND (Tc_timecard_gross.Pay_type <= ' '
                       OR Tc_timecard_gross.Pay_type IS NULL OR Capspay.Tc_timecard_gross.Pay_type LIKE '---')
                 AND Tc_timecard_gross.Timecard_header_id = @P_Timecard_Header_Id
                 AND Tc_timecard_gross.Is_deleted = 0

          --Update tc_gross pay_type flags;
          UPDATE Capspay.Tc_timecard_gross
          SET    Is_other_pay = ISNULL(Pt.Is_other_pay, 0),
                 Is_vacationable = ISNULL(Pt.Is_vacation, 0),
                 Is_taxable = ISNULL(Pt.Is_taxable, 0),
                 Is_expense = ISNULL(Pt.Is_expense, 0),
                 Is_multiple = ISNULL(Pt.Is_multiple, 0),
                 Is_holidayable = ISNULL(Pt.Is_holiday, 0),
                 Is_pensionable = ISNULL(Pt.Is_fringeable, 0),
                 Is_compable = ISNULL(Pt.Is_compable, 0),
                 Is_usage = ISNULL(Pt.Is_usage, 0),
                 Is_misc = ISNULL(Pt.Is_misc, 0),
                 Is_feesable = ISNULL(Pt.Is_feesable, 0),
                 Is_commissionable = ISNULL(Pt.Is_commissionable, 0),
                 Is_supplemental_pay = ISNULL(Pt.Is_supplemental_pay, 0),
                 Exp_mask = ISNULL(Pt.Exp_mask, 0),
                 Exp_mask_corp = ISNULL(Pt.Exp_mask_corp, 0),
                 Rev_mask = ISNULL(Pt.Rev_mask, 0),
                 Rev_mask_corp = ISNULL(Pt.Rev_mask_corp, 0),
                 Pay_type_id = ISNULL(Pt.Pay_type_id, 2336),
				 G_Pension_Hours = CASE WHEN ISNULL(pt.is_fringeable, 0) = 0 THEN 0 ELSE G_Pension_Hours END,
				 Sick_Time_Hours = IIF(pt.Is_Sicktime_Accrual = 0, 0, IIF(pt.Is_Sicktime_Accrual = 1 AND tch.Is_Sick_Time_Accrual=1, Sick_Time_Hours, 0)),
				 Scale = IIF(tcg.G_Mult BETWEEN 100 AND 8000,  ROUND(tcg.G_Mult / 100, 4), pt.Scale)				
          FROM   Capspay.Tc_timecard_gross tcg
                 INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tcg.Timecard_header_id
                                                              AND Tch.Is_deleted = 0
                 INNER JOIN Capspay.Pr_pay_type pt ON Pt.Pay_type = IIF(Tcg.Pay_type IS NULL OR tcg.Pay_Type = '', '---', tcg.Pay_Type)
                                                      AND Pt.Is_deleted = 0
          WHERE  Tcg.Is_deleted = 0
                 AND Tch.Batch_id = @P_Batch_Id
                 AND Tcg.Timecard_header_id = @P_Timecard_Header_Id

		 UPDATE Capspay.Tc_Expense
           SET    is_vacation = Pt.is_vacation,
                  is_taxable = Pt.is_taxable,
                  is_expense = Pt.is_expense,
                  is_multiple = Pt.is_multiple,
                  is_holiday = Pt.is_holiday,
                  is_fringeable = Pt.is_fringeable,
                  is_compable = Pt.is_compable,
                  is_usage = Pt.is_usage,
                  is_misc = Pt.is_misc,
                  is_feesable = Pt.is_feesable,
                  is_commissionable = Pt.is_commissionable,
                  is_supplemental_pay = Pt.is_supplemental_pay,
                  exp_mask = Pt.exp_mask,
                  exp_mask_corp = Pt.exp_mask_corp,
                  rev_mask = Pt.rev_mask,
                  rev_mask_corp = Pt.rev_mask_corp,
                  pay_type_id = Pt.pay_type_id,
                  sort_order = Pt.sort_order,
                  scale = Pt.scale,
                  is_session = Pt.is_other_pay
           FROM   Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Tc_Expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
                                                       AND Tce.is_deleted = 0
                  INNER JOIN Capspay.As_Expense_Definition expense_def ON Tce.expense_definition_id = Expense_def.expense_definition_id
                                                                          AND Expense_def.is_deleted = 0
                  INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
                                                       AND Pt.is_deleted = 0
           WHERE  Tch.is_deleted = 0
                  AND Tch.batch_id = @P_Batch_Id
                  AND Tch.timecard_header_id = @P_Timecard_Header_Id; 
           
	   -- For 1 day sag expenses
	   UPDATE CapsPay.Tc_Expense
	   SET    expense_rate = CASE
						  WHEN tce.expense_quantity = 0 THEN
						    CONVERT(DECIMAL(16, 6), (isnull(tce.expense_amount, 0.000000)))
						  ELSE
						    CONVERT(DECIMAL(16, 6), tce.expense_rate)
						END,
			expense_quantity = CASE
							 WHEN tce.expense_quantity = 0 THEN
							   1.0
							 ELSE
							   tce.expense_quantity
						    END
	   FROM   CapsPay.Tc_Timecard_Header tch
			INNER JOIN Capspay.Tc_Expense tce ON tch.timecard_header_id = tce.timecard_header_id
										  AND tce.is_deleted = 0
	   WHERE  tch.is_deleted = 0
			AND tch.batch_id = @P_Batch_Id
			AND tch.timecard_header_id = @P_Timecard_Header_Id
			AND tch.Timecard_Type_Id = 1; -- (tch.Timecard_Type_Id = 1 OR tch.Timecard_Type_Id = 2); 


	   UPDATE Capspay.Tc_Other_Pay
	   SET    is_vacation = Pt.is_vacation,
			is_taxable = Pt.is_taxable,
			is_expense = Pt.is_expense,
			is_multiple = Pt.is_multiple,
			is_holiday = Pt.is_holiday,
			is_fringeable = Pt.is_fringeable,
			is_compable = Pt.is_compable,
			is_usage = Pt.is_usage,
			is_misc = Pt.is_misc,
			is_feesable = Pt.is_feesable,
			is_commissionable = Pt.is_commissionable,
			is_supplemental_pay = Pt.is_supplemental_pay,
			exp_mask = Pt.exp_mask,
			exp_mask_corp = Pt.exp_mask_corp,
			rev_mask = Pt.rev_mask,
			rev_mask_corp = Pt.rev_mask_corp,
			pay_type_id = Pt.pay_type_id,
			sort_order = Pt.sort_order,
			scale = Pt.scale,
			is_session = Pt.is_other_pay,
			other_pay_rate = CASE
						    WHEN tco.other_pay_quantity = 0 THEN
							 ISNULL(tco.other_pay_total_gross, 0.000000)
						    ELSE
							 tco.other_pay_rate
						  END,
			other_pay_quantity = CASE
							   WHEN tco.other_pay_quantity = 0 THEN
								1.0
							   ELSE
								tco.other_pay_quantity
							 END
	   FROM   Capspay.Tc_Timecard_Header tch
			INNER JOIN Capspay.Tc_Other_Pay tco ON Tch.timecard_header_id = tco.timecard_header_id
										    AND tco.is_deleted = 0
			INNER JOIN Capspay.As_Other_Pay_Definition expense_def ON tco.other_pay_definition_id = Expense_def.other_pay_definition_id
														   AND Expense_def.is_deleted = 0
			INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
										  AND Pt.is_deleted = 0
	   WHERE  Tch.is_deleted = 0
			AND Tch.batch_id = @P_Batch_Id
			AND Tch.timecard_header_id = @P_Timecard_Header_Id; 

     
	   --Updating schedule occupation id and work state for expenses and other pay
	   UPDATE Tce
		    SET Schedule_occupation_id=Occ.Schedule_occupation_id
		    FROM Capspay.Tc_expense tce
		    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tce.Timecard_header_id AND Tch.Is_deleted=0
		    INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id AND Occ.Is_deleted=0
		    WHERE Tch.Batch_id = @P_Batch_Id
				  AND Tch.Timecard_header_id = @P_Timecard_Header_Id;

	   UPDATE Tce
		    SET Work_state=Loc.Loc_state
		    FROM Capspay.Tc_expense tce
		    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tce.Timecard_header_id AND Tch.Is_deleted = 0
		    INNER JOIN Capspay.Su_location loc ON Loc.Location_id = Tce.Location_id AND Loc.Is_deleted=0
		    WHERE Tch.Batch_id = @P_Batch_Id
				  AND Tch.Timecard_header_id = @P_Timecard_Header_Id;

	   UPDATE Tco
		    SET Schedule_occupation_id=Occ.Schedule_occupation_id
		    FROM Capspay.Tc_other_pay tco
		    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tco.Timecard_header_id AND Tch.Is_deleted=0
		    INNER JOIN Capspay.Em_occupation occ ON Occ.Occupation_id = Tch.Occupation_id AND Occ.Is_deleted=0
		    WHERE Tch.Batch_id = @P_Batch_Id
				  AND Tch.Timecard_header_id = @P_Timecard_Header_Id;

	   UPDATE Tco
		    SET Work_state=Loc.Loc_state
		    FROM Capspay.Tc_other_pay tco
		    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Timecard_header_id = Tco.Timecard_header_id AND Tch.Is_deleted=0
		    INNER JOIN Capspay.Su_location loc ON Loc.Location_id = Tch.Location_id AND Loc.Is_deleted=0
		    WHERE Tch.Batch_id = @P_Batch_Id
				  AND Tch.Timecard_header_id = @P_Timecard_Header_Id;

		EXEC Capspay.Usp_htg_update_timecard_header_totals @P_Timecard_Header_Id;

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END
