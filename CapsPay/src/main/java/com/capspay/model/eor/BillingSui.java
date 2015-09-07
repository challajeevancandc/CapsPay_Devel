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
 * model for BillingSui
 * 
 * @author svangara
 * 
 */
@NamedQueries({
	@NamedQuery(name="BillingSui.getBillingSuiListByEor" , 
	                      query="SELECT b FROM BillingSui b WHERE b.deleted = 0  "),
  	@NamedQuery(name="BillingSui.getYearBillingSuiComboList" , 
  	                      query="SELECT b FROM BillingSui b WHERE b.deleted = 0 AND ideor = 1 ORDER BY year ")	                      
})


@Entity
@Table(name = "cl_client_sui")
public class BillingSui implements Serializable {

	private static final long serialVersionUID = -7310451678450931898L;
	
	public static final String GET_BILLING_SUI_LIST_BY_EOR = "BillingSui.getBillingSuiListByEor";
	public static final String GET_BILLING_COMBO_LIST_BY_EOR = "BillingSui.getYearBillingSuiComboList";
	

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_sui")
	private Long id;

	@Column(name = "ideor")
	private Long ideor;

	@Column(name = "idClient")
	private Long idclient;

	@Column(name = "state")
	private String state;

	@Column(name = "year")
	private Integer year;

	@Column(name = "rate")
	private Double rate;

	@Column(name = "include_other_state_sui_wages_in_ytd")
	private Integer includeOtherStateSuiWagesInYtd;

	@Column(name = "effective_date")
	private Date effectiveDate;

	@Column(name = "import_datetime")
	private Date importDateTime;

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

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public Long getIdeor() {
		return ideor;
	}

	public void setIdeor(Long ideor) {
		this.ideor = ideor;
	}

	public Long getIdclient() {
		return idclient;
	}

	public void setIdclient(Long idclient) {
		this.idclient = idclient;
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

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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
