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
public class EorEmployeePermanentAddress implements Serializable {

	private static final long serialVersionUID = 3538026666767336187L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Address_Id")
	private Integer pEorEmployeeAddressId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer pEorEmployeeId;
	
	@Column(name = "Addr_Type")
	private String pAddressType;
	
	@Column(name = "Effective_Date")
	private String pEffectiveDate;
	
	@Column(name = "Addr_Line_1")
	private String pAddressLine1;
	
	@Column(name = "Addr_Line_2")
	private String pAddressLine2;
	
	@Column(name = "City")
	private String pCity;
	
	@Column(name = "State")
	private String pState;
	
	@Column(name = "Country")
	private String pCountry;
	
	@Column(name = "Zip")
	private String pZip;
	
	@Column(name = "Addr_Geocode")
	private String pAddressGeocode;
	
	@Column(name = "Municipality_Code")
	private String pMunicipalityCode;
	
	@Column(name = "School_District_Code")
	private String pSchoolDistrictCode;
	
	@Column(name = "Transit_District_Code")
	private String pTransitDistrictCode;
	
	@Column(name = "Is_Mailing_Active")
	private Integer pIsMailingActive;
	
	@Column(name = "Is_Deleted")
	private Integer pDeleted;
	
	@Column(name = "Update_Count")
	private Integer pUpdateCount;
	
	@Column(name = "Updated_On")
	private Date pUpdateDatetime;
	
	@Column(name = "Created_On")
	private Date pCreateDatetime;
	
	@Column(name = "Updated_By")
	private Integer pUpdateUser;

	@Column(name = "Is_Latest")
	private Integer pIsLatest;
	
	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;
	
	public Integer getpEorEmployeeAddressId() {
		return pEorEmployeeAddressId;
	}

	public void setpEorEmployeeAddressId(Integer pEorEmployeeAddressId) {
		this.pEorEmployeeAddressId = pEorEmployeeAddressId;
	}

	public Integer getpEorEmployeeId() {
		return pEorEmployeeId;
	}

	public void setpEorEmployeeId(Integer pEorEmployeeId) {
		this.pEorEmployeeId = pEorEmployeeId;
	}

	public String getpAddressType() {
		return pAddressType;
	}

	public void setpAddressType(String pAddressType) {
		this.pAddressType = pAddressType;
	}

	public String getpEffectiveDate() {
		return pEffectiveDate;
	}

	public void setpEffectiveDate(String pEffectiveDate) {
		this.pEffectiveDate = pEffectiveDate;
	}

	public String getpAddressLine1() {
		return pAddressLine1;
	}

	public void setpAddressLine1(String pAddressLine1) {
		this.pAddressLine1 = pAddressLine1;
	}

	public String getpAddressLine2() {
		return pAddressLine2;
	}

	public void setpAddressLine2(String pAddressLine2) {
		this.pAddressLine2 = pAddressLine2;
	}

	public String getpCity() {
		return pCity;
	}

	public void setpCity(String pCity) {
		this.pCity = pCity;
	}

	public String getpState() {
		return pState;
	}

	public void setpState(String pState) {
		this.pState = pState;
	}

	public String getpCountry() {
		return pCountry;
	}

	public void setpCountry(String pCountry) {
		this.pCountry = pCountry;
	}

	public String getpZip() {
		return pZip;
	}

	public void setpZip(String pZip) {
		this.pZip = pZip;
	}

	public String getpAddressGeocode() {
		return pAddressGeocode;
	}

	public void setpAddressGeocode(String pAddressGeocode) {
		this.pAddressGeocode = pAddressGeocode;
	}

	public String getpMunicipalityCode() {
		return pMunicipalityCode;
	}

	public void setpMunicipalityCode(String pMunicipalityCode) {
		this.pMunicipalityCode = pMunicipalityCode;
	}

	public String getpSchoolDistrictCode() {
		return pSchoolDistrictCode;
	}

	public void setpSchoolDistrictCode(String pSchoolDistrictCode) {
		this.pSchoolDistrictCode = pSchoolDistrictCode;
	}

	public String getpTransitDistrictCode() {
		return pTransitDistrictCode;
	}

	public void setpTransitDistrictCode(String pTransitDistrictCode) {
		this.pTransitDistrictCode = pTransitDistrictCode;
	}

	public Integer getpIsMailingActive() {
		return pIsMailingActive;
	}

	public void setpIsMailingActive(Integer pIsMailingActive) {
		this.pIsMailingActive = pIsMailingActive;
	}

	public Integer getpDeleted() {
		return pDeleted;
	}

	public void setpDeleted(Integer pDeleted) {
		this.pDeleted = pDeleted;
	}

	public Integer getpUpdateCount() {
		return pUpdateCount;
	}

	public void setpUpdateCount(Integer pUpdateCount) {
		this.pUpdateCount = pUpdateCount;
	}

	public Date getpUpdateDatetime() {
		return pUpdateDatetime;
	}

	public void setpUpdateDatetime(Date pUpdateDatetime) {
		this.pUpdateDatetime = pUpdateDatetime;
	}

	public Date getpCreateDatetime() {
		return pCreateDatetime;
	}

	public void setpCreateDatetime(Date pCreateDatetime) {
		this.pCreateDatetime = pCreateDatetime;
	}

	public Integer getpUpdateUser() {
		return pUpdateUser;
	}

	public void setpUpdateUser(Integer pUpdateUser) {
		this.pUpdateUser = pUpdateUser;
	}

	public Integer getpIsLatest() {
		return pIsLatest;
	}

	public void setpIsLatest(Integer pIsLatest) {
		this.pIsLatest = pIsLatest;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}
}