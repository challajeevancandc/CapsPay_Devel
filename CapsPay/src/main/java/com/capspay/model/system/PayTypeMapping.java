package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "su_gross_mapping")
public class PayTypeMapping implements Serializable {

	private static final long serialVersionUID = 6965844964669010027L;
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idgross_mapping")
	private Long grossMappingId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "idUnionContract")
	private Long contractUnionId;

	@Column(name = "idSchedule")
	private Long contractUnionScheduleId;

	@Column(name = "idScheduleOccupation")
	private Long contractUnionScheduleOccupationId;

	@Column(name = "htg_pay_code")
	private String htgPayCode;

	@Column(name = "pay_type_code")
	private String payTypeCode;

	@Column(name = "sort_order")
	private Integer sortOrder;

	@Column(name = "meal_penalty")
	private Integer mealPenalty;

	@Column(name = "g_Mult")
	private Integer multiplier;

	@Column(name = "work_status_desc")
	private String workStatusDescription;

	@Column(name = "actual_work")
	private Integer actualWork;

	@Column(name = "pensionable")
	private Integer pensionable;

	@Column(name = "compable")
	private Integer compable;

	@Column(name = "billable")
	private Integer billable;

	@Column(name = "holidayable")
	private Integer holidayable;

	@Column(name = "vacationable")
	private Integer vacationable;

	@Column(name = "taxable")
	private Integer taxable;

	@Column(name = "on_prod")
	private Integer onProd;

	@Column(name = "day_number")
	private String dayNumber;

	@Column(name = "incl_gold_hrs_in_weekly_gty")
	private String includeGoldHrsInWeeklyGty;

	@Column(name = "not_null_count")
	private Integer notNullCount;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getGrossMappingId() {
		return grossMappingId;
	}

	public void setGrossMappingId(Long grossMappingId) {
		this.grossMappingId = grossMappingId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Long getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Long contractUnionScheduleOccupationId) {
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

	public Integer getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(Integer multiplier) {
		this.multiplier = multiplier;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

	public Integer getActualWork() {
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
	}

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

	public Integer getOnProd() {
		return onProd;
	}

	public void setOnProd(Integer onProd) {
		this.onProd = onProd;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
