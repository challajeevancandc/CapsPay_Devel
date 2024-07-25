package com.capspay.dto.setup;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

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

	private Integer contractId;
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
	private Integer isPrevWeekConsecDays;
	private Integer isSundayIsDay7;
	private Integer isCalcFringes;
	private Integer isDoesNotRequireHireLocations;
	private Integer isSameBumpOnPremiumDays;
	private Integer isNdbAllowed;
	private Integer isHalfDayAllowed;
	private Integer isForcePremOtBased10;
	private Integer isHideDriveTime;
	private Integer isNonUnion;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer deleted;
	private String message = EMPTY_STRING;
	private Integer isCopyContract;
	private Integer fromContractId;
	private String userId;
	private Integer contractTypeId;
	private Integer isSickTimeAccrual;
	private Integer isActive;
	private Integer isApplyProducersWeek;
	private Integer isDisplayEmployerContributions;
	private Integer isHideUnpaidTravel;
	private String dgaAgreemntCode;
	private Integer isHomePlan;
	private Integer isSOHApplies;
	private String scaleNotes;
	private String ruleNotes;
	private String fringeNotes;
	private String contractExpirationDate;
	private Integer isScaleWarning;

	private Integer isHideSickLeaveOnCheckStub;

	public Integer getContractId() {
		return contractId;
	}

	public Integer getIsPrevWeekConsecDays() {
		return isPrevWeekConsecDays;
	}

	public void setIsPrevWeekConsecDays(Integer isPrevWeekConsecDays) {
		this.isPrevWeekConsecDays = isPrevWeekConsecDays;
	}

	public Integer getIsSundayIsDay7() {
		return isSundayIsDay7;
	}

	public void setIsSundayIsDay7(Integer isSundayIsDay7) {
		this.isSundayIsDay7 = isSundayIsDay7;
	}

	public Integer getIsDoesNotRequireHireLocations() {
		return isDoesNotRequireHireLocations;
	}

	public void setIsDoesNotRequireHireLocations(Integer isDoesNotRequireHireLocations) {
		this.isDoesNotRequireHireLocations = isDoesNotRequireHireLocations;
	}

	public Integer getIsSameBumpOnPremiumDays() {
		return isSameBumpOnPremiumDays;
	}

	public void setIsSameBumpOnPremiumDays(Integer isSameBumpOnPremiumDays) {
		this.isSameBumpOnPremiumDays = isSameBumpOnPremiumDays;
	}

	public void setContractId(Integer contractId) {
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

	public Integer getIsNdbAllowed() {
		return isNdbAllowed;
	}

	public void setIsNdbAllowed(Integer isNdbAllowed) {
		this.isNdbAllowed = isNdbAllowed;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getIsCalcFringes() {
		return isCalcFringes;
	}

	public void setIsCalcFringes(Integer isCalcFringes) {
		this.isCalcFringes = isCalcFringes;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getFromContractId() {
		return fromContractId;
	}

	public void setFromContractId(Integer fromContractId) {
		this.fromContractId = fromContractId;
	}

	public Integer getIsCopyContract() {
		return isCopyContract;
	}

	public void setIsCopyContract(Integer isCopyContract) {
		this.isCopyContract = isCopyContract;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsApplyProducersWeek() {
		return isApplyProducersWeek;
	}

	public void setIsApplyProducersWeek(Integer isApplyProducersWeek) {
		this.isApplyProducersWeek = isApplyProducersWeek;
	}

	public Integer getIsDisplayEmployerContributions() {
		return isDisplayEmployerContributions;
	}

	public void setIsDisplayEmployerContributions(Integer isDisplayEmployerContributions) {
		this.isDisplayEmployerContributions = isDisplayEmployerContributions;
	}

	public Integer getIsHideUnpaidTravel() {
		return isHideUnpaidTravel;
	}

	public void setIsHideUnpaidTravel(Integer isHideUnpaidTravel) {
		this.isHideUnpaidTravel = isHideUnpaidTravel;
	}

	public String getDgaAgreemntCode() {
		return dgaAgreemntCode;
	}

	public void setDgaAgreemntCode(String dgaAgreemntCode) {
		this.dgaAgreemntCode = dgaAgreemntCode;
	}

	public Integer getIsHomePlan() {
		return isHomePlan;
	}

	public void setIsHomePlan(Integer isHomePlan) {
		this.isHomePlan = isHomePlan;
	}

	public Integer getIsSOHApplies() {
		return isSOHApplies;
	}

	public void setIsSOHApplies(Integer isSOHApplies) {
		this.isSOHApplies = isSOHApplies;
	}

	public String getScaleNotes() {
		return scaleNotes;
	}

	public void setScaleNotes(String scaleNotes) {
		this.scaleNotes = scaleNotes;
	}

	public String getRuleNotes() {
		return ruleNotes;
	}

	public void setRuleNotes(String ruleNotes) {
		this.ruleNotes = ruleNotes;
	}

	public String getFringeNotes() {
		return fringeNotes;
	}

	public void setFringeNotes(String fringeNotes) {
		this.fringeNotes = fringeNotes;
	}

	public String getContractExpirationDate() {
		return contractExpirationDate;
	}

	public void setContractExpirationDate(String contractExpirationDate) {
		this.contractExpirationDate = contractExpirationDate;
	}

	public Integer getIsScaleWarning() {
		return isScaleWarning;
	}

	public void setIsScaleWarning(Integer isScaleWarning) {
		this.isScaleWarning = isScaleWarning;
	}

	public Integer getIsHideSickLeaveOnCheckStub() {
		return isHideSickLeaveOnCheckStub;
	}

	public void setIsHideSickLeaveOnCheckStub(Integer isHideSickLeaveOnCheckStub) {
		this.isHideSickLeaveOnCheckStub = isHideSickLeaveOnCheckStub;
	}
}