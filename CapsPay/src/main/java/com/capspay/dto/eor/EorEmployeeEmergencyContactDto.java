package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeEmergencyContactDto implements Serializable {

	private static final long serialVersionUID = -4502680701138537124L;
	
	private Long eorEmployeeEmergencyContactId;
	private Integer eorEmployeeId;
	private String lastName;	
	private String firstName;
	private String middleInitial;	
	private String address1;	
	private String address2;
	private String city;
	private String state;	
	private String zip;	
	private String country;	
	private String relationship;	
	private String homephone;	
	private String dayphone;
	private String mobilephone;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;	
	private Date createDatetime;	
	private Integer updateUser;
	private String userId;
	

	public Long getEorEmployeeEmergencyContactId() {
		return eorEmployeeEmergencyContactId;
	}
	public void setEorEmployeeEmergencyContactId(Long eorEmployeeEmergencyContactId) {
		this.eorEmployeeEmergencyContactId = eorEmployeeEmergencyContactId;
	}
	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getMiddleInitial() {
		return middleInitial;
	}
	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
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
	public String getRelationship() {
		return relationship;
	}
	public void setRelationship(String relationship) {
		this.relationship = relationship;
	}
	public String getHomephone() {
		return homephone;
	}
	public void setHomephone(String homephone) {
		this.homephone = homephone;
	}
	public String getDayphone() {
		return dayphone;
	}
	public void setDayphone(String dayphone) {
		this.dayphone = dayphone;
	}
	public String getMobilephone() {
		return mobilephone;
	}
	public void setMobilephone(String mobilephone) {
		this.mobilephone = mobilephone;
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
	public Date getCreateDatetime() {
		return createDatetime;
	}
	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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
