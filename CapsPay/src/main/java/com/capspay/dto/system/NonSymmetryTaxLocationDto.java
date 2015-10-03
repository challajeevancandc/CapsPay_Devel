package com.capspay.dto.system;

import java.io.Serializable;
import java.math.BigInteger;
import java.util.Date;

public class NonSymmetryTaxLocationDto implements Serializable {

	
	private static final long serialVersionUID = -9088552390920515745L;
	
	private BigInteger nonSymmetryTaxLocationId;
	private BigInteger nonSymmetryTaxId;
	private BigInteger locationId;
	private int locationLevel = 0;
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime;
	private BigInteger updateUser; // syssecurityuserId 
	private String description;
	private String locationCode;
	private String locationName;
	private String locationState;
	private String updateUserId; // login userId
	
	
	public BigInteger getNonSymmetryTaxLocationId() {
		return nonSymmetryTaxLocationId;
	}
	public void setNonSymmetryTaxLocationId(BigInteger nonSymmetryTaxLocationId) {
		this.nonSymmetryTaxLocationId = nonSymmetryTaxLocationId;
	}
	public BigInteger getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}
	public void setNonSymmetryTaxId(BigInteger nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}
	public BigInteger getLocationId() {
		return locationId;
	}
	public void setLocationId(BigInteger locationId) {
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
	public BigInteger getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(BigInteger updateUser) {
		this.updateUser = updateUser;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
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
	public String getUpdateUserId() {
		return updateUserId;
	}
	public void setUpdateUserId(String updateUserId) {
		this.updateUserId = updateUserId;
	}

}
