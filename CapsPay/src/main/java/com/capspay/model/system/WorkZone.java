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
 * model for System Work Zone
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="WorkZone.getWorkZoneList" , 
	                      query="SELECT w FROM WorkZone w WHERE w.deleted = 0 AND w.contractType = :contractType "
	                      		+ "AND w.unionLocalId = :unionLocalId ORDER BY w.workZoneOrder, w.workZoneDescription ")
})

@Entity
@Table(name = "su_work_zone")
public class WorkZone implements Serializable {

	private static final long serialVersionUID = -3045664667396767099L;
	
	public static final String GET_WORK_ZONE_LIST = "WorkZone.getWorkZoneList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Work_Zone_Id")
	private Long workZoneId;
	
	@Column(name = "Contract_Type")
	private String contractType;
	
	@Column(name = "Union_Local_Id")
	private Long unionLocalId;
	
	@Column(name = "Work_Zone")
	private String workZone;
	
	@Column(name = "Work_Zone_Desc")
	private String workZoneDescription;
	
	@Column(name = "Work_Zone_Order")
	private Integer workZoneOrder;
	
	@Column(name = "is_deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Long updateUser;

	public Long getWorkZoneId() {
		return workZoneId;
	}

	public void setWorkZoneId(Long workZoneId) {
		this.workZoneId = workZoneId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
}
