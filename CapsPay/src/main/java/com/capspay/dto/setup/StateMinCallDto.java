package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

/**
 * Dto for client - State Minimum Call
 * 
 * @author varun.malempati
 * 
 */
public class StateMinCallDto implements Serializable {

	private static final long serialVersionUID = 2944619201974196739L;

	private Integer stateMinCallId;
	private Integer unionLocalId;
	private String unionId;
	private String stateCode;
	private Integer isActive;
	private Integer locationId;
	private String effectiveDate;
	private BigDecimal minCall;
	private String locationCode;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String message;

	public Integer getStateMinCallId() {
		return stateMinCallId;
	}

	public void setStateMinCallId(Integer stateMinCallId) {
		this.stateMinCallId = stateMinCallId;
	}
	
	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}
	
	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}
	
	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public BigDecimal getMinCall() {
		return minCall;
	}

	public void setMinCall(BigDecimal minCall) {
		this.minCall = minCall;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}
	
}
