package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientCoordinatorsDto implements Serializable{

	private static final long serialVersionUID = -1600544727012302730L;
	private Long coordinatorId ;
	private Long clientId;
	private Long coordinatorUserId;
	private String userName;
	private Integer deleted = 0;
	private Date updateDatetime;
	private Long updateUser;
	public Long getCoordinatorId() {
		return coordinatorId;
	}
	public void setCoordinatorId(Long coordinatorId) {
		this.coordinatorId = coordinatorId;
	}
	public Long getClientId() {
		return clientId;
	}
	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}
	public Long getCoordinatorUserId() {
		return coordinatorUserId;
	}
	public void setCoordinatorUserId(Long coordinatorUserId) {
		this.coordinatorUserId = coordinatorUserId;
	}
	public String getUserName() {
		return userName;
	}
	public void setUserName(String userName) {
		this.userName = userName;
	}
	public Integer getDeleted() {
		return deleted;
	}
	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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
