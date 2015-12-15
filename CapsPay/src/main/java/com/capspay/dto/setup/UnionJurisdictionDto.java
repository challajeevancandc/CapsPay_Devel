package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class UnionJurisdictionDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 506994981200537915L;
	
	private Integer unionJurisdictionId;
	private String locationCode;
	private String locationName;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	public Integer getUnionJurisdictionId() {
		return unionJurisdictionId;
	}
	public void setUnionJurisdictionId(Integer unionJurisdictionId) {
		this.unionJurisdictionId = unionJurisdictionId;
	}
	public String getLocationCode() {
		return locationCode;
	}
	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}
	public String getLocationName() {
		return locationName;
	}
	public void setLocationName(String locationName) {
		this.locationName = locationName;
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
