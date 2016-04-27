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
})


@Entity
@Table(name = "Cl_Client_Sui")
public class ClientBillingSui implements Serializable {
	
	private static final long serialVersionUID = 5727102161217564270L;

	public static String GET_CLIENT_BILLING_SUI_LIST="ClientBillingSui.getClientBillingSuiList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Sui_Id")
	private Integer clientBillingSuiId;
	
	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Eor_Id")
	private Integer eorId;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Rate")
	private Double rate;
	
	@Column(name = "Year")
	private Integer year;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	/*@Column(name = "Is_Include_Other_State_Sui_Wages_In_Ytd")
	private Integer isIncludeOtherStateSuiWagesInYtd;*/
	
	@Column(name = "Import_Datetime")
	private Date importDateTime;
	
	@Column(name = "Import_File_Name")
	private String importFileName;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getClientBillingSuiId() {
		return clientBillingSuiId;
	}

	public void setClientBillingSuiId(Integer clientBillingSuiId) {
		this.clientBillingSuiId = clientBillingSuiId;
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

	/*public Integer getIsIncludeOtherStateSuiWagesInYtd() {
		return isIncludeOtherStateSuiWagesInYtd;
	}

	public void setIsIncludeOtherStateSuiWagesInYtd(Integer isIncludeOtherStateSuiWagesInYtd) {
		this.isIncludeOtherStateSuiWagesInYtd = isIncludeOtherStateSuiWagesInYtd;
	}*/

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

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

}
