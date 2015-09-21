package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientTruckLoadingDateDto implements Serializable {

	private static final long serialVersionUID = -2073352161153842115L;
	
	private Long clientTruckLoadingDateId;
	private Long clientId;
	private String loadDate;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getClientTruckLoadingDateId() {
		return clientTruckLoadingDateId;
	}

	public void setClientTruckLoadingDateId(Long clientTruckLoadingDateId) {
		this.clientTruckLoadingDateId = clientTruckLoadingDateId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getLoadDate() {
		return loadDate;
	}

	public void setLoadDate(String loadDate) {
		this.loadDate = loadDate;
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
