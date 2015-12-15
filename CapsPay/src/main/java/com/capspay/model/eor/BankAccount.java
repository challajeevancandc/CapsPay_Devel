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


/** 
 * 
 * @author pdevi
 * 
 */


@Entity
@Table(name = "Aa_Bank")
public class BankAccount implements Serializable {

	private static final long serialVersionUID = 47053493412329700L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Bank_Id")
	private Integer bankAccountId;

	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "Bank_No")
	private String bankNumber;
	
	@Column(name = "Disbursement_Type")
	private String disbursementType;
	
	@Column(name = "Bank_Name")
	private String bankName;
	
	@Column(name = "Bank_Account")
	private String bankAccountNumber;
	
	@Column(name = "Description")
	private String accountDescription;
	
	@Column(name = "Bank_Route")
	private String bankRouteNumber;
	
	@Column(name = "Gl_Acct")
	private String glAccount;
	
	@Column(name = "Acct_Type")
	private String accountType;
	
	@Column(name = "Curr_Code")
	private String currencyCode;
	
	@Column(name = "Stmt_Begin")
	private Date statementBegin;
	
	@Column(name = "Next_Comp")
	private Integer nextComputerWrittenCheckNumber;
	
	@Column(name = "Next_Hand")
	private Integer nextHandWrittenCheckNumber;
	
	@Column(name = "Next_Trs_No")
	private Integer nextDepositNumber;
	
	@Column(name = "Is_Auto_Dep_No")
	private Integer isUseSystemGeneratedDepositNumber;
	
	@Column(name = "Is_Share")
	private Integer isShare;
	
	@Column(name = "Is_Use_Ap")
	private Integer isAccountPayable;
	
	@Column(name = "Is_Use_Pr")
	private Integer isPayroll;
	
	@Column(name = "Is_Use_Ar_So")
	private Integer isSalesOrderAndReceivables;
	
	@Column(name = "Max_Comp")
	private BigDecimal maxComputerWrittenCheck;
	
	@Column(name = "Max_Hand")
	private BigDecimal maxHandWrittenCheck;
	
	@Column(name = "Branch_No")
	private String branchNumber;
	
/*	@Column(name = "address1")
	private String address1;
	
	@Column(name = "address2")
	private String address2;*/
	
	@Column(name = "City")
	private String city;

	@Column(name = "State")
	private String state;

	@Column(name = "Zip")
	private String zip;
	
	@Column(name = "Country")
	private String country;
	
	@Column(name = "Trace_No")
	private String traceNo;
	
	@Column(name = "Chk_Format")
	private String checkFormat;
	
/*	@Column(name = "full_name")
	private String fullName;*/
	
	@Column(name = "Signature")
	private String bankSignature;
	
	@Column(name = "Pos_Pay")
	private String positivePayFormat;
	
	@Column(name = "Next_Batch")
	private Integer nextPositivePayBatch;
	
	@Column(name = "Export_Dir_Ap")
	private String apPositivePayDirectory;
	
	@Column(name = "Export_Dir_Pr")
	private String prPositivePayDirectory;
	
	@Column(name = "Ach_Dir")
	private String directDepositDirectory;
	
	@Column(name = "Is_Ach_Offset")
	private Integer includeOffsetDebitInDirectDepositFile;
	
	@Column(name = "Ach_Route")
	private String directDepositingRouteNumber;
	
	@Column(name = "Is_Ach_Zero_Debit")
	private Integer isUseZeroDebitInDirectDeposit;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getBankAccountId() {
		return bankAccountId;
	}

	public void setBankAccountId(Integer bankAccountId) {
		this.bankAccountId = bankAccountId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public String getBankNumber() {
		return bankNumber;
	}

	public void setBankNumber(String bankNumber) {
		this.bankNumber = bankNumber;
	}

	public String getDisbursementType() {
		return disbursementType;
	}

	public void setDisbursementType(String disbursementType) {
		this.disbursementType = disbursementType;
	}

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public String getBankAccountNumber() {
		return bankAccountNumber;
	}

	public void setBankAccountNumber(String bankAccountNumber) {
		this.bankAccountNumber = bankAccountNumber;
	}

	public String getAccountDescription() {
		return accountDescription;
	}

	public void setAccountDescription(String accountDescription) {
		this.accountDescription = accountDescription;
	}

	public String getBankRouteNumber() {
		return bankRouteNumber;
	}

	public void setBankRouteNumber(String bankRouteNumber) {
		this.bankRouteNumber = bankRouteNumber;
	}

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public String getCurrencyCode() {
		return currencyCode;
	}

	public void setCurrencyCode(String currencyCode) {
		this.currencyCode = currencyCode;
	}

	public Date getStatementBegin() {
		return statementBegin;
	}

	public void setStatementBegin(Date statementBegin) {
		this.statementBegin = statementBegin;
	}

	public Integer getNextComputerWrittenCheckNumber() {
		return nextComputerWrittenCheckNumber;
	}

	public void setNextComputerWrittenCheckNumber(
			Integer nextComputerWrittenCheckNumber) {
		this.nextComputerWrittenCheckNumber = nextComputerWrittenCheckNumber;
	}

	public Integer getNextHandWrittenCheckNumber() {
		return nextHandWrittenCheckNumber;
	}

	public void setNextHandWrittenCheckNumber(Integer nextHandWrittenCheckNumber) {
		this.nextHandWrittenCheckNumber = nextHandWrittenCheckNumber;
	}

	public Integer getNextDepositNumber() {
		return nextDepositNumber;
	}

	public void setNextDepositNumber(Integer nextDepositNumber) {
		this.nextDepositNumber = nextDepositNumber;
	}
	public Integer getIsUseSystemGeneratedDepositNumber() {
		return isUseSystemGeneratedDepositNumber;
	}

	public void setIsUseSystemGeneratedDepositNumber(
			Integer isUseSystemGeneratedDepositNumber) {
		this.isUseSystemGeneratedDepositNumber = isUseSystemGeneratedDepositNumber;
	}

	public Integer getIsShare() {
		return isShare;
	}

	public void setIsShare(Integer isShare) {
		this.isShare = isShare;
	}

	public Integer getIsAccountPayable() {
		return isAccountPayable;
	}

	public void setIsAccountPayable(Integer isAccountPayable) {
		this.isAccountPayable = isAccountPayable;
	}

	public Integer getIsPayroll() {
		return isPayroll;
	}

	public void setIsPayroll(Integer isPayroll) {
		this.isPayroll = isPayroll;
	}

	public Integer getIsSalesOrderAndReceivables() {
		return isSalesOrderAndReceivables;
	}

	public void setIsSalesOrderAndReceivables(Integer isSalesOrderAndReceivables) {
		this.isSalesOrderAndReceivables = isSalesOrderAndReceivables;
	}

	public BigDecimal getMaxComputerWrittenCheck() {
		return maxComputerWrittenCheck;
	}

	public void setMaxComputerWrittenCheck(BigDecimal maxComputerWrittenCheck) {
		this.maxComputerWrittenCheck = maxComputerWrittenCheck;
	}

	public BigDecimal getMaxHandWrittenCheck() {
		return maxHandWrittenCheck;
	}

	public void setMaxHandWrittenCheck(BigDecimal maxHandWrittenCheck) {
		this.maxHandWrittenCheck = maxHandWrittenCheck;
	}

	public String getBranchNumber() {
		return branchNumber;
	}

	public void setBranchNumber(String branchNumber) {
		this.branchNumber = branchNumber;
	}

/*	public String getAddress1() {
		return address1;
	}

	public void setAddress1(String address1) {
		this.address1 = address1;
	}

	public String getAddress2() {
		return address2;
	}

	public void setAddress2(String address2) {
		this.address2 = address2;
	}*/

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

	public String getTraceNo() {
		return traceNo;
	}

	public void setTraceNo(String traceNo) {
		this.traceNo = traceNo;
	}

	public String getCheckFormat() {
		return checkFormat;
	}

	public void setCheckFormat(String checkFormat) {
		this.checkFormat = checkFormat;
	}

/*	public String getFullName() {
		return fullName;
	}

	public void setFullName(String fullName) {
		this.fullName = fullName;
	}*/
	
	public String getBankSignature() {
		return bankSignature;
	}

	public void setBankSignature(String bankSignature) {
		this.bankSignature = bankSignature;
	}

	public String getPositivePayFormat() {
		return positivePayFormat;
	}

	public void setPositivePayFormat(String positivePayFormat) {
		this.positivePayFormat = positivePayFormat;
	}

	public Integer getNextPositivePayBatch() {
		return nextPositivePayBatch;
	}

	public void setNextPositivePayBatch(Integer nextPositivePayBatch) {
		this.nextPositivePayBatch = nextPositivePayBatch;
	}

	public String getApPositivePayDirectory() {
		return apPositivePayDirectory;
	}

	public void setApPositivePayDirectory(String apPositivePayDirectory) {
		this.apPositivePayDirectory = apPositivePayDirectory;
	}

	public String getPrPositivePayDirectory() {
		return prPositivePayDirectory;
	}

	public void setPrPositivePayDirectory(String prPositivePayDirectory) {
		this.prPositivePayDirectory = prPositivePayDirectory;
	}

	public String getDirectDepositDirectory() {
		return directDepositDirectory;
	}

	public void setDirectDepositDirectory(String directDepositDirectory) {
		this.directDepositDirectory = directDepositDirectory;
	}

	public Integer getIncludeOffsetDebitInDirectDepositFile() {
		return includeOffsetDebitInDirectDepositFile;
	}

	public void setIncludeOffsetDebitInDirectDepositFile(
			Integer includeOffsetDebitInDirectDepositFile) {
		this.includeOffsetDebitInDirectDepositFile = includeOffsetDebitInDirectDepositFile;
	}

	public String getDirectDepositingRouteNumber() {
		return directDepositingRouteNumber;
	}

	public void setDirectDepositingRouteNumber(String directDepositingRouteNumber) {
		this.directDepositingRouteNumber = directDepositingRouteNumber;
	}
	
	public Integer getIsUseZeroDebitInDirectDeposit() {
		return isUseZeroDebitInDirectDeposit;
	}

	public void setIsUseZeroDebitInDirectDeposit(
			Integer isUseZeroDebitInDirectDeposit) {
		this.isUseZeroDebitInDirectDeposit = isUseZeroDebitInDirectDeposit;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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
		
}
