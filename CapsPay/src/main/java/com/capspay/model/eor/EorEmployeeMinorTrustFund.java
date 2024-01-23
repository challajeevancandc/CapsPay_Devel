package com.capspay.model.eor;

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
@Table(name = "Eo_Eor_Employee_Minor_Trust_Fund")
public class EorEmployeeMinorTrustFund implements Serializable {

	private static final long serialVersionUID = -602372931018366355L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Minor_Trust_Fund_Id")
	private Integer eorEmployeeMinorTrustFundId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Pr_Vendor_Id")
	private Integer vendorId;
	
	@Column(name = "Pr_Vendor2_Id")
	private Integer vendor2Id;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Effective_Date", updatable = false)
	private String effectiveDate;
	
	@Column(name = "Expiry_Date")
	private String expiryDate;
	
	@Column(name = "Account_Number")
	private String accountNumber;
	
	@Column(name = "Withhold_Percent")
	private BigDecimal withholdPercent;
	
	@Column(name = "Minimum_Contract")
	private BigDecimal minimumContract;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Bank_Name")
	private String bankName;
	
	@Column(name = "Bank_Route")
	private String bankRoute;
	
	@Column(name = "Bank_Account")
	private String bankAccount;
	
	@Column(name = "Bank_Address")
	private String bankAddress;
	
	@Column(name = "Bank_City")
	private String bankCity;
	
	@Column(name = "Bank_State")
	private String bankState;
	
	@Column(name = "Zip")
	private String zip;
	
	@Column(name = "Preferred_Payment_Method")
	private String preferredPaymentMethod;

	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;
	
	public Integer getEorEmployeeMinorTrustFundId() {
		return eorEmployeeMinorTrustFundId;
	}

	public void setEorEmployeeMinorTrustFundId(Integer eorEmployeeMinorTrustFundId) {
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

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

}
