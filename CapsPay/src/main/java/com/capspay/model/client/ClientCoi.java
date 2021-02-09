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

	@Column(name = "GL_Expiration_Start_Date")
	private String glExpirationStartDate;
	
	@Column(name = "GL_Expiration_Date")
	private String glExpirationEndDate;

	@Column(name = "Auto_Expiration_Start_Date")
	private String autoExpirationStartDate;
	
	@Column(name = "Auto_Expiration_Date")
	private String autoExpirationEndDate;

	@Column(name = "Umbrella_Expiration_Start_Date")
	private String umbrellaExpirationStartDate;
	
	@Column(name = "Umbrella_Expiration_Date")
	private String umbrellaExpirationEndDate;
	
	@Column(name = "Is_GL_Expiration")
	private Integer isGlExpiration;
	
	@Column(name = "Is_Auto_Expiration")
	private Integer isAutoExpiration;
	
	@Column(name = "Is_Umbrella_Expiration")
	private Integer isUmbrellaExpiration;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "WComp_Expiration_Start_Date")
	private String wCompExpirationStartDate;
	
	@Column(name = "WComp_Expiration_End_Date")
	private String wCompExpirationEndDate;
	
	@Column(name = "Is_WComp_Expiration")
	private Integer isWCompExpiration;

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

	public String getGlExpirationStartDate() {
		return glExpirationStartDate;
	}

	public void setGlExpirationStartDate(String glExpirationStartDate) {
		this.glExpirationStartDate = glExpirationStartDate;
	}

	public String getGlExpirationEndDate() {
		return glExpirationEndDate;
	}

	public void setGlExpirationEndDate(String glExpirationEndDate) {
		this.glExpirationEndDate = glExpirationEndDate;
	}

	public String getAutoExpirationStartDate() {
		return autoExpirationStartDate;
	}

	public void setAutoExpirationStartDate(String autoExpirationStartDate) {
		this.autoExpirationStartDate = autoExpirationStartDate;
	}

	public String getAutoExpirationEndDate() {
		return autoExpirationEndDate;
	}

	public void setAutoExpirationEndDate(String autoExpirationEndDate) {
		this.autoExpirationEndDate = autoExpirationEndDate;
	}

	public String getUmbrellaExpirationStartDate() {
		return umbrellaExpirationStartDate;
	}

	public void setUmbrellaExpirationStartDate(String umbrellaExpirationStartDate) {
		this.umbrellaExpirationStartDate = umbrellaExpirationStartDate;
	}

	public String getUmbrellaExpirationEndDate() {
		return umbrellaExpirationEndDate;
	}

	public void setUmbrellaExpirationEndDate(String umbrellaExpirationEndDate) {
		this.umbrellaExpirationEndDate = umbrellaExpirationEndDate;
	}

	public Integer getIsGlExpiration() {
		return isGlExpiration;
	}

	public void setIsGlExpiration(Integer isGlExpiration) {
		this.isGlExpiration = isGlExpiration;
	}

	public Integer getIsAutoExpiration() {
		return isAutoExpiration;
	}

	public void setIsAutoExpiration(Integer isAutoExpiration) {
		this.isAutoExpiration = isAutoExpiration;
	}

	public Integer getIsUmbrellaExpiration() {
		return isUmbrellaExpiration;
	}

	public void setIsUmbrellaExpiration(Integer isUmbrellaExpiration) {
		this.isUmbrellaExpiration = isUmbrellaExpiration;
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

	public String getwCompExpirationStartDate() {
		return wCompExpirationStartDate;
	}

	public void setwCompExpirationStartDate(String wCompExpirationStartDate) {
		this.wCompExpirationStartDate = wCompExpirationStartDate;
	}

	public String getwCompExpirationEndDate() {
		return wCompExpirationEndDate;
	}

	public void setwCompExpirationEndDate(String wCompExpirationEndDate) {
		this.wCompExpirationEndDate = wCompExpirationEndDate;
	}

	public Integer getIsWCompExpiration() {
		return isWCompExpiration;
	}

	public void setIsWCompExpiration(Integer isWCompExpiration) {
		this.isWCompExpiration = isWCompExpiration;
	}

}
