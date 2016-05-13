package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Ot_Rule_Detail")
public class OtRuleHeaderDetail implements Serializable {

	private static final long serialVersionUID = -6025633637795283632L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ot_Rule_Detail_Id")
	private Long otRuleDetailId;

	@Column(name = "Ot_Rule_Header_Id")
	private Integer otRuleHeaderId;

	@Column(name = "Day_Code")
	private String dayCode;

	@Column(name = "Gold_Time_After", precision = 9, scale = 2)
	private BigDecimal goldTimeAfter;

	@Column(name = "Is_Gold_Time_Round_1St_Hour")
	private Integer isGoldTimeRound1stHour;

	@Column(name = "Is_Apply_Ot_Ceiling")
	private Integer isApplyOtCeiling;

	@Column(name = "Past_Midnight_Percent")
	private BigDecimal pastMidNightPercent;

	@Column(name = "Travel_Min_Mult")
	private Integer travelMinMultiplier;

	@Column(name = "Travel_Max_Mult")
	private Integer travelMaxMultiplier;

	@Column(name = "Is_Travel_In_Min_Call")
	private Integer isTravelMinCall;

	@Column(name = "Ot_Premium", precision = 7, scale = 6)
	private BigDecimal otPremium;

	@Column(name = "Is_Travel_Outside_Mc_Counts_To_Gold")
	private Integer travelOutsideMcCountsToGold;

	@Column(name = "Short_Week_Proration_Percent", precision = 9, scale = 6)
	private BigDecimal shortWorkProrationPercent;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Is_Multi_Gold_Time_Rule")
	private Integer isMultiGoldTimeRule;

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

	public Integer getTravelOutsideMcCountsToGold() {
		return travelOutsideMcCountsToGold;
	}

	public void setTravelOutsideMcCountsToGold(Integer travelOutsideMcCountsToGold) {
		this.travelOutsideMcCountsToGold = travelOutsideMcCountsToGold;
	}

	public BigDecimal getShortWorkProrationPercent() {
		return shortWorkProrationPercent;
	}

	public void setShortWorkProrationPercent(BigDecimal shortWorkProrationPercent) {
		this.shortWorkProrationPercent = shortWorkProrationPercent;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getIsMultiGoldTimeRule() {
		return isMultiGoldTimeRule;
	}

	public void setIsMultiGoldTimeRule(Integer isMultiGoldTimeRule) {
		this.isMultiGoldTimeRule = isMultiGoldTimeRule;
	}
}
