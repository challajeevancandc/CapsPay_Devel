package com.capspay.model.eor;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


@Entity
@Table(name = "Eo_Eor_Loan_Out_Corp")
public class EorEmployeeCorporation implements Serializable {

	private static final long serialVersionUID = 4901455141830179875L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Loan_Out_Corp_Id")
	private Integer eorEmployeeCorporationId;
	
	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "Corp_Name")
	private String corpName;
	
	@Column(name = "Fed_Id")
	private String fedId;
	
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
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Same_As_Permanent_Address")
	private Integer isSameAsPermanentAddress;
	
	@Column(name = "Is_Same_As_Mailing_Address")
	private Integer isSameAsMailingAddress;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	@Column(name = "Phone1")
	private String phone1;

	@Column(name = "Phone2")
	private String phone2;

	@Column(name = "Is_W9_Received")
	private Integer isW9Received;

	@Column(name = "Last_W9_Verified_Date")
	private String lastW9VerifiedDate;

	@Column(name = "Corporation_Type_Id")
	private String corpType;

	@Column(name = "Is_LOI_Received")
	private Integer isLOIReceived;

	@Column(name = "LOI_Received_Date")
	private String isLOIReceivedDate;

	@Column(name = "LOI_Expiry_Date")
	private String isLOIExpiryDate;

	@Column(name = "LOI_Updated_By")
	private Integer loiUpdatedBy;

	@Column(name = "LOI_Updated_On")
	private Date loiUpdateDatetime;

//	@Column(name = "Loan_Out_Submitted_Date")
//	private String loanOutSubmittedDate;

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

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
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

	public Integer getIsW9Received() {
		return isW9Received;
	}

	public void setIsW9Received(Integer isW9Received) {
		this.isW9Received = isW9Received;
	}

	public String getLastW9VerifiedDate() {
		return lastW9VerifiedDate;
	}

	public void setLastW9VerifiedDate(String lastW9VerifiedDate) {
		this.lastW9VerifiedDate = lastW9VerifiedDate;
	}

	public String getCorpType() {
		return corpType;
	}

	public void setCorpType(String corpType) {
		this.corpType = corpType;
	}

	public Integer getIsLOIReceived() {
		return isLOIReceived;
	}

	public void setIsLOIReceived(Integer isLOIReceived) {
		this.isLOIReceived = isLOIReceived;
	}

	public String getIsLOIReceivedDate() {
		return isLOIReceivedDate;
	}

	public void setIsLOIReceivedDate(String isLOIReceivedDate) {
		this.isLOIReceivedDate = isLOIReceivedDate;
	}

	public String getIsLOIExpiryDate() {
		return isLOIExpiryDate;
	}

	public void setIsLOIExpiryDate(String isLOIExpiryDate) {
		this.isLOIExpiryDate = isLOIExpiryDate;
	}

	public Integer getLoiUpdatedBy() {
		return loiUpdatedBy;
	}

	public void setLoiUpdatedBy(Integer loiUpdatedBy) {
		this.loiUpdatedBy = loiUpdatedBy;
	}

	public Date getLoiUpdateDatetime() {
		return loiUpdateDatetime;
	}

	public void setLoiUpdateDatetime(Date loiUpdateDatetime) {
		this.loiUpdateDatetime = loiUpdateDatetime;
	}

//	public String getLoanOutSubmittedDate() {
//		return loanOutSubmittedDate;
//	}
//
//	public void setLoanOutSubmittedDate(String loanOutSubmittedDate) {
//		this.loanOutSubmittedDate = loanOutSubmittedDate;
//	}
}
