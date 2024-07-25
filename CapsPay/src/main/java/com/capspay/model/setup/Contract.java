package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "Contract.getContractComboList",
		                         query = "SELECT c FROM Contract c WHERE c.deleted = 0 ORDER BY c.contractName ") 
		
})

@Entity
@Table(name = "Hg_Contract")
public class Contract implements Serializable {

	private static final long serialVersionUID = -2747109586129976240L;

	public static final String GET_CONTRACT_COMBO_LIST = "Contract.getContractComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Contract_Name")
	private String contractName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Is_Gold_Time_Supported")
	private Integer goldTimeSupported;

	@Column(name = "Time_Rounding_Day_Mins")
	private Integer timeRoundingDayMins;

	@Column(name = "Time_Rounding_Punch_Mins")
	private Integer timeRoundingPunchMins;

	@Column(name = "Ot_Rounding_Mins")
	private Integer otRoundingMins;

	@Column(name = "Travel_Hours_Min")
	private String travelHoursMin;

	@Column(name = "Travel_Hours_Max")
	private String travelHoursMax;

	@Column(name = "Am_Contract_Type")
	private String amContractType;

	@Column(name = "Is_Prev_Wk_Consec_Days")
	private Integer isPrevWeekConsecDays;

	@Column(name = "Is_Sunday_Is_Day_7")
	private Integer isSundayIsDay7;

	@Column(name = "Is_Calc_Fringes")
	private Integer isCalcFringes;

	@Column(name = "Is_Hire_Locations_Not_Required")
	private Integer isDoesNotRequireHireLocations;

	@Column(name = "Is_Same_Bump_On_Premium_Day")
	private Integer isSameBumpOnPremiumDays;

	@Column(name = "Is_Ndb_Allowed")
	private Integer isNdbAllowed;

	@Column(name = "Is_Half_Day_Allowed")
	private Integer isHalfDayAllowed;

	@Column(name = "Is_Force_Prem_Ot_Based_10")
	private Integer isForcePremOtBased10;

	@Column(name = "Is_Hide_Drive_Time")
	private Integer isHideDriveTime;

	@Column(name = "Is_Non_Union")
	private Integer isNonUnion;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Sick_Time_Accrual")
	private Integer isSickTimeAccrual;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Apply_Producers_Week")
	private Integer isApplyProducersWeek;
	
	@Column(name = "Is_Display_Employer_Contributions")
	private Integer isDisplayEmployerContributions;
	
	@Column(name = "Is_Hide_Unpaid_Travel")
	private Integer isHideUnpaidTravel;
	
	@Column(name = "DGA_Agreement_Code")
	private String dgaAgreemntCode;
	
	@Column(name = "Is_Home_Plan")
	private Integer isHomePlan;
	
	@Column(name = "Is_Soh_Applies")
	private Integer isSOHApplies;
	
	@Column(name = "Scale_Notes")
	private String scaleNotes;
	
	@Column(name = "Rule_Notes")
	private String ruleNotes;
	
	@Column(name = "Fringe_Notes")
	private String fringeNotes;
	
	@Column(name = "Contract_Expiration_Date")
	private String contractExpirationDate;
	
	@Column(name = "Is_At_Scale")
	private Integer isScaleWarning;

	@Column(name = "is_Hide_Sick_Leave_on_check_stub")
	private Integer isHideSickLeaveOnCheckStub;

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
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

	public Integer getIsCalcFringes() {
		return isCalcFringes;
	}

	public void setIsCalcFringes(Integer isCalcFringes) {
		this.isCalcFringes = isCalcFringes;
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

	public Integer getIsNdbAllowed() {
		return isNdbAllowed;
	}

	public void setIsNdbAllowed(Integer isNdbAllowed) {
		this.isNdbAllowed = isNdbAllowed;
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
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