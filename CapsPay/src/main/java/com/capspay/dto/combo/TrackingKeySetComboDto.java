package com.capspay.dto.combo;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class TrackingKeySetComboDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Integer trackingKeySetId;
	private String setName;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	
	
	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}
	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}
	public String getSetName() {
		return setName;
	}
	public void setSetName(String setName) {
		this.setName = setName;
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
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
