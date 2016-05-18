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
	private int workWeek;
	private Long timecardHeaderId;
	private int workYear;
	private String workGeocode;
	private String state;
	private String payCode;
	private BigDecimal payRate;
	private int multiplier;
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
	private int isBasedOnHours;
	private int isExcludeOtPremium;
	private int isExcludeCorpGroup;
	private int isExcludeCorp;
	private int isEmployeeWorkersCompensation;
	private BigDecimal rate;
	private BigDecimal limit;
	private BigDecimal sumCompableHours;
	private BigDecimal sumCompableAmount;
	private Integer wcCodeId;
	private Integer wcGroupId;
	private BigDecimal wcRate;
	private BigDecimal wcLimit;
	private Integer wcStateId;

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

	public int getWorkWeek() {
		return workWeek;
	}

	public void setWorkWeek(int workWeek) {
		this.workWeek = workWeek;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public int getWorkYear() {
		return workYear;
	}

	public void setWorkYear(int workYear) {
		this.workYear = workYear;
	}

	public String getWorkGeocode() {
		return workGeocode;
	}

	public void setWorkGeocode(String workGeocode) {
		this.workGeocode = workGeocode;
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

	public int getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(int multiplier) {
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

	public int getIsBasedOnHours() {
		return isBasedOnHours;
	}

	public void setIsBasedOnHours(int isBasedOnHours) {
		this.isBasedOnHours = isBasedOnHours;
	}

	public int getIsExcludeOtPremium() {
		return isExcludeOtPremium;
	}

	public void setIsExcludeOtPremium(int isExcludeOtPremium) {
		this.isExcludeOtPremium = isExcludeOtPremium;
	}

	public int getIsExcludeCorpGroup() {
		return isExcludeCorpGroup;
	}

	public void setIsExcludeCorpGroup(int isExcludeCorpGroup) {
		this.isExcludeCorpGroup = isExcludeCorpGroup;
	}

	public int getIsExcludeCorp() {
		return isExcludeCorp;
	}

	public void setIsExcludeCorp(int isExcludeCorp) {
		this.isExcludeCorp = isExcludeCorp;
	}

	public int getIsEmployeeWorkersCompensation() {
		return isEmployeeWorkersCompensation;
	}

	public void setIsEmployeeWorkersCompensation(int isEmployeeWorkersCompensation) {
		this.isEmployeeWorkersCompensation = isEmployeeWorkersCompensation;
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

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public BigDecimal getWcRate() {
		return wcRate;
	}

	public void setWcRate(BigDecimal wcRate) {
		this.wcRate = wcRate;
	}

	public BigDecimal getWcLimit() {
		return wcLimit;
	}

	public void setWcLimit(BigDecimal wcLimit) {
		this.wcLimit = wcLimit;
	}

	public Integer getWcStateId() {
		return wcStateId;
	}

	public void setWcStateId(Integer wcStateId) {
		this.wcStateId = wcStateId;
	}

}
