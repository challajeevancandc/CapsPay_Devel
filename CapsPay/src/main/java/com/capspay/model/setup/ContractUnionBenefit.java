package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name = "ContractUnionBenefit.getContractUnionBenefitList", 
			query = "SELECT c FROM ContractUnionBenefit c WHERE c.deleted = 0 "
					+ "AND c.contractUnionId = :contractUnionId ORDER BY c.effectiveDate ") 
})

@Entity
@Table(name = "hg_union_contract_benefit_group")
public class ContractUnionBenefit implements Serializable {

	private static final long serialVersionUID = -7622800287536192442L;
	
	public static final String GET_CONTRACT_UNION_BENEFIT_LIST = "ContractUnionBenefit.getContractUnionBenefitList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idunion_contract_benefit_group")
	private Long contractUnionBenefitId;
	
	@Column(name = "idUnionContract")
	private Long contractUnionId;
	
	@Column(name = "idbenefit_group")
	private Long benefitGroupId;
	
	@Column(name = "effective_date")
	private String effectiveDate;
	
	@Column(name = "union_code")
	private String unionCode;
	
	@Column(name = "rate_group")
	private String rateGroup;
	
	@Column(name = "production_code")
	private String productionCode;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idbenefit_group", updatable = false, insertable = false)
	BenefitGroup benefitGroupObj;

	public Long getContractUnionBenefitId() {
		return contractUnionBenefitId;
	}

	public void setContractUnionBenefitId(Long contractUnionBenefitId) {
		this.contractUnionBenefitId = contractUnionBenefitId;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Long benefitGroupId) {
		this.benefitGroupId = benefitGroupId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getUnionCode() {
		return unionCode;
	}

	public void setUnionCode(String unionCode) {
		this.unionCode = unionCode;
	}

	public String getRateGroup() {
		return rateGroup;
	}

	public void setRateGroup(String rateGroup) {
		this.rateGroup = rateGroup;
	}

	public String getProductionCode() {
		return productionCode;
	}

	public void setProductionCode(String productionCode) {
		this.productionCode = productionCode;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public BenefitGroup getBenefitGroupObj() {
		return benefitGroupObj;
	}

	public void setBenefitGroupObj(BenefitGroup benefitGroupObj) {
		this.benefitGroupObj = benefitGroupObj;
	}
	
}
