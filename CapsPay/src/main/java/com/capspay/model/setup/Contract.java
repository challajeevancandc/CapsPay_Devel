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
 * model for set up contracts
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "Contract.getContractList",
				                 query = "SELECT c FROM Contract c WHERE c.deleted = 0  ORDER BY c.contractName , c.description "),
	@NamedQuery(name = "Contract.getContractComboList",
		                         query = "SELECT c FROM Contract c WHERE c.deleted = 0 ORDER BY c.contractName ") 
		
})

@Entity
@Table(name = "hg_contract")
public class Contract implements Serializable {

	private static final long serialVersionUID = -2747109586129976240L;
	
	public static final String GET_CONTRACT_LIST = "Contract.getContractList";
	public static final String GET_CONTRACT_COMBO_LIST = "Contract.getContractComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "contract_name")
	private String contractName;

	@Column(name = "description")
	private String description;

	@Column(name = "contract_type")
	private String contractType;

	@Column(name = "gold_time_supported")
	private Integer goldTimeSupported = 0;

	@Column(name = "time_rounding_day_mins")
	private Integer timeRoundingDayMins = 0;

	@Column(name = "time_rounding_punch_mins")
	private Integer timeRoundingPunchMins = 0;

	@Column(name = "ot_rounding_mins")
	private Integer otRoundingMins = 0;

	@Column(name = "travel_hours_min")
	private String travelHoursMin;

	@Column(name = "travel_hours_max")
	private String travelHoursMax;

	@Column(name = "am_contract_type")
	private String amContractType;

	@Column(name = "prev_wk_consec_days")
	private Integer isPrevWeekConsecDays = 0;

	@Column(name = "sunday_is_day_7")
	private Integer isSundayIsDay7 = 0;

	@Column(name = "calc_fringes")
	private Integer isCalcFringes = 0;

	@Column(name = "does_not_require_hire_locations")
	private Integer isDoesNotRequireHireLocations = 0;

	@Column(name = "same_bump_on_premium_day")
	private Integer isSameBumpOnPremiumDays = 0;

	@Column(name = "ndb_allowed")
	private Integer isNdbAllowed = 0;

	@Column(name = "is_half_day_allowed")
	private Integer isHalfDayAllowed = 0;

	@Column(name = "is_force_prem_ot_based_10")
	private Integer isForcePremOtBased10 = 0;

	@Column(name = "is_hide_drive_time")
	private Integer isHideDriveTime = 0;

	@Column(name = "is_non_union")
	private Integer isNonUnion = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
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

	public void setIsDoesNotRequireHireLocations(
			Integer isDoesNotRequireHireLocations) {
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
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}

	}

}
