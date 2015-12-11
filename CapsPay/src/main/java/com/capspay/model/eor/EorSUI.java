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
@Table(name = "aa_eor_sui")
public class EorSUI implements Serializable {

	private static final long serialVersionUID = 5365199205198371714L;
	
	public static final String GET_EOR_SUI_LIST_BY_EOR = "EorSUI.getEorSuiListByEor";
	public static final String GET_Eor_SUI_YEAR_COMBO_LIST_BY_EOR = "EorSUI.getYearComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "ideor_sui")
	private Long eorSuiId;

	@Column(name = "ideor")
	private Long eorId;

	@Column(name = "state")
	private String state;

	@Column(name = "year")
	private Integer year;

	@Column(name = "rate")
	private Double rate;

	@Column(name = "include_other_state_sui_wages_in_ytd")
	private Integer includeOtherStateSuiWagesInYtd;

	@Column(name = "effective_date")
	private String effectiveDate;

	@Column(name = "import_datetime")
	private Date importDatetime;

	@Column(name = "import_file_name")
	private String importFileName;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getEorSuiId() {
		return eorSuiId;
	}

	public void setEorSuiId(Long eorSuiId) {
		if(eorSuiId == null){
			this.eorSuiId = 0L;
		}else{
			this.eorSuiId = eorSuiId;
		}
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public Integer getIncludeOtherStateSuiWagesInYtd() {
		return includeOtherStateSuiWagesInYtd;
	}

	public void setIncludeOtherStateSuiWagesInYtd(
			Integer includeOtherStateSuiWagesInYtd) {
		this.includeOtherStateSuiWagesInYtd = includeOtherStateSuiWagesInYtd;
	}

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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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
