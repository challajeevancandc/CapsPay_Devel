package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

import com.capspay.model.system.Location;

public class ContractWorkLocationDto implements Serializable {

	private static final long serialVersionUID = -3573862932902157821L;

	private Long contractWorkLocationId;
	private String locationCode;
	private String locationName;
	private Integer locationId;
	private Integer contractId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private Boolean success = true;
	private Location location;

	public Boolean getSuccess() {
		return success;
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

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public Location getLocation() {
		return location;
	}

	public void setLocation(Location location) {
		this.location = location;
	}

	public Long getContractWorkLocationId() {
		return contractWorkLocationId;
	}

	public void setContractWorkLocationId(Long contractWorkLocationId) {
		this.contractWorkLocationId = contractWorkLocationId;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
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
		if (updateDatetime == null) {
			this.updateDatetime = new Date();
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
