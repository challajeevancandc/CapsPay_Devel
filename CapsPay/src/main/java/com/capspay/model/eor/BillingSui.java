package com.capspay.model.eor;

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
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name="BillingSui.getBillingSuiListByYear" , 
	                      query="SELECT b FROM BillingSui b WHERE b.deleted = 0 AND b.eorId = :eorId AND b.year = :year "),
	@NamedQuery(name="BillingSui.getBillingSuiComboListByEor" , 
  	                      query="SELECT DISTINCT b.year , b.deleted FROM BillingSui b WHERE b.deleted = 0 AND b.eorId = :eorId ORDER BY b.year ")	  
})


@Entity
@Table(name = "Cl_Client_Sui")
public class BillingSui implements Serializable {

	private static final long serialVersionUID = -7310451678450931898L;

	public static final String GET_BILLING_SUI_YEAR_COMBO_LIST_BY_EOR = "BillingSui.getBillingSuiComboListByEor";
	public static final String GET_BILLING_SUI_LIST_BY_YEAR = "BillingSui.getBillingSuiListByYear";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Sui_Id")
	private Integer billingSuiId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "State")
	private String state;

	@Column(name = "Year")
	private Integer year;

	@Column(name = "Rate")
	private Double rate;

	@Column(name = "Is_Include_Other_State_Sui_Wages_In_Ytd")
	private Integer includeOtherStateSuiWagesInYtd;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Import_Datetime")
	private Date importDateTime;

	@Column(name = "Import_File_Name")
	private String importFileName;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getBillingSuiId() {
		return billingSuiId;
	}

	public void setBillingSuiId(Integer billingSuiId) {
		this.billingSuiId = billingSuiId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public Integer getYear() {
		return year;
	}

	public void setYear(Integer year) {
		this.year = year;
	}

	public Double getRate() {
		return rate;
	}

	public void setRate(Double rate) {
		this.rate = rate;
	}

	public Integer getIncludeOtherStateSuiWagesInYtd() {
		return includeOtherStateSuiWagesInYtd;
	}

	public void setIncludeOtherStateSuiWagesInYtd(Integer includeOtherStateSuiWagesInYtd) {
		this.includeOtherStateSuiWagesInYtd = includeOtherStateSuiWagesInYtd;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getImportDateTime() {
		return importDateTime;
	}

	public void setImportDateTime(Date importDateTime) {
		this.importDateTime = importDateTime;
	}

	public String getImportFileName() {
		return importFileName;
	}

	public void setImportFileName(String importFileName) {
		this.importFileName = importFileName;
	}

	public Integer getDeleted() {
		return deleted;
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

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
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

}
