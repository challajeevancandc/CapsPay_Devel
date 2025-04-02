package com.capspay.model.timecard;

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
@Table(name = "tc_expense")
public class Expense implements Serializable {

	private static final long serialVersionUID = 1L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Timecard_Expense_Id")
	private Long timecardExpenseId;
	
	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;
	
	@Column(name = "Expense_Definition_Id")
	private Integer expenseDefinitionId;
	
	@Column(name = "client_prod_job_num_id")
	private Integer clientProdJobNumberId;
			
	@Column(name = "Tk1_Val")
	private String tk1Value;
	
	@Column(name = "Tk2_Val")
	private String tk2Value;
	
	@Column(name = "Tk3_Val")
	private String tk3Value;
	
	@Column(name = "Tk4_Val")
	private String tk4Value;
	
	@Column(name = "Tk5_Val")
	private String tk5Value;
	
	@Column(name = "Tk6_Val")
	private String tk6Value;
	
	@Column(name = "Tk7_Val")
	private String tk7Value;
	
	@Column(name = "Tk8_Val")
	private String tk8Value;
	
	@Column(name = "Tk9_Val")
	private String tk9Value;
	
	@Column(name = "Tk10_Val")
	private String tk10Value;
		
	@Column(name = "Expense_Date")
	private String expenseDate;
	
	@Column(name = "Expense_Rate")
	private BigDecimal expenseRate;
	
	@Column(name = "Location_Id")
	private Integer locationId;
	
	@Column(name = "Expense_Quantity")
	private BigDecimal expenseQuantity;
	
	@Column(name = "Expense_Amount")
	private BigDecimal expenseTaxable;
	
	@Column(name = "Expense_Location")
	private String expenseLocation;
	
	@Column(name = "Project_Location_Id")
	private Integer projectLocationId;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Is_Split")
	private Integer isSplit;
	
	@Column(name = "Pay_Type_Id")
	private Integer payTypeId;
	
	@Column(name = "Project_Employee_Expense_Id")
	private Integer projectEmployeeExpenseId;

	@Column(name = "Rental_Days",columnDefinition = "TEXT")
	private String rentalDays;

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

	public Integer getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Integer expenseDefinitionId) {
		this.expenseDefinitionId = expenseDefinitionId;
	}

	public Integer getClientProdJobNumberId() {
		return clientProdJobNumberId;
	}

	public void setClientProdJobNumberId(Integer clientProdJobNumberId) {
		this.clientProdJobNumberId = clientProdJobNumberId;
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

	public String getExpenseDate() {
		return expenseDate;
	}

	public void setExpenseDate(String expenseDate) {
		this.expenseDate = expenseDate;
	}

	public BigDecimal getExpenseRate() {
		return expenseRate;
	}

	public void setExpenseRate(BigDecimal expenseRate) {
		this.expenseRate = expenseRate;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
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

	public String getExpenseLocation() {
		return expenseLocation;
	}

	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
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

	public Integer getPayTypeId() {
		return payTypeId;
	}

	public void setPayTypeId(Integer payTypeId) {
		this.payTypeId = payTypeId;
	}

	public Integer getProjectEmployeeExpenseId() {
		return projectEmployeeExpenseId;
	}

	public void setProjectEmployeeExpenseId(Integer projectEmployeeExpenseId) {
		this.projectEmployeeExpenseId = projectEmployeeExpenseId;
	}

	public String getRentalDays() {
		return rentalDays;
	}

	public void setRentalDays(String rentalDays) {
		this.rentalDays = rentalDays;
	}
}

