package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class CompableGrossDto implements Serializable {

	private static final long serialVersionUID = -5944007088839237732L;
	
	private Integer eorEmployeeId;
	private String employeeType;
	private String ssn;
	private Long paySheetId;
	private Integer invoiceSheetId;
	private Long batchId;
	private String startOfWeek;
	private String workStartDate;
	private Integer workWeek;
	private Long timecardHeaderId;
	private Integer workYear;
	private String workgeoCode;
	private String state;
	private String payCode;
	private BigDecimal payRate;
	private Integer multiplier;
	private Integer scheduleOccupationId;
	private Integer clientProductionJobNumberId;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	private Integer workersCompensationCodeId;
	private Integer isBasedOnHours;
    private Integer isExcludeOTPremium;
    private Integer isExcludeCorpGroup;
	private Integer isExcludeCorp;
	private Integer isEmployeeWorkersCompensation;
	private BigDecimal rate;
	private BigDecimal limit;
	private BigDecimal sumCompableHours;
	private BigDecimal sumCompableAmount;
	
	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public String getEmployeeType() {
		return employeeType;
	}
	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public Long getPaySheetId() {
		return paySheetId;
	}
	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}
	public Integer getInvoiceSheetId() {
		return invoiceSheetId;
	}
	public void setInvoiceSheetId(Integer invoiceSheetId) {
		this.invoiceSheetId = invoiceSheetId;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public String getStartOfWeek() {
		return startOfWeek;
	}
	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public Integer getWorkWeek() {
		return workWeek;
	}
	public void setWorkWeek(Integer workWeek) {
		this.workWeek = workWeek;
	}
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public Integer getWorkYear() {
		return workYear;
	}
	public void setWorkYear(Integer workYear) {
		this.workYear = workYear;
	}
	public String getWorkgeoCode() {
		return workgeoCode;
	}
	public void setWorkgeoCode(String workgeoCode) {
		this.workgeoCode = workgeoCode;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getPayCode() {
		return payCode;
	}
	public void setPayCode(String payCode) {
		this.payCode = payCode;
	}
	public BigDecimal getPayRate() {
		return payRate;
	}
	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}
	public Integer getMultiplier() {
		return multiplier;
	}
	public void setMultiplier(Integer multiplier) {
		this.multiplier = multiplier;
	}
	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}
	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}
	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}
	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}
	public String getTk1Value() {
		return tk1Value;
	}
	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}
	public String getTk2Value() {
		return tk2Value;
	}
	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}
	public String getTk3Value() {
		return tk3Value;
	}
	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}
	public String getTk4Value() {
		return tk4Value;
	}
	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}
	public String getTk5Value() {
		return tk5Value;
	}
	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}
	public String getTk6Value() {
		return tk6Value;
	}
	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}
	public String getTk7Value() {
		return tk7Value;
	}
	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}
	public String getTk8Value() {
		return tk8Value;
	}
	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}
	public String getTk9Value() {
		return tk9Value;
	}
	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}
	public String getTk10Value() {
		return tk10Value;
	}
	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}
	public Integer getWorkersCompensationCodeId() {
		return workersCompensationCodeId;
	}
	public void setWorkersCompensationCodeId(Integer workersCompensationCodeId) {
		this.workersCompensationCodeId = workersCompensationCodeId;
	}
	public Integer getIsBasedOnHours() {
		return isBasedOnHours;
	}
	public void setIsBasedOnHours(Integer isBasedOnHours) {
		this.isBasedOnHours = isBasedOnHours;
	}
	public Integer getIsExcludeCorp() {
		return isExcludeCorp;
	}
	public void setIsExcludeCorp(Integer isExcludeCorp) {
		this.isExcludeCorp = isExcludeCorp;
	}
	public BigDecimal getRate() {
		return rate;
	}
	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}
	public BigDecimal getLimit() {
		return limit;
	}
	public void setLimit(BigDecimal limit) {
		this.limit = limit;
	}
	public BigDecimal getSumCompableHours() {
		return sumCompableHours;
	}
	public void setSumCompableHours(BigDecimal sumCompableHours) {
		this.sumCompableHours = sumCompableHours;
	}
	public BigDecimal getSumCompableAmount() {
		return sumCompableAmount;
	}
	public void setSumCompableAmount(BigDecimal sumCompableAmount) {
		this.sumCompableAmount = sumCompableAmount;
	}
	public Integer getIsExcludeOTPremium() {
		return isExcludeOTPremium;
	}
	public void setIsExcludeOTPremium(Integer isExcludeOTPremium) {
		this.isExcludeOTPremium = isExcludeOTPremium;
	}
	public Integer getIsExcludeCorpGroup() {
		return isExcludeCorpGroup;
	}
	public void setIsExcludeCorpGroup(Integer isExcludeCorpGroup) {
		this.isExcludeCorpGroup = isExcludeCorpGroup;
	}
	public Integer getIsEmployeeWorkersCompensation() {
		return isEmployeeWorkersCompensation;
	}
	public void setIsEmployeeWorkersCompensation(Integer isEmployeeWorkersCompensation) {
		this.isEmployeeWorkersCompensation = isEmployeeWorkersCompensation;
	}
	
}
