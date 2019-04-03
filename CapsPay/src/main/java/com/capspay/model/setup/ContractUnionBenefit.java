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
@Table(name = "Hg_Union_Contract_Benefit_Group")
public class ContractUnionBenefit implements Serializable {

	private static final long serialVersionUID = -7622800287536192442L;

	public static final String GET_CONTRACT_UNION_BENEFIT_LIST = "ContractUnionBenefit.getContractUnionBenefitList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Union_Contract_Benefit_Group_Id")
	private Integer contractUnionBenefitId;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Benefit_Group_Id")
	private Integer benefitGroupId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Union_Code")
	private String unionCode;

	@Column(name = "Rate_Group")
	private String rateGroup;

	@Column(name = "Production_Code")
	private String productionCode;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Benefit_Group_Id", updatable = false, insertable = false)
	BenefitGroup benefitGroupObj;
	
	@Column(name = "Sag_Xml_Contract_Type_Id")
	private Integer xmlContractTypeId;


	public Integer getContractUnionBenefitId() {
		return contractUnionBenefitId;
	}

	public void setContractUnionBenefitId(Integer contractUnionBenefitId) {
		this.contractUnionBenefitId = contractUnionBenefitId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Integer benefitGroupId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public BenefitGroup getBenefitGroupObj() {
		return benefitGroupObj;
	}

	public void setBenefitGroupObj(BenefitGroup benefitGroupObj) {
		this.benefitGroupObj = benefitGroupObj;
	}

	public Integer getXmlContractTypeId() {
		return xmlContractTypeId;
	}

	public void setXmlContractTypeId(Integer xmlContractTypeId) {
		this.xmlContractTypeId = xmlContractTypeId;
	}

}
