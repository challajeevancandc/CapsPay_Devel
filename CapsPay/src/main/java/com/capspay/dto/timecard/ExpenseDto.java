package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class ExpenseDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	private Long timecardExpenseId;
	private Long timecardHeaderId;
	private String expenseName;
	private Long expenseDefinitionId;
	private BigDecimal expenseTaxable;
	private BigDecimal expenseQuantity;
	private BigDecimal expenseRate;
	private String expenseLocation;
	private Integer locationId;
	private Integer projectLocationId;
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
	private Integer clientProdJobNumberId;
	private Integer updateUser;
	private String updateDatetime;
	private Integer updateCount;
	private Integer deleted;
	public Long getTimecardExpenseId() {
		return timecardExpenseId;
	}
	public void setTimecardExpenseId(Long timecardExpenseId) {
		this.timecardExpenseId = timecardExpenseId;
	}
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public String getExpenseName() {
		return expenseName;
	}
	public void setExpenseName(String expenseName) {
		this.expenseName = expenseName;
	}
	public Long getExpenseDefinitionId() {
		return expenseDefinitionId;
	}
	public void setExpenseDefinitionId(Long expenseDefinitionId) {
		this.expenseDefinitionId = expenseDefinitionId;
	}
	public BigDecimal getExpenseTaxable() {
		return expenseTaxable;
	}
	public void setExpenseTaxable(BigDecimal expenseTaxable) {
		this.expenseTaxable = expenseTaxable;
	}
	public BigDecimal getExpenseQuantity() {
		return expenseQuantity;
	}
	public void setExpenseQuantity(BigDecimal expenseQuantity) {
		this.expenseQuantity = expenseQuantity;
	}
	public BigDecimal getExpenseRate() {
		return expenseRate;
	}
	public void setExpenseRate(BigDecimal expenseRate) {
		this.expenseRate = expenseRate;
	}
	public String getExpenseLocation() {
		return expenseLocation;
	}
	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}
	public Integer getLocationId() {
		return locationId;
	}
	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}
	public Integer getProjectLocationId() {
		return projectLocationId;
	}
	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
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
	public Integer getClientProdJobNumberId() {
		return clientProdJobNumberId;
	}
	public void setClientProdJobNumberId(Integer clientProdJobNumberId) {
		this.clientProdJobNumberId = clientProdJobNumberId;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public String getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(String updateDatetime) {
		this.updateDatetime = updateDatetime;
	}
	public Integer getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	
	

}
