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
	private String isActive;
	private Integer deleted = 0;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;

	List<Integer> subscribedCleintList;
	List<Integer> unSubscribedCleintList;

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

	public String getIsActive() {
		return isActive;
	}

	public void setIsActive(String isActive) {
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

	public List<Integer> getSubscribedCleintList() {
		return subscribedCleintList;
	}

	public void setSubscribedCleintList(List<Integer> subscribedCleintList) {
		this.subscribedCleintList = subscribedCleintList;
	}

	public List<Integer> getUnSubscribedCleintList() {
		return unSubscribedCleintList;
	}

	public void setUnSubscribedCleintList(List<Integer> unSubscribedCleintList) {
		this.unSubscribedCleintList = unSubscribedCleintList;
	}

}
