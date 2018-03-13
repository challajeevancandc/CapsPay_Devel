package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class OtherPayDefinitionDto implements Serializable {

	private static final long serialVersionUID = 6930228007874833527L;

	private Integer otherPayDefinitionId;
	private String otherPayCode;
	private String description;
	private String otherPayDescription;
	private String amPayCode;
	private Double scaleRate;
	private Integer isAffectsOtRate;
	private Integer isAffectsNightPremium;
	private Integer isPayUsingOccScaleRate;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer isSupplementalPay;
	private String userId;

	private List<OtherPayScaleRateDto> otherPayScaleRateList;

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
	}

	public String getOtherPayCode() {
		return otherPayCode;
	}

	public void setOtherPayCode(String otherPayCode) {
		this.otherPayCode = otherPayCode;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getOtherPayDescription() {
		return otherPayDescription;
	}

	public void setOtherPayDescription(String otherPayDescription) {
		this.otherPayDescription = otherPayDescription;
	}

	public String getAmPayCode() {
		return amPayCode;
	}

	public void setAmPayCode(String amPayCode) {
		this.amPayCode = amPayCode;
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

	public Integer getIsPayUsingOccScaleRate() {
		return isPayUsingOccScaleRate;
	}

	public void setIsPayUsingOccScaleRate(Integer isPayUsingOccScaleRate) {
		this.isPayUsingOccScaleRate = isPayUsingOccScaleRate;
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

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public List<OtherPayScaleRateDto> getOtherPayScaleRateList() {
		return otherPayScaleRateList;
	}

	public void setOtherPayScaleRateList(
			List<OtherPayScaleRateDto> otherPayScaleRateList) {
		this.otherPayScaleRateList = otherPayScaleRateList;
	}
}
