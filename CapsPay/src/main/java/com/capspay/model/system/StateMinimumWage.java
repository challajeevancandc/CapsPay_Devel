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
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;


/**
 * model for System - State Minimum Wages
 * 
 * @author pdevi
 * 
 */


@NamedQueries({
	@NamedQuery(name = "StateMinimumWage.getStateMinimumWageList", 
			query = "SELECT b FROM StateMinimumWage b WHERE b.deleted = 0")
})

@Entity
@Table(name = "hg_state_min_wage")
public class StateMinimumWage implements Serializable {

	private static final long serialVersionUID = 1895165035307143804L;
	
	public static String GET_STATE_MINIMUM_WAGES_LIST = "StateMinimumWage.getStateMinimumWageList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idState_min_wage")
	private Long stateMinimumWageId;
	
	@Column(name = "state_code")
	private String stateCode;
	
	@Column(name = "idLocation")
	private Long locationId;
	
	@Column(name = "effective_date")
	private String effectiveDate;
	
	@Column(name = "min_wage", precision = 9, scale = 2) 
	private BigDecimal minimumWage;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idLocation", updatable = false, insertable = false, nullable = true)
	Location locationObj;

	public Long getStateMinimumWageId() {
		return stateMinimumWageId;
	}

	public void setStateMinimumWageId(Long stateMinimumWageId) {
		this.stateMinimumWageId = stateMinimumWageId;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Location getLocationObj() {
		return locationObj;
	}

	public void setLocationObj(Location locationObj) {
		this.locationObj = locationObj;
	}
	

}
