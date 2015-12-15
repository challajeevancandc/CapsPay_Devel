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
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name = "ContractHireLocation.getContractHireLocationList", 
			query = "SELECT c FROM ContractHireLocation c WHERE c.deleted = 0 AND c.contractId = :contractId  ORDER BY c.hireLocationObj.hireLocationCode") 
})

@Entity
@Table(name = "Hg_Contract_Hire_Location")
public class ContractHireLocation implements Serializable {

	private static final long serialVersionUID = -5914936624669612288L;
	public static final String GET_CONTRACT_HIRE_LOCATION_LIST = "ContractHireLocation.getContractHireLocationList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Contract_Hire_Location_Id")
	private Integer contractHireLocationId;

	@Column(name = "Union_Jurisdiction_Id")
	private Integer hireLocationId;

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
	@JoinColumn(name = "Union_Jurisdiction_Id", updatable = false, insertable = false)
	HireLocation hireLocationObj;

	public Integer getContractHireLocationId() {
		return contractHireLocationId;
	}

	public void setContractHireLocationId(Integer contractHireLocationId) {
		this.contractHireLocationId = contractHireLocationId;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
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

	public HireLocation getHireLocationObj() {
		return hireLocationObj;
	}

	public void setHireLocationObj(HireLocation hireLocationObj) {
		this.hireLocationObj = hireLocationObj;
	}

}
