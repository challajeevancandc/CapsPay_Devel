package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

//import org.hibernate.annotations.ColumnDefault;

@Entity
@Table(name = "Em_Project_Employee")
public class ProjectEmployee implements Serializable {

	private static final long serialVersionUID = -5991817574137421511L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Project_Employee_Id")
	private Integer projectEmployeeId;
	
	@Column(name = "Project_Id")
	private Integer projectId;
	
	@Column(name = "Employee_Id")
	private Integer clientEmployeeId;
	
	@Column(name = "Contract_Id")
	private Integer contractId;
	
	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;
	
	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;
	
	@Column(name = "Hire_Location_Id")
	private Integer hireLocationId;
	
	@Column(name = "Wcomp_Type_Code")
	private String workersCompensationType;
	
	@Column(name = "Is_On_Producer_Week")
	//@ColumnDefault (value = "0")
	private Integer isOnProducerWeek;
	
	@Column(name = "Is_Overtime_Exempt")
	//@ColumnDefault (value = "0")
	private Integer isOvertimeExempt;
	
	@Column(name = "Is_Restrict_To_8_Per_Day")
	//@ColumnDefault (value = "0")
	private Integer isRestrictTo8PerDay;
	
	@Column(name = "Is_Allow_Pay_Below_Scale")
	//@ColumnDefault (value = "0")
	private Integer isAllowPayBelowScale;
	
	@Column(name = "Accrual_Paid_Unworked_Hol")
	private BigDecimal accrualPaidUnworkedHol;
	
	@Column(name = "Department_Id")
	private Integer departmentId;
	
	@Column(name = "Card_Number")
	private String cardNumber;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Pay_Expense_Sep_Check")
	//@ColumnDefault (value = "0")
	private Integer isPayExpenseSepCheck;
	
	@Column(name = "Is_Deleted")
	//@ColumnDefault (value = "0")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Source")
	private String source;	
	
	@Column(name = "notes")
	private String notes;	
	
	@Column(name = "Is_Pay_To_Agent")
	private Integer isPayToAgent;
	
	@Column(name = "Agent_Id")
	private Integer agentId;
	
	@Column(name="Agent_Num")
	private String agentNum;
	
	@Column(name = "Is_Draft")
	private Integer isPEDraft;
	
	public String getAgentNum() {
		return agentNum;
	}

	public void setAgentNum(String agentNum) {
		this.agentNum = agentNum;
	}

	public Integer getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(Integer isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientEmployeeId() {
		return clientEmployeeId;
	}

	public void setClientEmployeeId(Integer clientEmployeeId) {
		this.clientEmployeeId = clientEmployeeId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getWorkersCompensationType() {
		return workersCompensationType;
	}

	public void setWorkersCompensationType(String workersCompensationType) {
		this.workersCompensationType = workersCompensationType;
	}

	public Integer getIsOnProducerWeek() {
		return isOnProducerWeek;
	}

	public void setIsOnProducerWeek(Integer isOnProducerWeek) {
		this.isOnProducerWeek = isOnProducerWeek;
	}

	public Integer getIsOvertimeExempt() {
		return isOvertimeExempt;
	}

	public void setIsOvertimeExempt(Integer isOvertimeExempt) {
		this.isOvertimeExempt = isOvertimeExempt;
	}

	public Integer getIsRestrictTo8PerDay() {
		return isRestrictTo8PerDay;
	}

	public void setIsRestrictTo8PerDay(Integer isRestrictTo8PerDay) {
		this.isRestrictTo8PerDay = isRestrictTo8PerDay;
	}

	public Integer getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(Integer isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}

	public BigDecimal getAccrualPaidUnworkedHol() {
		return accrualPaidUnworkedHol;
	}

	public void setAccrualPaidUnworkedHol(BigDecimal accrualPaidUnworkedHol) {
		this.accrualPaidUnworkedHol = accrualPaidUnworkedHol;
	}

	public Integer getDepartmentId() {
	    return departmentId;
	}

	public void setDepartmentId(Integer departmentId) {
	    this.departmentId = departmentId;
	}

	public String getCardNumber() {
		return cardNumber;
	}

	public void setCardNumber(String cardNumber) {
		this.cardNumber = cardNumber;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsPayExpenseSepCheck() {
		return isPayExpenseSepCheck;
	}

	public void setIsPayExpenseSepCheck(Integer isPayExpenseSepCheck) {
		this.isPayExpenseSepCheck = isPayExpenseSepCheck;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public Integer getIsPEDraft() {
		return isPEDraft;
	}

	public void setIsPEDraft(Integer isPEDraft) {
		this.isPEDraft = isPEDraft;
	}
}
