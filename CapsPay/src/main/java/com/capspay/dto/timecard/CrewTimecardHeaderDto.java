package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class CrewTimecardHeaderDto implements Serializable {

	private static final long serialVersionUID = 7059048172801624909L;

	private Long timecardHeaderId;
	
	private String startOfWeek;

	private String workLocation;

	private String unionLocal;

	private String jobTitle;

	private String taxFrequency;

	private String cpjn;

	private BigDecimal negotiationRate;

	private String rateUnit;

	private BigDecimal guaranteeHours;
	
	private Integer guaranteeDays;

	private Integer isPayPremiumOt;
	
	private List<TimecardDayDto> timecardDayList;

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getWorkLocation() {
		return workLocation;
	}

	public void setWorkLocation(String workLocation) {
		this.workLocation = workLocation;
	}

	public String getUnionLocal() {
		return unionLocal;
	}

	public void setUnionLocal(String unionLocal) {
		this.unionLocal = unionLocal;
	}

	public String getJobTitle() {
		return jobTitle;
	}

	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}

	public String getTaxFrequency() {
		return taxFrequency;
	}

	public void setTaxFrequency(String taxFrequency) {
		this.taxFrequency = taxFrequency;
	}

	public String getCpjn() {
		return cpjn;
	}

	public void setCpjn(String cpjn) {
		this.cpjn = cpjn;
	}

	public BigDecimal getNegotiationRate() {
		return negotiationRate;
	}

	public void setNegotiationRate(BigDecimal negotiationRate) {
		this.negotiationRate = negotiationRate;
	}

	public String getRateUnit() {
		return rateUnit;
	}

	public void setRateUnit(String rateUnit) {
		this.rateUnit = rateUnit;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteedHours) {
		this.guaranteeHours = guaranteedHours;
	}

	public Integer getIsPayPremiumOt() {
		return isPayPremiumOt;
	}

	public void setIsPayPremiumOt(Integer isPayPremiumOt) {
		this.isPayPremiumOt = isPayPremiumOt;
	}

	public List<TimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<TimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

}
