package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class ClientBillingPoolDto implements Serializable {

    private static final long serialVersionUID = 8886622946457312977L;

    private Integer clientBillingPoolId;
    private Integer eorId;
    private String poolName;
    private String description;
    private Integer isActive;
    private Integer deleted = 0;
    private Integer updateCount;
    private Date updateDatetime;
    private Integer updateUser;
    private String userId;
    
    private List<BillingPoolClientDto> billingPoolClientDtoList;

    public Integer getClientBillingPoolId() {
	return clientBillingPoolId;
    }

    public void setClientBillingPoolId(Integer clientBillingPoolId) {
	this.clientBillingPoolId = clientBillingPoolId;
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

    public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public List<BillingPoolClientDto> getBillingPoolClientDtoList() {
        return billingPoolClientDtoList;
    }

    public void setBillingPoolClientDtoList(List<BillingPoolClientDto> billingPoolClientDtoList) {
        this.billingPoolClientDtoList = billingPoolClientDtoList;
    }


}
