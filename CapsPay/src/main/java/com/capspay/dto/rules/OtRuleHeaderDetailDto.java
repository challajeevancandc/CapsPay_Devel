package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class OtRuleHeaderDetailDto implements Serializable {

	private static final long serialVersionUID = -4848505977359223874L;

	private Integer otRuleDetailId;
	private Integer otRuleHeaderId;
	private String dayCode;
	private BigDecimal goldTimeAfter;
	private Integer isGoldTimeRound1stHour;

	private Integer isApplyOtCeiling;
	private BigDecimal pastMidNightPercent;
	private Integer travelMinMultiplier;
	private Integer travelMaxMultiplier;
	private Integer isTravelMinCall;
	private BigDecimal otPremium;
	private Integer isTravelOutsideMcCountsToGold;
	private BigDecimal shortWorkProrationPercent;

	private Integer isMultiGoldTimeRule;
	private Integer deleted;

	List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;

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

	public Integer getIsApplyOtCeiling() {
		return isApplyOtCeiling;
	}

	public void setIsApplyOtCeiling(Integer isApplyOtCeiling) {
		this.isApplyOtCeiling = isApplyOtCeiling;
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

	public Integer getIsTravelMinCall() {
		return isTravelMinCall;
	}

	public void setIsTravelMinCall(Integer isTravelMinCall) {
		this.isTravelMinCall = isTravelMinCall;
	}

	public BigDecimal getOtPremium() {
		return otPremium;
	}

	public void setOtPremium(BigDecimal otPremium) {
		this.otPremium = otPremium;
	}

	public Integer getIsTravelOutsideMcCountsToGold() {
		return isTravelOutsideMcCountsToGold;
	}

	public void setIsTravelOutsideMcCountsToGold(Integer isTravelOutsideMcCountsToGold) {
		this.isTravelOutsideMcCountsToGold = isTravelOutsideMcCountsToGold;
	}

	public BigDecimal getShortWorkProrationPercent() {
		return shortWorkProrationPercent;
	}

	public void setShortWorkProrationPercent(BigDecimal shortWorkProrationPercent) {
		this.shortWorkProrationPercent = shortWorkProrationPercent;
	}

	public Integer getIsMultiGoldTimeRule() {
		return isMultiGoldTimeRule;
	}

	public void setIsMultiGoldTimeRule(Integer isMultiGoldTimeRule) {
		this.isMultiGoldTimeRule = isMultiGoldTimeRule;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierDetailList() {
		return otRuleMultiplierDetailList;
	}

	public void setOtRuleMultiplierDetailList(List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList) {
		this.otRuleMultiplierDetailList = otRuleMultiplierDetailList;
	}

}
