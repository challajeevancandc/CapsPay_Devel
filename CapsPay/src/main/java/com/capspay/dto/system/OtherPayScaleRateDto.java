package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class OtherPayScaleRateDto implements Serializable {

	private static final long serialVersionUID = -6359661402300835137L;

	private Integer otherPayScaleRateId;
	private Integer otherPayDefinitionId;
	private Integer contractId;
	private Double scaleRate;
	private Integer isAffectsOtRate;
	private Integer isAffectsNightPremium;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getOtherPayScaleRateId() {
		return otherPayScaleRateId;
	}

	public void setOtherPayScaleRateId(Integer otherPayScaleRateId) {
		this.otherPayScaleRateId = otherPayScaleRateId;
	}

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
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

	public Integer getIsAffectsNightPremium() {
		return isAffectsNightPremium;
	}

	public void setIsAffectsNightPremium(Integer isAffectsNightPremium) {
		this.isAffectsNightPremium = isAffectsNightPremium;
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
