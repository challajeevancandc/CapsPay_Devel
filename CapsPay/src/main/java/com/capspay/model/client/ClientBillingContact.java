package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * model for client - Client Billing Contact
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "cl_client_billing_contact")
public class ClientBillingContact implements Serializable {

	private static final long serialVersionUID = 7570432489253746762L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Billing_Contact_Id")
	private Integer clientBillingContactId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Addr_Type")
	private String addressType;

	@Column(name = "Addr_Line_1")
	private String address1;

	@Column(name = "Addr_Line_2")
	private String address2;

	@Column(name = "City")
	private String city;

	@Column(name = "State")
	private String state;

	@Column(name = "Zip")
	private String zip;

	@Column(name = "Country")
	private String country;

	@Column(name = "Contact_Title")
	private String contactTitle;

	@Column(name = "Contact_First_Name")
	private String contactFirst;

	@Column(name = "Contact_Last_Name")
	private String contactLast;

	@Column(name = "Phone1")
	private String phone1;

	@Column(name = "Phone2")
	private String phone2;

	@Column(name = "Fax")
	private String fax;

	@Column(name = "Email")
	private String email;

	@Column(name = "Production_Company")
	private String productionCompany;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Am_Customer_Num")
	private String amCustomerNumber;
	
	@Column(name = "Worksite_Employer")
	private String worksiteEmployer;
	
	@Column(name = "Check_Addr_Line_1")
	private String checkAddressLine1;
	
	@Column(name = "Check_Addr_Line_2")
	private String checkAddressLine2;
	
	@Column(name = "Check_City")
	private String checkCity;
	
	@Column(name = "Check_State")
	private String checkState;
	
	@Column(name = "Check_Zip")
	private String checkZip;
	
	@Column(name = "Check_Country")
	private String checkCountry;
	
	@Column(name = "Is_Cpas")
	private Integer isCpas;
	
	@Column(name = "Is_Lajit")
	private Integer isLajit;
	
	@Column(name = "Is_Caps_Pay")
	private Integer isCapspay;
	
	@Column(name = "Is_ETC")
	private Integer isEtc;
	
	@Column(name = "Is_Production_Incentives")
	private Integer isProductionIncentives;
	
	@Column(name = "Is_Labor_Relations")
	private Integer isLaborRelations;
	
	@Column(name = "Is_Commercial_FreeLancers")
	private Integer isCommercialFreelancers;
	
	@Column(name = "Is_Executives")
	private Integer isExecutives;
	
	@Column(name = "Is_Finance")
	private Integer isFinance;
	
	@Column(name = "Is_Film_Commissioners_Office")
	private Integer isFilmCommissionersOffice;
	
	@Column(name = "Is_Production_Accountants")
	private Integer isProductionAccountants;
	
	@Column(name = "Is_Sales")
	private Integer isSales;
	
	@Column(name = "Is_Receive_AR_Communications")
	private Integer isReceiveARCommunications;
	
	@Column(name = "Is_Worksite")
	private Integer isWorksite;
	
	@Column(name = "Is_Staffing")
	private Integer isStaffing;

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

	public String getAmCustomerNumber() {
		return amCustomerNumber;
	}

	public void setAmCustomerNumber(String amCustomerNumber) {
		this.amCustomerNumber = amCustomerNumber;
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

	public Integer getIsCpas() {
		return isCpas;
	}

	public void setIsCpas(Integer isCpas) {
		this.isCpas = isCpas;
	}

	public Integer getIsLajit() {
		return isLajit;
	}

	public void setIsLajit(Integer isLajit) {
		this.isLajit = isLajit;
	}

	public Integer getIsCapspay() {
		return isCapspay;
	}

	public void setIsCapspay(Integer isCapspay) {
		this.isCapspay = isCapspay;
	}

	public Integer getIsEtc() {
		return isEtc;
	}

	public void setIsEtc(Integer isEtc) {
		this.isEtc = isEtc;
	}

	public Integer getIsProductionIncentives() {
		return isProductionIncentives;
	}

	public void setIsProductionIncentives(Integer isProductionIncentives) {
		this.isProductionIncentives = isProductionIncentives;
	}

	public Integer getIsLaborRelations() {
		return isLaborRelations;
	}

	public void setIsLaborRelations(Integer isLaborRelations) {
		this.isLaborRelations = isLaborRelations;
	}

	public Integer getIsCommercialFreelancers() {
		return isCommercialFreelancers;
	}

	public void setIsCommercialFreelancers(Integer isCommercialFreelancers) {
		this.isCommercialFreelancers = isCommercialFreelancers;
	}

	public Integer getIsExecutives() {
		return isExecutives;
	}

	public void setIsExecutives(Integer isExecutives) {
		this.isExecutives = isExecutives;
	}

	public Integer getIsFinance() {
		return isFinance;
	}

	public void setIsFinance(Integer isFinance) {
		this.isFinance = isFinance;
	}

	public Integer getIsFilmCommissionersOffice() {
		return isFilmCommissionersOffice;
	}

	public void setIsFilmCommissionersOffice(Integer isFilmCommissionersOffice) {
		this.isFilmCommissionersOffice = isFilmCommissionersOffice;
	}

	public Integer getIsProductionAccountants() {
		return isProductionAccountants;
	}

	public void setIsProductionAccountants(Integer isProductionAccountants) {
		this.isProductionAccountants = isProductionAccountants;
	}

	public Integer getIsSales() {
		return isSales;
	}

	public void setIsSales(Integer isSales) {
		this.isSales = isSales;
	}

	public Integer getIsReceiveARCommunications() {
		return isReceiveARCommunications;
	}

	public void setIsReceiveARCommunications(Integer isReceiveARCommunications) {
		this.isReceiveARCommunications = isReceiveARCommunications;
	}

	public Integer getIsWorksite() {
		return isWorksite;
	}

	public void setIsWorksite(Integer isWorksite) {
		this.isWorksite = isWorksite;
	}

	public Integer getIsStaffing() {
		return isStaffing;
	}

	public void setIsStaffing(Integer isStaffing) {
		this.isStaffing = isStaffing;
	}

}
