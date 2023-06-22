package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ContractUnionScheduleOccupationScaleDto implements Serializable {

	private static final long serialVersionUID = 499241614055488154L;

	private Integer contractUnionScheduleOccupationScaleId;
	private Integer contractUnionScheduleOccupationId;
	private String prod;
	private String contractType;
	private BigDecimal scaleRate;
	private BigDecimal distantScaleRate;
	private String rateUnits;
	private BigDecimal hourlyScaleRate;
	private BigDecimal distantHourlyScaleRate;
	private BigDecimal benefitHourlyScaleRate;
	private BigDecimal hourlyScaleOtRate;
	private BigDecimal distantHourlyScaleOtRate;
	private BigDecimal scaleProdFee;
	private BigDecimal distantScaleProdFee;
	private String scaleProdFeeUnits;
	private String effectiveDate;
	private Date importDatetime;
	private String importFileName;
	private Integer isPresumedSalary;
	private BigDecimal presumedSalary;	
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer contractTypeId;
	
	// Used for Export
	private String contractName;
	private String unionId;
	private String scheduleCode;
	private String occCode;
	

	public Integer getContractUnionScheduleOccupationScaleId() {
		return contractUnionScheduleOccupationScaleId;
	}

	public void setContractUnionScheduleOccupationScaleId(
			Integer contractUnionScheduleOccupationScaleId) {
		this.contractUnionScheduleOccupationScaleId = contractUnionScheduleOccupationScaleId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getProd() {
		return prod;
	}

	public void setProd(String prod) {
		this.prod = prod;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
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

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getDistantHourlyScaleRate() {
		return distantHourlyScaleRate;
	}

	public void setDistantHourlyScaleRate(BigDecimal distantHourlyScaleRate) {
		this.distantHourlyScaleRate = distantHourlyScaleRate;
	}

	public BigDecimal getBenefitHourlyScaleRate() {
		return benefitHourlyScaleRate;
	}

	public void setBenefitHourlyScaleRate(BigDecimal benefitHourlyScaleRate) {
		this.benefitHourlyScaleRate = benefitHourlyScaleRate;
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

	public BigDecimal getScaleProdFee() {
		return scaleProdFee;
	}

	public void setScaleProdFee(BigDecimal scaleProdFee) {
		this.scaleProdFee = scaleProdFee;
	}

	public BigDecimal getDistantScaleProdFee() {
		return distantScaleProdFee;
	}

	public void setDistantScaleProdFee(BigDecimal distantScaleProdFee) {
		this.distantScaleProdFee = distantScaleProdFee;
	}

	public String getScaleProdFeeUnits() {
		return scaleProdFeeUnits;
	}

	public void setScaleProdFeeUnits(String scaleProdFeeUnits) {
		this.scaleProdFeeUnits = scaleProdFeeUnits;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getImportDatetime() {
		return importDatetime;
	}

	public void setImportDatetime(Date importDatetime) {
		this.importDatetime = importDatetime;
	}

	public String getImportFileName() {
		return importFileName;
	}

	public void setImportFileName(String importFileName) {
		this.importFileName = importFileName;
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getScheduleCode() {
		return scheduleCode;
	}

	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}

	public String getOccCode() {
		return occCode;
	}

	public void setOccCode(String occCode) {
		this.occCode = occCode;
	}

	public Integer getIsPresumedSalary() {
		return isPresumedSalary;
	}

	public void setIsPresumedSalary(Integer isPresumedSalary) {
		this.isPresumedSalary = isPresumedSalary;
	}

	public BigDecimal getPresumedSalary() {
		return presumedSalary;
	}

	public void setPresumedSalary(BigDecimal presumedSalary) {
		this.presumedSalary = presumedSalary;
	}

}
