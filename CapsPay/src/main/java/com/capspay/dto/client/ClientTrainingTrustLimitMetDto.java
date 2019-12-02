package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientTrainingTrustLimitMetDto implements Serializable {

	private static final long serialVersionUID = -8344535578711169078L;

	private Integer clientTrainingTrustLimitMetId;
	private Integer clientId;
	private String trainingTrustLimitMet;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	public Integer getClientTrainingTrustLimitMetId() {
		return clientTrainingTrustLimitMetId;
	}

	public void setClientTrainingTrustLimitMetId(Integer clientTrainingTrustLimitMetId) {
		this.clientTrainingTrustLimitMetId = clientTrainingTrustLimitMetId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getTrainingTrustLimitMet() {
		return trainingTrustLimitMet;
	}

	public void setTrainingTrustLimitMet(String trainingTrustLimitMet) {
		this.trainingTrustLimitMet = trainingTrustLimitMet;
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

}