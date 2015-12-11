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
 * model for set up Contract Work Location
 * 
 * @author svangara
 * 
 */
@NamedQueries({ 
	@NamedQuery(name = "ContractWorkLocation.getContractWorkLocationsList", 
			query = "SELECT c FROM ContractWorkLocation c WHERE c.deleted = 0 AND c.contractId = :contractId ORDER BY locationObj.locationCode") 
	})

@Entity
@Table(name = "hg_contract_work_location")
public class ContractWorkLocation implements Serializable {

	private static final long serialVersionUID = 6669989610937487808L;
	
	public static final String GET_CONTRACT_WORK_LOCATION_LIST = "ContractWorkLocation.getContractWorkLocationsList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idContract_work_location")
	private Long contractWorkLocationId;

	@Column(name = "idLocation")
	private Long locationId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idLocation", updatable = false, insertable = false)
	Location locationObj;

	public Long getContractWorkLocationId() {
		return contractWorkLocationId;
	}

	public void setContractWorkLocationId(Long contractWorkLocationId) {
		this.contractWorkLocationId = contractWorkLocationId;
	}

	public Long getLocationId() {
		return locationId;
	}

	public void setLocationId(Long locationId) {
		this.locationId = locationId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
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

	public Location getLocationObj() {
		return locationObj;
	}

	public void setLocationObj(Location locationObj) {
		this.locationObj = locationObj;
	}
	
}
