package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

import org.springframework.beans.factory.annotation.Autowired;


import com.capspay.service.setup.impl.ClientNotAllowedTitlesServiceImpl;

public class ClientNotAllowedTitlesDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	private Integer contractId;
	private Integer clientId;
	private Integer clientUnionContractId;
	private Integer clientScheduleId;
	private Integer clientScheduleOccupationId;
	private String isAllowedForCorp;
	private Integer deleted;
	private Date createdOn;
	private Integer updatedBy;
	private Date updateTime;
	private Integer clientNotAllowedTitleId;
	private Integer updateCount;
	private String contractName;
	private String description;
	private String occCode;
	private Integer projectId;
	
	public Integer getContractId() {
		return contractId;
	}
	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}
	public Integer getClientUnionContractId() {
		return clientUnionContractId;
	}
	public void setClientUnionContractId(Integer clientUnionContractId) {
		this.clientUnionContractId = clientUnionContractId;
	}
	public Integer getClientScheduleId() {
		return clientScheduleId;
	}
	public void setClientScheduleId(Integer clientScheduleId) {
		this.clientScheduleId = clientScheduleId;
	}
	public Integer getClientScheduleOccupationId() {
		return clientScheduleOccupationId;
	}
	public void setClientScheduleOccupationId(Integer clientScheduleOccupationId) {
		this.clientScheduleOccupationId = clientScheduleOccupationId;
	}
	public String getIsAllowedForCorp() {
		return isAllowedForCorp;
	}
	public void setIsAllowedForCorp(String isAllowedForCorp) {
		this.isAllowedForCorp = isAllowedForCorp;
	}
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Date getCreatedOn() {
		return createdOn;
	}
	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}
	public Integer getUpdatedBy() {
		return updatedBy;
	}
	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}
	public Date getUpdateTime() {
		return updateTime;
	}
	public void setUpdateTime(Date updateTime) {
		this.updateTime = updateTime;
	}
	public Integer getClientNotAllowedTitleId() {
		return clientNotAllowedTitleId;
	}
	public void setClientNotAllowedTitleId(Integer clientNotAllowedTitleId) {
		this.clientNotAllowedTitleId = clientNotAllowedTitleId;
	}
	public Integer getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}
	public String getContractName() {
		return contractName;
	}
	public void setContractName(String contractName) {
		this.contractName = contractName;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public String getOccCode() {
		return occCode;
	}
	public void setOccCode(String occCode) {
		this.occCode = occCode;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	

}
