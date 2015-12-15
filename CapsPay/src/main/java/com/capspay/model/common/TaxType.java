package com.capspay.model.common;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


/**
 * @author svangara
 *
 */
@Entity
@Table(name = "Pr_Tax_Type")
public class TaxType implements Serializable {

	private static final long serialVersionUID = 8612523731895071205L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tax_Type_Id")
	private Integer taxTypeId;
	
	@Column(name = "Tax_Type")
	private String taxType;
	
	@Column(name = "Description")
	private String description;
	
	@Column(name = "Symmetry_Id")
	private Integer symmetryId;
	
	@Column(name = "Overhead_Type")
	private String overHeadType;
	
	@Column(name = "Overhead_Type_Cc")
	private String costCodeOverheadType;
	
	@Column(name = "Overhead_Type_Uf")
	private String uploadFilesOverheadType;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Is_Employer")
	private Integer isEmployer;
	
	@Column(name = "Is_Fed")
	private Integer isFederal;
	
	@Column(name = "Is_State")
	private Integer isState;
	
	@Column(name = "Is_Local")
	private Integer isLocal;
	
	@Column(name = "Is_Symmetry")
	private Integer isSymmetry;
	
	@Column(name = "Is_Rate_Available")
	private Integer isRateAvailable;
	
	@Column(name = "Is_Exclude_Billing")
	private Integer excludeBilling;
	
	@Column(name = "Is_Exclude_Eor")
	private Integer excludeEor;
	
	@Column(name = "Sort_Order")
	private Integer sortOrder;
	
	@Column(name = "Rev_Gl_Acct")
	private String revenueGlAccount;
	
	@Column(name = "Exp_Gl_Acct")
	private String expenseGlAccount;
	
	@Column(name = "Lia_Gl_Acct")
	private String liaGlAccount;
	
	@Column(name = "Mastertax_Code")
	private String masterTaxCode;
	
	@Column(name = "Wage_Base_Type")
	private String wageBaseType;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDateTime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Created_On")
	private Date createDateTime;

	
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
