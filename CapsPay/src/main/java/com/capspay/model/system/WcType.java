package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for System WcType
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name="WcType.getAllWcTypeListByContractType" , 
	                      query="SELECT w FROM WcType w WHERE w.deleted = 0 and w.contractType =:contractType ")                      
})


@Entity
@Table(name = "ax_work_comp_def")
public class WcType implements Serializable {

	private static final long serialVersionUID = 882937399422258558L;
	
	public static final String GET_WC_TYPE_LIST_BY_CONTRACT_TYPE = "WcType.getAllWcTypeListByContractType";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idax_work_comp_def")
	private Long workersCompensationId;

	@Column(name = "work_comp_type")
	private String workersCompensationType;

	@Column(name = "description")
	private String description;

	@Column(name = "contract_type")
	private String contractType;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;


	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getWorkersCompensationId() {
		return workersCompensationId;
	}

	public void setWorkersCompensationId(Long workersCompensationId) {
		if (workersCompensationId == null) {
			this.workersCompensationId = 0L;
		} else {
			this.workersCompensationId = workersCompensationId;
		}	
	}

	public String getWorkersCompensationType() {
		return workersCompensationType;
	}

	public void setWorkersCompensationType(String workersCompensationType) {
		this.workersCompensationType = workersCompensationType;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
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
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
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
