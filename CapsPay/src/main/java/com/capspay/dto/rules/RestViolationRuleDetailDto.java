package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class RestViolationRuleDetailDto implements Serializable {

	private static final long serialVersionUID = -6656832648497265247L;

	private Integer restViolationRuleDetailId;
	private Integer restViolationRuleId;
	private BigDecimal band1Daily;
	private Integer interval;
	private BigDecimal band2Daily;
	private BigDecimal band3Daily;
	private String rule1PaymentDaily;
	private String rule1DurationDaily;
	private String rule2PaymentDaily;
	private String rule2DurationDaily;
	private String rule3PaymentDaily;
	private String rule3DurationDaily;
	private BigDecimal rvTotalCap;
	private Integer rvMultiplierCap;
	private BigDecimal amAdjustmentHours;
	private BigDecimal pmAdjustmentHours;
	private Integer portalToPortal;
	private Integer isMultiBand;
	private Integer includeTravelAm;
	private Integer includeTravelPm;
	private Integer includeMakeupAm;
	private Integer includeMakeupPm;
	private Integer allowOverrides;
	private Integer calcOnElapsed;
	private String effectiveDate;
	private Integer deleted;
	private BigDecimal flat1;
	private BigDecimal flat2;
	private BigDecimal flat3;
	private Integer isInterval1;
	private Integer isInterval2;
	private Integer isInterval3;
	private Integer interval1;
	private Integer interval2;
	private Integer interval3;
	private BigDecimal restPeriod1;
	private BigDecimal restPeriod2;
	private BigDecimal restPeriod3;
	
	private BigDecimal weeklyDay1StartTime;
	
	private String weekly5DayDurationBand1;
	private String weekly5DayDurationBand2;
	private String weekly6DayDuration;
	private String weekly7DayDuration;
	private String weekly5Day1PenaltyDur;
	private String weekly5Day2PenaltyDur;
	private String weekly6DayPenaltyDur;
	private String weekly7DayPenaltyDur;
	private String weekly5DayPaymentBand1;
	private String weekly5DayPaymentBand2;
	private String weekly6DayPayment;
	private String weekly7DayPayment;
	private BigDecimal weekly5Day1RestPeriod;
	private BigDecimal weekly5Day2RestPeriod;
	private BigDecimal weekly6DayRestPeriod;
	private BigDecimal weekly7DayRestPeriod;
	private BigDecimal weeklyflat1;
	private BigDecimal weeklyflat2;
	private BigDecimal weeklyflat3;
	private BigDecimal weeklyflat4;
	
	
	public Integer getRestViolationRuleDetailId() {
		return restViolationRuleDetailId;
	}

	public void setRestViolationRuleDetailId(Integer restViolationRuleDetailId) {
		this.restViolationRuleDetailId = restViolationRuleDetailId;
	}

	public Integer getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Integer restViolationRuleId) {
		this.restViolationRuleId = restViolationRuleId;
	}

	public BigDecimal getBand1Daily() {
		return band1Daily;
	}

	public void setBand1Daily(BigDecimal band1Daily) {
		this.band1Daily = band1Daily;
	}

	public Integer getInterval() {
		return interval;
	}

	public void setInterval(Integer interval) {
		this.interval = interval;
	}

	public BigDecimal getBand2Daily() {
		return band2Daily;
	}

	public void setBand2Daily(BigDecimal band2Daily) {
		this.band2Daily = band2Daily;
	}

	public BigDecimal getBand3Daily() {
		return band3Daily;
	}

	public void setBand3Daily(BigDecimal band3Daily) {
		this.band3Daily = band3Daily;
	}

	public String getRule1PaymentDaily() {
		return rule1PaymentDaily;
	}

	public void setRule1PaymentDaily(String rule1PaymentDaily) {
		this.rule1PaymentDaily = rule1PaymentDaily;
	}

	public String getRule1DurationDaily() {
		return rule1DurationDaily;
	}

	public void setRule1DurationDaily(String rule1DurationDaily) {
		this.rule1DurationDaily = rule1DurationDaily;
	}

	public String getRule2PaymentDaily() {
		return rule2PaymentDaily;
	}

	public void setRule2PaymentDaily(String rule2PaymentDaily) {
		this.rule2PaymentDaily = rule2PaymentDaily;
	}

	public String getRule2DurationDaily() {
		return rule2DurationDaily;
	}

	public void setRule2DurationDaily(String rule2DurationDaily) {
		this.rule2DurationDaily = rule2DurationDaily;
	}

	public String getRule3PaymentDaily() {
		return rule3PaymentDaily;
	}

	public void setRule3PaymentDaily(String rule3PaymentDaily) {
		this.rule3PaymentDaily = rule3PaymentDaily;
	}

	public String getRule3DurationDaily() {
		return rule3DurationDaily;
	}

	public void setRule3DurationDaily(String rule3DurationDaily) {
		this.rule3DurationDaily = rule3DurationDaily;
	}

	public BigDecimal getWeeklyDay1StartTime() {
		return weeklyDay1StartTime;
	}

	public void setWeeklyDay1StartTime(BigDecimal weeklyDay1StartTime) {
		this.weeklyDay1StartTime = weeklyDay1StartTime;
	}

	public String getWeekly5DayPaymentBand1() {
		return weekly5DayPaymentBand1;
	}

	public void setWeekly5DayPaymentBand1(String weekly5DayPaymentBand1) {
		this.weekly5DayPaymentBand1 = weekly5DayPaymentBand1;
	}

	public String getWeekly5DayDurationBand1() {
		return weekly5DayDurationBand1;
	}

	public void setWeekly5DayDurationBand1(String weekly5DayDurationBand1) {
		this.weekly5DayDurationBand1 = weekly5DayDurationBand1;
	}

	public String getWeekly5DayPaymentBand2() {
		return weekly5DayPaymentBand2;
	}

	public void setWeekly5DayPaymentBand2(String weekly5DayPaymentBand2) {
		this.weekly5DayPaymentBand2 = weekly5DayPaymentBand2;
	}

	public String getWeekly5DayDurationBand2() {
		return weekly5DayDurationBand2;
	}

	public void setWeekly5DayDurationBand2(String weekly5DayDurationBand2) {
		this.weekly5DayDurationBand2 = weekly5DayDurationBand2;
	}

	public String getWeekly6DayPayment() {
		return weekly6DayPayment;
	}

	public void setWeekly6DayPayment(String weekly6DayPayment) {
		this.weekly6DayPayment = weekly6DayPayment;
	}

	public String getWeekly6DayDuration() {
		return weekly6DayDuration;
	}

	public void setWeekly6DayDuration(String weekly6DayDuration) {
		this.weekly6DayDuration = weekly6DayDuration;
	}

	public String getWeekly7DayPayment() {
		return weekly7DayPayment;
	}

	public void setWeekly7DayPayment(String weekly7DayPayment) {
		this.weekly7DayPayment = weekly7DayPayment;
	}

	public String getWeekly7DayDuration() {
		return weekly7DayDuration;
	}

	public void setWeekly7DayDuration(String weekly7DayDuration) {
		this.weekly7DayDuration = weekly7DayDuration;
	}

	public BigDecimal getRvTotalCap() {
		return rvTotalCap;
	}

	public void setRvTotalCap(BigDecimal rvTotalCap) {
		this.rvTotalCap = rvTotalCap;
	}

	public Integer getRvMultiplierCap() {
		return rvMultiplierCap;
	}

	public void setRvMultiplierCap(Integer rvMultiplierCap) {
		this.rvMultiplierCap = rvMultiplierCap;
	}

	public BigDecimal getAmAdjustmentHours() {
		return amAdjustmentHours;
	}

	public void setAmAdjustmentHours(BigDecimal amAdjustmentHours) {
		this.amAdjustmentHours = amAdjustmentHours;
	}

	public BigDecimal getPmAdjustmentHours() {
		return pmAdjustmentHours;
	}

	public void setPmAdjustmentHours(BigDecimal pmAdjustmentHours) {
		this.pmAdjustmentHours = pmAdjustmentHours;
	}

	public Integer getPortalToPortal() {
		return portalToPortal;
	}

	public void setPortalToPortal(Integer portalToPortal) {
		this.portalToPortal = portalToPortal;
	}

	public Integer getIsMultiBand() {
		return isMultiBand;
	}

	public void setIsMultiBand(Integer isMultiBand) {
		this.isMultiBand = isMultiBand;
	}

	public Integer getIncludeTravelAm() {
		return includeTravelAm;
	}

	public void setIncludeTravelAm(Integer includeTravelAm) {
		this.includeTravelAm = includeTravelAm;
	}

	public Integer getIncludeTravelPm() {
		return includeTravelPm;
	}

	public void setIncludeTravelPm(Integer includeTravelPm) {
		this.includeTravelPm = includeTravelPm;
	}

	public Integer getIncludeMakeupAm() {
		return includeMakeupAm;
	}

	public void setIncludeMakeupAm(Integer includeMakeupAm) {
		this.includeMakeupAm = includeMakeupAm;
	}

	public Integer getIncludeMakeupPm() {
		return includeMakeupPm;
	}

	public void setIncludeMakeupPm(Integer includeMakeupPm) {
		this.includeMakeupPm = includeMakeupPm;
	}

	public Integer getAllowOverrides() {
		return allowOverrides;
	}

	public void setAllowOverrides(Integer allowOverrides) {
		this.allowOverrides = allowOverrides;
	}

	public Integer getCalcOnElapsed() {
		return calcOnElapsed;
	}

	public void setCalcOnElapsed(Integer calcOnElapsed) {
		this.calcOnElapsed = calcOnElapsed;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public BigDecimal getFlat1() {
		return flat1;
	}

	public void setFlat1(BigDecimal flat1) {
		this.flat1 = flat1;
	}

	public BigDecimal getFlat2() {
		return flat2;
	}

	public void setFlat2(BigDecimal flat2) {
		this.flat2 = flat2;
	}

	public BigDecimal getFlat3() {
		return flat3;
	}

	public void setFlat3(BigDecimal flat3) {
		this.flat3 = flat3;
	}

	public BigDecimal getWeeklyflat1() {
		return weeklyflat1;
	}

	public void setWeeklyflat1(BigDecimal weeklyflat1) {
		this.weeklyflat1 = weeklyflat1;
	}

	public BigDecimal getWeeklyflat2() {
		return weeklyflat2;
	}

	public void setWeeklyflat2(BigDecimal weeklyflat2) {
		this.weeklyflat2 = weeklyflat2;
	}

	public BigDecimal getWeeklyflat3() {
		return weeklyflat3;
	}

	public void setWeeklyflat3(BigDecimal weeklyflat3) {
		this.weeklyflat3 = weeklyflat3;
	}

	public BigDecimal getWeeklyflat4() {
		return weeklyflat4;
	}

	public void setWeeklyflat4(BigDecimal weeklyflat4) {
		this.weeklyflat4 = weeklyflat4;
	}
	public Integer getIsInterval1() {
		return isInterval1;
	}

	public void setIsInterval1(Integer isInterval1) {
		this.isInterval1 = isInterval1;
	}

	public Integer getIsInterval2() {
		return isInterval2;
	}

	public void setIsInterval2(Integer isInterval2) {
		this.isInterval2 = isInterval2;
	}

	public Integer getIsInterval3() {
		return isInterval3;
	}

	public void setIsInterval3(Integer isInterval3) {
		this.isInterval3 = isInterval3;
	}

	public Integer getInterval1() {
		return interval1;
	}

	public void setInterval1(Integer interval1) {
		this.interval1 = interval1;
	}

	public Integer getInterval2() {
		return interval2;
	}

	public void setInterval2(Integer interval2) {
		this.interval2 = interval2;
	}

	public Integer getInterval3() {
		return interval3;
	}

	public void setInterval3(Integer interval3) {
		this.interval3 = interval3;
	}

	public BigDecimal getRestPeriod1() {
		return restPeriod1;
	}

	public void setRestPeriod1(BigDecimal restPeriod1) {
		this.restPeriod1 = restPeriod1;
	}

	public BigDecimal getRestPeriod2() {
		return restPeriod2;
	}

	public void setRestPeriod2(BigDecimal restPeriod2) {
		this.restPeriod2 = restPeriod2;
	}

	public BigDecimal getRestPeriod3() {
		return restPeriod3;
	}

	public void setRestPeriod3(BigDecimal restPeriod3) {
		this.restPeriod3 = restPeriod3;
	}

	public String getWeekly5Day1PenaltyDur() {
		return weekly5Day1PenaltyDur;
	}

	public void setWeekly5Day1PenaltyDur(String weekly5Day1PenaltyDur) {
		this.weekly5Day1PenaltyDur = weekly5Day1PenaltyDur;
	}

	public String getWeekly5Day2PenaltyDur() {
		return weekly5Day2PenaltyDur;
	}

	public void setWeekly5Day2PenaltyDur(String weekly5Day2PenaltyDur) {
		this.weekly5Day2PenaltyDur = weekly5Day2PenaltyDur;
	}

	public String getWeekly6DayPenaltyDur() {
		return weekly6DayPenaltyDur;
	}

	public void setWeekly6DayPenaltyDur(String weekly6DayPenaltyDur) {
		this.weekly6DayPenaltyDur = weekly6DayPenaltyDur;
	}

	public String getWeekly7DayPenaltyDur() {
		return weekly7DayPenaltyDur;
	}

	public void setWeekly7DayPenaltyDur(String weekly7DayPenaltyDur) {
		this.weekly7DayPenaltyDur = weekly7DayPenaltyDur;
	}

	public BigDecimal getWeekly5Day1RestPeriod() {
		return weekly5Day1RestPeriod;
	}

	public void setWeekly5Day1RestPeriod(BigDecimal weekly5Day1RestPeriod) {
		this.weekly5Day1RestPeriod = weekly5Day1RestPeriod;
	}

	public BigDecimal getWeekly5Day2RestPeriod() {
		return weekly5Day2RestPeriod;
	}

	public void setWeekly5Day2RestPeriod(BigDecimal weekly5Day2RestPeriod) {
		this.weekly5Day2RestPeriod = weekly5Day2RestPeriod;
	}

	public BigDecimal getWeekly6DayRestPeriod() {
		return weekly6DayRestPeriod;
	}

	public void setWeekly6DayRestPeriod(BigDecimal weekly6DayRestPeriod) {
		this.weekly6DayRestPeriod = weekly6DayRestPeriod;
	}

	public BigDecimal getWeekly7DayRestPeriod() {
		return weekly7DayRestPeriod;
	}

	public void setWeekly7DayRestPeriod(BigDecimal weekly7DayRestPeriod) {
		this.weekly7DayRestPeriod = weekly7DayRestPeriod;
	}

}
