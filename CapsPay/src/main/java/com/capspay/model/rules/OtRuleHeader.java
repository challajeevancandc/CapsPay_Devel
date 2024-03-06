package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.*;


@NamedQueries({
		@NamedQuery(name = "otrule.getOtRuleHeaderList",
				query = "SELECT f FROM OtRuleHeader f WHERE f.deleted = 0 and f.otRuleId =:otRuleId")
})

@Entity
@Table(name = "Hg_Ot_Rule_Header")
public class OtRuleHeader implements Serializable {
	private static final long serialVersionUID = -2483390192370241536L;

	public static final String GET_OTRULE_HEADER_BY_OTRULE_ID = "otrule.getOtRuleHeaderList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ot_Rule_Header_Id")
	private Integer otRuleHeaderId;

	@Column(name = "Ot_Rule_Id")
	private Integer otRuleId;

	@Column(name = "Rule_Long_Day_Id")
	private Integer otRuleLongDayId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Wk_Tot_1X", precision = 9, scale = 2)
	private BigDecimal weekTotal1x;

	@Column(name = "Wk_Tot_Calc_Method")
	private String weekTotalCalcMethod;

	@Column(name = "Rule_Calc_Method")
	private String ruleCalcMethod;

	@Column(name = "Is_Ot_Calc_Elapsed")
	private Integer otCalcElapsed;

	@Column(name = "Is_Gold_Calc_Elapsed")
	private Integer goldCalcElapsed;

	@Column(name = "Is_Prev_Wk_Consec_Days")
	private Integer previousWorkConsecutiveDays;

	@Column(name = "Is_Wk_Tot_Include_Travel")
	private Integer weekTotalIncludeTravel;

	@Column(name = "Is_Sunday_Is_Day_7")
	private Integer isSundayDay7;

	@Column(name = "Wk_Tot_Days_To_Count")
	private String weekTotalDaysToCount;

	@Column(name = "Daily_Unpaid_Travel", precision = 9, scale = 2)
	private BigDecimal dailyUnPaidTravel;

	@Column(name = "Default_100X", precision = 5, scale = 2)
	private BigDecimal default100x;

	@Column(name = "Default_150X", precision = 5, scale = 2)
	private BigDecimal default150x;

	@Column(name = "Default_200X", precision = 5, scale = 2)
	private BigDecimal default200x;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Drive_Time_In_Ot_Calculation ")
	private Integer isDriveTimeInOtCalculation ;

	@Column(name = "Split_Weekly_Ot")
	private Integer splitWeeklyOt;

	public Integer getOtRuleHeaderId() {
		return otRuleHeaderId;
	}

	public void setOtRuleHeaderId(Integer otRuleHeaderId) {
		this.otRuleHeaderId = otRuleHeaderId;
	}

	public Integer getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Integer otRuleId) {
		this.otRuleId = otRuleId;
	}

	public Integer getOtRuleLongDayId() {
		return otRuleLongDayId;
	}

	public void setOtRuleLongDayId(Integer otRuleLongDayId) {
		this.otRuleLongDayId = otRuleLongDayId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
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

	public void setPreviousWorkConsecutiveDays(
			Integer previousWorkConsecutiveDays) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsDriveTimeInOtCalculation() {
		return isDriveTimeInOtCalculation;
	}

	public void setIsDriveTimeInOtCalculation(Integer isDriveTimeInOtCalculation) {
		this.isDriveTimeInOtCalculation = isDriveTimeInOtCalculation;
	}

	public Integer getSplitWeeklyOt() {
		return splitWeeklyOt;
	}

	public void setSplitWeeklyOt(Integer splitWeeklyOt) {
		this.splitWeeklyOt = splitWeeklyOt;
	}
}
