package com.capspay.model.common;

import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "External_App_Properties")
public class ExternalAppProperties {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "External_App_Property_Id")
	Long externalAppPropertyId;
	
	@Column(name = "External_App_Name")
	String externalAppName;
	
	@Column(name = "Property_Name")
	String propertyName;
	
	@Column(name = "Property_Value")
	String propertyValue;
	
	@Column(name = "Is_Deleted")
	Byte isDeleted;
	
	@Column(name = "Requested_By")
	String requestedBy;
	
	@Column(name = "External_App_ID")
	Integer externalAppID;
	
	@Column(name = "Expiry_Date_Time")
	Date expiryDateTime;
	
	@Column(name = "Update_Count")
	Integer updateCount;

	@Column(name = "User_Id")
	Integer userId;

	public Integer getExternalAppID() {
		return externalAppID;
	}

	public void setExternalAppID(Integer externalAppID) {
		this.externalAppID = externalAppID;
	}

	public Long getExternalAppPropertyId() {
		return externalAppPropertyId;
	}

	public void setExternalAppPropertyId(Long externalAppPropertyId) {
		this.externalAppPropertyId = externalAppPropertyId;
	}

	public String getExternalAppName() {
		return externalAppName;
	}

	public void setExternalAppName(String externalAppName) {
		this.externalAppName = externalAppName;
	}

	public String getPropertyName() {
		return propertyName;
	}

	public void setPropertyName(String propertyName) {
		this.propertyName = propertyName;
	}

	public String getPropertyValue() {
		return propertyValue;
	}

	public void setPropertyValue(String propertyValue) {
		this.propertyValue = propertyValue;
	}

	public Byte getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Byte isDeleted) {
		this.isDeleted = isDeleted;
	}

	public String getRequestedBy() {
		return requestedBy;
	}

	public void setRequestedBy(String requestedBy) {
		this.requestedBy = requestedBy;
	}

	public Date getExpiryDateTime() {
		return expiryDateTime;
	}

	public void setExpiryDateTime(Date expiryDateTime) {
		this.expiryDateTime = expiryDateTime;
	}
    
	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}
	public Integer getUserId() {
		return userId;
	}

	public void setUserId(Integer userId) {
		this.userId = userId;
	}
	
}
