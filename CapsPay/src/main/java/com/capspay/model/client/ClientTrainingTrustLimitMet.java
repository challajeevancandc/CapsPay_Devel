package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Cl_Client_Training_Trust_Limit_Met")
public class ClientTrainingTrustLimitMet implements Serializable {

	private static final long serialVersionUID = 3658579654874929976L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Training_Trust_Limit_Met_Id")
	private Integer clientTrainingTrustLimitMetId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Training_Trust_Limit_Met")
	private String trainingTrustLimitMet;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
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