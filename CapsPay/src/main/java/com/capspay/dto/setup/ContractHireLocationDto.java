package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class ContractHireLocationDto implements Serializable {

	private static final long serialVersionUID = -5089227871412995005L;

	private Long contractHireLocationId;
//	private String locationCode;
//	private String locationName;
	private Integer unionJurisdictionId;
	private Integer contractId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;


	public Long getContractHireLocationId() {
		return contractHireLocationId;
	}

	public void setContractHireLocationId(Long contractHireLocationId) {
		this.contractHireLocationId = contractHireLocationId;
	}

	/*public String getLocationCode() {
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
	}*/

	public Integer getUnionJurisdictionId() {
		return unionJurisdictionId;
	}

	public void setUnionJurisdictionId(Integer unionJurisdictionId) {
		this.unionJurisdictionId = unionJurisdictionId;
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

}
