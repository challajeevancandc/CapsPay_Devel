package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class PayTypeMappingDto implements Serializable {

	private static final long serialVersionUID = 5755918039753090776L;

	private Long grossMappingId;
	private Long contractId;
	private Long contractUnionId;
	private Long contractUnionScheduleId;
	private Long contractUnionScheduleOccupationId;
	private String htgPayCode;
	private String payTypeCode;
	private Integer sortOrder;
	private Integer mealPenalty;
	private Integer multiplier;
	private String workStatusDescription;
	private Integer actualWork;
	private Integer pensionable;
	private Integer compable;
	private Integer billable;
	private Integer holidayable;
	private Integer vacationable;
	private Integer taxable;
	private Integer onProd;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
