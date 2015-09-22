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

/**
 * model for set up Contract Hire Location
 * 
 * @author apuppala
 * 
 */
@NamedQueries({
	@NamedQuery(name = "ContractHireLocation.getContractHireLocationList", 
							query = "SELECT c FROM ContractHireLocation c WHERE c.deleted = 0 AND c.contractId = :contractId ") 
})

@Entity
@Table(name = "hg_contract_hire_location")
public class ContractHireLocation implements Serializable {

	private static final long serialVersionUID = -5914936624669612288L;
	public static final String GET_CONTRACT_HIRE_LOCATION_LIST = "ContractHireLocation.getContractHireLocationList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "IDCONTRACT_HIRE_LOCATION")
	private Long contractHireLocationId;

	/*@Column(name = "uj_CODE")
	private String locationCode;

	@Column(name = "uj_NAME")
	private String locationName;*/

	@Column(name = "idunion_Jurisdiction")
	private Integer unionJurisdictionId;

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
	@JoinColumn(name="idunion_Jurisdiction")
	List<UnionJurisdiction> unionJurisdictions;

	public Long getContractHireLocationId() {
		return contractHireLocationId;
	}

	public void setContractHireLocationId(Long contractHireLocationId) {
		this.contractHireLocationId = contractHireLocationId;
	}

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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}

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

	public List<UnionJurisdiction> getUnionJurisdictions() {
		return unionJurisdictions;
	}

	public void setUnionJurisdictions(List<UnionJurisdiction> unionJurisdictions) {
		this.unionJurisdictions = unionJurisdictions;
	}

}
