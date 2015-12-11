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
@Table(name = "hg_rule_detail")
public class OtRuleHeaderDetail implements Serializable {

	private static final long serialVersionUID = -6025633637795283632L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_rule_detail")
	private Long otRuleDetailId;

	@Column(name = "idhg_rule_header")
	private Long otRuleHeaderId;

	@Column(name = "day_code")
	private String dayCode;

	@Column(name = "r1_100x", precision = 5, scale = 2)
	private BigDecimal r1100x;

	@Column(name = "r2_150x", precision = 5, scale = 2)
	private BigDecimal r2150x;

	@Column(name = "r3_200x", precision = 5, scale = 2)
	private BigDecimal r3200x;

	@Column(name = "r4_mult")
	private Integer r4Multiplier;

	@Column(name = "r4_hours", precision = 5, scale = 2)
	private BigDecimal r4Hours;

	@Column(name = "r5_mult")
	private Integer r5Multiplier;

	@Column(name = "r5_hours", precision = 5, scale = 2)
	private BigDecimal r5Hours;

	@Column(name = "r6_mult")
	private Integer r6Multiplier;

	@Column(name = "r6_hours", precision = 5, scale = 2)
	private BigDecimal r6Hours;

	@Column(name = "r7_mult")
	private Integer r7Multiplier;

	@Column(name = "r7_hours", precision = 5, scale = 2)
	private BigDecimal r7Hours;

	@Column(name = "r8_mult")
	private Integer r8Multiplier;

	@Column(name = "r8_hours", precision = 5, scale = 2)
	private BigDecimal r8Hours;

	@Column(name = "gold_time_after", precision = 9, scale = 2)
	private BigDecimal goldTimeAfter;

	@Column(name = "gold_time_round_1st_hour")
	private Integer isGoldTimeRound1stHour;

	@Column(name = "gold_time_meal_ded_ind")
	private String goldTimeMealDeductionIndicator;

	@Column(name = "apply_ot_ceiling")
	private Integer isApplyOtCeiling;

	@Column(name = "midnight_change_in")
	private Integer isMidNightChangeIn;

	@Column(name = "midnight_change_out")
	private Integer isMidNightChangeOut;

	@Column(name = "past_midnight_percent")
	private BigDecimal pastMidNightPercent;

	@Column(name = "travel_min_mult")
	private Integer travelMinMultiplier;

	@Column(name = "travel_max_mult")
	private Integer travelMaxMultiplier;

	@Column(name = "travel_in_min_call")
	private Integer travelMinCall;

	@Column(name = "ot_premium", precision = 7, scale = 6)
	private BigDecimal otPremium;

	@Column(name = "travel_outside_MC_counts_to_gold")
	private Integer travelOutsideMcCountsToGold;

	@Column(name = "short_week_proration_percent", precision = 9, scale = 6)
	private BigDecimal shortWorkProrationPercent;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "has_multi_gold_time_rule")
	private Integer hasMultiGoldTimeRule;

	public Long getOtRuleDetailId() {
		return otRuleDetailId;
	}

	public void setOtRuleDetailId(Long otRuleDetailId) {
		this.otRuleDetailId = otRuleDetailId;
	}

	public Long getOtRuleHeaderId() {
		return otRuleHeaderId;
	}

	public void setOtRuleHeaderId(Long otRuleHeaderId) {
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
