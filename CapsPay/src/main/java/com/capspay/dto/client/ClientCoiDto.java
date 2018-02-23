package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientCoiDto implements Serializable {

	private static final long serialVersionUID = -5455693527747213156L;

	private Integer clientCoiId;
	private Integer clientId;
	private String policyHolderBroker;
	private String glExpirationDate;
	private String autoExpirationDate;
	private String umbrellaExpirationDate;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
