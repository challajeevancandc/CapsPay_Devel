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

import com.capspay.model.system.HireLocation;

/**
 * model for set up Contract Hire Location
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name = "ContractHireLocation.getContractHireLocationList", 
			query = "SELECT c FROM ContractHireLocation c WHERE c.deleted = 0 AND c.contractId = :contractId  ORDER BY c.hireLocationObj.hireLocationCode") 
})

@Entity
@Table(name = "hg_contract_hire_location")
public class ContractHireLocation implements Serializable {

	private static final long serialVersionUID = -5914936624669612288L;
	public static final String GET_CONTRACT_HIRE_LOCATION_LIST = "ContractHireLocation.getContractHireLocationList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcontract_hire_location")
	private Long contractHireLocationId;

	@Column(name = "idUnion_jurisdiction")
	private Long hireLocationId;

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
	@JoinColumn(name = "idUnion_jurisdiction", updatable = false, insertable = false)
	HireLocation hireLocationObj;

	public Long getContractHireLocationId() {
		return contractHireLocationId;
	}

	public void setContractHireLocationId(Long contractHireLocationId) {
		this.contractHireLocationId = contractHireLocationId;
	}

	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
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

	public HireLocation getHireLocationObj() {
		return hireLocationObj;
	}

	public void setHireLocationObj(HireLocation hireLocationObj) {
		this.hireLocationObj = hireLocationObj;
	}

}
