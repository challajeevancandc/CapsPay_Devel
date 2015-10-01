package com.capspay.model.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name="Eor.getAllEorsForCombo" , 
	                      query="SELECT eor FROM Eor eor WHERE eor.deleted = 0")
})


@Entity
@Table(name = "aa_eor")
public class Eor implements Serializable {

	private static final long serialVersionUID = -7362318275350034038L;
	
	public static String GET_ALL_EORS_FOR_COMBO = "Eor.getAllEorsForCombo";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "ideor")
	private Long eorId;

	@Column(name = "corp_code")
	private String corpCode;

	@Column(name = "corp_name")
	private String corpName;
	
	@Column(name = "mastertax_code")
	private String mastertaxCode;
	
	@Column(name = "dba_name")
	private String dbaName;
	
	@Column(name = "fed_id")
	private String fedId;
	
	@Column(name = "sui_id")
	private String suiId;
	
	@Column(name = "accountmate_db")
	private String accountmateDb;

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
	
	@Column(name = "last_invoice_num")
	private Long lastInvoiceNum;
	
	@Column(name = "max_pmt_amt", precision = 9, scale = 2)
	private BigDecimal maximumPaymentAmount;
	
	@Column(name = "logo_path")
	private String logoPath;
	
	@Column(name = "export_path")
	private String exportDirectory;
	
	@Column(name = "employer_number")
	private String employerNumber;
	
	@Column(name = "is_force_sui_on_res")
	private Integer isForceSuiOnRes;
	
	@Column(name = "is_active")
	private Integer isActive;
	
	@Column(name = "deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public String getDbaName() {
		return dbaName;
	}

	public void setDbaName(String dbaName) {
		this.dbaName = dbaName;
	}

	public String getFedId() {
		return fedId;
	}

	public void setFedId(String fedId) {
		this.fedId = fedId;
	}

	public String getSuiId() {
		return suiId;
	}

	public void setSuiId(String suiId) {
		this.suiId = suiId;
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

	public Long getLastInvoiceNum() {
		return lastInvoiceNum;
	}

	public void setLastInvoiceNum(Long lastInvoiceNum) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
