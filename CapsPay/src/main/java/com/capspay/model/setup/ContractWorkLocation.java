package com.capspay.model.setup;

import java.io.Serializable;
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

import com.capspay.model.system.Location;

/**
 * 
 * @author svangara
 * 
 */
@NamedQueries({ 
	@NamedQuery(name = "ContractWorkLocation.getContractWorkLocationsList", 
			query = "SELECT c FROM ContractWorkLocation c WHERE c.deleted = 0 AND c.contractId = :contractId ORDER BY locationObj.locationCode") 
	})

@Entity
@Table(name = "Hg_Contract_Work_Location")
public class ContractWorkLocation implements Serializable {

	private static final long serialVersionUID = 6669989610937487808L;

	public static final String GET_CONTRACT_WORK_LOCATION_LIST = "ContractWorkLocation.getContractWorkLocationsList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Contract_Work_Location_Id")
	private Integer contractWorkLocationId;

	@Column(name = "Location_Id")
	private Integer locationId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Location_Id", updatable = false, insertable = false)
	Location locationObj;

	public Integer getContractWorkLocationId() {
		return contractWorkLocationId;
	}

	public void setContractWorkLocationId(Integer contractWorkLocationId) {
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

}
