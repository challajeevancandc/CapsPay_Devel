package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientBillingContactDto implements Serializable {

	private static final long serialVersionUID = -51638258843849619L;

	private Integer clientBillingContactId;
	private Integer clientId;
	private String addressType;
	private String clientName;
	private String address1;
	private String address2;
	private String city;
	private String state;
	private String zip;
	private String country;
	private String contactTitle;
	private String contactDear;
	private String contactFirst;
	private String contactLast;
	private String phone1;
	private String phone2;
	private String fax;
	private String email;
	private String productionCompany;
	private String amCustomerNumber;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String worksiteEmployer;
	private String checkAddressLine1;
	private String checkAddressLine2;
	private String checkCity;
	private String checkState;
	private String checkZip;
	private String checkCountry;

	public Integer getClientBillingContactId() {
		return clientBillingContactId;
	}

	public void setClientBillingContactId(Integer clientBillingContactId) {
		this.clientBillingContactId = clientBillingContactId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getAddressType() {
		return addressType;
	}

	public void setAddressType(String addressType) {
		this.addressType = addressType;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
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

	public String getContactTitle() {
		return contactTitle;
	}

	public void setContactTitle(String contactTitle) {
		this.contactTitle = contactTitle;
	}

	public String getContactDear() {
		return contactDear;
	}

	public void setContactDear(String contactDear) {
		this.contactDear = contactDear;
	}

	public String getContactFirst() {
		return contactFirst;
	}

	public void setContactFirst(String contactFirst) {
		this.contactFirst = contactFirst;
	}

	public String getContactLast() {
		return contactLast;
	}

	public void setContactLast(String contactLast) {
		this.contactLast = contactLast;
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

	public String getFax() {
		return fax;
	}

	public void setFax(String fax) {
		this.fax = fax;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getProductionCompany() {
		return productionCompany;
	}

	public void setProductionCompany(String productionCompany) {
		this.productionCompany = productionCompany;
	}

	public String getAmCustomerNumber() {
		return amCustomerNumber;
	}

	public void setAmCustomerNumber(String amCustomerNumber) {
		this.amCustomerNumber = amCustomerNumber;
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

	public String getWorksiteEmployer() {
		return worksiteEmployer;
	}

	public void setWorksiteEmployer(String worksiteEmployer) {
		this.worksiteEmployer = worksiteEmployer;
	}

	public String getCheckAddressLine1() {
		return checkAddressLine1;
	}

	public void setCheckAddressLine1(String checkAddressLine1) {
		this.checkAddressLine1 = checkAddressLine1;
	}

	public String getCheckAddressLine2() {
		return checkAddressLine2;
	}

	public void setCheckAddressLine2(String checkAddressLine2) {
		this.checkAddressLine2 = checkAddressLine2;
	}

	public String getCheckCity() {
		return checkCity;
	}

	public void setCheckCity(String checkCity) {
		this.checkCity = checkCity;
	}

	public String getCheckState() {
		return checkState;
	}

	public void setCheckState(String checkState) {
		this.checkState = checkState;
	}

	public String getCheckZip() {
		return checkZip;
	}

	public void setCheckZip(String checkZip) {
		this.checkZip = checkZip;
	}

	public String getCheckCountry() {
		return checkCountry;
	}

	public void setCheckCountry(String checkCountry) {
		this.checkCountry = checkCountry;
	}

}
