package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToMany;
import javax.persistence.Table;

import com.capspay.model.system.Location;

/**
 * model for set up Contract Work Location
 * 
 * @author pdevi
 * 
 */
@NamedQueries({ @NamedQuery(name = "ContractWorkLocation.getContractWorkLocationsList", query = "SELECT c FROM ContractWorkLocation c WHERE c.deleted = 0 AND c.contractId = :contractId ") })
@Entity
@Table(name = "hg_contract_work_location")
public class ContractWorkLocation implements Serializable {

	private static final long serialVersionUID = 6669989610937487808L;
	public static final String GET_CONTRACT_WORK_LOCATION_LIST = "ContractWorkLocation.getContractWorkLocationsList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "IDCONTRACT_WORK_LOCATION")
	private Long contractWorkLocationId;

	// @Column(name = "LOC_CODE")
	private String locationCode;

	@Column(name = "LOC_NAME")
	private String locationName;

	@Column(name = "IDLOCATION")
	private Integer locationId;

	@Column(name = "IDCONTRACT")
	private Integer contractId;

	@Column(name = "DELETED")
	private Integer deleted = 0;

	@Column(name = "UPDATE_COUNT")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "UPDATE_USER")
	private Long updateUser;

	@OneToMany(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idLocation")
	List<Location> locations;

	public List<Location> getLocations() {
		return locations;
	}

	public void setLocations(List<Location> locations) {
		this.locations = locations;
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

	/*
	 * @OneToOne(targetEntity = Location.class, cascade = CascadeType.ALL)
	 * 
	 * @JoinColumn(name = "locationId", referencedColumnName = "locationId",
	 * insertable = false, updatable = false) private Location location;
	 */
	/*
	 * public Location getLocation() { return location; }
	 * 
	 * public void setLocation(Location location) { this.location = location; }
	 */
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
