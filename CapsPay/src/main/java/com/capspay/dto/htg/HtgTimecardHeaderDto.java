package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.common.MessageDto;

public class HtgTimecardHeaderDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long timecardHeaderId;

	private Integer contractUnionScheduleOccupationId;

	private BigDecimal negotiationRate = BigDecimal.ZERO;

	private String rateUnit;

	private BigDecimal guaranteeHours = BigDecimal.ZERO;

	private int guaranteeDays;

	private BigDecimal hourlyPayRate = BigDecimal.ZERO;

	private int payPremiumOtType; // Client set up

	private BigDecimal scaleRate = BigDecimal.ZERO; // not in use

	private String scaleRateUnit; // not in use

	private BigDecimal hourlyScaleRate = BigDecimal.ZERO; // not in use

	private BigDecimal scaleOtRate = BigDecimal.ZERO;

	private int isPayPremiumOt = 0;

	private BigDecimal minCallHours = BigDecimal.ZERO;

	private BigDecimal stateMinCallHours = BigDecimal.ZERO;

	private int projectEmployeeId;

	private BigDecimal hourlyOTRate = BigDecimal.ZERO;

	private BigDecimal payPremiumOTBasedOn = BigDecimal.ZERO;

	private BigDecimal payRate = BigDecimal.ZERO;

	private String timecardType;

	private int isSucces = 1;
	
	private BigDecimal prodFeeCap = BigDecimal.ZERO;
	
	private String prodFeeUnits;
	
	private Integer totalWeeklyMPs=0;

	List<HtgTimecardDayDto> timecardDayList = new ArrayList<HtgTimecardDayDto>();

	private List<MessageDto> messageList = new ArrayList<MessageDto>();
	private List<String> timecardDayIdsForSohRule = new ArrayList<String>();
	
	private Integer isClientUser = 0;
    private Integer totalWeeklyMPs=0;
	private Integer isWeekChanged=0;

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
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

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public int getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public int getPayPremiumOtType() {
		return payPremiumOtType;
	}

	public void setPayPremiumOtType(int payPremiumOtType) {
		this.payPremiumOtType = payPremiumOtType;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public String getScaleRateUnit() {
		return scaleRateUnit;
	}

	public void setScaleRateUnit(String scaleRateUnit) {
		this.scaleRateUnit = scaleRateUnit;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getScaleOtRate() {
		return scaleOtRate;
	}

	public void setScaleOtRate(BigDecimal scaleOtRate) {
		this.scaleOtRate = scaleOtRate;
	}

	public int getIsPayPremiumOt() {
		return isPayPremiumOt;
	}

	public void setIsPayPremiumOt(int isPayPremiumOt) {
		this.isPayPremiumOt = isPayPremiumOt;
	}

	public BigDecimal getMinCallHours() {
		return minCallHours;
	}

	public void setMinCallHours(BigDecimal minCallHours) {
		this.minCallHours = minCallHours;
	}

	public BigDecimal getStateMinCallHours() {
		return stateMinCallHours;
	}

	public void setStateMinCallHours(BigDecimal stateMinCallHours) {
		this.stateMinCallHours = stateMinCallHours;
	}

	public int getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(int projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getPayPremiumOTBasedOn() {
		return payPremiumOTBasedOn;
	}

	public void setPayPremiumOTBasedOn(BigDecimal payPremiumOTBasedOn) {
		this.payPremiumOTBasedOn = payPremiumOTBasedOn;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public String getTimecardType() {
		return timecardType;
	}

	public void setTimecardType(String timecardType) {
		this.timecardType = timecardType;
	}

	public int getIsSucces() {
		return isSucces;
	}

	public void setIsSucces(int isSucces) {
		this.isSucces = isSucces;
	}

	public List<HtgTimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<HtgTimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}

	public List<MessageDto> getMessageList() {
		return messageList;
	}

	public void setMessageList(List<MessageDto> messageList) {
		this.messageList = messageList;
	}

	public BigDecimal getProdFeeCap() {
		return prodFeeCap;
	}

	public void setProdFeeCap(BigDecimal prodFeeCap) {
		this.prodFeeCap = prodFeeCap;
	}

	public String getProdFeeUnits() {
		return prodFeeUnits;
	}

	public void setProdFeeUnits(String prodFeeUnits) {
		this.prodFeeUnits = prodFeeUnits;
	}

	public List<String> getTimecardDayIdsForSohRule() {
		return timecardDayIdsForSohRule;
	}

	public void setTimecardDayIdsForSohRule(List<String> timecardDayIdsForSohRule) {
		this.timecardDayIdsForSohRule = timecardDayIdsForSohRule;
	}

	public Integer getIsClientUser() {
		return isClientUser;
	}

	public void setIsClientUser(Integer isClientUser) {
		this.isClientUser = isClientUser;
	}

	public Integer getTotalWeeklyMPs() {
		return totalWeeklyMPs;
	}

	public void setTotalWeeklyMPs(Integer totalWeeklyMPs) {
		this.totalWeeklyMPs = totalWeeklyMPs;
	}

	public Integer getIsWeekChanged() {
		return isWeekChanged;
	}

	public void setIsWeekChanged(Integer isWeekChanged) {
		this.isWeekChanged = isWeekChanged;
	}
	

}
