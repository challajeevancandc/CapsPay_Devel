package com.capspay.model.rules;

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
 * model for rules - Night Premium Detail
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name="NightPremiumDetail.getNightPremiumDetailListByNightPremium" , 
	                      query="SELECT n FROM NightPremiumDetail n WHERE n.deleted = 0 AND n.nightPremiumId = :nightPremiumId "
	                      		+ "ORDER BY n.calledToWorkBegin, n.calledToWorkEnd, n.workDayStartBegin, n.workDayStartEnd ")
})


@Entity
@Table(name = "Hg_Night_Premium_Detail")
public class NightPremiumDetail implements Serializable {

	private static final long serialVersionUID = -9100571399530959822L;

	public static final String GET_NIGHT_PREMIUM_DETAIL_LIST_BY_NIGHT_PREMIUM = "NightPremiumDetail.getNightPremiumDetailListByNightPremium";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Night_Premium_Detail_Id")
	private Integer nightPremiumDetailId;

	@Column(name = "Night_Premium_Id")
	private Integer nightPremiumId;

	@Column(name = "Called_To_Work_Begin")
	private String calledToWorkBegin;

	@Column(name = "Called_To_Work_End")
	private String calledToWorkEnd;

	@Column(name = "Work_Day_Start_Begin")
	private String workDayStartBegin;

	@Column(name = "Work_Day_Start_End")
	private String workDayStartEnd;

	@Column(name = "Premium_Percentage")
	private String premiumPercentage;

	@Column(name = "Is_Pay_On_1X_Only")
	private Integer payOn1xOnly;

	@Column(name = "Is_Pay_At_1X_Only")
	private Integer payAt1xOnly;

	@Column(name = "Is_Pay_Worked_Only")
	private Integer payWorkedOnly;

	@Column(name = "Is_Pay_On_Gold_Time")
	private Integer payOnGoldTime;

	@Column(name = "Max_Hourly_Rate")
	private String maximumHourlyRate;

	@Column(name = "Is_Incl_Travel_Am")
	private Integer includeTravelAM;

	@Column(name = "Is_Incl_Travel_Pm")
	private Integer includeTravelPM;

	@Column(name = "Is_Incl_Mkup_Am")
	private Integer includeMakeupAM;

	@Column(name = "Is_Incl_Mkup_Pm")
	private Integer includeMakeupPM;

	@Column(name = "Effective_Date")
	private Date effectiveDate;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getNightPremiumDetailId() {
		return nightPremiumDetailId;
	}

	public void setNightPremiumDetailId(Integer nightPremiumDetailId) {
		this.nightPremiumDetailId = nightPremiumDetailId;
	}

	public Integer getNightPremiumId() {
		return nightPremiumId;
	}

	public void setNightPremiumId(Integer nightPremiumId) {
		this.nightPremiumId = nightPremiumId;
	}

	public String getCalledToWorkBegin() {
		return calledToWorkBegin;
	}

	public void setCalledToWorkBegin(String calledToWorkBegin) {
		this.calledToWorkBegin = calledToWorkBegin;
	}

	public String getCalledToWorkEnd() {
		return calledToWorkEnd;
	}

	public void setCalledToWorkEnd(String calledToWorkEnd) {
		this.calledToWorkEnd = calledToWorkEnd;
	}

	public String getWorkDayStartBegin() {
		return workDayStartBegin;
	}

	public void setWorkDayStartBegin(String workDayStartBegin) {
		this.workDayStartBegin = workDayStartBegin;
	}

	public String getWorkDayStartEnd() {
		return workDayStartEnd;
	}

	public void setWorkDayStartEnd(String workDayStartEnd) {
		this.workDayStartEnd = workDayStartEnd;
	}

	public String getPremiumPercentage() {
		return premiumPercentage;
	}

	public void setPremiumPercentage(String premiumPercentage) {
		this.premiumPercentage = premiumPercentage;
	}

	public Integer getPayOn1xOnly() {
		return payOn1xOnly;
	}

	public void setPayOn1xOnly(Integer payOn1xOnly) {
		this.payOn1xOnly = payOn1xOnly;
	}

	public Integer getPayAt1xOnly() {
		return payAt1xOnly;
	}

	public void setPayAt1xOnly(Integer payAt1xOnly) {
		this.payAt1xOnly = payAt1xOnly;
	}

	public Integer getPayWorkedOnly() {
		return payWorkedOnly;
	}

	public void setPayWorkedOnly(Integer payWorkedOnly) {
		this.payWorkedOnly = payWorkedOnly;
	}

	public Integer getPayOnGoldTime() {
		return payOnGoldTime;
	}

	public void setPayOnGoldTime(Integer payOnGoldTime) {
		this.payOnGoldTime = payOnGoldTime;
	}

	public String getMaximumHourlyRate() {
		return maximumHourlyRate;
	}

	public void setMaximumHourlyRate(String maximumHourlyRate) {
		this.maximumHourlyRate = maximumHourlyRate;
	}

	public Integer getIncludeTravelAM() {
		return includeTravelAM;
	}

	public void setIncludeTravelAM(Integer includeTravelAM) {
		this.includeTravelAM = includeTravelAM;
	}

	public Integer getIncludeTravelPM() {
		return includeTravelPM;
	}

	public void setIncludeTravelPM(Integer includeTravelPM) {
		this.includeTravelPM = includeTravelPM;
	}

	public Integer getIncludeMakeupAM() {
		return includeMakeupAM;
	}

	public void setIncludeMakeupAM(Integer includeMakeupAM) {
		this.includeMakeupAM = includeMakeupAM;
	}

	public Integer getIncludeMakeupPM() {
		return includeMakeupPM;
	}

	public void setIncludeMakeupPM(Integer includeMakeupPM) {
		this.includeMakeupPM = includeMakeupPM;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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
