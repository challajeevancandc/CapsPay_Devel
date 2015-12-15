package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class OtRuleHeaderDetailDto implements Serializable {

	private static final long serialVersionUID = -4848505977359223874L;

	private Integer otRuleDetailId;
	private Integer otRuleHeaderId;
	private String dayCode;
	private BigDecimal r1100x;
	private BigDecimal r2150x;
	private BigDecimal r3200x;
	private Integer r4Multiplier;
	private BigDecimal r4Hours;
	private Integer r5Multiplier;
	private BigDecimal r5Hours;
	private Integer r6Multiplier;
	private BigDecimal r6Hours;
	private Integer r7Multiplier;
	private BigDecimal r7Hours;
	private Integer r8Multiplier;
	private BigDecimal r8Hours;
	private BigDecimal goldTimeAfter;
	private Integer isGoldTimeRound1stHour;
	private String goldTimeMealDeductionIndicator;
	private Integer isApplyOtCeiling;
	private Integer isMidNightChangeIn;
	private Integer isMidNightChangeOut;
	private BigDecimal pastMidNightPercent;
	private Integer travelMinMultiplier;
	private Integer travelMaxMultiplier;
	private Integer travelMinCall;
	private BigDecimal otPremium;
	private Integer travelOutsideMcCountsToGold;
	private BigDecimal shortWorkProrationPercent;
	private Integer deleted;
	private Integer hasMultiGoldTimeRule;

	public Integer getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(Integer otRuleDetailId) {
		this.otRuleDetailId = otRuleDetailId;
	}

	public Integer getOtRuleHeaderId() {
		return otRuleHeaderId;
	}

	public void setOtRuleHeaderId(Integer otRuleHeaderId) {
		this.otRuleHeaderId = otRuleHeaderId;
	}

	
	public String getDayCode() {
		return dayCode;
	}

	public void setDayCode(String dayCode) {
		this.dayCode = dayCode;
	}

	public BigDecimal getR1100x() {
		return r1100x;
	}

	public void setR1100x(BigDecimal r1100x) {
		this.r1100x = r1100x;
	}

	public BigDecimal getR2150x() {
		return r2150x;
	}

	public void setR2150x(BigDecimal r2150x) {
		this.r2150x = r2150x;
	}

	public BigDecimal getR3200x() {
		return r3200x;
	}

	public void setR3200x(BigDecimal r3200x) {
		this.r3200x = r3200x;
	}

	public Integer getR4Multiplier() {
		return r4Multiplier;
	}

	public void setR4Multiplier(Integer r4Multiplier) {
		this.r4Multiplier = r4Multiplier;
	}

	public BigDecimal getR4Hours() {
		return r4Hours;
	}

	public void setR4Hours(BigDecimal r4Hours) {
		this.r4Hours = r4Hours;
	}

	public Integer getR5Multiplier() {
		return r5Multiplier;
	}

	public void setR5Multiplier(Integer r5Multiplier) {
		this.r5Multiplier = r5Multiplier;
	}

	public BigDecimal getR5Hours() {
		return r5Hours;
	}

	public void setR5Hours(BigDecimal r5Hours) {
		this.r5Hours = r5Hours;
	}

	public Integer getR6Multiplier() {
		return r6Multiplier;
	}

	public void setR6Multiplier(Integer r6Multiplier) {
		this.r6Multiplier = r6Multiplier;
	}

	public BigDecimal getR6Hours() {
		return r6Hours;
	}

	public void setR6Hours(BigDecimal r6Hours) {
		this.r6Hours = r6Hours;
	}

	public Integer getR7Multiplier() {
		return r7Multiplier;
	}

	public void setR7Multiplier(Integer r7Multiplier) {
		this.r7Multiplier = r7Multiplier;
	}

	public BigDecimal getR7Hours() {
		return r7Hours;
	}

	public void setR7Hours(BigDecimal r7Hours) {
		this.r7Hours = r7Hours;
	}

	public Integer getR8Multiplier() {
		return r8Multiplier;
	}

	public void setR8Multiplier(Integer r8Multiplier) {
		this.r8Multiplier = r8Multiplier;
	}

	public BigDecimal getR8Hours() {
		return r8Hours;
	}

	public void setR8Hours(BigDecimal r8Hours) {
		this.r8Hours = r8Hours;
	}

	public BigDecimal getGoldTimeAfter() {
		return goldTimeAfter;
	}

	public void setGoldTimeAfter(BigDecimal goldTimeAfter) {
		this.goldTimeAfter = goldTimeAfter;
	}

	public Integer getIsGoldTimeRound1stHour() {
		return isGoldTimeRound1stHour;
	}

	public void setIsGoldTimeRound1stHour(Integer isGoldTimeRound1stHour) {
		this.isGoldTimeRound1stHour = isGoldTimeRound1stHour;
	}

	public String getGoldTimeMealDeductionIndicator() {
		return goldTimeMealDeductionIndicator;
	}

	public void setGoldTimeMealDeductionIndicator(
			String goldTimeMealDeductionIndicator) {
		this.goldTimeMealDeductionIndicator = goldTimeMealDeductionIndicator;
	}

	public Integer getIsApplyOtCeiling() {
		return isApplyOtCeiling;
	}

	public void setIsApplyOtCeiling(Integer isApplyOtCeiling) {
		this.isApplyOtCeiling = isApplyOtCeiling;
	}

	public Integer getIsMidNightChangeIn() {
		return isMidNightChangeIn;
	}

	public void setIsMidNightChangeIn(Integer isMidNightChangeIn) {
		this.isMidNightChangeIn = isMidNightChangeIn;
	}

	public Integer getIsMidNightChangeOut() {
		return isMidNightChangeOut;
	}

	public void setIsMidNightChangeOut(Integer isMidNightChangeOut) {
		this.isMidNightChangeOut = isMidNightChangeOut;
	}

	public BigDecimal getPastMidNightPercent() {
		return pastMidNightPercent;
	}

	public void setPastMidNightPercent(BigDecimal pastMidNightPercent) {
		this.pastMidNightPercent = pastMidNightPercent;
	}

	public Integer getTravelMinMultiplier() {
		return travelMinMultiplier;
	}

	public void setTravelMinMultiplier(Integer travelMinMultiplier) {
		this.travelMinMultiplier = travelMinMultiplier;
	}

	public Integer getTravelMaxMultiplier() {
		return travelMaxMultiplier;
	}

	public void setTravelMaxMultiplier(Integer travelMaxMultiplier) {
		this.travelMaxMultiplier = travelMaxMultiplier;
	}

	public Integer getTravelMinCall() {
		return travelMinCall;
	}

	public void setTravelMinCall(Integer travelMinCall) {
		this.travelMinCall = travelMinCall;
	}

	public BigDecimal getOtPremium() {
		return otPremium;
	}

	public void setOtPremium(BigDecimal otPremium) {
		this.otPremium = otPremium;
	}

	public Integer getTravelOutsideMcCountsToGold() {
		return travelOutsideMcCountsToGold;
	}

	public void setTravelOutsideMcCountsToGold(
			Integer travelOutsideMcCountsToGold) {
		this.travelOutsideMcCountsToGold = travelOutsideMcCountsToGold;
	}

	public BigDecimal getShortWorkProrationPercent() {
		return shortWorkProrationPercent;
	}

	public void setShortWorkProrationPercent(
			BigDecimal shortWorkProrationPercent) {
		this.shortWorkProrationPercent = shortWorkProrationPercent;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getHasMultiGoldTimeRule() {
		return hasMultiGoldTimeRule;
	}

	public void setHasMultiGoldTimeRule(Integer hasMultiGoldTimeRule) {
		this.hasMultiGoldTimeRule = hasMultiGoldTimeRule;
	}
}
