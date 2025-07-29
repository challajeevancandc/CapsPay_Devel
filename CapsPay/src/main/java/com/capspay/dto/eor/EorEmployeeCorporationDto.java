package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class EorEmployeeCorporationDto implements Serializable {

	private static final long serialVersionUID = 2928576099794439679L;

	private Integer eorEmployeeCorporationId;
	private Integer eorId;
	private String corpName;
	private String fedId;
	private String address1;
	private String address2;
	private String city;
	private String state;
	private String zip;
	private String country;
	private Integer isActive;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String message;
	private String phone1;
	private String phone2;
	
	private List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateDtoList;
	private Integer isSameAsPermanentAddress;
	private Integer isSameAsMailingAddress;

	private String source;

	public Integer getEorEmployeeCorporationId() {
		return eorEmployeeCorporationId;
	}

	public void setEorEmployeeCorporationId(Integer eorEmployeeCorporationId) {
		this.eorEmployeeCorporationId = eorEmployeeCorporationId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public String getFedId() {
		return fedId;
	}

	public void setFedId(String fedId) {
		this.fedId = fedId;
	}

	public String getAddress1() {
		return address1;
	}

	public void setAddress1(String address1) {
		this.address1 = address1;
	}

	public String getAddress2() {
		return address2;
	}

	public void setAddress2(String address2) {
		this.address2 = address2;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public String getMessage() {
	    return message;
	}

	public void setMessage(String message) {
	    this.message = message;
	}

	public List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateDtoList() {
		return eorEmployeeCorporationStateDtoList;
	}

	public void setEorEmployeeCorporationStateDtoList(List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateDtoList) {
		this.eorEmployeeCorporationStateDtoList = eorEmployeeCorporationStateDtoList;
	}

	public Integer getIsSameAsPermanentAddress() {
		return isSameAsPermanentAddress;
	}

	public void setIsSameAsPermanentAddress(Integer isSameAsPermanentAddress) {
		this.isSameAsPermanentAddress = isSameAsPermanentAddress;
	}

	public Integer getIsSameAsMailingAddress() {
		return isSameAsMailingAddress;
	}

	public void setIsSameAsMailingAddress(Integer isSameAsMailingAddress) {
		this.isSameAsMailingAddress = isSameAsMailingAddress;
	}

	public String getPhone1() {
		return phone1;
	}

	public void setPhone1(String phone1) {
		this.phone1 = phone1;
	}

	public String getPhone2() {
		return phone2;
	}

	public void setPhone2(String phone2) {
		this.phone2 = phone2;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

}
