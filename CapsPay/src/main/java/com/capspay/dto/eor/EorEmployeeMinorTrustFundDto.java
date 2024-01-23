package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorEmployeeMinorTrustFundDto implements Serializable {

	private static final long serialVersionUID = 4427819757793534661L;

	private Integer eorEmployeeMinorTrustFundId;
	private Integer eorEmployeeId;
	private Integer vendorId;
	private Integer vendor2Id;
	private String state;
	private String effectiveDate;
	private String expiryDate;
	private String accountNumber;
	private BigDecimal withholdPercent;
	private BigDecimal minimumContract;
	private Integer isActive;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;

	// for read operation

	private String vendorNumber;
	private String vendorName;
	private String vendorAddress;
	private String vendorCity;
	private String vendorState;
	private String vendorZip;
	private String vendorCountry;
	private String vendor2Number;
	private String vendor2Name;
	private String vendor2Address;
	private String vendor2City;
	private String vendor2State;
	private String vendor2Zip;
	private String vendor2Country;
	private String outStandingCredit;
	private String userId;
	
	private String bankName;
	private String bankRoute;
	private String bankAccount;
	private String bankAddress;
	private String bankCity;
	private String bankState;
	private String zip;
	private String preferredPaymentMethod;
	private int isFMSRequest = 0;
	private Long lastPayrollInputId;
	
	public Integer getEorEmployeeMinorTrustFundId() {
		return eorEmployeeMinorTrustFundId;
	}

	public void setEorEmployeeMinorTrustFundId(
			Integer eorEmployeeMinorTrustFundId) {
		this.eorEmployeeMinorTrustFundId = eorEmployeeMinorTrustFundId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
	}

	public Integer getVendor2Id() {
		return vendor2Id;
	}

	public void setVendor2Id(Integer vendor2Id) {
		this.vendor2Id = vendor2Id;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getExpiryDate() {
		return expiryDate;
	}

	public void setExpiryDate(String expiryDate) {
		this.expiryDate = expiryDate;
	}

	public String getAccountNumber() {
		return accountNumber;
	}

	public void setAccountNumber(String accountNumber) {
		this.accountNumber = accountNumber;
	}

	public BigDecimal getWithholdPercent() {
		return withholdPercent;
	}

	public void setWithholdPercent(BigDecimal withholdPercent) {
		this.withholdPercent = withholdPercent;
	}

	public BigDecimal getMinimumContract() {
		return minimumContract;
	}

	public void setMinimumContract(BigDecimal minimumContract) {
		this.minimumContract = minimumContract;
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

	public String getVendorAddress() {
		return vendorAddress;
	}

	public void setVendorAddress(String vendorAddress) {
		this.vendorAddress = vendorAddress;
	}

	public String getVendorCity() {
		return vendorCity;
	}

	public void setVendorCity(String vendorCity) {
		this.vendorCity = vendorCity;
	}

	public String getVendorState() {
		return vendorState;
	}

	public void setVendorState(String vendorState) {
		this.vendorState = vendorState;
	}

	public String getVendorZip() {
		return vendorZip;
	}

	public void setVendorZip(String vendorZip) {
		this.vendorZip = vendorZip;
	}

	public String getVendorCountry() {
		return vendorCountry;
	}

	public void setVendorCountry(String vendorCountry) {
		this.vendorCountry = vendorCountry;
	}

	public String getVendor2Number() {
		return vendor2Number;
	}

	public void setVendor2Number(String vendor2Number) {
		this.vendor2Number = vendor2Number;
	}

	public String getVendor2Name() {
		return vendor2Name;
	}

	public void setVendor2Name(String vendor2Name) {
		this.vendor2Name = vendor2Name;
	}

	public String getVendor2Address() {
		return vendor2Address;
	}

	public void setVendor2Address(String vendor2Address) {
		this.vendor2Address = vendor2Address;
	}

	public String getVendor2City() {
		return vendor2City;
	}

	public void setVendor2City(String vendor2City) {
		this.vendor2City = vendor2City;
	}

	public String getVendor2State() {
		return vendor2State;
	}

	public void setVendor2State(String vendor2State) {
		this.vendor2State = vendor2State;
	}

	public String getVendor2Zip() {
		return vendor2Zip;
	}

	public void setVendor2Zip(String vendor2Zip) {
		this.vendor2Zip = vendor2Zip;
	}

	public String getVendor2Country() {
		return vendor2Country;
	}

	public void setVendor2Country(String vendor2Country) {
		this.vendor2Country = vendor2Country;
	}

	public String getOutStandingCredit() {
		return outStandingCredit;
	}

	public void setOutStandingCredit(String outStandingCredit) {
		this.outStandingCredit = outStandingCredit;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public String getBankRoute() {
		return bankRoute;
	}

	public void setBankRoute(String bankRoute) {
		this.bankRoute = bankRoute;
	}

	public String getBankAccount() {
		return bankAccount;
	}

	public void setBankAccount(String bankAccount) {
		this.bankAccount = bankAccount;
	}

	public String getBankAddress() {
		return bankAddress;
	}

	public void setBankAddress(String bankAddress) {
		this.bankAddress = bankAddress;
	}

	public String getBankCity() {
		return bankCity;
	}

	public void setBankCity(String bankCity) {
		this.bankCity = bankCity;
	}

	public String getBankState() {
		return bankState;
	}

	public void setBankState(String bankState) {
		this.bankState = bankState;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getPreferredPaymentMethod() {
		return preferredPaymentMethod;
	}

	public void setPreferredPaymentMethod(String preferredPaymentMethod) {
		this.preferredPaymentMethod = preferredPaymentMethod;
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
	

}
