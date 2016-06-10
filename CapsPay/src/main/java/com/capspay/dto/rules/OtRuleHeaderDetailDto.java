package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class OtRuleHeaderDetailDto implements Serializable {

	private static final long serialVersionUID = -4848505977359223874L;

	private Long otRuleDetailId;
	private Integer otRuleHeaderId;
	private String dayCode;
	private BigDecimal goldTimeAfter;
	private int isGoldTimeRound1stHour;
	private int isApplyOtCeiling;
	private BigDecimal pastMidNightPercent;
	private Integer travelMinMultiplier;
	private Integer travelMaxMultiplier;
	private int isTravelMinCall;
	private BigDecimal otPremium;
	private int isTravelOutsideMcCountsToGold;
	private BigDecimal shortWorkProrationPercent;
	private int isMultiGoldTimeRule;
	private int deleted;

	List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;

	public Long getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(Long otRuleDetailId) {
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

	public int getIsTravelMinCall() {
		return isTravelMinCall;
	}

	public void setIsTravelMinCall(int isTravelMinCall) {
		this.isTravelMinCall = isTravelMinCall;
	}

	public BigDecimal getOtPremium() {
		return otPremium;
	}

	public void setOtPremium(BigDecimal otPremium) {
		this.otPremium = otPremium;
	}

	public int getIsTravelOutsideMcCountsToGold() {
		return isTravelOutsideMcCountsToGold;
	}

	public void setIsTravelOutsideMcCountsToGold(int isTravelOutsideMcCountsToGold) {
		this.isTravelOutsideMcCountsToGold = isTravelOutsideMcCountsToGold;
	}

	public BigDecimal getShortWorkProrationPercent() {
		return shortWorkProrationPercent;
	}

	public void setShortWorkProrationPercent(BigDecimal shortWorkProrationPercent) {
		this.shortWorkProrationPercent = shortWorkProrationPercent;
	}

	public int getIsMultiGoldTimeRule() {
		return isMultiGoldTimeRule;
	}

	public void setIsMultiGoldTimeRule(int isMultiGoldTimeRule) {
		this.isMultiGoldTimeRule = isMultiGoldTimeRule;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierDetailList() {
		return otRuleMultiplierDetailList;
	}

	public void setOtRuleMultiplierDetailList(List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList) {
		this.otRuleMultiplierDetailList = otRuleMultiplierDetailList;
	}

}
