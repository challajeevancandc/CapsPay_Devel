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
@Table(name = "as_expense_definition")
public class ExpenseDefinition implements Serializable {
	private static final long serialVersionUID = -9207705371927589080L;
	
	public static final String GET_EXPENSE_DEFINITION_LIST = "ExpenseDefinition.getExpenseDefinitionList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idExpense_Definition")
	private Long	expenseDefinitionId;
	
	@Column(name = "Expense_Code")
	private String	expenseCode;
	
	@Column(name = "Expense_Name")
	private String	expenseName;
	
	@Column(name = "Expense_Description")
	private String	expenseDescription;
	
	@Column(name = "am_pay_code")
	private String	amPayCode;
	
	@Column(name = "scale_rate")
	private Double	scaleRate;
	
	@Column(name = "taxable")
	private Integer	isTaxable = 0;
	
	@Column(name = "fringeable")
	private Integer isFringable = 0;
	
	@Column(name = "is_allow_pay_sep_check")
	private Integer isAllowPaySepCheck = 0;
	
	@Column(name = "deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date 	updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Integer	updateUser;
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name="idExpense_Definition")
	List<ExpenseScaleRate> expenseScaleRates;

	public Long getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Long expenseDefinitionId) {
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

	public Integer getIsFringable() {
		return isFringable;
	}

	public void setIsFringable(Integer isFringable) {
		this.isFringable = isFringable;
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
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		if (updateDatetime == null) {
			this.updateDatetime = new Date();
		} else {
			this.updateDatetime = updateDatetime;
		}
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
}
