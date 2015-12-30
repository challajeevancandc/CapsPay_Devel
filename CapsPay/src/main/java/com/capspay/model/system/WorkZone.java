package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;
/**
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Su_Work_Zone")
public class WorkZone implements Serializable {

	private static final long serialVersionUID = -3045664667396767099L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Work_Zone_Id")
	private Integer workZoneId;

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;

	@Column(name = "Work_Zone")
	private String workZone;

	@Column(name = "Work_Zone_Desc")
	private String workZoneDescription;

	@Column(name = "Work_Zone_Order")
	private Integer workZoneOrder;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Integer workZoneId) {
		this.workZoneId = workZoneId;
	}

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getWorkZoneDescription() {
		return workZoneDescription;
	}

	public void setWorkZoneDescription(String workZoneDescription) {
		this.workZoneDescription = workZoneDescription;
	}

	public Integer getWorkZoneOrder() {
		return workZoneOrder;
	}

	public void setWorkZoneOrder(Integer workZoneOrder) {
		this.workZoneOrder = workZoneOrder;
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

}
