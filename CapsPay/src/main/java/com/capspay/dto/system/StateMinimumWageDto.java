package com.capspay.dto.system;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;



/**
 * Dto for client - State Minimum Wages
 * 
 * @author pdevi
 * 
 */
public class StateMinimumWageDto implements Serializable {

	private static final long serialVersionUID = 2944619201974196739L;

	private Long stateMinimumWageId;
	private String stateCode;
	private Long locationId;
	private String effectiveDate;
	private BigDecimal minimumWage;
	private String locationCode;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private Boolean success = false;
	private String userId;
	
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
	public String getLocationCode() {
		return locationCode;
	}
	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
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
	public Boolean getSuccess() {
		return success;
	}
	public void setSuccess(Boolean success) {
		this.success = success;
	}
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
}
