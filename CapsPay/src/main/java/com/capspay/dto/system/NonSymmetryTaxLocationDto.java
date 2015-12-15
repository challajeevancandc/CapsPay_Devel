package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class NonSymmetryTaxLocationDto implements Serializable {

	private static final long serialVersionUID = -9088552390920515745L;

	private Integer nonSymmetryTaxLocationId;
	private Integer nonSymmetryTaxId;
	private Integer locationId;
	private int locationLevel = 0;
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser; // syssecurityuserId
	private String taxTypeDescription;
	private String locationCode;
	private String locationName;
	private String locationState;
	private String userId; // login userId

	public Integer getNonSymmetryTaxLocationId() {
		return nonSymmetryTaxLocationId;
	}

	public void setNonSymmetryTaxLocationId(Integer nonSymmetryTaxLocationId) {
		this.nonSymmetryTaxLocationId = nonSymmetryTaxLocationId;
	}

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public int getLocationLevel() {
		return locationLevel;
	}

	public void setLocationLevel(int locationLevel) {
		this.locationLevel = locationLevel;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public String getTaxTypeDescription() {
		return taxTypeDescription;
	}

	public void setTaxTypeDescription(String taxTypeDescription) {
		this.taxTypeDescription = taxTypeDescription;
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

	public String getLocationState() {
		return locationState;
	}

	public void setLocationState(String locationState) {
		this.locationState = locationState;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
