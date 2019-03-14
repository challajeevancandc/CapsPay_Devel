package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientProtocolsDto implements Serializable {

	private static final long serialVersionUID = -3524176258971881209L;

	private Integer clientProtocolId;
	private Integer clientId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String clientProtocolName;
	private String userId;
	private String clientProtocolDescription;
	
	public Integer getClientProtocolId() {
		return clientProtocolId;
	}
	public void setClientProtocolId(Integer clientProtocolId) {
		this.clientProtocolId = clientProtocolId;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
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
	public String getClientProtocolName() {
		return clientProtocolName;
	}
	public void setClientProtocolName(String clientProtocolName) {
		this.clientProtocolName = clientProtocolName;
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
	public String getClientProtocolDescription() {
		return clientProtocolDescription;
	}
	public void setClientProtocolDescription(String clientProtocolDescription) {
		this.clientProtocolDescription = clientProtocolDescription;
	}
	
	
}
