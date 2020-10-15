package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name = "ExpenseDefinition.getExpenseDefinitionList", 
						 	query = "SELECT e FROM ExpenseDefinition e WHERE e.deleted = 0 ORDER BY e.expenseCode") 
	})

@Entity
@Table(name = "As_Expense_Definition")
public class ExpenseDefinition implements Serializable {

	private static final long serialVersionUID = -9207705371927589080L;

	public static final String GET_EXPENSE_DEFINITION_LIST = "ExpenseDefinition.getExpenseDefinitionList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Expense_Definition_Id")
	private Integer expenseDefinitionId;

	@Column(name = "Expense_Code")
	private String expenseCode;	

	@Column(name = "Expense_Name")
	private String expenseName;

	@Column(name = "Expense_Description")
	private String expenseDescription;

	@Column(name = "Am_Pay_Code")
	private String amPayCode;

	@Column(name = "Scale_Rate")
	private Double scaleRate;

	@Column(name = "Is_Taxable", columnDefinition = "INT(1)")
	private Integer isTaxable;

	@Column(name = "Is_Fringeable")
	private Integer isFringeable;

	@Column(name = "Is_Allow_Pay_Sep_Check")
	private Integer isAllowPaySepCheck;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Expense_Definition_Id")
	List<ExpenseScaleRate> expenseScaleRates;
	
	@Column(name = "Is_Active")
	private Integer isActive;

	public Integer getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Integer expenseDefinitionId) {
		this.expenseDefinitionId = expenseDefinitionId;
	}

	public String getExpenseCode() {
		return expenseCode;
	}

	public void setExpenseCode(String expenseCode) {
		this.expenseCode = expenseCode;
	}

	public String getExpenseName() {
		return expenseName;
	}

	public void setExpenseName(String expenseName) {
		this.expenseName = expenseName;
	}

	public String getExpenseDescription() {
		return expenseDescription;
	}

	public void setExpenseDescription(String expenseDescription) {
		this.expenseDescription = expenseDescription;
	}

	public String getAmPayCode() {
		return amPayCode;
	}

	public void setAmPayCode(String amPayCode) {
		this.amPayCode = amPayCode;
	}

	public Double getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(Double scaleRate) {
		this.scaleRate = scaleRate;
	}

	public Integer getIsTaxable() {
		return isTaxable;
	}

	public void setIsTaxable(Integer isTaxable) {
		this.isTaxable = isTaxable;
	}

	public Integer getIsFringeable() {
		return isFringeable;
	}

	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
	}

	public Integer getIsAllowPaySepCheck() {
		return isAllowPaySepCheck;
	}

	public void setIsAllowPaySepCheck(Integer isAllowPaySepCheck) {
		this.isAllowPaySepCheck = isAllowPaySepCheck;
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

	public List<ExpenseScaleRate> getExpenseScaleRates() {
		return expenseScaleRates;
	}

	public void setExpenseScaleRates(List<ExpenseScaleRate> expenseScaleRates) {
		this.expenseScaleRates = expenseScaleRates;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}
	
}
