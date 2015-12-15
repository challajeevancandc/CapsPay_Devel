package com.capspay.dto.common;

import java.io.Serializable;
import java.util.Date;

/**
 * @author svangara
 *
 */
public class TaxTypeDto implements Serializable {
	
	private static final long serialVersionUID = 1L;

	private Integer taxTypeId;
	private String taxType;
	private String description;
	private Integer symmetryId;
	private String overHeadType;
	private String costCodeOverheadType;
	private String uploadFilesOverheadType;
	private String state;
	private Integer isEmployer;
	private Integer isFederal;
	private Integer isState;
	private Integer isLocal;
	private Integer isSymmetry;
	private Integer isRateAvailable;
	private Integer excludeBilling;
	private Integer excludeEor;
	private Integer sortOrder;
	private String revenueGlAccount;
	private String expenseGlAccount;
	private String liaGlAccount;
	private String masterTaxCode;
	private String wageBaseType;
	private Integer deleted = 0;
	private Integer updateCount;
	private Date createDateTime;
	private Date updateDateTime;
	private Integer updateUser;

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

	public String getOverHeadType() {
		return overHeadType;
	}

	public void setOverHeadType(String overHeadType) {
		this.overHeadType = overHeadType;
	}

	public String getCostCodeOverheadType() {
		return costCodeOverheadType;
	}

	public void setCostCodeOverheadType(String costCodeOverheadType) {
		this.costCodeOverheadType = costCodeOverheadType;
	}

	public String getUploadFilesOverheadType() {
		return uploadFilesOverheadType;
	}

	public void setUploadFilesOverheadType(String uploadFilesOverheadType) {
		this.uploadFilesOverheadType = uploadFilesOverheadType;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public Integer getIsEmployer() {
		return isEmployer;
	}

	public void setIsEmployer(Integer isEmployer) {
		this.isEmployer = isEmployer;
	}

	public Integer getIsFederal() {
		return isFederal;
	}

	public void setIsFederal(Integer isFederal) {
		this.isFederal = isFederal;
	}

	public Integer getIsState() {
		return isState;
	}

	public void setIsState(Integer isState) {
		this.isState = isState;
	}

	public Integer getIsLocal() {
		return isLocal;
	}

	public void setIsLocal(Integer isLocal) {
		this.isLocal = isLocal;
	}

	public Integer getIsSymmetry() {
		return isSymmetry;
	}

	public void setIsSymmetry(Integer isSymmetry) {
		this.isSymmetry = isSymmetry;
	}

	public Integer getIsRateAvailable() {
		return isRateAvailable;
	}

	public void setIsRateAvailable(Integer isRateAvailable) {
		this.isRateAvailable = isRateAvailable;
	}

	public Integer getExcludeBilling() {
		return excludeBilling;
	}

	public void setExcludeBilling(Integer excludeBilling) {
		this.excludeBilling = excludeBilling;
	}

	public Integer getExcludeEor() {
		return excludeEor;
	}

	public void setExcludeEor(Integer excludeEor) {
		this.excludeEor = excludeEor;
	}

	public Integer getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(Integer sortOrder) {
		this.sortOrder = sortOrder;
	}

	public String getRevenueGlAccount() {
		return revenueGlAccount;
	}

	public void setRevenueGlAccount(String revenueGlAccount) {
		this.revenueGlAccount = revenueGlAccount;
	}

	public String getExpenseGlAccount() {
		return expenseGlAccount;
	}

	public void setExpenseGlAccount(String expenseGlAccount) {
		this.expenseGlAccount = expenseGlAccount;
	}

	public String getLiaGlAccount() {
		return liaGlAccount;
	}

	public void setLiaGlAccount(String liaGlAccount) {
		this.liaGlAccount = liaGlAccount;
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

	public Date getCreateDateTime() {
		return createDateTime;
	}

	public void setCreateDateTime(Date createDateTime) {
		this.createDateTime = createDateTime;
	}

	public Date getUpdateDateTime() {
		return updateDateTime;
	}

	public void setUpdateDateTime(Date updateDateTime) {
		this.updateDateTime = updateDateTime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
