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
	@NamedQuery(name="NightPremiumDetail.getNightPremiumDetailListByRules" , 
	                      query="SELECT npd FROM NightPremiumDetail npd WHERE npd.deleted = 0 ORDER BY calledToWorkBegin, calledToWorkEnd, workDayStartBegin, workDayStartEnd ")
})


@Entity
@Table(name = "hg_night_premium_detail")
public class NightPremiumDetail implements Serializable {

	private static final long serialVersionUID = -9100571399530959822L;
	
	public static final String GET_NIGHT_PREMIUM_DETAIL_LIST_BY_RULES = "NightPremiumDetail.getNightPremiumDetailListByRules";
	

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idnight_premium_detail")
	private Long id;

	@Column(name = "idnight_premium")
	private Long idnightPremium;

	@Column(name = "called_to_work_begin")
	private String calledToWorkBegin;

	@Column(name = "called_to_work_end")
	private String calledToWorkEnd;

	@Column(name = "work_day_start_begin")
	private String workDayStartBegin;

	@Column(name = "work_day_start_end")
	private String workDayStartEnd;

	@Column(name = "premium_percentage")
	private String premiumPercentage;

	@Column(name = "pay_on_1x_only")
	private Integer payOn1xOnly;

	@Column(name = "pay_at_1x_only")
	private Integer payAt1xOnly;

	@Column(name = "pay_worked_only")
	private Integer payWorkedOnly;

	@Column(name = "pay_on_gold_time")
	private Integer payOnGoldTime;

	@Column(name = "max_hourly_rate")
	private String maxHourlyRate;

	@Column(name = "incl_travel_AM")
	private Integer inclTravelAM;

	@Column(name = "incl_travel_PM")
	private Integer inclTravelPM;

	@Column(name = "incl_mkup_AM")
	private Integer inclMkupAM;

	@Column(name = "incl_mkup_PM")
	private Integer inclMkupPM;

	@Column(name = "effective_date")
	private Date effectiveDate;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public Long getIdnightPremium() {
		return idnightPremium;
	}

	public void setIdnightPremium(Long idnightPremium) {
		this.idnightPremium = idnightPremium;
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

	public String getMaxHourlyRate() {
		return maxHourlyRate;
	}

	public void setMaxHourlyRate(String maxHourlyRate) {
		this.maxHourlyRate = maxHourlyRate;
	}

	public Integer getInclTravelAM() {
		return inclTravelAM;
	}

	public void setInclTravelAM(Integer inclTravelAM) {
		this.inclTravelAM = inclTravelAM;
	}

	public Integer getInclTravelPM() {
		return inclTravelPM;
	}

	public void setInclTravelPM(Integer inclTravelPM) {
		this.inclTravelPM = inclTravelPM;
	}

	public Integer getInclMkupAM() {
		return inclMkupAM;
	}

	public void setInclMkupAM(Integer inclMkupAM) {
		this.inclMkupAM = inclMkupAM;
	}

	public Integer getInclMkupPM() {
		return inclMkupPM;
	}

	public void setInclMkupPM(Integer inclMkupPM) {
		this.inclMkupPM = inclMkupPM;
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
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

}
