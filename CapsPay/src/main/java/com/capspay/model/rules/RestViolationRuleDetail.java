package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "hg_rest_violation_rule_detail")
public class RestViolationRuleDetail implements Serializable {

	private static final long serialVersionUID = 6720872407557941109L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_rest_violation_rule_detail")
	private Long restViolationRuleDetailId;
	
	@Column(name = "idhg_rest_violation_rule")
	private Long restViolationRuleId;
	
	@Column(name = "band_1_daily")
	private BigDecimal band1Daily;
	
	@Column(name = "interval")
	private Integer interval;
	
	@Column(name = "band_2_daily")
	private BigDecimal band2Daily;
	
	@Column(name = "band_3_daily")
	private BigDecimal band3Daily;
	
	@Column(name = "rule_1_payment_daily")
	private String rule1PaymentDaily;
	
	@Column(name = "rule_1_duration_daily")
	private String rule1DurationDaily;
	
	@Column(name = "rule_2_payment_daily")
	private String rule2PaymentDaily;
	
	@Column(name = "rule_2_duration_daily")
	private String rule2DurationDaily;
	
	@Column(name = "rule_3_payment_daily")
	private String rule3PaymentDaily;
	
	@Column(name = "rule_3_duration_daily")
	private String rule3DurationDaily;
	
	@Column(name = "weekly_day1_start_time")
	private BigDecimal weeklyDay1StartTime;
	
	@Column(name = "weekly_5day_payment_band1")
	private String weekly5DayPaymentBand1;
	
	@Column(name = "weekly_5day_duration_band1")
	private String weekly5DayDurationBand1;
	
	@Column(name = "weekly_5day_weekend_len_band1")
	private BigDecimal weekly5DayWeekendLengthBand1;
	
	@Column(name = "weekly_5day_payment_band2")
	private String weekly5DayPaymentBand2;
	
	@Column(name = "weekly_5day_duration_band2")
	private String weekly5DayDurationBand2;
	
	@Column(name = "weekly_5day_weekend_len_band2")
	private BigDecimal weekly5DayWeekendLenthBand2;
	
	@Column(name = "weekly_6day_payment")
	private String weekly6DayPayment;
	
	@Column(name = "weekly_6day_duration")
	private String weekly6DayDuration;
	
	@Column(name = "weekly_6day_weekend_len")
	private BigDecimal weekly6dayWeekendLength;
	
	@Column(name = "weekly_7day_payment")
	private String weekly7DayPayment;
	
	@Column(name = "weekly_7day_duration")
	private String weekly7DayDuration;
	
	@Column(name = "weekly_7day_weekend_len")
	private BigDecimal weekly7DayWeekendLength;
	
	@Column(name = "rv_total_cap")
	private BigDecimal rvTotalCap;
	
	@Column(name = "rv_multiplier_cap")
	private Integer rvMultiplierCap;
	
	@Column(name = "AM_adjustment_hrs")
	private BigDecimal amAdjustmentHours;
	
	@Column(name = "PM_adjustment_hrs")
	private BigDecimal pmAdjustmentHours;
	
	@Column(name = "portal_to_portal")
	private Integer portalToPortal;
	
	@Column(name = "is_multi_band")
	private Integer isMultiBand;
	
	@Column(name = "incl_travel_AM")
	private Integer includeTravelAm;
	
	@Column(name = "incl_travel_PM")
	private Integer includeTravelPm;
	
	@Column(name = "incl_mkup_AM")
	private Integer includeMakeupAm;
	
	@Column(name = "incl_mkup_PM")
	private Integer includeMakeupPm;
	
	@Column(name = "allow_overrides")
	private Integer allowOverrides;
	
	@Column(name = "calc_on_elapsed")
	private Integer calc_on_elapsed;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "Deleted")
	private Integer deleted;

	public Long getRestViolationRuleDetailId() {
		return restViolationRuleDetailId;
	}

	public void setRestViolationRuleDetailId(Long restViolationRuleDetailId) {
		this.restViolationRuleDetailId = restViolationRuleDetailId;
	}

	public Long getRestViolationRuleId() {
		return restViolationRuleId;
	}

	public void setRestViolationRuleId(Long restViolationRuleId) {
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

	public BigDecimal getWeekly5DayWeekendLengthBand1() {
		return weekly5DayWeekendLengthBand1;
	}

	public void setWeekly5DayWeekendLengthBand1(
			BigDecimal weekly5DayWeekendLengthBand1) {
		this.weekly5DayWeekendLengthBand1 = weekly5DayWeekendLengthBand1;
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

	public BigDecimal getWeekly5DayWeekendLenthBand2() {
		return weekly5DayWeekendLenthBand2;
	}

	public void setWeekly5DayWeekendLenthBand2(
			BigDecimal weekly5DayWeekendLenthBand2) {
		this.weekly5DayWeekendLenthBand2 = weekly5DayWeekendLenthBand2;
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

	public BigDecimal getWeekly6dayWeekendLength() {
		return weekly6dayWeekendLength;
	}

	public void setWeekly6dayWeekendLength(BigDecimal weekly6dayWeekendLength) {
		this.weekly6dayWeekendLength = weekly6dayWeekendLength;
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

	public BigDecimal getWeekly7DayWeekendLength() {
		return weekly7DayWeekendLength;
	}

	public void setWeekly7DayWeekendLength(BigDecimal weekly7DayWeekendLength) {
		this.weekly7DayWeekendLength = weekly7DayWeekendLength;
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

	public Integer getCalc_on_elapsed() {
		return calc_on_elapsed;
	}

	public void setCalc_on_elapsed(Integer calc_on_elapsed) {
		this.calc_on_elapsed = calc_on_elapsed;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	
}
