package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigDecimal;

public class ContractUnionScheduleOccupationComboDto implements Serializable {

	private static final long serialVersionUID = 5364554885551123330L;

	private Integer contractUnionScheduleOccupationId;
	private Integer contractUnionScheduleId;
	private String occupationCode;
	private String description;
	private Integer guaranteeDays;
	private BigDecimal guaranteeHours;
	private Integer distantGuaranteeDays;
	private BigDecimal distantGuaranteeHours;
	private String workZone;
	private BigDecimal scaleRate;
	private BigDecimal distantScaleRate;
	private BigDecimal hourlyScaleRate;
	private BigDecimal hourlyScaleOtRate;
	private BigDecimal distantHourlyScaleOtRate;
	private String rateUnits;
	private BigDecimal scaleProdFee;
	private String scaleProdFeeUnits;
	private BigDecimal distantScaleProdFee;
	private int deleted;
	private int updateCount;
	private Integer updateUser;

	private Integer isExemptIndicator;

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public Integer getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(Integer distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public BigDecimal getDistantScaleRate() {
		return distantScaleRate;
	}

	public void setDistantScaleRate(BigDecimal distantScaleRate) {
		this.distantScaleRate = distantScaleRate;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getHourlyScaleOtRate() {
		return hourlyScaleOtRate;
	}

	public void setHourlyScaleOtRate(BigDecimal hourlyScaleOtRate) {
		this.hourlyScaleOtRate = hourlyScaleOtRate;
	}

	public BigDecimal getDistantHourlyScaleOtRate() {
		return distantHourlyScaleOtRate;
	}

	public void setDistantHourlyScaleOtRate(BigDecimal distantHourlyScaleOtRate) {
		this.distantHourlyScaleOtRate = distantHourlyScaleOtRate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getScaleProdFee() {
		return scaleProdFee;
	}

	public void setScaleProdFee(BigDecimal scaleProdFee) {
		this.scaleProdFee = scaleProdFee;
	}

	public String getScaleProdFeeUnits() {
		return scaleProdFeeUnits;
	}

	public void setScaleProdFeeUnits(String scaleProdFeeUnits) {
		this.scaleProdFeeUnits = scaleProdFeeUnits;
	}

	public BigDecimal getDistantScaleProdFee() {
		return distantScaleProdFee;
	}

	public void setDistantScaleProdFee(BigDecimal distantScaleProdFee) {
		this.distantScaleProdFee = distantScaleProdFee;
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

	public Integer getIsExemptIndicator() {
		return isExemptIndicator;
	}

	public void setIsExemptIndicator(Integer isExemptIndicator) {
		this.isExemptIndicator = isExemptIndicator;
	}
}
