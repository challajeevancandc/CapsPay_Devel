package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorEmployeeDeductionDto implements Serializable {

	private static final long serialVersionUID = -1706307171623140520L;

	private Integer eorEmployeeDeductionId;
	private Integer eorEmployeeId;
	private Integer deductionTypeId;
	private Integer contractUnionId;
	private Integer unionLocalId;
	private String description;
	private Integer isBillableDeduction;
	private Integer clientId;
	private Long invoiceGroupId;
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
	private String calculateBy;
	private String calculateOn;
	private BigDecimal calculateRate;
	private String payCycle;
	private BigDecimal capLifetimeAmount = BigDecimal.ZERO;
	private BigDecimal capYtdAmount = BigDecimal.ZERO;
	private BigDecimal capWorkPeriodAmount = BigDecimal.ZERO;
	private BigDecimal capMonthAmount = BigDecimal.ZERO;
	private BigDecimal capCheckAmount = BigDecimal.ZERO;
	private Integer vendorId;
	private String bankAccount;
	private String bankRoute;
	private BigDecimal netCheckMinimum;
	private String inActiveReason;
	private Integer priority;
	private String effectiveDate;
	private BigDecimal capYtdCatchupAmount = BigDecimal.ZERO;
	private Integer isZeroNet;
	private BigDecimal employeeMatchPercent;
	private BigDecimal employeeMatchAmount;
	private Integer isActive;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	
	private Integer isRestrictToClientParent;
	private Integer isRestrictToClient;
	private String clientName;
	private String unionId;
	private String deductionType;
	private String deductionDescription;
	private String userId;
	private String vendorNumber;
	private String vendorName;
	private String address1;
	private String city;
	private String state;
	private String zip;
	private String country;
	private int isFMSRequest = 0;
	private Long lastPayrollInputId;
	private String wireTemplateId;
	private Integer isAllow401KCatchUp;
	private Integer isHighlyCompensated;
	private Integer symmetryTaxId;

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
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

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public String getCalculateOn() {
		return calculateOn;
	}

	public void setCalculateOn(String calculateOn) {
		this.calculateOn = calculateOn;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public BigDecimal getCapLifetimeAmount() {
		return capLifetimeAmount;
	}

	public void setCapLifetimeAmount(BigDecimal capLifetimeAmount) {
		this.capLifetimeAmount = capLifetimeAmount;
	}

	public BigDecimal getCapYtdAmount() {
		return capYtdAmount;
	}

	public void setCapYtdAmount(BigDecimal capYtdAmount) {
		this.capYtdAmount = capYtdAmount;
	}

	public BigDecimal getCapWorkPeriodAmount() {
		return capWorkPeriodAmount;
	}

	public void setCapWorkPeriodAmount(BigDecimal capWorkPeriodAmount) {
		this.capWorkPeriodAmount = capWorkPeriodAmount;
	}

	public BigDecimal getCapMonthAmount() {
		return capMonthAmount;
	}

	public void setCapMonthAmount(BigDecimal capMonthAmount) {
		this.capMonthAmount = capMonthAmount;
	}

	public BigDecimal getCapCheckAmount() {
		return capCheckAmount;
	}

	public void setCapCheckAmount(BigDecimal capCheckAmount) {
		this.capCheckAmount = capCheckAmount;
	}

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
	}

	public String getBankAccount() {
		return bankAccount;
	}

	public void setBankAccount(String bankAccount) {
		this.bankAccount = bankAccount;
	}

	public String getBankRoute() {
		return bankRoute;
	}

	public void setBankRoute(String bankRoute) {
		this.bankRoute = bankRoute;
	}

	public BigDecimal getNetCheckMinimum() {
		return netCheckMinimum;
	}

	public void setNetCheckMinimum(BigDecimal netCheckMinimum) {
		this.netCheckMinimum = netCheckMinimum;
	}

	public String getInActiveReason() {
		return inActiveReason;
	}

	public void setInActiveReason(String inActiveReason) {
		this.inActiveReason = inActiveReason;
	}

	public Integer getPriority() {
		return priority;
	}

	public void setPriority(Integer priority) {
		this.priority = priority;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getCapYtdCatchupAmount() {
		return capYtdCatchupAmount;
	}

	public void setCapYtdCatchupAmount(BigDecimal capYtdCatchupAmount) {
		this.capYtdCatchupAmount = capYtdCatchupAmount;
	}

	public Integer getIsZeroNet() {
		return isZeroNet;
	}

	public void setIsZeroNet(Integer isZeroNet) {
		this.isZeroNet = isZeroNet;
	}

	public BigDecimal getEmployeeMatchPercent() {
		return employeeMatchPercent;
	}

	public void setEmployeeMatchPercent(BigDecimal employeeMatchPercent) {
		this.employeeMatchPercent = employeeMatchPercent;
	}

	public BigDecimal getEmployeeMatchAmount() {
		return employeeMatchAmount;
	}

	public void setEmployeeMatchAmount(BigDecimal employeeMatchAmount) {
		this.employeeMatchAmount = employeeMatchAmount;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getDeductionDescription() {
		return deductionDescription;
	}

	public void setDeductionDescription(String deductionDescription) {
		this.deductionDescription = deductionDescription;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getVendorNumber() {
		return vendorNumber;
	}

	public void setVendorNumber(String vendorNumber) {
		this.vendorNumber = vendorNumber;
	}

	public String getVendorName() {
		return vendorName;
	}

	public void setVendorName(String vendorName) {
		this.vendorName = vendorName;
	}

	public String getAddress1() {
		return address1;
	}

	public void setAddress1(String address1) {
		this.address1 = address1;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public Integer getIsRestrictToClient() {
		return isRestrictToClient;
	}

	public void setIsRestrictToClient(Integer isRestrictToClient) {
		this.isRestrictToClient = isRestrictToClient;
	}

	public Integer getIsRestrictToClientParent() {
		return isRestrictToClientParent;
	}

	public void setIsRestrictToClientParent(Integer isRestrictToClientParent) {
		this.isRestrictToClientParent = isRestrictToClientParent;
	}
	public int getIsFMSRequest() {
		return isFMSRequest;
	}

	public void setIsFMSRequest(int isFMSRequest) {
		this.isFMSRequest = isFMSRequest;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
	public String getWireTemplateId() {return wireTemplateId;}

	public void setWireTemplateId(String wireTemplateId) {this.wireTemplateId = wireTemplateId;}

	public Integer getIsAllow401KCatchUp() {
		return isAllow401KCatchUp;
	}

	public void setIsAllow401KCatchUp(Integer isAllow401KCatchUp) {
		this.isAllow401KCatchUp = isAllow401KCatchUp;
	}

	public Integer getIsHighlyCompensated() {
		return isHighlyCompensated;
	}

	public void setIsHighlyCompensated(Integer isHighlyCompensated) {
		this.isHighlyCompensated = isHighlyCompensated;
	}

	public Integer getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Integer symmetryTaxId) {
		this.symmetryTaxId = symmetryTaxId;
	}

}