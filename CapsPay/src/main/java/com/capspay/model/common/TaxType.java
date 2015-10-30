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
@Table(name = "pr_tax_type")
public class TaxType implements Serializable {

	private static final long serialVersionUID = 8612523731895071205L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idTax_type")
	private Long taxTypeId;
	
	@Column(name = "tax_type")
	private String taxType;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "idSymmetry")
	private Long symmetryId;
	
	@Column(name = "overhead_type")
	private String overHeadType;
	
	@Column(name = "overhead_type_cc")
	private String costCodeOverheadType;
	
	@Column(name = "overhead_type_uf")
	private String uploadFilesOverheadType;
	
	@Column(name = "state")
	private String state;
	
	@Column(name = "is_employer")
	private Integer isEmployer;
	
	@Column(name = "is_fed")
	private Integer isFederal;
	
	@Column(name = "is_state")
	private Integer isState;
	
	@Column(name = "is_local")
	private Integer isLocal;
	
	@Column(name = "is_symmetry")
	private Integer isSymmetry;
	
	@Column(name = "is_rate_available")
	private Integer isRateAvailable;
	
	@Column(name = "exclude_billing")
	private Integer excludeBilling;
	
	@Column(name = "exclude_eor")
	private Integer excludeEor;
	
	@Column(name = "sort_order")
	private Integer sortOrder;
	
	@Column(name = "rev_gl_acct")
	private String revenueGlAccount;
	
	@Column(name = "exp_gl_acct")
	private String expenseGlAccount;
	
	@Column(name = "lia_gl_acct")
	private String liaGlAccount;
	
	@Column(name = "mastertax_code")
	private String masterTaxCode;
	
	@Column(name = "wage_base_type")
	private String wageBaseType;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount;
	
	@Column(name = "create_datetime")
	private Date createDateTime;
	
	@Column(name = "update_datetime")
	private Date updateDateTime;
	
	@Column(name = "update_user")
	private Integer updateUser;

	
	public Long getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Long taxTypeId) {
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

	public Long getSymmetryId() {
		return symmetryId;
	}

	public void setSymmetryId(Long symmetryId) {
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
