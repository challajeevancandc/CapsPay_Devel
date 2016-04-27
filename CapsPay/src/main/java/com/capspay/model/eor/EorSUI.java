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
 * model for EorSUI
 * 
 * @author svangara
 * 
 */


@NamedQueries({
	@NamedQuery(name="EorSUI.getEorSuiListByEor" , 
	                      query="SELECT e FROM EorSUI e WHERE e.deleted = 0 And e.eorId = :eorId AND e.year = :year ORDER BY e.state , e.year , e.effectiveDate , e.updateDatetime  "),
  	@NamedQuery(name="EorSUI.getYearComboList" , 
  	                      query="SELECT  DISTINCT e.year , e.deleted FROM EorSUI e WHERE e.deleted = 0 AND e.eorId = :eorId ORDER BY e.year ")	                      
})

@Entity
@Table(name = "Aa_Eor_Sui")
public class EorSUI implements Serializable {

	private static final long serialVersionUID = 5365199205198371714L;

	public static final String GET_EOR_SUI_LIST_BY_EOR = "EorSUI.getEorSuiListByEor";
	public static final String GET_Eor_SUI_YEAR_COMBO_LIST_BY_EOR = "EorSUI.getYearComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Sui_Id")
	private Integer eorSuiId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "State")
	private String state;

	@Column(name = "Year")
	private Integer year;

	@Column(name = "Rate")
	private Double rate;

	/*@Column(name = "Is_Include_Other_State_Sui_Wages_In_Ytd")
	private Integer includeOtherStateSuiWagesInYtd;*/

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Import_Datetime")
	private Date importDatetime;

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

	public Integer getEorSuiId() {
		return eorSuiId;
	}

	public void setEorSuiId(Integer eorSuiId) {
		this.eorSuiId = eorSuiId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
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

	/*public Integer getIncludeOtherStateSuiWagesInYtd() {
		return includeOtherStateSuiWagesInYtd;
	}

	public void setIncludeOtherStateSuiWagesInYtd(Integer includeOtherStateSuiWagesInYtd) {
		this.includeOtherStateSuiWagesInYtd = includeOtherStateSuiWagesInYtd;
	}*/

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getImportDatetime() {
		return importDatetime;
	}

	public void setImportDatetime(Date importDatetime) {
		this.importDatetime = importDatetime;
	}

	public String getImportFileName() {
		return importFileName;
	}

	public void setImportFileName(String importFileName) {
		this.importFileName = importFileName;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

}
