package com.capspay.dto.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class PayTypeMappingDto implements Serializable {

	private static final long serialVersionUID = 5755918039753090776L;

	private Integer grossMappingId;
	private Integer contractId;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private Integer contractUnionScheduleOccupationId;
	private String htgPayCode;
	private String payTypeCode;
	private Integer sortOrder;
	private Integer mealPenalty;
	private BigDecimal multiplier = BigDecimal.ZERO;
	private String workStatusDescription;
	private Integer actualWork;
	private Integer pensionable;
	private Integer compable;
	private Integer billable;
	private Integer holidayable;
	private Integer vacationable;
	private Integer taxable;
	private String dayNumber;
	private String includeGoldHrsInWeeklyGty;
	private Integer notNullCount;
	private String contractName;
	private String scheduleName;
	private String occupation;
	private String occupationCode;
	private String unionId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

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

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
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

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getScheduleName() {
		return scheduleName;
	}

	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}

	public String getOccupation() {
		return occupation;
	}

	public void setOccupation(String occupation) {
		this.occupation = occupation;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
