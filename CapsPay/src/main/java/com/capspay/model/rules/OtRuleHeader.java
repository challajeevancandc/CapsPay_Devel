package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.OneToMany;
import javax.persistence.Table;

@Entity
@Table(name = "hg_rule_header")
public class OtRuleHeader implements Serializable {
	private static final long serialVersionUID = -2483390192370241536L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_rule_header")
	private Long otRuleHeaderId;
	
	@Column(name = "idhg_rule")
	private Long otRuleId;
	
	@Column(name = "idrule_long_day")
	private Long otRuleLongDayId;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "wk_tot_1x", precision = 9, scale = 2)
	private BigDecimal weekTotal1x;
	
	@Column(name = "wk_tot_calc_method")
	private String weekTotalCalcMethod;
	
	@Column(name = "rule_calc_method")
	private String ruleCalcMethod;
	
	@Column(name = "ot_calc_elapsed")
	private Integer otCalcElapsed;
	
	@Column(name = "gold_calc_elapsed")
	private Integer goldCalcElapsed;
	
	@Column(name = "prev_wk_consec_days")
	private Integer previousWorkConsecutiveDays;
	
	@Column(name = "wk_tot_include_travel")
	private Integer weekTotalIncludeTravel;
	
	@Column(name = "sunday_is_day_7")
	private Integer isSundayDay7;
	
	@Column(name = "wk_tot_days_to_count")
	private String weekTotalDaysToCount;

	@Column(name = "daily_unpaid_travel", precision = 9, scale = 2)
	private BigDecimal dailyUnPaidTravel;
	
	@Column(name = "default_100x", precision = 5, scale = 2)
	private BigDecimal default100x;
	
	@Column(name = "default_150x", precision = 5, scale = 2)
	private BigDecimal default150x;
	
	@Column(name = "default_200x", precision = 5, scale = 2)
	private BigDecimal default200x;
	
	@Column(name = "deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToMany(orphanRemoval = true, fetch = FetchType.LAZY, cascade = CascadeType.PERSIST)
	@JoinColumn(name="otRuleHeaderId")
	List<OtRuleHeaderDetail> otRuleHeaderDetailList;
	
	public Long getOtRuleHeaderId() {
		return otRuleHeaderId;
	}

	public void setOtRuleHeaderId(Long otRuleHeaderId) {
		this.otRuleHeaderId = otRuleHeaderId;
	}

	public Long getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Long otRuleId) {
		this.otRuleId = otRuleId;
	}

	public Long getOtRuleLongDayId() {
		return otRuleLongDayId;
	}

	public void setOtRuleLongDayId(Long otRuleLongDayId) {
		this.otRuleLongDayId = otRuleLongDayId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getWorkTotal1x() {
		return weekTotal1x;
	}

	public void setWorkTotal1x(BigDecimal weekTotal1x) {
		this.weekTotal1x = weekTotal1x;
	}

	public String getWorkTotalCalcMethod() {
		return weekTotalCalcMethod;
	}

	public void setWorkTotalCalcMethod(String weekTotalCalcMethod) {
		this.weekTotalCalcMethod = weekTotalCalcMethod;
	}

	public String getRuleCalcMethod() {
		return ruleCalcMethod;
	}

	public void setRuleCalcMethod(String ruleCalcMethod) {
		this.ruleCalcMethod = ruleCalcMethod;
	}

	public Integer getOtCalcElapsed() {
		return otCalcElapsed;
	}

	public void setOtCalcElapsed(Integer otCalcElapsed) {
		this.otCalcElapsed = otCalcElapsed;
	}

	public Integer getGoldCalcElapsed() {
		return goldCalcElapsed;
	}

	public void setGoldCalcElapsed(Integer goldCalcElapsed) {
		this.goldCalcElapsed = goldCalcElapsed;
	}

	public Integer getPreviousWorkConsecutiveDays() {
		return previousWorkConsecutiveDays;
	}

	public void setPreviousWorkConsecutiveDays(Integer previousWorkConsecutiveDays) {
		this.previousWorkConsecutiveDays = previousWorkConsecutiveDays;
	}

	public Integer getWorkTotalIncludeTravel() {
		return weekTotalIncludeTravel;
	}

	public void setWorkTotalIncludeTravel(Integer weekTotalIncludeTravel) {
		this.weekTotalIncludeTravel = weekTotalIncludeTravel;
	}

	public Integer getIsSundayDay7() {
		return isSundayDay7;
	}

	public void setIsSundayDay7(Integer isSundayDay7) {
		this.isSundayDay7 = isSundayDay7;
	}
	public BigDecimal getWeekTotal1x() {
		return weekTotal1x;
	}

	public void setWeekTotal1x(BigDecimal weekTotal1x) {
		this.weekTotal1x = weekTotal1x;
	}

	public String getWeekTotalCalcMethod() {
		return weekTotalCalcMethod;
	}

	public void setWeekTotalCalcMethod(String weekTotalCalcMethod) {
		this.weekTotalCalcMethod = weekTotalCalcMethod;
	}

	public Integer getWeekTotalIncludeTravel() {
		return weekTotalIncludeTravel;
	}

	public void setWeekTotalIncludeTravel(Integer weekTotalIncludeTravel) {
		this.weekTotalIncludeTravel = weekTotalIncludeTravel;
	}

	public String getWeekTotalDaysToCount() {
		return weekTotalDaysToCount;
	}

	public void setWeekTotalDaysToCount(String weekTotalDaysToCount) {
		this.weekTotalDaysToCount = weekTotalDaysToCount;
	}

	public BigDecimal getDailyUnPaidTravel() {
		return dailyUnPaidTravel;
	}

	public void setDailyUnPaidTravel(BigDecimal dailyUnPaidTravel) {
		this.dailyUnPaidTravel = dailyUnPaidTravel;
	}

	public BigDecimal getDefault100x() {
		return default100x;
	}

	public void setDefault100x(BigDecimal default100x) {
		this.default100x = default100x;
	}

	public BigDecimal getDefault150x() {
		return default150x;
	}

	public void setDefault150x(BigDecimal default150x) {
		this.default150x = default150x;
	}

	public BigDecimal getDefault200x() {
		return default200x;
	}

	public void setDefault200x(BigDecimal default200x) {
		this.default200x = default200x;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<OtRuleHeaderDetail> getOtRuleHeaderDetailList() {
		return otRuleHeaderDetailList;
	}

	public void setOtRuleHeaderDetailList(
			List<OtRuleHeaderDetail> otRuleHeaderDetailList) {
		this.otRuleHeaderDetailList = otRuleHeaderDetailList;
	}
}
