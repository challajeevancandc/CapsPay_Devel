package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;

//@Entity
//@Table(name = "pr_tax_type")
public class TaxType implements Serializable {

	private static final long serialVersionUID = 6987740888994978208L;
	
	@Column(name = "idTax_type")
	private Long taxTypeId;
	
	@Column(name = "tax_type")
	private String taxType;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "idSymmetry")
	private Long symmetryId;
	
	@Column(name = "overhead_type")
	private String overheadType;
	
	@Column(name = "overhead_type_cc")
	private String overheadTypeCc;
	
	@Column(name = "overhead_type_uf")
	private String overheadTypeUf;
	
	@Column(name = "state")
	private String state;
	
	@Column(name = "is_employer")
	private int isEmployer = 0;
	
	@Column(name = "is_fed")
	private int isFed = 0;
	
	@Column(name = "is_state")
	private int isState = 0;
	
	@Column(name = "is_local")
	private int isLocal = 0;
	
	@Column(name = "is_symmetry")
	private int isSymmetry = 1;
	
	@Column(name = "is_rate_available")
	private int isRateAvailable = 0;
	
	@Column(name = "exclude_billing")
	private int excludeBilling = 0;
	
	@Column(name = "exclude_eor")
	private int excludeEor = 0;
	
	@Column(name = "sort_order")
	private int sortOrder = 0;	
	
	@Column(name = "rev_gl_acct")
	private String revGlAcct;
	
	@Column(name = "exp_gl_acct")
	private String expGlAcct;
	
	@Column(name = "lia_gl_acct")
	private String liaGlAcct;
	
	@Column(name = "mastertax_code")
	private String masterTaxCode;
	
	@Column(name = "wage_base_type")
	private String wageBaseType;
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private int updateCount = 0;
	
	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime = new Date();
	
	@Column(name = "user_id")
	private String updateUserid;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Integer updateUser = 0;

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
