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
@Table(name = "Eo_Eor_Employee_Address")
public class EorEmployeeMailingAddress implements Serializable {

	private static final long serialVersionUID = 4040516980615047857L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Address_Id")
	private Integer mailingEorEmployeeAddressId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer mailingEorEmployeeId;
	
	@Column(name = "Addr_Type")
	private String mailingAddressType;
	
	@Column(name = "Effective_Date")
	private String mailingEffectiveDate;
	
	@Column(name = "Addr_Line_1")
	private String mailingAddressLine1;
	
	@Column(name = "Addr_Line_2")
	private String mailingAddressLine2;
	
	@Column(name = "City")
	private String mailingCity;
	
	@Column(name = "State")
	private String mailingState;
	
	@Column(name = "Country")
	private String mailingCountry;
	
	@Column(name = "Zip")
	private String mailingZip;
	
	@Column(name = "Addr_Geocode")
	private String mailingAddressGeocode;
	
	@Column(name = "Municipality_Code")
	private String mailingMunicipalityCode;
	
	@Column(name = "School_District_Code")
	private String mailingSchoolDistrictCode;
	
	@Column(name = "Transit_District_Code")
	private String mailingTransitDistrictCode;
	
	@Column(name = "Is_Mailing_Active")
	private Integer mailingIsMailingActive;
	
	@Column(name = "Is_Deleted")
	private Integer mailingDeleted;
	
	@Column(name = "Update_Count")
	private Integer mailingUpdateCount;

	@Column(name = "Updated_On")
	private Date mailingUpdateDatetime;
	
	@Column(name = "Created_On")
	private Date mailingCreateDatetime;
	
	@Column(name = "Updated_By")
	private Integer mailingUpdateUser;
	
	@Column(name = "Is_Latest")
	private Integer mailingIsLatest;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	public Integer getMailingEorEmployeeAddressId() {
		return mailingEorEmployeeAddressId;
	}

	public void setMailingEorEmployeeAddressId(Integer mailingEorEmployeeAddressId) {
		this.mailingEorEmployeeAddressId = mailingEorEmployeeAddressId;
	}

	public Integer getMailingEorEmployeeId() {
		return mailingEorEmployeeId;
	}

	public void setMailingEorEmployeeId(Integer mailingEorEmployeeId) {
		this.mailingEorEmployeeId = mailingEorEmployeeId;
	}

	public String getMailingAddressType() {
		return mailingAddressType;
	}

	public void setMailingAddressType(String mailingAddressType) {
		this.mailingAddressType = mailingAddressType;
	}

	public String getMailingEffectiveDate() {
		return mailingEffectiveDate;
	}

	public void setMailingEffectiveDate(String mailingEffectiveDate) {
		this.mailingEffectiveDate = mailingEffectiveDate;
	}

	public String getMailingAddressLine1() {
		return mailingAddressLine1;
	}

	public void setMailingAddressLine1(String mailingAddressLine1) {
		this.mailingAddressLine1 = mailingAddressLine1;
	}

	public String getMailingAddressLine2() {
		return mailingAddressLine2;
	}

	public void setMailingAddressLine2(String mailingAddressLine2) {
		this.mailingAddressLine2 = mailingAddressLine2;
	}

	public String getMailingCity() {
		return mailingCity;
	}

	public void setMailingCity(String mailingCity) {
		this.mailingCity = mailingCity;
	}

	public String getMailingState() {
		return mailingState;
	}

	public void setMailingState(String mailingState) {
		this.mailingState = mailingState;
	}

	public String getMailingCountry() {
		return mailingCountry;
	}

	public void setMailingCountry(String mailingCountry) {
		this.mailingCountry = mailingCountry;
	}

	public String getMailingZip() {
		return mailingZip;
	}

	public void setMailingZip(String mailingZip) {
		this.mailingZip = mailingZip;
	}

	public String getMailingAddressGeocode() {
		return mailingAddressGeocode;
	}

	public void setMailingAddressGeocode(String mailingAddressGeocode) {
		this.mailingAddressGeocode = mailingAddressGeocode;
	}

	public String getMailingMunicipalityCode() {
		return mailingMunicipalityCode;
	}

	public void setMailingMunicipalityCode(String mailingMunicipalityCode) {
		this.mailingMunicipalityCode = mailingMunicipalityCode;
	}

	public String getMailingSchoolDistrictCode() {
		return mailingSchoolDistrictCode;
	}

	public void setMailingSchoolDistrictCode(String mailingSchoolDistrictCode) {
		this.mailingSchoolDistrictCode = mailingSchoolDistrictCode;
	}

	public String getMailingTransitDistrictCode() {
		return mailingTransitDistrictCode;
	}

	public void setMailingTransitDistrictCode(String mailingTransitDistrictCode) {
		this.mailingTransitDistrictCode = mailingTransitDistrictCode;
	}

	public Integer getMailingIsMailingActive() {
		return mailingIsMailingActive;
	}

	public void setMailingIsMailingActive(Integer mailingIsMailingActive) {
		this.mailingIsMailingActive = mailingIsMailingActive;
	}

	public Integer getMailingDeleted() {
		return mailingDeleted;
	}

	public void setMailingDeleted(Integer mailingDeleted) {
		this.mailingDeleted = mailingDeleted;
	}

	public Integer getMailingUpdateCount() {
		return mailingUpdateCount;
	}

	public void setMailingUpdateCount(Integer mailingUpdateCount) {
		this.mailingUpdateCount = mailingUpdateCount;
	}

	public Date getMailingUpdateDatetime() {
		return mailingUpdateDatetime;
	}

	public void setMailingUpdateDatetime(Date mailingUpdateDatetime) {
		this.mailingUpdateDatetime = mailingUpdateDatetime;
	}

	public Date getMailingCreateDatetime() {
		return mailingCreateDatetime;
	}

	public void setMailingCreateDatetime(Date mailingCreateDatetime) {
		this.mailingCreateDatetime = mailingCreateDatetime;
	}

	public Integer getMailingUpdateUser() {
		return mailingUpdateUser;
	}

	public void setMailingUpdateUser(Integer mailingUpdateUser) {
		this.mailingUpdateUser = mailingUpdateUser;
	}

	public Integer getMailingIsLatest() {
		return mailingIsLatest;
	}

	public void setMailingIsLatest(Integer mailingIsLatest) {
		this.mailingIsLatest = mailingIsLatest;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
}