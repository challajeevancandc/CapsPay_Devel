package com.capspay.dto.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectEmployeeExpenseDto implements Serializable {

    private static final long serialVersionUID = 6028354407750555666L;

    private Integer projectEmployeeExpenseId;
    private Integer expenseDefinitionId;
    private Integer projectEmployeeId;
    private String tk1Value;
    private String tk2Value;
    private String tk3Value;
    private String tk4Value;
    private String tk5Value;
    private String tk6Value;
    private String tk7Value;
    private String tk8Value;
    private String tk9Value;
    private String tk10Value;
    private BigDecimal expenseRate;
    private BigDecimal expenseQuantity;
    private BigDecimal expenseTaxable;
    private Integer deleted;
    private Integer updateCount;
    private Date updateDatetime;
    private Integer updateUser;
    private String userId;

    private String expenseCode;
    private String expenseName;
    private Integer expenseOccupationId;
    private String description;
    private String message;
	private Integer isActive;
    
    public Integer getProjectEmployeeExpenseId() {
	return projectEmployeeExpenseId;
    }

    public void setProjectEmployeeExpenseId(Integer projectEmployeeExpenseId) {
	this.projectEmployeeExpenseId = projectEmployeeExpenseId;
    }

    public Integer getExpenseDefinitionId() {
	return expenseDefinitionId;
    }

    public void setExpenseDefinitionId(Integer expenseDefinitionId) {
	this.expenseDefinitionId = expenseDefinitionId;
    }

    public Integer getProjectEmployeeId() {
	return projectEmployeeId;
    }

    public void setProjectEmployeeId(Integer projectEmployeeId) {
	this.projectEmployeeId = projectEmployeeId;
    }

    public String getTk1Value() {
	return tk1Value;
    }

    public void setTk1Value(String tk1Value) {
	this.tk1Value = tk1Value;
    }

    public String getTk2Value() {
	return tk2Value;
    }

    public void setTk2Value(String tk2Value) {
	this.tk2Value = tk2Value;
    }

    public String getTk3Value() {
	return tk3Value;
    }

    public void setTk3Value(String tk3Value) {
	this.tk3Value = tk3Value;
    }

    public String getTk4Value() {
	return tk4Value;
    }

    public void setTk4Value(String tk4Value) {
	this.tk4Value = tk4Value;
    }

    public String getTk5Value() {
	return tk5Value;
    }

    public void setTk5Value(String tk5Value) {
	this.tk5Value = tk5Value;
    }

    public String getTk6Value() {
	return tk6Value;
    }

    public void setTk6Value(String tk6Value) {
	this.tk6Value = tk6Value;
    }

    public String getTk7Value() {
	return tk7Value;
    }

    public void setTk7Value(String tk7Value) {
	this.tk7Value = tk7Value;
    }

    public String getTk8Value() {
	return tk8Value;
    }

    public void setTk8Value(String tk8Value) {
	this.tk8Value = tk8Value;
    }

    public String getTk9Value() {
	return tk9Value;
    }

    public void setTk9Value(String tk9Value) {
	this.tk9Value = tk9Value;
    }

    public String getTk10Value() {
	return tk10Value;
    }

    public void setTk10Value(String tk10Value) {
	this.tk10Value = tk10Value;
    }

    public BigDecimal getExpenseRate() {
	return expenseRate;
    }

    public void setExpenseRate(BigDecimal expenseRate) {
	this.expenseRate = expenseRate;
    }

    public BigDecimal getExpenseQuantity() {
	return expenseQuantity;
    }

    public void setExpenseQuantity(BigDecimal expenseQuantity) {
	this.expenseQuantity = expenseQuantity;
    }

    public BigDecimal getExpenseTaxable() {
	return expenseTaxable;
    }

    public void setExpenseTaxable(BigDecimal expenseTaxable) {
	this.expenseTaxable = expenseTaxable;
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

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getExpenseOccupationId() {
		return expenseOccupationId;
	}

	public void setExpenseOccupationId(Integer expenseOccupationId) {
		this.expenseOccupationId = expenseOccupationId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

}
