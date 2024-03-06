package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.rules.OtRuleMultiplierDetailDto;

public class HtgOtRule implements Serializable {

	private static final long serialVersionUID = 691692447241223476L;

	private int otRuleId;
	private int otRuleHeaderId;
	private int otRuleDetailId;
	private Integer otRuleLongDayId;

	// Rule Data
	private String ruleName;

	// Header Data
	private String ruleCalcMethod;
	private BigDecimal weekOtAfter;
	private String weekTotalCalcMethod;
	private String workTotalDaysToCount;
	private int isOtOnElapsed;
	private int isGoldOnElapsed;
	private int isIncludeTravelInWorkTotal;
	private BigDecimal dailyUnPaidTravel;

	// Rule Detail
	private String dayCode;
	private BigDecimal goldTimeAfterHours;
	private int isGoldTimeRound1stHour;
	private int isApplyOtCeiling;

	private BigDecimal travelMinMultiplier;
	private BigDecimal travelMaxMultiplier;
	private int isTravelInMinCall;
	private BigDecimal shortWeekProrationPercent;
	private BigDecimal premiumDay;
	private int isTravelCountsToGold;
	private int isMultiGoldTimeRule;

	private Integer splitWeeklyOt;
	private List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;

	private List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailListFor1to5;

	private List<HtgLongDayRule> longDayRuleDeatils = new ArrayList<HtgLongDayRule>();

	private int currentIndicator = 0;
	private int isDriveTimeOtCalc;

	public int getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(int otRuleId) {
		this.otRuleId = otRuleId;
	}

	public int getOtRuleHeaderId() {
		return otRuleHeaderId;
	}

	public void setOtRuleHeaderId(int otRuleHeaderId) {
		this.otRuleHeaderId = otRuleHeaderId;
	}

	public int getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(int otRuleDetailId) {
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

	public BigDecimal getWeekOtAfter() {
		return weekOtAfter;
	}

	public void setWeekOtAfter(BigDecimal weekOtAfter) {
		this.weekOtAfter = weekOtAfter;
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

	public int getIsOtOnElapsed() {
		return isOtOnElapsed;
	}

	public void setIsOtOnElapsed(int isOtOnElapsed) {
		this.isOtOnElapsed = isOtOnElapsed;
	}

	public int getIsGoldOnElapsed() {
		return isGoldOnElapsed;
	}

	public void setIsGoldOnElapsed(int isGoldOnElapsed) {
		this.isGoldOnElapsed = isGoldOnElapsed;
	}

	public int getIsIncludeTravelInWorkTotal() {
		return isIncludeTravelInWorkTotal;
	}

	public void setIsIncludeTravelInWorkTotal(int isIncludeTravelInWorkTotal) {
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

	public int getIsGoldTimeRound1stHour() {
		return isGoldTimeRound1stHour;
	}

	public void setIsGoldTimeRound1stHour(int isGoldTimeRound1stHour) {
		this.isGoldTimeRound1stHour = isGoldTimeRound1stHour;
	}

	public int getIsApplyOtCeiling() {
		return isApplyOtCeiling;
	}

	public void setIsApplyOtCeiling(int isApplyOtCeiling) {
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

	public int getIsTravelInMinCall() {
		return isTravelInMinCall;
	}

	public void setIsTravelInMinCall(int isTravelInMinCall) {
		this.isTravelInMinCall = isTravelInMinCall;
	}

	public BigDecimal getShortWeekProrationPercent() {
		return shortWeekProrationPercent;
	}

	public void setShortWeekProrationPercent(BigDecimal shortWeekProrationPercent) {
		this.shortWeekProrationPercent = shortWeekProrationPercent;
	}

	public BigDecimal getPremiumDay() {
		return premiumDay;
	}

	public void setPremiumDay(BigDecimal premiumDay) {
		this.premiumDay = premiumDay;
	}

	public int getIsTravelCountsToGold() {
		return isTravelCountsToGold;
	}

	public void setIsTravelCountsToGold(int isTravelCountsToGold) {
		this.isTravelCountsToGold = isTravelCountsToGold;
	}

	public int getIsMultiGoldTimeRule() {
		return isMultiGoldTimeRule;
	}

	public void setIsMultiGoldTimeRule(int isMultiGoldTimeRule) {
		this.isMultiGoldTimeRule = isMultiGoldTimeRule;
	}

	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierDetailList() {
		return otRuleMultiplierDetailList;
	}

	public void setOtRuleMultiplierDetailList(List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList) {
		this.otRuleMultiplierDetailList = otRuleMultiplierDetailList;
	}

	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierDetailListFor1to5() {
		return otRuleMultiplierDetailListFor1to5;
	}

	public void setOtRuleMultiplierDetailListFor1to5(
			List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailListFor1to5) {
		this.otRuleMultiplierDetailListFor1to5 = otRuleMultiplierDetailListFor1to5;
	}

	public List<HtgLongDayRule> getLongDayRuleDeatils() {
		return longDayRuleDeatils;
	}

	public void setLongDayRuleDeatils(List<HtgLongDayRule> longDayRuleDeatils) {
		this.longDayRuleDeatils = longDayRuleDeatils;
	}

	public int getCurrentIndicator() {
		return currentIndicator;
	}

	public void setCurrentIndicator(int currentIndicator) {
		this.currentIndicator = currentIndicator;
	}

	public int getIsDriveTimeOtCalc() {
		return isDriveTimeOtCalc;
	}

	public void setIsDriveTimeOtCalc(int isDriveTimeOtCalc) {
		this.isDriveTimeOtCalc = isDriveTimeOtCalc;
	}

	public Integer getSplitWeeklyOt() {
		return splitWeeklyOt;
	}

	public void setSplitWeeklyOt(Integer splitWeeklyOt) {
		this.splitWeeklyOt = splitWeeklyOt;
	}
}
