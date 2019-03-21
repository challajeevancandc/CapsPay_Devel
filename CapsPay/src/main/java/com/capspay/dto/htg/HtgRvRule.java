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

}
