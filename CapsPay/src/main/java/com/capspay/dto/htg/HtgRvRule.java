package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgRvRule implements Serializable {

	private static final long serialVersionUID = 6615833857649445936L;

	private Integer rvRuleId;

	// Rule Data
	private String ruleName;

	private int interval;

	private BigDecimal dailyBand1 = BigDecimal.ZERO;

	private BigDecimal dailyBand2 = BigDecimal.ZERO;

	private BigDecimal dailyBand3 = BigDecimal.ZERO;

	private String paymentDaily1;
	private String durationDaily1;
	

	private String paymentDaily2;
	private String durationDaily2;

	private String paymentDaily3;
	private String durationDaily3;

	private BigDecimal rvTotalCap;

	private BigDecimal rvMultipleCap = BigDecimal.ZERO;

	private BigDecimal amAdjustmentHours = BigDecimal.ZERO;

	private BigDecimal pmAdjustmentHours = BigDecimal.ZERO;

	private int isPortalToPortal;

	// Commercial multi band
	private int isMultiBand;

	private int isIncludeTravelAm;

	private int isIncludeTravelPm;

	private int isIncludeMakeupAm;

	private int isIncludeMakeupPm;

	private int isAllowOverrides;

	private int isCalcOnElapsed;

	private BigDecimal flat1;
	
	private BigDecimal flat2;
	
	private BigDecimal flat3;
	

	private String weekly5Day1PenaltyDur;
	private String weekly5DayBand1Duration;
	private String weekly5DayBand1Payment;
	private BigDecimal weekly5DayBand1Length;
	private BigDecimal weeklyflat1;


	private String weekly5Day2PenaltyDur;
	private String weekly5DayBand2Duration;
	private String weekly5DayBand2Payment;
	private BigDecimal weekly5DayBand2Length;
	private BigDecimal weeklyflat2;
	

	private String weekly6DayPenaltyDur;
	private String weekly6DayBandDuration;
	private String weekly6DayBandPayment;
	private BigDecimal weekly6DayBandLength;
	private BigDecimal weeklyflat3;
	

	private String weekly7DayPenaltyDur;
	private String weekly7DayBandDuration;
	private String weekly7DayBandPayment;
	private BigDecimal weekly7DayBandLength;
	private BigDecimal weeklyflat4;
	
	private Integer isInterval1;
	private Integer isInterval2;
	private Integer isInterval3;
	private Integer interval1;
	private Integer interval2;
	private Integer interval3;
	private BigDecimal restPeriod1;
	private BigDecimal restPeriod2;
	private BigDecimal restPeriod3;
	
	
	public Integer getRvRuleId() {
		return rvRuleId;
	}
	public void setRvRuleId(Integer rvRuleId) {
		this.rvRuleId = rvRuleId;
	}
	public String getRuleName() {
		return ruleName;
	}
	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}
	public int getInterval() {
		return interval;
	}
	public void setInterval(int interval) {
		this.interval = interval;
	}
	public BigDecimal getDailyBand1() {
		return dailyBand1;
	}
	public void setDailyBand1(BigDecimal dailyBand1) {
		this.dailyBand1 = dailyBand1;
	}
	public BigDecimal getDailyBand2() {
		return dailyBand2;
	}
	public void setDailyBand2(BigDecimal dailyBand2) {
		this.dailyBand2 = dailyBand2;
	}
	public BigDecimal getDailyBand3() {
		return dailyBand3;
	}
	public void setDailyBand3(BigDecimal dailyBand3) {
		this.dailyBand3 = dailyBand3;
	}
	public String getPaymentDaily1() {
		return paymentDaily1;
	}
	public void setPaymentDaily1(String paymentDaily1) {
		this.paymentDaily1 = paymentDaily1;
	}
	public String getDurationDaily1() {
		return durationDaily1;
	}
	public void setDurationDaily1(String durationDaily1) {
		this.durationDaily1 = durationDaily1;
	}
	public String getPaymentDaily2() {
		return paymentDaily2;
	}
	public void setPaymentDaily2(String paymentDaily2) {
		this.paymentDaily2 = paymentDaily2;
	}
	public String getDurationDaily2() {
		return durationDaily2;
	}
	public void setDurationDaily2(String durationDaily2) {
		this.durationDaily2 = durationDaily2;
	}
	public String getPaymentDaily3() {
		return paymentDaily3;
	}
	public void setPaymentDaily3(String paymentDaily3) {
		this.paymentDaily3 = paymentDaily3;
	}
	public String getDurationDaily3() {
		return durationDaily3;
	}
	public void setDurationDaily3(String durationDaily3) {
		this.durationDaily3 = durationDaily3;
	}
	public BigDecimal getRvTotalCap() {
		return rvTotalCap;
	}
	public void setRvTotalCap(BigDecimal rvTotalCap) {
		this.rvTotalCap = rvTotalCap;
	}
	public BigDecimal getRvMultipleCap() {
		return rvMultipleCap;
	}
	public void setRvMultipleCap(BigDecimal rvMultipleCap) {
		this.rvMultipleCap = rvMultipleCap;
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
	public int getIsPortalToPortal() {
		return isPortalToPortal;
	}
	public void setIsPortalToPortal(int isPortalToPortal) {
		this.isPortalToPortal = isPortalToPortal;
	}
	public int getIsMultiBand() {
		return isMultiBand;
	}
	public void setIsMultiBand(int isMultiBand) {
		this.isMultiBand = isMultiBand;
	}
	public int getIsIncludeTravelAm() {
		return isIncludeTravelAm;
	}
	public void setIsIncludeTravelAm(int isIncludeTravelAm) {
		this.isIncludeTravelAm = isIncludeTravelAm;
	}
	public int getIsIncludeTravelPm() {
		return isIncludeTravelPm;
	}
	public void setIsIncludeTravelPm(int isIncludeTravelPm) {
		this.isIncludeTravelPm = isIncludeTravelPm;
	}
	public int getIsIncludeMakeupAm() {
		return isIncludeMakeupAm;
	}
	public void setIsIncludeMakeupAm(int isIncludeMakeupAm) {
		this.isIncludeMakeupAm = isIncludeMakeupAm;
	}
	public int getIsIncludeMakeupPm() {
		return isIncludeMakeupPm;
	}
	public void setIsIncludeMakeupPm(int isIncludeMakeupPm) {
		this.isIncludeMakeupPm = isIncludeMakeupPm;
	}
	public int getIsAllowOverrides() {
		return isAllowOverrides;
	}
	public void setIsAllowOverrides(int isAllowOverrides) {
		this.isAllowOverrides = isAllowOverrides;
	}
	public int getIsCalcOnElapsed() {
		return isCalcOnElapsed;
	}
	public void setIsCalcOnElapsed(int isCalcOnElapsed) {
		this.isCalcOnElapsed = isCalcOnElapsed;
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
	public String getWeekly5DayBand1Duration() {
		return weekly5DayBand1Duration;
	}
	public void setWeekly5DayBand1Duration(String weekly5DayBand1Duration) {
		this.weekly5DayBand1Duration = weekly5DayBand1Duration;
	}
	public String getWeekly5DayBand1Payment() {
		return weekly5DayBand1Payment;
	}
	public void setWeekly5DayBand1Payment(String weekly5DayBand1Payment) {
		this.weekly5DayBand1Payment = weekly5DayBand1Payment;
	}
	public BigDecimal getWeekly5DayBand1Length() {
		return weekly5DayBand1Length;
	}
	public void setWeekly5DayBand1Length(BigDecimal weekly5DayBand1Length) {
		this.weekly5DayBand1Length = weekly5DayBand1Length;
	}
	public BigDecimal getWeeklyflat1() {
		return weeklyflat1;
	}
	public void setWeeklyflat1(BigDecimal weeklyflat1) {
		this.weeklyflat1 = weeklyflat1;
	}
	public String getWeekly5DayBand2Duration() {
		return weekly5DayBand2Duration;
	}
	public void setWeekly5DayBand2Duration(String weekly5DayBand2Duration) {
		this.weekly5DayBand2Duration = weekly5DayBand2Duration;
	}
	public String getWeekly5DayBand2Payment() {
		return weekly5DayBand2Payment;
	}
	public void setWeekly5DayBand2Payment(String weekly5DayBand2Payment) {
		this.weekly5DayBand2Payment = weekly5DayBand2Payment;
	}
	public BigDecimal getWeekly5DayBand2Length() {
		return weekly5DayBand2Length;
	}
	public void setWeekly5DayBand2Length(BigDecimal weekly5DayBand2Length) {
		this.weekly5DayBand2Length = weekly5DayBand2Length;
	}
	public BigDecimal getWeeklyflat2() {
		return weeklyflat2;
	}
	public void setWeeklyflat2(BigDecimal weeklyflat2) {
		this.weeklyflat2 = weeklyflat2;
	}
	public String getWeekly6DayBandDuration() {
		return weekly6DayBandDuration;
	}
	public void setWeekly6DayBandDuration(String weekly6DayBandDuration) {
		this.weekly6DayBandDuration = weekly6DayBandDuration;
	}
	public String getWeekly6DayBandPayment() {
		return weekly6DayBandPayment;
	}
	public void setWeekly6DayBandPayment(String weekly6DayBandPayment) {
		this.weekly6DayBandPayment = weekly6DayBandPayment;
	}
	public BigDecimal getWeekly6DayBandLength() {
		return weekly6DayBandLength;
	}
	public void setWeekly6DayBandLength(BigDecimal weekly6DayBandLength) {
		this.weekly6DayBandLength = weekly6DayBandLength;
	}
	public BigDecimal getWeeklyflat3() {
		return weeklyflat3;
	}
	public void setWeeklyflat3(BigDecimal weeklyflat3) {
		this.weeklyflat3 = weeklyflat3;
	}
	public String getWeekly7DayBandDuration() {
		return weekly7DayBandDuration;
	}
	public void setWeekly7DayBandDuration(String weekly7DayBandDuration) {
		this.weekly7DayBandDuration = weekly7DayBandDuration;
	}
	public String getWeekly7DayBandPayment() {
		return weekly7DayBandPayment;
	}
	public void setWeekly7DayBandPayment(String weekly7DayBandPayment) {
		this.weekly7DayBandPayment = weekly7DayBandPayment;
	}
	public BigDecimal getWeekly7DayBandLength() {
		return weekly7DayBandLength;
	}
	public void setWeekly7DayBandLength(BigDecimal weekly7DayBandLength) {
		this.weekly7DayBandLength = weekly7DayBandLength;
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
	
}
