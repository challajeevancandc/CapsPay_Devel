package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.OneToOne;
import javax.persistence.Table;

@Entity
@Table(name = "Cf_Wc_State")
public class WcGroupDetail implements Serializable {

	private static final long serialVersionUID = -2745180043033316823L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Wc_State_Id")
	private Integer wcGroupDetailId;
	
	@Column(name = "Wc_Group_Id")
	private Integer wcGroupId;
	
	@Column(name = "Wc_Code_Id")
	private Integer wcCodeId;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Import_Datetime")
	private Date importDatetime;
	
	@Column(name = "Import_File_Name")
	private String importFileName;
	
	@Column(name = "Is_Based_On_Hours")
	private Integer isBasedOnHours;
	
	@Column(name = "Is_Exclude_Corp")
	private Integer isExcludeCorporations;
	
	@Column(name = "Is_Employee_Workers_Comp")
	private Integer isEmployeeWorkersComp;
	
	@Column(name = "Rate", precision = 9, scale = 2)
	private BigDecimal rate;
	
	@Column(name = "Limit", precision = 9, scale = 2)
	private BigDecimal limit;
	
	@Column(name = "Sub_Wc_Code")
	private String subWorkersCompCode;
	
	@Column(name = "Is_Deleted")
	private Integer deleted = 0;

	@Column(name = "Update_Count")
	private Integer updateCount = 0;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Wc_Code_Id", updatable = false, insertable = false)
	WcCode wcCodeObj;
	
	public Integer getWcGroupDetailId() {
		return wcGroupDetailId;
	}

	public void setWcGroupDetailId(Integer wcGroupDetailId) {
		this.wcGroupDetailId = wcGroupDetailId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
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

	public Integer getIsBasedOnHours() {
		return isBasedOnHours;
	}

	public void setIsBasedOnHours(Integer isBasedOnHours) {
		this.isBasedOnHours = isBasedOnHours;
	}

	public Integer getIsExcludeCorporations() {
		return isExcludeCorporations;
	}

	public void setIsExcludeCorporations(Integer isExcludeCorporations) {
		this.isExcludeCorporations = isExcludeCorporations;
	}

	public Integer getIsEmployeeWorkersComp() {
		return isEmployeeWorkersComp;
	}

	public void setIsEmployeeWorkersComp(Integer isEmployeeWorkersComp) {
		this.isEmployeeWorkersComp = isEmployeeWorkersComp;
	}

	public String getSubWorkersCompCode() {
		return subWorkersCompCode;
	}

	public void setSubWorkersCompCode(String subWorkersCompCode) {
		this.subWorkersCompCode = subWorkersCompCode;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public BigDecimal getLimit() {
		return limit;
	}

	public void setLimit(BigDecimal limit) {
		this.limit = limit;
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

	/*public WcCode getWcCodeObj() {
		return wcCodeObj;
	}

	public void setWcCodeObj(WcCode wcCodeObj) {
		this.wcCodeObj = wcCodeObj;
	}*/
	
}
