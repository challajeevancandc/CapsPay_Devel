package com.capspay.dto.eor;

import com.fasterxml.jackson.annotation.JsonFormat;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeCorporationStateDto implements Serializable {

	private static final long serialVersionUID = 9142571216077067168L;

	private Integer eorEmployeeCorporationStateId;
	private Integer eorEmployeeCorporationId;
	private String state;
	private String stateRegistrationId;
	private String status;
	private Integer deleted;
	private Integer updateCount;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd HH:mm:ss")
	private Date updateDatetime;
	private Integer updateUser;
	private String eddRegistrationNumber;
	private String verificationEffectiveDate;
	private String verificationExpiryDate;

	//add it here

	public Integer getEorEmployeeCorporationStateId() {
		return eorEmployeeCorporationStateId;
	}

	public void setEorEmployeeCorporationStateId(Integer eorEmployeeCorporationStateId) {
		this.eorEmployeeCorporationStateId = eorEmployeeCorporationStateId;
	}

	public Integer getEorEmployeeCorporationId() {
		return eorEmployeeCorporationId;
	}

	public void setEorEmployeeCorporationId(Integer eorEmployeeCorporationId) {
		this.eorEmployeeCorporationId = eorEmployeeCorporationId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getStateRegistrationId() {
		return stateRegistrationId;
	}

	public void setStateRegistrationId(String stateRegistrationId) {
		this.stateRegistrationId = stateRegistrationId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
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

	public String getEddRegistrationNumber() {
		return eddRegistrationNumber;
	}

	public void setEddRegistrationNumber(String eddRegistrationNumber) {
		this.eddRegistrationNumber = eddRegistrationNumber;
	}
	public String getVerificationEffectiveDate() {
		return verificationEffectiveDate;
	}
	public void setVerificationEffectiveDate(String verificationEffectiveDate) {
		this.verificationEffectiveDate = verificationEffectiveDate;
	}
	public String getVerificationExpiryDate() {
		return verificationExpiryDate;
	}
	public void setVerificationExpiryDate(String verificationExpiryDate) {
		this.verificationExpiryDate = verificationExpiryDate;
	}
}