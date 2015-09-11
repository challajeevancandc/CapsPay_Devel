package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class OtherPayScaleRateDto implements Serializable {

	private static final long serialVersionUID = -6359661402300835137L;

	private Long otherPayScaleRateId;
	private Long otherPayDefinitionId;
	private Long contractId;
	private Double scaleRate;
	private Integer isAffectsOtRate;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;

	public Long getOtherPayScaleRateId() {
		return otherPayScaleRateId;
	}

	public void setOtherPayScaleRateId(Long otherPayScaleRateId) {
		this.otherPayScaleRateId = otherPayScaleRateId;
	}

	public Long getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Long otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Double getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(Double scaleRate) {
		this.scaleRate = scaleRate;
	}

	public Integer getIsAffectsOtRate() {
		return isAffectsOtRate;
	}

	public void setIsAffectsOtRate(Integer isAffectsOtRate) {
		this.isAffectsOtRate = isAffectsOtRate;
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
