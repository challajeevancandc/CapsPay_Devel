package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import com.capspay.dto.client.ClientDto;

public class ClientBillingPoolDto implements Serializable {

	private static final long serialVersionUID = 8886622946457312977L;

	private Long clientBillingPoolId;
	private Long eorId;
	private String poolName;
	private String description;
	private String isActive;
	private Integer deleted = 0;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private List<Long> subscribedClientIds;
	private List<ClientDto> unsubscribedClientList;

	public Long getClientBillingPoolId() {
		return clientBillingPoolId;
	}

	public void setClientBillingPoolId(Long clientBillingPoolId) {
		this.clientBillingPoolId = clientBillingPoolId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<Long> getSubscribedClientIds() {
		return subscribedClientIds;
	}

	public void setSubscribedClientIds(List<Long> subscribedClientIds) {
		this.subscribedClientIds = subscribedClientIds;
	}

	public List<ClientDto> getUnsubscribedClientList() {
		return unsubscribedClientList;
	}

	public void setUnsubscribedClientList(List<ClientDto> unsubscribedClientList) {
		this.unsubscribedClientList = unsubscribedClientList;
	}
	
	

}
