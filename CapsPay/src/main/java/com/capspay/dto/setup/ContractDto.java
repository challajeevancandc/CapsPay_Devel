package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

/**
 * setup contract dto
 * 
 * @author pdevi
 * 
 */

public class ContractDto implements Serializable {

	private static final long serialVersionUID = -217819670432492557L;

	private Long contractId;
	private String contractName;
	private String description;
	private String contractType;
	private Integer goldTimeSupported;
	private Integer timeRoundingDayMins;
	private Integer timeRoundingPunchMins;
	private Integer otRoundingMins;
	private String travelHoursMin;
	private String travelHoursMax;
	private String amContractType;
	private Integer prevWkConsecDays = 0;
	private Integer sundayIsDay7 = 0;
	private Integer calcFringes = 0;
	private Integer doesNotRequireHireLocations = 0;
	private Integer sameBumpOnPremiumDays = 0;
	private Integer ndbAllowed = 0;
	private Integer isHalfDayAllowed = 0;
	private Integer isForcePremOtBased10 = 0;
	private Integer isHideDriveTime = 0;
	private Integer isNonUnion = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private Integer deleted = 0;
	private Boolean success = true;

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	
	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Integer getGoldTimeSupported() {
		return goldTimeSupported;
	}

	public void setGoldTimeSupported(Integer goldTimeSupported) {
		this.goldTimeSupported = goldTimeSupported;
	}

	public Integer getTimeRoundingDayMins() {
		return timeRoundingDayMins;
	}

	public void setTimeRoundingDayMins(Integer timeRoundingDayMins) {
		this.timeRoundingDayMins = timeRoundingDayMins;
	}

	public Integer getTimeRoundingPunchMins() {
		return timeRoundingPunchMins;
	}

	public void setTimeRoundingPunchMins(Integer timeRoundingPunchMins) {
		this.timeRoundingPunchMins = timeRoundingPunchMins;
	}

	public Integer getOtRoundingMins() {
		return otRoundingMins;
	}

	public void setOtRoundingMins(Integer otRoundingMins) {
		this.otRoundingMins = otRoundingMins;
	}

	public String getTravelHoursMin() {
		return travelHoursMin;
	}

	public void setTravelHoursMin(String travelHoursMin) {
		this.travelHoursMin = travelHoursMin;
	}

	public String getTravelHoursMax() {
		return travelHoursMax;
	}

	public void setTravelHoursMax(String travelHoursMax) {
		this.travelHoursMax = travelHoursMax;
	}

	public String getAmContractType() {
		return amContractType;
	}

	public void setAmContractType(String amContractType) {
		this.amContractType = amContractType;
	}

	public Integer getPrevWkConsecDays() {
		return prevWkConsecDays;
	}

	public void setPrevWkConsecDays(Integer prevWkConsecDays) {
		this.prevWkConsecDays = prevWkConsecDays;
	}

	public Integer getSundayIsDay7() {
		return sundayIsDay7;
	}

	public void setSundayIsDay7(Integer sundayIsDay7) {
		this.sundayIsDay7 = sundayIsDay7;
	}

	public Integer getCalcFringes() {
		return calcFringes;
	}

	public void setCalcFringes(Integer calcFringes) {
		this.calcFringes = calcFringes;
	}

	public Integer getDoesNotRequireHireLocations() {
		return doesNotRequireHireLocations;
	}

	public void setDoesNotRequireHireLocations(
			Integer doesNotRequireHireLocations) {
		this.doesNotRequireHireLocations = doesNotRequireHireLocations;
	}

	public Integer getSameBumpOnPremiumDays() {
		return sameBumpOnPremiumDays;
	}

	public void setSameBumpOnPremiumDays(Integer sameBumpOnPremiumDays) {
		this.sameBumpOnPremiumDays = sameBumpOnPremiumDays;
	}

	public Integer getNdbAllowed() {
		return ndbAllowed;
	}

	public void setNdbAllowed(Integer ndbAllowed) {
		this.ndbAllowed = ndbAllowed;
	}

	public Integer getIsHalfDayAllowed() {
		return isHalfDayAllowed;
	}

	public void setIsHalfDayAllowed(Integer isHalfDayAllowed) {
		this.isHalfDayAllowed = isHalfDayAllowed;
	}

	public Integer getIsForcePremOtBased10() {
		return isForcePremOtBased10;
	}

	public void setIsForcePremOtBased10(Integer isForcePremOtBased10) {
		this.isForcePremOtBased10 = isForcePremOtBased10;
	}

	public Integer getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public Integer getIsNonUnion() {
		return isNonUnion;
	}

	public void setIsNonUnion(Integer isNonUnion) {
		this.isNonUnion = isNonUnion;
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

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
}
