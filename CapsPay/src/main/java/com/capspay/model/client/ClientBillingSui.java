package com.capspay.model.client;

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

@NamedQueries({
	@NamedQuery(name="ClientBillingSui.getClientBillingSuiList" , 
	                      query="SELECT cl FROM ClientBillingSui cl WHERE cl.eorId=:eorId AND cl.clientId =:clientId AND cl.year =:year AND cl.deleted = 0")
	/*@NamedQuery(name="ClientBillingSui.getYearComboList" , 
    					  query="SELECT DISTINCT cl.year,cl.deleted FROM ClientBillingSui cl WHERE cl.deleted = 0  ORDER BY cl.year ")*/
})


@Entity
@Table(name = "cl_client_sui")
public class ClientBillingSui implements Serializable {
	
	private static final long serialVersionUID = 5727102161217564270L;

	public static String GET_CLIENT_BILLING_SUI_LIST="ClientBillingSui.getClientBillingSuiList";
//	public static String GET_CLIENT_BILLING_SUI_YEAR_COMBO_LIST_BY_EOR = "ClientBillingSui.getYearComboList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient_sui")
	private Long clientBillingSuiId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "ideor")
	private Long eorId;
	
	@Column(name = "state")
	private String state;
	
	@Column(name = "rate")
	private Double rate;
	
	@Column(name = "year")
	private Integer year;
	
	@Column(name = "effective_date")
	private String effectiveDate;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "include_other_state_sui_wages_in_ytd")
	private Integer isIncludeOtherStateSuiWagesInYtd;
	
	@Column(name = "import_datetime")
	private Date importDateTime;
	
	@Column(name = "import_file_name")
	private String importFileName;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;
	
	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getClientBillingSuiId() {
		return clientBillingSuiId;
	}

	public void setClientBillingSuiId(Long clientBillingSuiId) {
		if (clientBillingSuiId == null) {
			this.clientBillingSuiId = 0L;
		} else {
			this.clientBillingSuiId = clientBillingSuiId;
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

	public Double getRate() {
		return rate;
	}

	public void setRate(Double rate) {
		this.rate = rate;
	}

	public Integer getYear() {
		return year;
	}

	public void setYear(Integer year) {
		this.year = year;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public Integer getIsIncludeOtherStateSuiWagesInYtd() {
		return isIncludeOtherStateSuiWagesInYtd;
	}

	public void setIsIncludeOtherStateSuiWagesInYtd(
			Integer isIncludeOtherStateSuiWagesInYtd) {
		this.isIncludeOtherStateSuiWagesInYtd = isIncludeOtherStateSuiWagesInYtd;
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
		this.deleted = deleted;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

}
