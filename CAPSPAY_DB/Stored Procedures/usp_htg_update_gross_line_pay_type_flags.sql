SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE [CapsPay].[usp_htg_update_gross_line_pay_type_flags] @P_Timecard_Header_Id BIGINT,
                                                                      @P_Batch_Id           BIGINT
AS
  BEGIN
      SET Nocount ON;

      IF @P_Timecard_Header_Id = 0 
         AND @P_Batch_Id  = 0
        BEGIN
            RETURN;
        END;

      BEGIN Try
          --Update pay_type in tc gross table using gross mapping;
          UPDATE Capspay.Tc_Timecard_Gross
          SET    Tc_timecard_gross.pay_type = Pay.sugm_pay_type
          FROM   (SELECT          Tcg.timecard_gross_id,
                                  isnull(Sugm.pay_type_code, '') AS Sugm_pay_type
                  FROM            Capspay.Tc_Timecard_Header tch
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND 0 = Pb.is_deleted
                  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                          AND 0 = Cl.is_deleted
                  INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tch.timecard_header_id = Tcd.timecard_header_id
                                                                 AND 0 = Tcd.is_deleted
                  INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                   AND Tcg.is_deleted = 0
													  /*added project_employee_id for hourcard fringes*/
                  INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ISNULL(tcg.Project_Employee_Id,Tch.project_employee_id) = Proj_emp.project_employee_id
                                                                          AND 0 = Proj_emp.is_deleted
                  INNER JOIN      Capspay.Hg_Schedule sched ON Proj_emp.schedule_id = Sched.schedule_id
                                                               AND 0 = Sched.is_deleted
                  LEFT JOIN       Capspay.Em_Occupation occ ON Tcd.occupation_id = Occ.occupation_id
                                                               AND 0 = Occ.is_deleted
                  LEFT JOIN       Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                              AND 0 = Sched_occ.is_deleted
                  INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Un_cont.union_contract_id = Sched.union_contract_id
                                                                       AND 0 = Un_cont.is_deleted
                  INNER JOIN      Capspay.Hg_Contract cont ON Cont.contract_id = Un_cont.contract_id
                                                              AND 0 = Cont.is_deleted
                  LEFT OUTER JOIN Capspay.Su_Paytype_Mapping sugm ON Sugm.gross_mapping_id = (SELECT Gm.gross_mapping_id
                                                                                              FROM   Capspay.Su_Paytype_Mapping gm
                                                                                              WHERE  Gm.g_mult = Tcg.g_mult
                                                                                                     AND Gm.is_deleted = 0
                                                                                                     AND (Gm.htg_pay_code = '*'
                                                                                                           OR Gm.htg_pay_code = Tcg.pay_type_code)
                                                                                                     AND (ISNULL(Gm.day_number,'') =''
                                                                                                           OR (Gm.day_number = '5'
                                                                                                               AND Tcd.g_work_day_num < 6)
                                                                                                           OR (Gm.day_number = '6'
                                                                                                               AND Tcd.g_work_day_num = 6)
                                                                                                           OR (Gm.day_number = '7'
                                                                                                               AND Tcd.g_work_day_num = 7))
                                                                                                     AND (COALESCE(Gm.work_status_desc, '') = ''
                                                                                                           OR Gm.work_status_desc = Tcd.work_status)
                                                                                                     AND (Gm.contract_id IS NULL
                                                                                                           OR Gm.contract_id = Cont.contract_id)
                                                                                                     AND (Gm.union_contract_id IS NULL
                                                                                                           OR Gm.union_contract_id = Un_cont.union_contract_id)
                                                                                                     AND (Gm.schedule_id IS NULL
                                                                                                           OR Gm.schedule_id = Sched.schedule_id)
                                                                                                     AND (Gm.schedule_occupation_id IS NULL
                                                                                                           OR Gm.schedule_occupation_id = Sched_occ.schedule_occupation_id)
                                                                                                     AND (Gm.incl_gold_hrs_in_weekly_gty IS NULL
                                                                                                           OR Gm.incl_gold_hrs_in_weekly_gty <= ' '
                                                                                                           OR (Gm.incl_gold_hrs_in_weekly_gty = 'Y'
                                                                                                               AND Cl.incl_gold_hrs_in_weekly_gty = 1)
                                                                                                           OR (Gm.incl_gold_hrs_in_weekly_gty = 'N'
                                                                                                               AND Cl.incl_gold_hrs_in_weekly_gty = 0))
                                                                                              ORDER  BY
                                                                                               CASE
                                                                                                 WHEN Gm.htg_pay_code != '*' THEN
                                                                                                   not_null_count + 2000000
                                                                                                 ELSE
                                                                                                   not_null_count
                                                                                               END DESC,
                                                                                               sort_order DESC OFFSET 0 Rows FETCH Next 1 Rows Only
                                                                                             )
                  WHERE           (@P_Batch_Id = 0 OR Tch.batch_id = @P_Batch_Id)
                                  AND (@P_Timecard_Header_Id = 0  OR Tch.timecard_header_id = @P_Timecard_Header_Id)
                                  AND Tch.is_deleted = 0) Pay
          WHERE  Tc_Timecard_Gross.timecard_gross_id = Pay.timecard_gross_id
                 AND (Tc_Timecard_Gross.pay_type <= ' '
                       OR Tc_Timecard_Gross.pay_type IS NULL OR CapsPay.Tc_Timecard_Gross.pay_type LIKE '---')
                 AND Tc_Timecard_Gross.timecard_header_id = @P_Timecard_Header_Id
                 AND Tc_Timecard_Gross.is_deleted = 0

          --Update tc_gross pay_type flags;
          UPDATE Capspay.Tc_Timecard_Gross
          SET    is_other_pay = isnull(Pt.is_other_pay, 0),
                 is_vacationable = isnull(Pt.is_vacation, 0),
                 is_taxable = isnull(Pt.is_taxable, 0),
                 is_expense = isnull(Pt.is_expense, 0),
                 is_multiple = isnull(Pt.is_multiple, 0),
                 is_holidayable = isnull(Pt.is_holiday, 0),
                 is_pensionable = isnull(Pt.is_fringeable, 0),
                 is_compable = isnull(Pt.is_compable, 0),
                 is_usage = isnull(Pt.is_usage, 0),
                 is_misc = isnull(Pt.is_misc, 0),
                 is_feesable = isnull(Pt.is_feesable, 0),
                 is_commissionable = isnull(Pt.is_commissionable, 0),
                 is_supplemental_pay = isnull(Pt.is_supplemental_pay, 0),
                 exp_mask = isnull(Pt.exp_mask, 0),
                 exp_mask_corp = isnull(Pt.exp_mask_corp, 0),
                 rev_mask = isnull(Pt.rev_mask, 0),
                 rev_mask_corp = isnull(Pt.rev_mask_corp, 0),
                 pay_type_id = Pt.pay_type_id
          FROM   Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                              AND Tch.is_deleted = 0
                 INNER JOIN Capspay.Pr_Pay_Type pt ON Tcg.pay_type = Pt.pay_type
                                                      AND Pt.is_deleted = 0
          WHERE  Tcg.is_deleted = 0
                 AND (@P_Batch_Id = 0  OR Tch.batch_id = @P_Batch_Id)
                 AND (@P_Timecard_Header_Id = 0 OR Tcg.timecard_header_id = @P_Timecard_Header_Id);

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
				 pay_type_id = pt.pay_type_id,
				 Sort_Order=pt.Sort_Order,
				 Scale=pt.Scale
		    FROM   Capspay.Tc_Timecard_Header tch
				 INNER JOIN Capspay.Tc_Expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
											   AND Tce.is_deleted = 0
				 INNER JOIN Capspay.As_Expense_Definition expense_def ON Tce.expense_definition_id = Expense_def.expense_definition_id
															  AND Expense_def.is_deleted = 0
				 INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
											   AND Pt.is_deleted = 0
		    WHERE  tch.is_deleted = 0
				 AND (@P_Batch_Id = 0 OR tch.batch_id = @P_Batch_Id)
				  AND (@P_Timecard_Header_Id = 0 OR tch.timecard_header_id = @P_Timecard_Header_Id);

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
				 pay_type_id = pt.pay_type_id,
				 Sort_Order=pt.Sort_Order,
				 Scale=pt.Scale
		    FROM   Capspay.Tc_Timecard_Header tch
				 INNER JOIN Capspay.Tc_Other_Pay tce ON Tch.timecard_header_id = Tce.timecard_header_id
											   AND Tce.is_deleted = 0
				 INNER JOIN Capspay.As_Other_Pay_Definition expense_def ON Tce.Other_Pay_Definition_Id = Expense_def.Other_Pay_Definition_Id
															  AND Expense_def.is_deleted = 0
				 INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
											   AND Pt.is_deleted = 0
		    WHERE  tch.is_deleted = 0
				 AND (@P_Batch_Id = 0 OR tch.batch_id = @P_Batch_Id)
				  AND (@P_Timecard_Header_Id = 0 OR tch.timecard_header_id = @P_Timecard_Header_Id);
     
	   --Updating schedule occupation id and work state for expenses and other pay
	   UPDATE tce
		    SET Schedule_Occupation_Id=occ.Schedule_Occupation_Id
		    FROM CapsPay.Tc_Expense tce
		    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id AND tch.Is_Deleted=0
		    INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted=0
		    WHERE (@P_Batch_Id = 0  OR tch.batch_id = @P_Batch_Id)
				  AND (@P_Timecard_Header_Id = 0 OR tch.timecard_header_id = @P_Timecard_Header_Id);

	   UPDATE tce
		    SET Work_State=loc.Loc_State
		    FROM CapsPay.Tc_Expense tce
		    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id AND tch.Is_Deleted = 0
		    INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = tce.Location_Id AND loc.Is_Deleted=0
		    WHERE (@P_Batch_Id = 0 OR tch.batch_id = @P_Batch_Id)
				  AND (@P_Timecard_Header_Id = 0 OR tch.timecard_header_id = @P_Timecard_Header_Id);

	   UPDATE tco
		    SET Schedule_Occupation_Id=occ.Schedule_Occupation_Id
		    FROM CapsPay.Tc_Other_Pay tco
		    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tco.Timecard_Header_Id AND tch.Is_Deleted=0
		    INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted=0
		    WHERE (@P_Batch_Id = 0  OR tch.batch_id = @P_Batch_Id)
				  AND (@P_Timecard_Header_Id = 0 OR tch.timecard_header_id = @P_Timecard_Header_Id);

	   UPDATE tco
		    SET Work_State=loc.Loc_State
		    FROM CapsPay.Tc_Other_Pay tco
		    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tco.Timecard_Header_Id AND tch.Is_Deleted=0
		    INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = tch.Location_Id AND loc.Is_Deleted=0
		    WHERE (@P_Batch_Id = 0  OR tch.batch_id = @P_Batch_Id)
				  AND (@P_Timecard_Header_Id = 0 OR tch.timecard_header_id = @P_Timecard_Header_Id);


          EXEC Capspay.usp_htg_update_timecard_header_totals
            @P_Timecard_Header_Id;



      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
