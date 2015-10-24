package com.capspay.dto.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class NonSymmetryTaxDto implements Serializable {

	private static final long serialVersionUID = 8244538907723014989L;
	
	private Long nonSymmetryTaxId;
	private Long taxTypeId;
	private Long taxTypeToReplaceId;
	private Long eorId;
	private Long clientId;
	private int isAllEmployeeTypesExceptCorp = 0;
	private Long employeTypeId;
	private Date effectiveDate;
	private String calculatedOn;
	private String calculatedBy;
	private int isFlat = 0;
	private int isEorTax = 0;
	private int isBillingTax = 0;
	private int isExcludeClient = 0;
	private BigDecimal taxRate;
	private BigDecimal wageMinimumDay;
	private BigDecimal wageMinimumWeek;
	private BigDecimal wageMinimumByWeekly;
	private BigDecimal wageMinimumSemiMonthly;
	private BigDecimal wageMinimumMonthly;
	private BigDecimal wageMinimumQuarterly;
	private BigDecimal wageMinimumSemiAnnual;
	private BigDecimal wageMinimumAnnual;
	
	private BigDecimal wageBaseDay;
	private BigDecimal wageBaseWeek;
	private BigDecimal wageBaseByWeekly;
	private BigDecimal wageBaseSemiMonthly;
	private BigDecimal wageBaseMonthly;
	private BigDecimal wageBaseQuarterly;
	private BigDecimal wageBaseSemiAnnual;
	private BigDecimal wageBaseAnnual;
	
	private int isBasedOnLocation = 0;
	private int isCreditFWT = 0;
	private int isReplaceOtherLocalTax = 0;
	private String country = "US";//Default
	private String state = "";
	private String workersCompTypeCode;
	private String excludeWorkerscompTypeCode;
	private int isActive = 1;//Default
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime = new Date(); 
	private Integer updateUser = 0;
	
	private String description;
	private String taxType;
	private String taxTypeToReplace;
	private String corpCode;
	private String clientName;
	private String employeeType;
	private String updateUserId;

	private List<Long> selectedClientId;
	
	public Long getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}
	public void setNonSymmetryTaxId(Long nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}
	public Long getTaxTypeId() {
		return taxTypeId;
	}
	public void setTaxTypeId(Long taxTypeId) {
		this.taxTypeId = taxTypeId;
	}
	public Long getTaxTypeToReplaceId() {
		return taxTypeToReplaceId;
	}
	public void setTaxTypeToReplaceId(Long taxTypeToReplaceId) {
		this.taxTypeToReplaceId = taxTypeToReplaceId;
	}
	public Long getEorId() {
		return eorId;
	}
	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}
	public Long getClientId() {
		return clientId;
	}
	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}
	public int getIsAllEmployeeTypesExceptCorp() {
		return isAllEmployeeTypesExceptCorp;
	}
	public void setIsAllEmployeeTypesExceptCorp(int isAllEmployeeTypesExceptCorp) {
		this.isAllEmployeeTypesExceptCorp = isAllEmployeeTypesExceptCorp;
	}
	public Long getEmployeTypeId() {
		return employeTypeId;
	}
	public void setEmployeTypeId(Long employeTypeId) {
		this.employeTypeId = employeTypeId;
	}
	public Date getEffectiveDate() {
		return effectiveDate;
	}
	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}
	public String getCalculatedOn() {
		return calculatedOn;
	}
	public void setCalculatedOn(String calculatedOn) {
		this.calculatedOn = calculatedOn;
	}
	public String getCalculatedBy() {
		return calculatedBy;
	}
	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}
	public int getIsFlat() {
		return isFlat;
	}
	public void setIsFlat(int isFlat) {
		this.isFlat = isFlat;
	}
	public int getIsEorTax() {
		return isEorTax;
	}
	public void setIsEorTax(int isEorTax) {
		this.isEorTax = isEorTax;
	}
	public int getIsBillingTax() {
		return isBillingTax;
	}
	public void setIsBillingTax(int isBillingTax) {
		this.isBillingTax = isBillingTax;
	}
	public int getIsExcludeClient() {
		return isExcludeClient;
	}
	public void setIsExcludeClient(int isExcludeClient) {
		this.isExcludeClient = isExcludeClient;
	}
	public BigDecimal getTaxRate() {
		return taxRate;
	}
	public void setTaxRate(BigDecimal taxRate) {
		this.taxRate = taxRate;
	}
	public BigDecimal getWageMinimumDay() {
		return wageMinimumDay;
	}
	public void setWageMinimumDay(BigDecimal wageMinimumDay) {
		this.wageMinimumDay = wageMinimumDay;
	}
	public BigDecimal getWageMinimumWeek() {
		return wageMinimumWeek;
	}
	public void setWageMinimumWeek(BigDecimal wageMinimumWeek) {
		this.wageMinimumWeek = wageMinimumWeek;
	}
	public BigDecimal getWageMinimumByWeekly() {
		return wageMinimumByWeekly;
	}
	public void setWageMinimumByWeekly(BigDecimal wageMinimumByWeekly) {
		this.wageMinimumByWeekly = wageMinimumByWeekly;
	}
	public BigDecimal getWageMinimumSemiMonthly() {
		return wageMinimumSemiMonthly;
	}
	public void setWageMinimumSemiMonthly(BigDecimal wageMinimumSemiMonthly) {
		this.wageMinimumSemiMonthly = wageMinimumSemiMonthly;
	}
	public BigDecimal getWageMinimumMonthly() {
		return wageMinimumMonthly;
	}
	public void setWageMinimumMonthly(BigDecimal wageMinimumMonthly) {
		this.wageMinimumMonthly = wageMinimumMonthly;
	}
	public BigDecimal getWageMinimumQuarterly() {
		return wageMinimumQuarterly;
	}
	public void setWageMinimumQuarterly(BigDecimal wageMinimumQuarterly) {
		this.wageMinimumQuarterly = wageMinimumQuarterly;
	}
	public BigDecimal getWageMinimumSemiAnnual() {
		return wageMinimumSemiAnnual;
	}
	public void setWageMinimumSemiAnnual(BigDecimal wageMinimumSemiAnnual) {
		this.wageMinimumSemiAnnual = wageMinimumSemiAnnual;
	}
	public BigDecimal getWageMinimumAnnual() {
		return wageMinimumAnnual;
	}
	public void setWageMinimumAnnual(BigDecimal wageMinimumAnnual) {
		this.wageMinimumAnnual = wageMinimumAnnual;
	}
	public BigDecimal getWageBaseDay() {
		return wageBaseDay;
	}
	public void setWageBaseDay(BigDecimal wageBaseDay) {
		this.wageBaseDay = wageBaseDay;
	}
	public BigDecimal getWageBaseWeek() {
		return wageBaseWeek;
	}
	public void setWageBaseWeek(BigDecimal wageBaseWeek) {
		this.wageBaseWeek = wageBaseWeek;
	}
	public BigDecimal getWageBaseByWeekly() {
		return wageBaseByWeekly;
	}
	public void setWageBaseByWeekly(BigDecimal wageBaseByWeekly) {
		this.wageBaseByWeekly = wageBaseByWeekly;
	}
	public BigDecimal getWageBaseSemiMonthly() {
		return wageBaseSemiMonthly;
	}
	public void setWageBaseSemiMonthly(BigDecimal wageBaseSemiMonthly) {
		this.wageBaseSemiMonthly = wageBaseSemiMonthly;
	}
	public BigDecimal getWageBaseMonthly() {
		return wageBaseMonthly;
	}
	public void setWageBaseMonthly(BigDecimal wageBaseMonthly) {
		this.wageBaseMonthly = wageBaseMonthly;
	}
	public BigDecimal getWageBaseQuarterly() {
		return wageBaseQuarterly;
	}
	public void setWageBaseQuarterly(BigDecimal wageBaseQuarterly) {
		this.wageBaseQuarterly = wageBaseQuarterly;
	}
	public BigDecimal getWageBaseSemiAnnual() {
		return wageBaseSemiAnnual;
	}
	public void setWageBaseSemiAnnual(BigDecimal wageBaseSemiAnnual) {
		this.wageBaseSemiAnnual = wageBaseSemiAnnual;
	}
	public BigDecimal getWageBaseAnnual() {
		return wageBaseAnnual;
	}
	public void setWageBaseAnnual(BigDecimal wageBaseAnnual) {
		this.wageBaseAnnual = wageBaseAnnual;
	}
	public int getIsBasedOnLocation() {
		return isBasedOnLocation;
	}
	public void setIsBasedOnLocation(int isBasedOnLocation) {
		this.isBasedOnLocation = isBasedOnLocation;
	}
	public int getIsCreditFWT() {
		return isCreditFWT;
	}
	public void setIsCreditFWT(int isCreditFWT) {
		this.isCreditFWT = isCreditFWT;
	}
	public int getIsReplaceOtherLocalTax() {
		return isReplaceOtherLocalTax;
	}
	public void setIsReplaceOtherLocalTax(int isReplaceOtherLocalTax) {
		this.isReplaceOtherLocalTax = isReplaceOtherLocalTax;
	}
	public String getCountry() {
		return country;
	}
	public void setCountry(String country) {
		this.country = country;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getWorkersCompTypeCode() {
		return workersCompTypeCode;
	}
	public void setWorkersCompTypeCode(String workersCompTypeCode) {
		this.workersCompTypeCode = workersCompTypeCode;
	}
	public String getExcludeWorkerscompTypeCode() {
		return excludeWorkerscompTypeCode;
	}
	public void setExcludeWorkerscompTypeCode(String excludeWorkerscompTypeCode) {
		this.excludeWorkerscompTypeCode = excludeWorkerscompTypeCode;
	}
	public int getIsActive() {
		return isActive;
	}
	public void setIsActive(int isActive) {
		this.isActive = isActive;
	}
	public int getDeleted() {
		return deleted;
	}
	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}
	public int getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}
	public Date getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getTaxType() {
		return taxType;
	}
	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}
	public String getTaxTypeToReplace() {
		return taxTypeToReplace;
	}
	public void setTaxTypeToReplace(String taxTypeToReplace) {
		this.taxTypeToReplace = taxTypeToReplace;
	}
	public String getCorpCode() {
		return corpCode;
	}
	public void setCorpCode(String corpCode) {
		this.corpCode = corpCode;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public String getEmployeeType() {
		return employeeType;
	}
	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}
	public String getUpdateUserId() {
		return updateUserId;
	}
	public void setUpdateUserId(String updateUserId) {
		this.updateUserId = updateUserId;
	}
	public List<Long> getSelectedClientId() {
		return selectedClientId;
	}
	public void setSelectedClientId(List<Long> selectedClientId) {
		this.selectedClientId = selectedClientId;
	}

}
