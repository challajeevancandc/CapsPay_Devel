package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class WorkStatusDto implements Serializable {
	
	private static final long serialVersionUID = 3878594319220171726L;
	
	private Long id;
	private String contractType;
	private Long idunionlocal;
	private String workStatus;
	private String workStatusDesc;
	private String workStatusOrder;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDateTime;
	private Long updateUser;
	
	public Long getId() {
		return id;
	}
	public void setId(Long id) {
		this.id = id;
	}
	public String getContractType() {
		return contractType;
	}
	public void setContractType(String contractType) {
		this.contractType = contractType;
	}
	public Long getIdunionlocal() {
		return idunionlocal;
	}
	public void setIdunionlocal(Long idunionlocal) {
		this.idunionlocal = idunionlocal;
	}
	public String getWorkStatus() {
		return workStatus;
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
	public Date getUpdateDateTime() {
		return updateDateTime;
	}
	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}
	public Long getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
	
}
