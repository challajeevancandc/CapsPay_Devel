package com.capspay.dto.batch;

import java.io.Serializable;
import java.math.BigDecimal;

public class HourTimecardDto implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = -1985404879250899532L;

	private String workStartDate;

	private String workEndDate;

	private String workLocation;

	private Integer locationId;

	private Integer isSickTimeAccrual;

	private Integer timecardHeaderId;

	private Integer contractId;

	private Integer contractUnionId;

	private Integer contractUnionScheduleId;

	private Integer contractUnionScheduleOccupationId;

	private Integer isHideRate;

	private Integer isOverrideSickTimeHours;

	private BigDecimal calculateRate;

	private BigDecimal payUnits;

	private String payType;

	private String payTypeDescription;

	private BigDecimal scale;

	private BigDecimal payAmount;

	private Integer isOverrideAmount;

	private BigDecimal pensionHours;

	private BigDecimal sickTimeHours;

	private String tk1;

	private String tk2;

	private String tk3;

	private String tk4;

	private String tk5;

	private String tk6;

	private String tk7;

	private String tk8;

	private String tk9;

	private String tk10;

	private Integer clientProductionJobNumberId;

	private String productionJobNumber;

	private Integer workZoneId;

	private Integer isProduction;

	private String voucherNumber;

	private Integer workStatusId;

	private Integer day;

	private Integer updateCount;

	private String updateUser;

	private String expenseLocation;

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getWorkLocation() {
		return workLocation;
	}

	public void setWorkLocation(String workLocation) {
		this.workLocation = workLocation;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Integer timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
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

	public Integer getIsHideRate() {
		return isHideRate;
	}

	public void setIsHideRate(Integer isHideRate) {
		this.isHideRate = isHideRate;
	}

	public Integer getIsOverrideSickTimeHours() {
		return isOverrideSickTimeHours;
	}

	public void setIsOverrideSickTimeHours(Integer isOverrideSickTimeHours) {
		this.isOverrideSickTimeHours = isOverrideSickTimeHours;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public BigDecimal getPayUnits() {
		return payUnits;
	}

	public void setPayUnits(BigDecimal payUnits) {
		this.payUnits = payUnits;
	}

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
	}

	public String getPayTypeDescription() {
		return payTypeDescription;
	}

	public void setPayTypeDescription(String payTypeDescription) {
		this.payTypeDescription = payTypeDescription;
	}

	public BigDecimal getScale() {
		return scale;
	}

	public void setScale(BigDecimal scale) {
		this.scale = scale;
	}

	public BigDecimal getPayAmount() {
		return payAmount;
	}

	public void setPayAmount(BigDecimal payAmount) {
		this.payAmount = payAmount;
	}

	public Integer getIsOverrideAmount() {
		return isOverrideAmount;
	}

	public void setIsOverrideAmount(Integer isOverrideAmount) {
		this.isOverrideAmount = isOverrideAmount;
	}

	public BigDecimal getPensionHours() {
		return pensionHours;
	}

	public void setPensionHours(BigDecimal pensionHours) {
		this.pensionHours = pensionHours;
	}

	public BigDecimal getSickTimeHours() {
		return sickTimeHours;
	}

	public void setSickTimeHours(BigDecimal sickTimeHours) {
		this.sickTimeHours = sickTimeHours;
	}

	public String getTk1() {
		return tk1;
	}

	public void setTk1(String tk1) {
		this.tk1 = tk1;
	}

	public String getTk2() {
		return tk2;
	}

	public void setTk2(String tk2) {
		this.tk2 = tk2;
	}

	public String getTk3() {
		return tk3;
	}

	public void setTk3(String tk3) {
		this.tk3 = tk3;
	}

	public String getTk4() {
		return tk4;
	}

	public void setTk4(String tk4) {
		this.tk4 = tk4;
	}

	public String getTk5() {
		return tk5;
	}

	public void setTk5(String tk5) {
		this.tk5 = tk5;
	}

	public String getTk6() {
		return tk6;
	}

	public void setTk6(String tk6) {
		this.tk6 = tk6;
	}

	public String getTk7() {
		return tk7;
	}

	public void setTk7(String tk7) {
		this.tk7 = tk7;
	}

	public String getTk8() {
		return tk8;
	}

	public void setTk8(String tk8) {
		this.tk8 = tk8;
	}

	public String getTk9() {
		return tk9;
	}

	public void setTk9(String tk9) {
		this.tk9 = tk9;
	}

	public String getTk10() {
		return tk10;
	}

	public void setTk10(String tk10) {
		this.tk10 = tk10;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(String productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
	}

	public Integer getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Integer workZoneId) {
		this.workZoneId = workZoneId;
	}

	public Integer getIsProduction() {
		return isProduction;
	}

	public void setIsProduction(Integer isProduction) {
		this.isProduction = isProduction;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
	}

	public Integer getDay() {
		return day;
	}

	public void setDay(Integer day) {
		this.day = day;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public String getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(String updateUser) {
		this.updateUser = updateUser;
	}

	public String getExpenseLocation() {
		return expenseLocation;
	}

	public void setExpenseLocation(String expenseLocation) {
		this.expenseLocation = expenseLocation;
	}
}
