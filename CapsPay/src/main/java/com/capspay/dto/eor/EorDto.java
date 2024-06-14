package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class EorDto implements Serializable {

	private static final long serialVersionUID = 3306151670891795224L;

	private Integer eorId;
	private String corpCode;
	private String corpName;
	private String mastertaxCode;
/*	private String dbaName;*/
	private String fedId;
	private String accountmateDb;
	private String address1;
	private String address2;
	private String city;
	private String state;
	private String zip;
	private String country;
	private Integer lastInvoiceNum;
	private BigDecimal maximumPaymentAmount;
	private String logoPath;
	private String exportDirectory;
	private String employerNumber;
	private Integer isForceSuiOnRes;
	private Integer isActive;
	private String systemMessage;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;
	private String userId;
	private Integer eorStatusId;
	private String eorYear;
	private String w2PeriodLastWorkDate;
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

	/*public String getDbaName() {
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

	public String getSystemMessage() {
		return systemMessage;
	}

	public void setSystemMessage(String systemMessage) {
		this.systemMessage = systemMessage;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getEorStatusId() {
		return eorStatusId;
	}

	public void setEorStatusId(Integer eorStatusId) {
		this.eorStatusId = eorStatusId;
	}

	public String getEorYear() {
		return eorYear;
	}

	public void setEorYear(String eorYear) {
		this.eorYear = eorYear;
	}

	public String getW2PeriodLastWorkDate() {
		return w2PeriodLastWorkDate;
	}

	public void setW2PeriodLastWorkDate(String w2PeriodLastWorkDate) {
		this.w2PeriodLastWorkDate = w2PeriodLastWorkDate;
	}

	public Integer getIsCopyCheckFileInExportPath() {
		return isCopyCheckFileInExportPath;
	}

	public void setIsCopyCheckFileInExportPath(Integer isCopyCheckFileInExportPath) {
		this.isCopyCheckFileInExportPath = isCopyCheckFileInExportPath;
	}
}