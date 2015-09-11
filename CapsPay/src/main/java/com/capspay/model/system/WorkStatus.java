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
 * model for System - Work Status
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name = "WorkStatus.getWorkStatusComboListByDistinctStatus", 
							query = "SELECT ws FROM WorkStatus ws WHERE ws.deleted = 0  ORDER BY ws.workStatusDesc") 
})


@Entity
@Table(name = "su_work_status")
public class WorkStatus implements Serializable {

	private static final long serialVersionUID = -8682682514627003566L;

	public static final String GET_WORK_STATUS_COMBO_LIST = "WorkStatus.getWorkStatusComboListByDistinctStatus";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idWork_status")
	private Long workStatusId;

	@Column(name = "contract_type")
	private String contractType;

	@Column(name = "idUnionLocal")
	private Long unionlocalId;

	@Column(name = "work_status")
	private String workStatus;

	@Column(name = "work_status_desc")
	private String workStatusDesc;

	@Column(name = "work_status_order")
	private String workStatusOrder;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Long workStatusId) {
		this.workStatusId = workStatusId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}
	
	public String getWorkStatus() {
		return workStatus;
	}

	public Long getUnionlocalId() {
		return unionlocalId;
	}

	public void setUnionlocalId(Long unionlocalId) {
		this.unionlocalId = unionlocalId;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDesc() {
		return workStatusDesc;
	}

	public void setWorkStatusDesc(String workStatusDesc) {
		this.workStatusDesc = workStatusDesc;
	}

	public String getWorkStatusOrder() {
		return workStatusOrder;
	}

	public void setWorkStatusOrder(String workStatusOrder) {
		this.workStatusOrder = workStatusOrder;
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
