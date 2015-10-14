package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class OtRuleHeaderDto implements Serializable {

	private static final long serialVersionUID = 1304687677764439946L;

	private Long otRuleHeaderId;
	private Long otRuleId;
	private Long otRuleLongDayId;
	private Date effectiveDate;
	private BigDecimal weekTotal1x;
	private String weekTotalCalcMethod;
	private String ruleCalcMethod;
	private Integer otCalcElapsed;
	private Integer goldCalcElapsed;
	private Integer previousWorkConsecutiveDays;
	private Integer weekTotalIncludeTravel;
	// private Integer isSundayDay7;
	private String weekTotalDaysToCount;
	private BigDecimal dailyUnPaidTravel;
	private BigDecimal default100x;
	private BigDecimal default150x;
	private BigDecimal default200x;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;

	private List<OtRuleHeaderDetailDto> otRuleHeaderDetailDtoList;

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

	// public Integer getIsSundayDay7() {
	// return isSundayDay7;
	// }
	//
	// public void setIsSundayDay7(Integer isSundayDay7) {
	// this.isSundayDay7 = isSundayDay7;
	// }

	public String getWorkTotalDaysToCount() {
		return weekTotalDaysToCount;
	}

	public void setWorkTotalDaysToCount(String weekTotalDaysToCount) {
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

	public List<OtRuleHeaderDetailDto> getOtRuleHeaderDetailDtoList() {
		return otRuleHeaderDetailDtoList;
	}

	public void setOtRuleHeaderDetailDtoList(
			List<OtRuleHeaderDetailDto> otRuleHeaderDetailDtoList) {
		this.otRuleHeaderDetailDtoList = otRuleHeaderDetailDtoList;
	}
}
