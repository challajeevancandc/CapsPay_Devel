package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigDecimal;

public class ContractUnionScheduleComboDto implements Serializable {

	private static final long serialVersionUID = 5060184953300341940L;

	private Integer contractUnionScheduleId;
	private String scheduleCode;
	private String scheduleName;
	private BigDecimal guaranteeHours;
	private int guaranteeDays;
	private BigDecimal distantGuaranteeHours;
	private int distantGuaranteeDays;
	private Integer contractUnionId;
	private int isExemptInd;
	private int isUseScaleOTRate;
	private int isPayProdFee;
	private int isHideGuaranteeHours;
	private int isDisallowPayHourlyOnTimeCard;
	private int isDisallowPayDailyOnTimeCard;
	private int isDisallowPayWeeklyOnTimeCard;
	private int isDisallowPayHourlyGuaranteesOnTimeCard;
	private int deleted;
	private int updateCount;
	private Integer updateUser;
	private Integer timeCardTypeId;

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}

	public String getScheduleName() {
		return scheduleName;
	}

	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public int getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(int guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public int getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(int distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public int getIsExemptInd() {
		return isExemptInd;
	}

	public void setIsExemptInd(int isExemptInd) {
		this.isExemptInd = isExemptInd;
	}

	public int getIsUseScaleOTRate() {
		return isUseScaleOTRate;
	}

	public void setIsUseScaleOTRate(int isUseScaleOTRate) {
		this.isUseScaleOTRate = isUseScaleOTRate;
	}

	public int getIsPayProdFee() {
		return isPayProdFee;
	}

	public void setIsPayProdFee(int isPayProdFee) {
		this.isPayProdFee = isPayProdFee;
	}

	public int getIsHideGuaranteeHours() {
		return isHideGuaranteeHours;
	}

	public void setIsHideGuaranteeHours(int isHideGuaranteeHours) {
		this.isHideGuaranteeHours = isHideGuaranteeHours;
	}

	public int getIsDisallowPayHourlyOnTimeCard() {
		return isDisallowPayHourlyOnTimeCard;
	}

	public void setIsDisallowPayHourlyOnTimeCard(
			int isDisallowPayHourlyOnTimeCard) {
		this.isDisallowPayHourlyOnTimeCard = isDisallowPayHourlyOnTimeCard;
	}

	public int getIsDisallowPayDailyOnTimeCard() {
		return isDisallowPayDailyOnTimeCard;
	}

	public void setIsDisallowPayDailyOnTimeCard(int isDisallowPayDailyOnTimeCard) {
		this.isDisallowPayDailyOnTimeCard = isDisallowPayDailyOnTimeCard;
	}

	public int getIsDisallowPayWeeklyOnTimeCard() {
		return isDisallowPayWeeklyOnTimeCard;
	}

	public void setIsDisallowPayWeeklyOnTimeCard(
			int isDisallowPayWeeklyOnTimeCard) {
		this.isDisallowPayWeeklyOnTimeCard = isDisallowPayWeeklyOnTimeCard;
	}

	public int getIsDisallowPayHourlyGuaranteesOnTimeCard() {
		return isDisallowPayHourlyGuaranteesOnTimeCard;
	}

	public void setIsDisallowPayHourlyGuaranteesOnTimeCard(
			int isDisallowPayHourlyGuaranteesOnTimeCard) {
		this.isDisallowPayHourlyGuaranteesOnTimeCard = isDisallowPayHourlyGuaranteesOnTimeCard;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getTimeCardTypeId() {
		return timeCardTypeId;
	}

	public void setTimeCardTypeId(Integer timeCardTypeId) {
		this.timeCardTypeId = timeCardTypeId;
	}

}
