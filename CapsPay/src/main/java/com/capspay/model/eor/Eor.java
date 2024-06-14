package com.capspay.model.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


@Entity
@Table(name = "Aa_Eor")
public class Eor implements Serializable {

	private static final long serialVersionUID = -7362318275350034038L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Corp_Code")
	private String corpCode;

	@Column(name = "Corp_Name")
	private String corpName;
	
	@Column(name = "Mastertax_Code")
	private String mastertaxCode;
	
/*	@Column(name = "dba_name")
	private String dbaName;*/
	
	@Column(name = "Fed_Id")
	private String fedId;
	
	@Column(name = "Accountmate_Db")
	private String accountmateDb;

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
	
	@Column(name = "Last_Invoice_Num")
	private Integer lastInvoiceNum;
	
	@Column(name = "Max_Pmt_Amt", precision = 9, scale = 2)
	private BigDecimal maximumPaymentAmount;
	
	@Column(name = "Logo_Path")
	private String logoPath;
	
	@Column(name = "Export_Path")
	private String exportDirectory;
	
	@Column(name = "Employer_Number")
	private String employerNumber;
	
	@Column(name = "Is_Force_Sui_On_Res")
	private Integer isForceSuiOnRes;
	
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

	@Column(name = "Is_Copy_Check_File_In_Export_Path")
	private Integer isCopyCheckFileInExportPath;

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getCorpCode() {
		return corpCode;
	}

	public void setCorpCode(String corpCode) {
		this.corpCode = corpCode;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public String getAccountmateDb() {
		return accountmateDb;
	}

	public void setAccountmateDb(String accountmateDb) {
		this.accountmateDb = accountmateDb;
	}

	public String getMastertaxCode() {
		return mastertaxCode;
	}

	public void setMastertaxCode(String mastertaxCode) {
		this.mastertaxCode = mastertaxCode;
	}

/*	public String getDbaName() {
		return dbaName;
	}

	public void setDbaName(String dbaName) {
		this.dbaName = dbaName;
	}*/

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

	public Integer getLastInvoiceNum() {
		return lastInvoiceNum;
	}

	public void setLastInvoiceNum(Integer lastInvoiceNum) {
		this.lastInvoiceNum = lastInvoiceNum;
	}

	public BigDecimal getMaximumPaymentAmount() {
		return maximumPaymentAmount;
	}

	public void setMaximumPaymentAmount(BigDecimal maximumPaymentAmount) {
		this.maximumPaymentAmount = maximumPaymentAmount;
	}

	public String getLogoPath() {
		return logoPath;
	}

	public void setLogoPath(String logoPath) {
		this.logoPath = logoPath;
	}

	public String getExportDirectory() {
		return exportDirectory;
	}

	public void setExportDirectory(String exportDirectory) {
		this.exportDirectory = exportDirectory;
	}

	public String getEmployerNumber() {
		return employerNumber;
	}

	public void setEmployerNumber(String employerNumber) {
		this.employerNumber = employerNumber;
	}

	public Integer getIsForceSuiOnRes() {
		return isForceSuiOnRes;
	}

	public void setIsForceSuiOnRes(Integer isForceSuiOnRes) {
		this.isForceSuiOnRes = isForceSuiOnRes;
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

	public Integer getIsCopyCheckFileInExportPath() {
		return isCopyCheckFileInExportPath;
	}

	public void setIsCopyCheckFileInExportPath(Integer isCopyCheckFileInExportPath) {
		this.isCopyCheckFileInExportPath = isCopyCheckFileInExportPath;
	}
}
