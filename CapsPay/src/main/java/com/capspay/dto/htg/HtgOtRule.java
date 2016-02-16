package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.rules.OtRuleMultiplierDetailDto;

public class HtgOtRule implements Serializable {

	private static final long serialVersionUID = 691692447241223476L;

	private Integer otRuleId;
	private Integer otRuleHeaderId;
	private Integer otRuleDetailId;
	private Integer otRuleLongDayId;

	// Rule Data
	private String ruleName;

	// Header Data
	private String ruleCalcMethod;
	private BigDecimal weelOtAfter;
	private String weekTotalCalcMethod;
	private String workTotalDaysToCount;
	private Integer isOtOnElapsed;
	private Integer isGoldOnElapsed;
	private Integer isIncludeTravelInWorkTotal;
	private BigDecimal dailyUnPaidTravel;

	// Rule Detail
	private String dayCode;
	private BigDecimal goldTimeAfterHours;
	private Integer isGoldTimeRound1stHour;
	private Integer isApplyOtCeiling;

	private BigDecimal travelMinMultiplier;
	private BigDecimal travelMaxMultiplier;
	private Integer isTravelInMinCall;
	private BigDecimal shortWeekProrationPercent;
	private BigDecimal premiumDay;
	private Integer isTravelCountsToGold;

	List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;
	
	private int currentIndicator = 0;

	public Integer getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Integer otRuleId) {
		this.otRuleId = otRuleId;
	}

	public Integer getOtRuleHeaderId() {
		return otRuleHeaderId;
	}

	public void setOtRuleHeaderId(Integer otRuleHeaderId) {
		this.otRuleHeaderId = otRuleHeaderId;
	}

	public Integer getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(Integer otRuleDetailId) {
		this.otRuleDetailId = otRuleDetailId;
	}

	public Integer getOtRuleLongDayId() {
		return otRuleLongDayId;
	}

	public void setOtRuleLongDayId(Integer otRuleLongDayId) {
		this.otRuleLongDayId = otRuleLongDayId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getRuleCalcMethod() {
		return ruleCalcMethod;
	}

	public void setRuleCalcMethod(String ruleCalcMethod) {
		this.ruleCalcMethod = ruleCalcMethod;
	}

	public BigDecimal getWeelOtAfter() {
		return weelOtAfter;
	}

	public void setWeelOtAfter(BigDecimal weelOtAfter) {
		this.weelOtAfter = weelOtAfter;
	}

	public String getWeekTotalCalcMethod() {
		return weekTotalCalcMethod;
	}

	public void setWeekTotalCalcMethod(String weekTotalCalcMethod) {
		this.weekTotalCalcMethod = weekTotalCalcMethod;
	}

	public String getWorkTotalDaysToCount() {
		return workTotalDaysToCount;
	}

	public void setWorkTotalDaysToCount(String workTotalDaysToCount) {
		this.workTotalDaysToCount = workTotalDaysToCount;
	}

	public Integer getIsOtOnElapsed() {
		return isOtOnElapsed;
	}

	public void setIsOtOnElapsed(Integer isOtOnElapsed) {
		this.isOtOnElapsed = isOtOnElapsed;
	}

	public Integer getIsGoldOnElapsed() {
		return isGoldOnElapsed;
	}

	public void setIsGoldOnElapsed(Integer isGoldOnElapsed) {
		this.isGoldOnElapsed = isGoldOnElapsed;
	}

	public Integer getIsIncludeTravelInWorkTotal() {
		return isIncludeTravelInWorkTotal;
	}

	public void setIsIncludeTravelInWorkTotal(Integer isIncludeTravelInWorkTotal) {
		this.isIncludeTravelInWorkTotal = isIncludeTravelInWorkTotal;
	}

	public BigDecimal getDailyUnPaidTravel() {
		return dailyUnPaidTravel;
	}

	public void setDailyUnPaidTravel(BigDecimal dailyUnPaidTravel) {
		this.dailyUnPaidTravel = dailyUnPaidTravel;
	}

	public String getDayCode() {
		return dayCode;
	}

	public void setDayCode(String dayCode) {
		this.dayCode = dayCode;
	}

	public BigDecimal getGoldTimeAfterHours() {
		return goldTimeAfterHours;
	}

	public void setGoldTimeAfterHours(BigDecimal goldTimeAfterHours) {
		this.goldTimeAfterHours = goldTimeAfterHours;
	}

	public Integer getIsGoldTimeRound1stHour() {
		return isGoldTimeRound1stHour;
	}

	public void setIsGoldTimeRound1stHour(Integer isGoldTimeRound1stHour) {
		this.isGoldTimeRound1stHour = isGoldTimeRound1stHour;
	}

	public Integer getIsApplyOtCeiling() {
		return isApplyOtCeiling;
	}

	public void setIsApplyOtCeiling(Integer isApplyOtCeiling) {
		this.isApplyOtCeiling = isApplyOtCeiling;
	}

	public BigDecimal getTravelMinMultiplier() {
		return travelMinMultiplier;
	}

	public void setTravelMinMultiplier(BigDecimal travelMinMultiplier) {
		this.travelMinMultiplier = travelMinMultiplier;
	}

	public BigDecimal getTravelMaxMultiplier() {
		return travelMaxMultiplier;
	}

	public void setTravelMaxMultiplier(BigDecimal travelMaxMultiplier) {
		this.travelMaxMultiplier = travelMaxMultiplier;
	}

	public Integer getIsTravelInMinCall() {
		return isTravelInMinCall;
	}

	public void setIsTravelInMinCall(Integer isTravelInMinCall) {
		this.isTravelInMinCall = isTravelInMinCall;
	}

	public BigDecimal getShortWeekProrationPercent() {
		return shortWeekProrationPercent;
	}

	public void setShortWeekProrationPercent(
			BigDecimal shortWeekProrationPercent) {
		this.shortWeekProrationPercent = shortWeekProrationPercent;
	}

	public BigDecimal getPremiumDay() {
		return premiumDay;
	}

	public void setPremiumDay(BigDecimal premiumDay) {
		this.premiumDay = premiumDay;
	}

	public Integer getIsTravelCountsToGold() {
		return isTravelCountsToGold;
	}

	public void setIsTravelCountsToGold(Integer isTravelCountsToGold) {
		this.isTravelCountsToGold = isTravelCountsToGold;
	}

	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierDetailList() {
		return otRuleMultiplierDetailList;
	}

	public void setOtRuleMultiplierDetailList(
			List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList) {
		this.otRuleMultiplierDetailList = otRuleMultiplierDetailList;
	}

	public int getCurrentIndicator() {
		return currentIndicator;
	}

	public void setCurrentIndicator(int currentIndicator) {
		this.currentIndicator = currentIndicator;
	}

}
