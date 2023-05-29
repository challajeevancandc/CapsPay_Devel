package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ContractUnionScheduleOccupationDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Integer contractUnionScheduleOccupationId;
	private Integer contractUnionScheduleId;
	private String description;
	private String occupationCode;
	private BigDecimal guaranteeHours;
	private Integer guaranteeDays;
	private BigDecimal distantGuaranteeHours;
	private Integer distantGuaranteeDays;
	private String amOccCode;
	private Integer isCalcProdFee;
	private String workersCompensationTypeCode;
	private String workersCompensationFeeOverride;
	private String unionOccupationCode;
	private Integer isActive;
	private Integer isTalent;
	private Integer isAllowedForCorp;
	private Integer isExecutive;
	private Integer isNyMtf;
	private Integer isPresumedSalary;
	private BigDecimal presumedSalary;
	private Integer isFringeable;
	private Integer updateUser;
	private Integer updateCount;
	private Integer deleted;
	private Date updateDatetime;
	private String contractName;
	private String unionId;
	private String message = "";
	private String eeo1Code;
	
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
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getOccupationCode() {
		return occupationCode;
	}
	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}
	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}
	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}
	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}
	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}
	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}
	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}
	public Integer getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}
	public void setDistantGuaranteeDays(Integer distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}
	public String getAmOccCode() {
		return amOccCode;
	}
	public void setAmOccCode(String amOccCode) {
		this.amOccCode = amOccCode;
	}
	public Integer getIsCalcProdFee() {
		return isCalcProdFee;
	}
	public void setIsCalcProdFee(Integer isCalcProdFee) {
		this.isCalcProdFee = isCalcProdFee;
	}
	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}
	public void setWorkersCompensationTypeCode(String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}
	public String getWorkersCompensationFeeOverride() {
		return workersCompensationFeeOverride;
	}
	public void setWorkersCompensationFeeOverride(
			String workersCompensationFeeOverride) {
		this.workersCompensationFeeOverride = workersCompensationFeeOverride;
	}
	public String getUnionOccupationCode() {
		return unionOccupationCode;
	}
	public void setUnionOccupationCode(String unionOccupationCode) {
		this.unionOccupationCode = unionOccupationCode;
	}
	public Integer getIsActive() {
		return isActive;
	}
	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}
	public Integer getIsTalent() {
		return isTalent;
	}
	public void setIsTalent(Integer isTalent) {
		this.isTalent = isTalent;
	}
	public Integer getIsAllowedForCorp() {
		return isAllowedForCorp;
	}
	public void setIsAllowedForCorp(Integer isAllowedForCorp) {
		this.isAllowedForCorp = isAllowedForCorp;
	}
	public Integer getIsNyMtf() {
		return isNyMtf;
	}
	public void setIsNyMtf(Integer isNyMtf) {
		this.isNyMtf = isNyMtf;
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
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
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
	public Date getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public Integer getIsExecutive() {
		return isExecutive;
	}
	public void setIsExecutive(Integer isExecutive) {
		this.isExecutive = isExecutive;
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

	public String getEeo1Code() {
		return eeo1Code;
	}
	public void setEeo1Code(String eeo1Code) {
		this.eeo1Code = eeo1Code;
	}
	public Integer getIsFringeable() {
		return isFringeable;
	}
	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
	}	
}
