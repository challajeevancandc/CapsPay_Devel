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
@Table(name = "Eo_Eor_Employee")
public class EorEmployeeData implements Serializable {

	private static final long serialVersionUID = 4721561695226574758L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Eor_Employee_Master_Id")
	private Integer eorEmployeeMasterId;
	
	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "Status")
	private String employeeStatus;
	
	@Column(name = "Employee_Type_Id")
	private Integer employeeTypeId;
	
	@Column(name = "Nra_Expiry_Date")
	private String nraExpiryDate;
	
	@Column(name = "Eor_Loan_Out_Corp_Id")
	private Integer eorEmployeeCorporationId;
	
	@Column(name = "Pay_Frequency")
	private String payFrequency;
	
	@Column(name = "Eor_Hire_Date")
	private String eorHireDate;
	
	@Column(name = "Is_Pay_To_Agent")
	private Integer isPayToAgent;
	
	@Column(name = "Is_Direct_Deposit")
	private Integer isDirectDeposit;
	
	@Column(name = "Is_Expense_On_Sep_Check")
	private Integer isExpenseOnSepCheck;
	
	@Column(name = "Agent_Id")
	private Integer agentId;
	
	@Column(name = "Agent_Commission")
	private BigDecimal agentCommission;
	
	@Column(name = "Term_Date")
	private String termDate;
	
	@Column(name = "Warning_Message")
	private String warningMessage;
	
	@Column(name = "Check_Memo")
	private String checkMemo;
	
	@Column(name = "Source")
	private String source;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Is_Completed_I9_Received")
	private Integer isCompletedI9Received;
	
	@Column(name = "Is_W9_Received")
	private Integer isW9Received;
	
	@Column(name = "Last_W9_Verified_Date")
	private String lastW9VerifiedDate;
	
	@Column(name = "Corporation_Type_Id")
	private String corpType;
	
	@Column(name = "Is_LOI_Received")
	private Integer isLOIReceived;
	
	@Column(name = "LOI_Received_Date")
	private String isLOIReceivedDate;
	
	@Column(name = "LOI_Expiry_Date")
	private String isLOIExpiryDate;
	
	@Column(name = "LOI_Updated_By")
	private String loiUserId;
	
	@Column(name = "LOI_Updated_On")
	private Date loiUpdateDatetime;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	@Column(name = "Is_Non_Binary")
	private Integer isNonBinary;

	public Integer getIsNonBinary() {
		return isNonBinary;
	}

	public void setIsNonBinary(Integer isNonBinary) {
		this.isNonBinary = isNonBinary;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getEorEmployeeMasterId() {
		return eorEmployeeMasterId;
	}

	public void setEorEmployeeMasterId(Integer eorEmployeeMasterId) {
		this.eorEmployeeMasterId = eorEmployeeMasterId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getEmployeeStatus() {
		return employeeStatus;
	}

	public void setEmployeeStatus(String employeeStatus) {
		this.employeeStatus = employeeStatus;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(Integer employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getNraExpiryDate() {
		return nraExpiryDate;
	}

	public void setNraExpiryDate(String nraExpiryDate) {
		this.nraExpiryDate = nraExpiryDate;
	}
	
	public Integer getEorEmployeeCorporationId() {
		return eorEmployeeCorporationId;
	}

	public void setEorEmployeeCorporationId(Integer eorEmployeeCorporationId) {
		this.eorEmployeeCorporationId = eorEmployeeCorporationId;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public String getEorHireDate() {
		return eorHireDate;
	}

	public void setEorHireDate(String eorHireDate) {
		this.eorHireDate = eorHireDate;
	}

	public Integer getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(Integer isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getIsDirectDeposit() {
		return isDirectDeposit;
	}

	public void setIsDirectDeposit(Integer isDirectDeposit) {
		this.isDirectDeposit = isDirectDeposit;
	}

	public Integer getIsExpenseOnSepCheck() {
		return isExpenseOnSepCheck;
	}

	public void setIsExpenseOnSepCheck(Integer isExpenseOnSepCheck) {
		this.isExpenseOnSepCheck = isExpenseOnSepCheck;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public BigDecimal getAgentCommission() {
		return agentCommission;
	}

	public void setAgentCommission(BigDecimal agentCommission) {
		this.agentCommission = agentCommission;
	}

	public String getTermDate() {
		return termDate;
	}

	public void setTermDate(String termDate) {
		this.termDate = termDate;
	}

	public String getWarningMessage() {
		return warningMessage;
	}

	public void setWarningMessage(String warningMessage) {
		this.warningMessage = warningMessage;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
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

	public Integer getIsCompletedI9Received() {
		return isCompletedI9Received;
	}

	public void setIsCompletedI9Received(Integer isCompletedI9Received) {
		this.isCompletedI9Received = isCompletedI9Received;
	}

	public Integer getIsW9Received() {
		return isW9Received;
	}

	public void setIsW9Received(Integer isW9Received) {
		this.isW9Received = isW9Received;
	}

	public String getLastW9VerifiedDate() {
		return lastW9VerifiedDate;
	}

	public void setLastW9VerifiedDate(String lastW9VerifiedDate) {
		this.lastW9VerifiedDate = lastW9VerifiedDate;
	}

	public String getCorpType() {
		return corpType;
	}

	public void setCorpType(String corpType) {
		this.corpType = corpType;
	}

	public Integer getIsLOIReceived() {
		return isLOIReceived;
	}

	public void setIsLOIReceived(Integer isLOIReceived) {
		this.isLOIReceived = isLOIReceived;
	}

	public String getIsLOIReceivedDate() {
		return isLOIReceivedDate;
	}

	public void setIsLOIReceivedDate(String isLOIReceivedDate) {
		this.isLOIReceivedDate = isLOIReceivedDate;
	}

	public String getIsLOIExpiryDate() {
		return isLOIExpiryDate;
	}

	public void setIsLOIExpiryDate(String isLOIExpiryDate) {
		this.isLOIExpiryDate = isLOIExpiryDate;
	}

	public String getLoiUserId() {
		return loiUserId;
	}

	public void setLoiUserId(String loiUserId) {
		this.loiUserId = loiUserId;
	}

	public Date getLoiUpdateDatetime() {
		return loiUpdateDatetime;
	}

	public void setLoiUpdateDatetime(Date loiUpdateDatetime) {
		this.loiUpdateDatetime = loiUpdateDatetime;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
	
}