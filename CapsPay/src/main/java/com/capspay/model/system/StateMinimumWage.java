package com.capspay.model.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.OneToOne;
import javax.persistence.Table;


/**
 * 
 * @author pdevi
 * 
 */

@Entity
@Table(name = "Hg_State_Min_Wage")
public class StateMinimumWage implements Serializable {

	private static final long serialVersionUID = 1895165035307143804L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "State_Min_Wage_Id")
	private Integer stateMinimumWageId;
	
	@Column(name = "State_Code")
	private String stateCode;
	
	@Column(name = "Location_Id")
	private Integer locationId;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Min_Wage", precision = 9, scale = 2) 
	private BigDecimal minimumWage;

	@Column(name = "Daily_Min_Wage_Exempt", precision = 9, scale = 2)
	private BigDecimal dailyMinWageExempt;

	@Column(name = "Weekly_Min_Wage_Exempt", precision = 9, scale = 2)
	private BigDecimal weeklyMinWageExempt;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Location_Id", updatable = false, insertable = false, nullable = true)
	Location locationObj;

	public Integer getStateMinimumWageId() {
		return stateMinimumWageId;
	}

	public void setStateMinimumWageId(Integer stateMinimumWageId) {
		this.stateMinimumWageId = stateMinimumWageId;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getMinimumWage() {
		return minimumWage;
	}

	public void setMinimumWage(BigDecimal minimumWage) {
		this.minimumWage = minimumWage;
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

	public Location getLocationObj() {
		return locationObj;
	}

	public void setLocationObj(Location locationObj) {
		this.locationObj = locationObj;
	}
	

	public BigDecimal getDailyMinWageExempt() {
		return dailyMinWageExempt;
	}

	public void setDailyMinWageExempt(BigDecimal dailyMinWageExempt) {
		this.dailyMinWageExempt = dailyMinWageExempt;
	}

	public BigDecimal getWeeklyMinWageExempt() {
		return weeklyMinWageExempt;
	}

	public void setWeeklyMinWageExempt(BigDecimal weeklyMinWageExempt) {
		this.weeklyMinWageExempt = weeklyMinWageExempt;
	}

}
