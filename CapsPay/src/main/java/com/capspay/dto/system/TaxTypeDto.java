package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class TaxTypeDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 6795405156418851571L;

	private Integer taxTypeId;
	private String taxType;
	private String description;
	private Integer symmetryId;
	private String overheadType;
	private String overheadTypeCc;
	private String overheadTypeUf;
	private String state;
	private int isEmployer = 0;
	private int isFed = 0;
	private int isState = 0;
	private int isLocal = 0;
	private int isSymmetry = 1;
	private int isRateAvailable = 0;
	private int excludeBilling = 0;
	private int excludeEor = 0;
	private int sortOrder = 0;
	private String revGlAcct;
	private String expGlAcct;
	private String liaGlAcct;
	private String masterTaxCode;
	private String wageBaseType;
	private int deleted = 0;
	private int updateCount = 0;
	private Date createDatetime = new Date();
	private String updateUserid;
	private Date updateDatetime = new Date();
	private Integer updateUser = 0;

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getSymmetryId() {
		return symmetryId;
	}

	public void setSymmetryId(Integer symmetryId) {
		this.symmetryId = symmetryId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public String getOverheadTypeCc() {
		return overheadTypeCc;
	}

	public void setOverheadTypeCc(String overheadTypeCc) {
		this.overheadTypeCc = overheadTypeCc;
	}

	public String getOverheadTypeUf() {
		return overheadTypeUf;
	}

	public void setOverheadTypeUf(String overheadTypeUf) {
		this.overheadTypeUf = overheadTypeUf;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public int getIsEmployer() {
		return isEmployer;
	}

	public void setIsEmployer(int isEmployer) {
		this.isEmployer = isEmployer;
	}

	public int getIsFed() {
		return isFed;
	}

	public void setIsFed(int isFed) {
		this.isFed = isFed;
	}

	public int getIsState() {
		return isState;
	}

	public void setIsState(int isState) {
		this.isState = isState;
	}

	public int getIsLocal() {
		return isLocal;
	}

	public void setIsLocal(int isLocal) {
		this.isLocal = isLocal;
	}

	public int getIsSymmetry() {
		return isSymmetry;
	}

	public void setIsSymmetry(int isSymmetry) {
		this.isSymmetry = isSymmetry;
	}

	public int getIsRateAvailable() {
		return isRateAvailable;
	}

	public void setIsRateAvailable(int isRateAvailable) {
		this.isRateAvailable = isRateAvailable;
	}

	public int getExcludeBilling() {
		return excludeBilling;
	}

	public void setExcludeBilling(int excludeBilling) {
		this.excludeBilling = excludeBilling;
	}

	public int getExcludeEor() {
		return excludeEor;
	}

	public void setExcludeEor(int excludeEor) {
		this.excludeEor = excludeEor;
	}

	public int getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(int sortOrder) {
		this.sortOrder = sortOrder;
	}

	public String getRevGlAcct() {
		return revGlAcct;
	}

	public void setRevGlAcct(String revGlAcct) {
		this.revGlAcct = revGlAcct;
	}

	public String getExpGlAcct() {
		return expGlAcct;
	}

	public void setExpGlAcct(String expGlAcct) {
		this.expGlAcct = expGlAcct;
	}

	public String getLiaGlAcct() {
		return liaGlAcct;
	}

	public void setLiaGlAcct(String liaGlAcct) {
		this.liaGlAcct = liaGlAcct;
	}

	public String getMasterTaxCode() {
		return masterTaxCode;
	}

	public void setMasterTaxCode(String masterTaxCode) {
		this.masterTaxCode = masterTaxCode;
	}

	public String getWageBaseType() {
		return wageBaseType;
	}

	public void setWageBaseType(String wageBaseType) {
		this.wageBaseType = wageBaseType;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public String getUpdateUserid() {
		return updateUserid;
	}

	public void setUpdateUserid(String updateUserid) {
		this.updateUserid = updateUserid;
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
