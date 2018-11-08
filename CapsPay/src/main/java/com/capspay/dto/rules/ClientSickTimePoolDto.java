package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class ClientSickTimePoolDto implements Serializable {

	private static final long serialVersionUID = 4240059374557539086L;

	private Integer clientSickTimePoolId;
    private Integer eorId;
    private String poolName;
    private String description;
    private Integer isActive;
    private Integer deleted = 0;
    private Integer updateCount;
    private Date updateDatetime;
    private Integer updateUser;
    private Date createDatetime;
    private Integer createdBy;
    private String userId;
    
    private List<SickTimePoolClientDto> sickTimePoolClientDtoList;

	public Integer getClientSickTimePoolId() {
		return clientSickTimePoolId;
	}

	public void setClientSickTimePoolId(Integer clientSickTimePoolId) {
		this.clientSickTimePoolId = clientSickTimePoolId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getPoolName() {
		return poolName;
	}

	public void setPoolName(String poolName) {
		this.poolName = poolName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public List<SickTimePoolClientDto> getSickTimePoolClientDtoList() {
		return sickTimePoolClientDtoList;
	}

	public void setSickTimePoolClientDtoList(List<SickTimePoolClientDto> sickTimePoolClientDtoList) {
		this.sickTimePoolClientDtoList = sickTimePoolClientDtoList;
	}

}
