package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class ExpenseDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long timecardExpenseId;
	private Long timecardHeaderId;
	private Long batchId;
	private String expenseName;
	private String expenseCode;
	private Integer expenseDefinitionId;
	private BigDecimal expenseTaxable = BigDecimal.ZERO;
	private BigDecimal expenseQuantity;
	private BigDecimal expenseRate;
	private String expenseDate;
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
	private Integer tk1Allow;
	private Integer tk2Allow;
	private Integer tk3Allow;
	private Integer tk4Allow;
	private Integer tk5Allow;
	private Integer tk6Allow;
	private Integer tk7Allow;
	private Integer tk8Allow;
	private Integer tk9Allow;
	private Integer tk10Allow;
	private Integer clientProdJobNumberId;
	private Integer updateUser;
	private String updateDatetime;
	private Integer updateCount = 0;
	private Integer deleted = 0;
	private Integer isSplit = 0;
	private Integer projectEmployeeExpenseId;

	private BigDecimal totalExpenses;
	private BigDecimal totalGross;
	private String message;
	
	private int isHomeState = 0;
	private Integer homeStateLocationId;
	private Integer homeStateProjectLocationId;
	private Integer projectId;
	private Integer eorEmployeeId;
	private int isActive = 0;
	private String productionJobNumberDescription;
	private String userId;
	private String rentalDays;
	private String expenseItemId;
	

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

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getExpenseName() {
		return expenseName;
	}

	public void setExpenseName(String expenseName) {
		this.expenseName = expenseName;
	}

	public String getExpenseCode() {
		return expenseCode;
	}

	public void setExpenseCode(String expenseCode) {
		this.expenseCode = expenseCode;
	}

	public Integer getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Integer expenseDefinitionId) {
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

	public String getExpenseDate() {
		return expenseDate;
	}

	public void setExpenseDate(String expenseDate) {
		this.expenseDate = expenseDate;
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

	public Integer getTk1Allow() {
		return tk1Allow;
	}

	public void setTk1Allow(Integer tk1Allow) {
		this.tk1Allow = tk1Allow;
	}

	public Integer getTk2Allow() {
		return tk2Allow;
	}

	public void setTk2Allow(Integer tk2Allow) {
		this.tk2Allow = tk2Allow;
	}

	public Integer getTk3Allow() {
		return tk3Allow;
	}

	public void setTk3Allow(Integer tk3Allow) {
		this.tk3Allow = tk3Allow;
	}

	public Integer getTk4Allow() {
		return tk4Allow;
	}

	public void setTk4Allow(Integer tk4Allow) {
		this.tk4Allow = tk4Allow;
	}

	public Integer getTk5Allow() {
		return tk5Allow;
	}

	public void setTk5Allow(Integer tk5Allow) {
		this.tk5Allow = tk5Allow;
	}

	public Integer getTk6Allow() {
		return tk6Allow;
	}

	public void setTk6Allow(Integer tk6Allow) {
		this.tk6Allow = tk6Allow;
	}

	public Integer getTk7Allow() {
		return tk7Allow;
	}

	public void setTk7Allow(Integer tk7Allow) {
		this.tk7Allow = tk7Allow;
	}

	public Integer getTk8Allow() {
		return tk8Allow;
	}

	public void setTk8Allow(Integer tk8Allow) {
		this.tk8Allow = tk8Allow;
	}

	public Integer getTk9Allow() {
		return tk9Allow;
	}

	public void setTk9Allow(Integer tk9Allow) {
		this.tk9Allow = tk9Allow;
	}

	public Integer getTk10Allow() {
		return tk10Allow;
	}

	public void setTk10Allow(Integer tk10Allow) {
		this.tk10Allow = tk10Allow;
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

	public Integer getIsSplit() {
		return isSplit;
	}

	public void setIsSplit(Integer isSplit) {
		this.isSplit = isSplit;
	}

	public Integer getProjectEmployeeExpenseId() {
		return projectEmployeeExpenseId;
	}

	public void setProjectEmployeeExpenseId(Integer projectEmployeeExpenseId) {
		this.projectEmployeeExpenseId = projectEmployeeExpenseId;
	}

	public BigDecimal getTotalExpenses() {
		return totalExpenses;
	}

	public void setTotalExpenses(BigDecimal totalExpenses) {
		this.totalExpenses = totalExpenses;
	}

	public BigDecimal getTotalGross() {
		return totalGross;
	}

	public void setTotalGross(BigDecimal totalGross) {
		this.totalGross = totalGross;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public int getIsHomeState() {
		return isHomeState;
	}

	public void setIsHomeState(int isHomeState) {
		this.isHomeState = isHomeState;
	}

	public Integer getHomeStateLocationId() {
		return homeStateLocationId;
	}

	public void setHomeStateLocationId(Integer homeStateLocationId) {
		this.homeStateLocationId = homeStateLocationId;
	}

	public Integer getHomeStateProjectLocationId() {
		return homeStateProjectLocationId;
	}

	public void setHomeStateProjectLocationId(Integer homeStateProjectLocationId) {
		this.homeStateProjectLocationId = homeStateProjectLocationId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public int getIsActive() {
		return isActive;
	}

	public void setIsActive(int isActive) {
		this.isActive = isActive;
	}

	public String getProductionJobNumberDescription() {
		return productionJobNumberDescription;
	}

	public void setProductionJobNumberDescription(String productionJobNumberDescription) {
		this.productionJobNumberDescription = productionJobNumberDescription;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getRentalDays() {
		return rentalDays;
	}

	public void setRentalDays(String rentalDays) {
		this.rentalDays = rentalDays;
	}

	public String getExpenseItemId() {
		return expenseItemId;
	}

	public void setExpenseItemId(String expenseItemId) {
		this.expenseItemId = expenseItemId;
	}
}
