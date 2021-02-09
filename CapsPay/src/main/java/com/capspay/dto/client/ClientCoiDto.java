package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientCoiDto implements Serializable {

	private static final long serialVersionUID = -5455693527747213156L;

	private Integer clientCoiId;
	private Integer clientId;
	private String policyHolderBroker;
	private String glExpirationStartDate;
	private String glExpirationEndDate;
	private String autoExpirationStartDate;
	private String autoExpirationEndDate;
	private String umbrellaExpirationStartDate;
	private String umbrellaExpirationEndDate;
	private Integer isGlExpiration;
	private Integer isAutoExpiration;
	private Integer isUmbrellaExpiration;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String wCompExpirationStartDate;
	private String wCompExpirationEndDate;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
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
