package com.capspay.model.system;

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
@Table(name = "su_paytype_mapping")
public class PayTypeMapping implements Serializable {

	private static final long serialVersionUID = 6965844964669010027L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Gross_Mapping_Id")
	private Integer grossMappingId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "Htg_Pay_Code")
	private String htgPayCode;

	@Column(name = "Pay_Type_Code")
	private String payTypeCode;

	@Column(name = "Sort_Order")
	private Integer sortOrder;

	@Column(name = "Meal_Penalty")
	private Integer mealPenalty;

	@Column(name = "G_Mult")
	private BigDecimal multiplier;

	@Column(name = "Work_Status_Desc")
	private String workStatusDescription;

/*	@Column(name = "actual_work")
	private Integer actualWork;

	@Column(name = "pensionable")
	private Integer pensionable;*/

	@Column(name = "Is_Compable")
	private Integer compable;

	@Column(name = "Is_Billable")
	private Integer billable;

	@Column(name = "Is_Holidayable")
	private Integer holidayable;

	@Column(name = "Is_Vacationable")
	private Integer vacationable;

	@Column(name = "Is_Taxable")
	private Integer taxable;

	@Column(name = "Day_Number")
	private String dayNumber;

	@Column(name = "Incl_Gold_Hrs_In_Weekly_Gty")
	private String includeGoldHrsInWeeklyGty;

	@Column(name = "Not_Null_Count")
	private Integer notNullCount;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getGrossMappingId() {
		return grossMappingId;
	}

	public void setGrossMappingId(Integer grossMappingId) {
		this.grossMappingId = grossMappingId;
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

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getHtgPayCode() {
		return htgPayCode;
	}

	public void setHtgPayCode(String htgPayCode) {
		this.htgPayCode = htgPayCode;
	}

	public String getPayTypeCode() {
		return payTypeCode;
	}

	public void setPayTypeCode(String payTypeCode) {
		this.payTypeCode = payTypeCode;
	}

	public Integer getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(Integer sortOrder) {
		this.sortOrder = sortOrder;
	}

	public Integer getMealPenalty() {
		return mealPenalty;
	}

	public void setMealPenalty(Integer mealPenalty) {
		this.mealPenalty = mealPenalty;
	}

	public BigDecimal getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

/*	public Integer getActualWork() {
		return actualWork;
	}

	public void setActualWork(Integer actualWork) {
		this.actualWork = actualWork;
	}

	public Integer getPensionable() {
		return pensionable;
	}

	public void setPensionable(Integer pensionable) {
		this.pensionable = pensionable;
	}*/

	public Integer getCompable() {
		return compable;
	}

	public void setCompable(Integer compable) {
		this.compable = compable;
	}

	public Integer getBillable() {
		return billable;
	}

	public void setBillable(Integer billable) {
		this.billable = billable;
	}

	public Integer getHolidayable() {
		return holidayable;
	}

	public void setHolidayable(Integer holidayable) {
		this.holidayable = holidayable;
	}

	public Integer getVacationable() {
		return vacationable;
	}

	public void setVacationable(Integer vacationable) {
		this.vacationable = vacationable;
	}

	public Integer getTaxable() {
		return taxable;
	}

	public void setTaxable(Integer taxable) {
		this.taxable = taxable;
	}

	public String getDayNumber() {
		return dayNumber;
	}

	public void setDayNumber(String dayNumber) {
		this.dayNumber = dayNumber;
	}

	public String getIncludeGoldHrsInWeeklyGty() {
		return includeGoldHrsInWeeklyGty;
	}

	public void setIncludeGoldHrsInWeeklyGty(String includeGoldHrsInWeeklyGty) {
		this.includeGoldHrsInWeeklyGty = includeGoldHrsInWeeklyGty;
	}

	public Integer getNotNullCount() {
		return notNullCount;
	}

	public void setNotNullCount(Integer notNullCount) {
		this.notNullCount = notNullCount;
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

}
