package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class ExpenseDefinitionDto implements Serializable {

	private static final long serialVersionUID = 3387681670284729480L;

	private Integer expenseDefinitionId;
	private String expenseCode;
	private String expenseName;
	private String expenseDescription;
	private String amPayCode;
	private Double scaleRate;
	private Integer isTaxable;
	private Integer isFringeable;
	private Integer isAllowPaySepCheck;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private Integer isActive;

	private List<ExpenseScaleRateDto> expenseScaleRateList;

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

	public List<ExpenseScaleRateDto> getExpenseScaleRateList() {
		return expenseScaleRateList;
	}

	public void setExpenseScaleRateList(List<ExpenseScaleRateDto> expenseScaleRateList) {
		this.expenseScaleRateList = expenseScaleRateList;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}
	
}
