package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for client - Client Billing Contact
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="ClientBillingContact.getClientBillingContactListByClient" , 
	                      query="SELECT c FROM ClientBillingContact c WHERE c.deleted = 0 AND c.clientId = :clientId ")
})


@Entity
@Table(name = "cl_client_billing_contact")
public class ClientBillingContact implements Serializable {

	private static final long serialVersionUID = 7570432489253746762L;

	public static final String GET_CLIENT_BILLING_CONTACT_LIST_BY_CLIENT = "ClientBillingContact.getClientBillingContactListByClient";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_billing_contact")
	private Long clientBillingContactId;

	@Column(name = "idClient")
	private Long clientId;

	@Column(name = "addr_type")
	private String addressType;

	@Column(name = "Client_Name")
	private String clientName;

	@Column(name = "address_1")
	private String address1;

	@Column(name = "address_2")
	private String address2;

	@Column(name = "city")
	private String city;

	@Column(name = "state")
	private String state;

	@Column(name = "zip")
	private String zip;

	@Column(name = "country")
	private String country;

	@Column(name = "contact_title")
	private String contactTitle;

	@Column(name = "contact_dear")
	private String contactDear;

	@Column(name = "contact_first")
	private String contactFirst;

	@Column(name = "contact_last")
	private String contactLast;

	@Column(name = "phone1")
	private String phone1;

	@Column(name = "phone2")
	private String phone2;

	@Column(name = "fax")
	private String fax;

	@Column(name = "email")
	private String email;

	@Column(name = "production_company")
	private String productionCompany;

	@Column(name = "am_customer_num")
	private String amCustomerNumber;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getClientBillingContactId() {
		return clientBillingContactId;
	}

	public void setClientBillingContactId(Long clientBillingContactId) {
		if(clientBillingContactId == null){
			this.clientBillingContactId = 0L;
		}else{
			this.clientBillingContactId = clientBillingContactId;
		}
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
