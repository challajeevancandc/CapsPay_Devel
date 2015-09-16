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
	private BigDecimal workTotal1x;
	private String workTotalCalcMethod;
	private String ruleCalcMethod;
	private Integer otCalcElapsed;
	private Integer goldCalcElapsed;
	private Integer previousWorkConsecutiveDays;
	private Integer workTotalIncludeTravel;
	private Integer isSundayDay7;
	private Integer workTotalDaysToCount;
	private BigDecimal dailyUnPaidTravel;
	private BigDecimal default100x;
	private BigDecimal default150x;
	private BigDecimal default200x;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	List<OtRuleDetailDto> otRuleDetailDtoList;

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
		return workTotal1x;
	}

	public void setWorkTotal1x(BigDecimal workTotal1x) {
		this.workTotal1x = workTotal1x;
	}

	public String getWorkTotalCalcMethod() {
		return workTotalCalcMethod;
	}

	public void setWorkTotalCalcMethod(String workTotalCalcMethod) {
		this.workTotalCalcMethod = workTotalCalcMethod;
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
		return workTotalIncludeTravel;
	}

	public void setWorkTotalIncludeTravel(Integer workTotalIncludeTravel) {
		this.workTotalIncludeTravel = workTotalIncludeTravel;
	}

	public Integer getIsSundayDay7() {
		return isSundayDay7;
	}

	public void setIsSundayDay7(Integer isSundayDay7) {
		this.isSundayDay7 = isSundayDay7;
	}

	public Integer getWorkTotalDaysToCount() {
		return workTotalDaysToCount;
	}

	public void setWorkTotalDaysToCount(Integer workTotalDaysToCount) {
		this.workTotalDaysToCount = workTotalDaysToCount;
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

	public List<OtRuleDetailDto> getOtRuleDetailDtoList() {
		return otRuleDetailDtoList;
	}

	public void setOtRuleDetailDtoList(List<OtRuleDetailDto> otRuleDetailDtoList) {
		this.otRuleDetailDtoList = otRuleDetailDtoList;
	}
}
