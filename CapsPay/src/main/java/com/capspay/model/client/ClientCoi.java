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
@Table(name = "Cl_Client_Coi")
public class ClientCoi implements Serializable {

	private static final long serialVersionUID = -5867706872561427294L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Coi_Id")
	private Integer clientCoiId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Policy_Holder_Broker")
	private String policyHolderBroker;

	@Column(name = "GL_Expiration_Date")
	private String glExpirationDate;

	@Column(name = "Auto_Expiration_Date")
	private String autoExpirationDate;

	@Column(name = "Umbrella_Expiration_Date")
	private String umbrellaExpirationDate;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getClientCoiId() {
		return clientCoiId;
	}

	public void setClientCoiId(Integer clientCoiId) {
		this.clientCoiId = clientCoiId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getPolicyHolderBroker() {
		return policyHolderBroker;
	}

	public void setPolicyHolderBroker(String policyHolderBroker) {
		this.policyHolderBroker = policyHolderBroker;
	}

	public String getGlExpirationDate() {
		return glExpirationDate;
	}

	public void setGlExpirationDate(String glExpirationDate) {
		this.glExpirationDate = glExpirationDate;
	}

	public String getAutoExpirationDate() {
		return autoExpirationDate;
	}

	public void setAutoExpirationDate(String autoExpirationDate) {
		this.autoExpirationDate = autoExpirationDate;
	}

	public String getUmbrellaExpirationDate() {
		return umbrellaExpirationDate;
	}

	public void setUmbrellaExpirationDate(String umbrellaExpirationDate) {
		this.umbrellaExpirationDate = umbrellaExpirationDate;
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
