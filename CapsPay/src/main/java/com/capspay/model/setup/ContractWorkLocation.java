package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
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
 * @author pdevi
 * 
 */
@NamedQueries({ @NamedQuery(name = "ContractWorkLocation.getContractWorkLocationList", query = "SELECT contwloc FROM ContractWorkLocation contwloc WHERE contwloc.deleted = 0  ") })
@Entity
@Table(name = "hg_contract_work_location")
public class ContractWorkLocation implements Serializable {

	private static final long serialVersionUID = 6669989610937487808L;
	public static final String GET_CONTRACT_WORK_LOCATION_LIST = "ContractWorkLocation.getContractWorkLocationList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "IDCONTRACT_WORK_LOCATION")
	private Long id;

	// @Column(name = "LOC_CODE")
	private String locCode;

	@Column(name = "LOC_NAME")
	private String locName;

	@Column(name = "IDLOCATION")
	private Integer idLocation;

	@Column(name = "IDCONTRACT")
	private Integer idContract;

	@Column(name = "DELETED")
	private Integer deleted = 0;

	@Column(name = "UPDATE_COUNT")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "UPDATE_USER")
	private Long updateUser;

	@OneToOne(targetEntity = Location.class, cascade = CascadeType.ALL)
	@JoinColumn(name = "idLocation", referencedColumnName = "idLocation", insertable = false, updatable = false)
	private Location location;

	public Location getLocation() {
		return location;
	}

	public void setLocation(Location location) {
		this.location = location;
	}

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getLocCode() {
		return locCode;
	}

	public void setLocCode(String locCode) {
		this.locCode = locCode;
	}

	public String getLocName() {
		return locName;
	}

	public void setLocName(String locName) {
		this.locName = locName;
	}

	public Integer getIdLocation() {
		return idLocation;
	}

	public void setIdLocation(Integer idLocation) {
		this.idLocation = idLocation;
	}

	public Integer getIdContract() {
		return idContract;
	}

	public void setIdContract(Integer idContract) {
		this.idContract = idContract;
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
