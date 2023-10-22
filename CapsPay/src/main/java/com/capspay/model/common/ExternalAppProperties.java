package com.capspay.model.common;

import java.sql.Timestamp;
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
	
	@Column(name = "Updated_By")
	Timestamp updatedByDATETIME;
	
	@Column(name = "External_App_ID")
	Byte externalAppID;
	
	public Byte getExternalAppID() {
		return externalAppID;
	}

	public void setExternalAppID(Byte externalAppID) {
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

	public Date getUpdatedByDATETIME() {
		return updatedByDATETIME;
	}

	public void setUpdatedByDATETIME(Timestamp updatedByDATETIME) {
		this.updatedByDATETIME = updatedByDATETIME;
	}

	
}
