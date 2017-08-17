TRUNCATE TABLE fringet;
TRUNCATE TABLE fringel;
TRUNCATE TABLE cc_cost_group_fringe_mapping;


IF OBJECT_ID('tempdb..#zz_cost_group_mapping') IS NOT NULL
    DROP TABLE #zz_cost_group_mapping

IF OBJECT_ID('tempdb..#zz_tmp_cost_group') IS NOT NULL
    DROP TABLE #zz_tmp_cost_group

IF OBJECT_ID('tempdb..#zz_tmp_cost_group_final') IS NOT NULL
    DROP TABLE #zz_tmp_cost_group_final

SELECT CONCAT('C', REPLACE(t1.Cost_Group, ' ', '')) AS fringe_table_id,
       t1.Description,
       NULL AS account_mask,
       'N' AS collapse_fringe,
       'N' AS summarize_by_cat,
       'N' AS summarize_by_fng,
       'N' AS col_clearing_ser,
       'N' AS locked,
       NULL AS remarks,
       NULL AS next_table_id,
       NULL AS special_options,
       'caps' entry_login_name,
       Upper(Format(t1.Updated_On, 'dd-MMM-yy')) AS date_entered,
       Upper(Format(t1.Updated_On, 'hh:mm')) AS time_entered,
       0 AS in_use,
	  t1.Cost_Group_Id,
	  ROW_NUMBER() OVER(ORDER BY t1.Cost_Group_Id) AS row_id
INTO #zz_tmp_cost_group
FROM   CAPSPAY_SOURCEDATA.CapsPay.Cc_Cost_Group t1
WHERE  t1.Is_Deleted = 0 AND t1.Eor_Id = 3;

SELECT CASE
         WHEN Len(fringe_table_id) <= 8 THEN fringe_table_id
         WHEN Len(fringe_table_id) > 8
              AND row_id < 10 THEN Concat(LEFT(fringe_table_id, 7), row_id)
         WHEN Len(fringe_table_id) > 8
              AND row_id < 100 THEN Concat(LEFT(fringe_table_id, 6), row_id)
         WHEN Len(fringe_table_id) > 8
              AND row_id < 1000 THEN Concat(LEFT(fringe_table_id, 5), row_id)
         ELSE Concat(LEFT(fringe_table_id, 4), row_id)
       END AS fringe_table_id,
       LEFT(description, 30) AS description,
       account_mask,
       collapse_fringe,
       summarize_by_cat,
       summarize_by_fng,
       col_clearing_ser,
       locked,
       remarks,
       next_table_id,
       special_options,
       entry_login_name,
       date_entered,
       time_entered,
       in_use,
	  Cost_Group_Id
INTO #zz_tmp_cost_group_final
FROM   #zz_tmp_cost_group 
;

CREATE INDEX idx_#zz_tmp_cost_group_final ON #zz_tmp_cost_group_final (Cost_Group_Id);

INSERT INTO dbo.cc_cost_group_fringe_mapping (cost_group_id, fringe_table_id)
SELECT cost_group_id, fringe_table_id FROM #zz_tmp_cost_group_final;

INSERT INTO dbo.fringet
            (fringe_table_id,
             description,
             account_mask,
             collapse_fringe,
             summarize_by_cat,
             summarize_by_fng,
             col_clearing_ser,
             locked,
             remarks,
             next_table_id,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT fringe_table_id,
             description,
             account_mask,
             collapse_fringe,
             summarize_by_cat,
             summarize_by_fng,
             col_clearing_ser,
             locked,
             remarks,
             next_table_id,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use
FROM #zz_tmp_cost_group_final


CREATE TABLE #zz_cost_group_mapping
(
id INT PRIMARY KEY IDENTITY(1,1),
caps_type VARCHAR(10),
major_type VARCHAR(4),
sub_type VARCHAR(4),
sub_class_type VARCHAR(4),
pay_code VARCHAR(8)
)
;

INSERT INTO #zz_cost_group_mapping VALUES('FICA','F','FT', '', 'USSSE');
INSERT INTO #zz_cost_group_mapping VALUES('FUI','F','FT', '', 'USFUI');
INSERT INTO #zz_cost_group_mapping VALUES('HAND','C','H', '', '');
INSERT INTO #zz_cost_group_mapping VALUES('HOL','E','H', '', '');
INSERT INTO #zz_cost_group_mapping VALUES('MED','F','FT', '', '');
INSERT INTO #zz_cost_group_mapping VALUES('OTHER','F','', '', '');
INSERT INTO #zz_cost_group_mapping VALUES('PW','F','P', '', '');
INSERT INTO #zz_cost_group_mapping VALUES('SDI','','', '', 'HISDI');
INSERT INTO #zz_cost_group_mapping VALUES('SUI','F','ST', 'SUI', '');
INSERT INTO #zz_cost_group_mapping VALUES('VAC','E','V', '', '');
INSERT INTO #zz_cost_group_mapping VALUES('WC','F','WC', '', '');


INSERT INTO dbo.fringel
        ( fringe_table_id,
          clearing_or_exp,
          starting_account,
          ending_account,
          fringe_account,
          collapse_emp,
          basis_type,
          pay_code,
          major_type,
          sub_type,
          sub_class,
          accrue,
          vac_or_hol,
          use_wage_account,
          override_ser,
          override_loc,
          override_set,
          override_ins,
          override_free,
          override_free2,
          override_free3,
          override_free4,
          override_free5,
          override_free6,
          override_free7,
          override_free8,
          series_code,
          location_code,
          set_code,
          insurance_code,
          free_field_code,
          free_field_code2,
          free_field_code3,
          free_field_code4,
          free_field_code5,
          free_field_code6,
          free_field_code7,
          free_field_code8,
          compute_type,
          union_id,
          work_state,
          res_state,
          work_country,
          res_country,
          match_series,
          match_location,
          match_set,
          match_insurance,
          match_free_fld1,
          match_free_fld2,
          match_free_fld3,
          match_free_fld4,
          match_free_fld5,
          match_free_fld6,
          match_free_fld7,
          match_free_fld8,
          start_date,
          end_date,
          special_options,
          entry_login_name,
          date_entered,
          time_entered,
          in_use
        )
SELECT DISTINCT t1.fringe_table_id AS fringe_table_id,
       'E' AS clearing_or_exp,
       cc.Tk1_Val AS starting_account,
       cc.Tk1_Val AS ending_account,
       cgo.Tk1_Val AS fringe_account,
       NULL AS collapse_emp,
       NULL AS basis_type,
       cgom.pay_code AS pay_code,
       cgom.major_type,
       cgom.sub_type,
       cgom.sub_class_type AS sub_class,
       NULL AS accrue,
       CASE WHEN cotype.Overhead_Type = 'VAC' THEN 'V'
	       WHEN cotype.Overhead_Type = 'HOL' THEN 'H'
		  ELSE NULL END 
	   AS vac_or_hol,
       NULL AS use_wage_account,
       'N' AS override_ser,
       'N' AS override_loc,
       'N' AS override_set,
       'N' AS override_ins,
       'N' AS override_free,
       'N' AS override_free2,
       'N' AS override_free3,
       'N' AS override_free4,
       'N' AS override_free5,
       'N' AS override_free6,
       'N' AS override_free7,
       'N' AS override_free8,
       NULL AS series_code,
       NULL AS location_code,
       NULL AS set_code,
       NULL AS insurance_code,
       NULL AS free_field_code,
       NULL AS free_field_code2,
       NULL AS free_field_code3,
       NULL AS free_field_code4,
       NULL AS free_field_code5,
       NULL AS free_field_code6,
       NULL AS free_field_code7,
       NULL AS free_field_code8,
       NULL AS compute_type,
       NULL AS union_id,
       NULL AS work_state,
       NULL AS res_state,
       NULL AS work_country,
       NULL AS res_country,
       NULL AS match_series,
       NULL AS match_location,
       NULL AS match_set,
       NULL AS match_insurance,
       NULL AS match_free_fld1,
       NULL AS match_free_fld2,
       NULL AS match_free_fld3,
       NULL AS match_free_fld4,
       NULL AS match_free_fld5,
       NULL AS match_free_fld6,
       NULL AS match_free_fld7,
       NULL AS match_free_fld8,
       NULL AS start_date,
       NULL AS end_date,
       NULL AS special_options,
       'caps' AS entry_login_name,
       Upper(Format(cgd.Updated_On, 'dd-MMM-yy')) AS date_entered,
       Upper(Format(cgd.Updated_On, 'hh:mm')) AS time_entered,
       0 AS in_use
	  --,
   --    ctype.Cat_Type,
   --    ctype.Description,
   --    cotype.Overhead_Type,
   --    cotype.Description,
   --    cgo.Tk1_Val AS fringe_tk1_val
FROM   CAPSPAY_SOURCEDATA.CapsPay.Cc_Cost_Group cg
       INNER JOIN CAPSPAY_SOURCEDATA.CapsPay.Cc_Cost_Group_Overhead cgo ON cgo.Cost_Group_Id = cg.Cost_Group_Id
       INNER JOIN CAPSPAY_SOURCEDATA.CapsPay.Cc_Cat_Type ctype ON ctype.Cat_Type_Id = cgo.Cat_Type_Id
                                               AND ctype.Is_Deleted = 0
       INNER JOIN CAPSPAY_SOURCEDATA.CapsPay.Cc_Overhead_Type cotype ON cotype.Overhead_Type_Id = cgo.Overhead_Type_Id
                                                     AND cotype.Is_Deleted = 0
       INNER JOIN CAPSPAY_SOURCEDATA.CapsPay.Cc_Cost_Group_Detail cgd ON cgd.Cost_Group_Id = cg.Cost_Group_Id
                                                      AND cgd.Cat_Type_Id = cgo.Cat_Type_Id
                                                      AND cgd.Is_Deleted = 0
       INNER JOIN CAPSPAY_SOURCEDATA.CapsPay.Cc_Cost_Code cc ON cc.Cost_Code_Id = cgd.Cost_Code_Id
                                             AND cc.Is_Deleted = 0
       INNER JOIN #zz_cost_group_mapping cgom ON cgom.caps_type = cotype.Overhead_Type
	  INNER JOIN #zz_tmp_cost_group_final t1 ON t1.Cost_Group_Id = cg.Cost_Group_Id
WHERE  cg.Is_Deleted = 0
       AND cgo.Is_Deleted = 0
       AND cg.Eor_Id = 3;


