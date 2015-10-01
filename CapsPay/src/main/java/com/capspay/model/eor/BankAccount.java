package com.capspay.model.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;


/**
 * model for Eor - Bank Account
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "BankAccount.getBankAccountList", 
			query="SELECT c FROM BankAccount c WHERE c.eorId = :eorId and c.deleted = 0") 
	                      
})
@Entity
@Table(name = "aa_bank")
public class BankAccount implements Serializable {

	private static final long serialVersionUID = 47053493412329700L;
	public static String GET_BANK_ACCOUNT_LIST = "BankAccount.getBankAccountList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idBank")
	private Long bankAccountId;

	@Column(name = "ideor")
	private Long eorId;
	
	@Column(name = "bank_no")
	private String bankNumber;
	
	@Column(name = "disbursement_type")
	private String disbursementType;
	
	@Column(name = "bank_name")
	private String bankName;
	
	@Column(name = "bank_account")
	private String bankAccountNumber;
	
	@Column(name = "description")
	private String accountDescription;
	
	@Column(name = "bank_route")
	private String bankRouteNumber;
	
	@Column(name = "gl_acc")
	private String glAccount;
	
	@Column(name = "acct_type")
	private String accountType;
	
	@Column(name = "curr_code")
	private String currencyCode;
	
	@Column(name = "stmt_begin")
	private Date statementBegin;
	
	@Column(name = "next_comp")
	private Integer nextComputerWrittenCheckNumber;
	
	@Column(name = "next_hand")
	private Integer nextHandWrittenCheckNumber;
	
	@Column(name = "next_trs_no")
	private Integer nextDepositNumber;
	
	@Column(name = "is_auto_dep_no")
	private Integer isUseSystemGeneratedDepositNumber;
	
	@Column(name = "is_share")
	private Integer isShare;
	
	@Column(name = "is_use_ap")
	private Integer isAccountPayable;
	
	@Column(name = "is_use_pr")
	private Integer isPayroll;
	
	@Column(name = "is_use_ar_so")
	private Integer isSalesOrderAndReceivables;
	
	@Column(name = "max_comp")
	private BigDecimal maxComputerWrittenCheck;
	
	@Column(name = "max_hand")
	private BigDecimal maxHandWrittenCheck;
	
	@Column(name = "branch_no")
	private String branchNumber;
	
	@Column(name = "address1")
	private String address1;
	
	@Column(name = "address2")
	private String address2;
	
	@Column(name = "city")
	private String city;

	@Column(name = "state")
	private String state;

	@Column(name = "zip")
	private String zip;
	
	@Column(name = "country")
	private String country;
	
	@Column(name = "trace_no")
	private String traceNo;
	
	@Column(name = "chk_format")
	private String checkFormat;
	
	@Column(name = "full_name")
	private String fullName;
	
	@Column(name = "signature")
	private String bankSignature;
	
	@Column(name = "pos_pay")
	private String positivePayFormat;
	
	@Column(name = "next_batch")
	private Integer nextPositivePayBatch;
	
	@Column(name = "export_dir_ap")
	private String apPositivePayDirectory;
	
	@Column(name = "export_dir_pr")
	private String prPositivePayDirectory;
	
	@Column(name = "ach_dir")
	private String directDepositDirectory;
	
	@Column(name = "is_ach_offset")
	private Integer includeOffsetDebitInDirectDepositFile;
	
	@Column(name = "ach_route")
	private String directDepositingRouteNumber;
	
	@Column(name = "is_ach_zero_debit")
	private Integer isUseZeroDebitInDirectDeposit;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getBankAccountId() {
		return bankAccountId;
	}

	public void setBankAccountId(Long bankAccountId) {
		this.bankAccountId = bankAccountId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public String getAddress1() {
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

	public String getFullName() {
		return fullName;
	}

	public void setFullName(String fullName) {
		this.fullName = fullName;
	}
	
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
		
}
