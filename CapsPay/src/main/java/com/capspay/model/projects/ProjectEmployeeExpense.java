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

@Entity
@Table(name = "em_project_employee_expense")
public class ProjectEmployeeExpense implements Serializable {

    private static final long serialVersionUID = 6028354407750555666L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "idProject_employee_expense")
    private Long projectEmployeeExpenseId;
    
    @Column(name = "idExpense_Definition")
    private Long expenseDefinitionId;
    
    @Column(name = "idProject_employee")
    private Long projectEmployeeId;
    
    @Column(name = "tk1_val")
    private String tk1Value;
    
    @Column(name = "tk2_val")
    private String tk2Value;
    
    @Column(name = "tk3_val")
    private String tk3Value;
    
    @Column(name = "tk4_val")
    private String tk4Value;
    
    @Column(name = "tk5_val")
    private String tk5Value;
    
    @Column(name = "tk6_val")
    private String tk6Value;
    
    @Column(name = "tk7_val")
    private String tk7Value;
    
    @Column(name = "tk8_val")
    private String tk8Value;
    
    @Column(name = "tk9_val")
    private String tk9Value;
    
    @Column(name = "tk10_val")
    private String tk10Value;
    
    @Column(name = "expense_rate")
    private BigDecimal expenseRate;
    
    @Column(name = "Expense_quantity")
    private BigDecimal expenseQuantity;
    
    @Column(name = "Expense_Taxable")
    private BigDecimal expenseTaxable;
    
    @Column(name = "Deleted")
    private Integer deleted = 0;
    
    @Column(name = "update_count")
    private Integer updateCount = 0;
    
    @Column(name = "update_datetime")
    private Date updateDatetime = new Date();
    
    @Column(name = "update_user")
    private Long updateUser;

    public Long getProjectEmployeeExpenseId() {
	return projectEmployeeExpenseId;
    }

    public void setProjectEmployeeExpenseId(Long projectEmployeeExpenseId) {
	this.projectEmployeeExpenseId = projectEmployeeExpenseId;
    }

    public Long getExpenseDefinitionId() {
	return expenseDefinitionId;
    }

    public void setExpenseDefinitionId(Long expenseDefinitionId) {
	this.expenseDefinitionId = expenseDefinitionId;
    }

    public Long getProjectEmployeeId() {
	return projectEmployeeId;
    }

    public void setProjectEmployeeId(Long projectEmployeeId) {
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

    public Long getUpdateUser() {
	return updateUser;
    }

    public void setUpdateUser(Long updateUser) {
	this.updateUser = updateUser;
    }

}
