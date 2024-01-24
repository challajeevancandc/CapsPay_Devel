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
@Table(name = "Eo_Eor_Employee_Payment")
public class EorEmployeeDirectDeposit implements Serializable {

	private static final long serialVersionUID = -9187209901100140417L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Payment_Id")
	private Integer eorEmployeePaymentId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Bank_Name")
	private String bankName;
	
	@Column(name = "Bank_Route")
	private String bankRoute;
	
	@Column(name = "Acct_Type")
	private String accountType;
	
	@Column(name = "Bank_Acct")
	private String bankAccount;
	
	@Column(name = "Limit_Amount")
	private BigDecimal limitAmount;
	
	@Column(name = "Prenote_Status")
	private String preNoteStatus;
	
	@Column(name = "Prenote_Status_Date")
	private String preNoteStatusDate;
	
	@Column(name = "Sequence")
	private Integer sequence;
	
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
	
	@Column(name = "Is_Paperless_Check_Stub")
	private Integer isPaperlessCheckStub;
	
	@Column(name = "Split_By")
	private String splitBy;
	
	@Column(name = "Percent_Amount")
	private Integer percentAmount;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	public Integer getEorEmployeePaymentId() {
		return eorEmployeePaymentId;
	}

	public void setEorEmployeePaymentId(Integer eorEmployeePaymentId) {
		this.eorEmployeePaymentId = eorEmployeePaymentId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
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

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public String getBankAccount() {
		return bankAccount;
	}

	public void setBankAccount(String bankAccount) {
		this.bankAccount = bankAccount;
	}

	public BigDecimal getLimitAmount() {
		return limitAmount;
	}

	public void setLimitAmount(BigDecimal limitAmount) {
		this.limitAmount = limitAmount;
	}

	public String getPreNoteStatus() {
		return preNoteStatus;
	}

	public void setPreNoteStatus(String preNoteStatus) {
		this.preNoteStatus = preNoteStatus;
	}

	public String getPreNoteStatusDate() {
		return preNoteStatusDate;
	}

	public void setPreNoteStatusDate(String preNoteStatusDate) {
		this.preNoteStatusDate = preNoteStatusDate;
	}

	public Integer getSequence() {
		return sequence;
	}

	public void setSequence(Integer sequence) {
		this.sequence = sequence;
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

	public Integer getIsPaperlessCheckStub() {
		return isPaperlessCheckStub;
	}

	public void setIsPaperlessCheckStub(Integer isPaperlessCheckStub) {
		this.isPaperlessCheckStub = isPaperlessCheckStub;
	}
	
	public String getSplitBy() {
		return splitBy;
	}

	public void setSplitBy(String splitBy) {
		this.splitBy = splitBy;
	}

	public Integer getPercentAmount() {
		return percentAmount;
	}

	public void setPercentAmount(Integer percentAmount) {
		this.percentAmount = percentAmount;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
	
	
}