package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class ContractUnionBenefitDto implements Serializable {

	private static final long serialVersionUID = 8429586788306265081L;

	private Integer contractUnionBenefitId;
	private Integer contractUnionId;
	private Integer benefitGroupId;
	private String benefitGroup;
	private String description;
	private String effectiveDate;
	private String unionCode;
	private String rateGroup;
	private String productionCode;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Date createDatetime;
	private Integer updateUser;
	private Integer xmlContractTypeId;
	private String xmlContractTypeName;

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

	public String getBenefitGroup() {
		return benefitGroup;
	}

	public void setBenefitGroup(String benefitGroup) {
		this.benefitGroup = benefitGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getXmlContractTypeId() {
		return xmlContractTypeId;
	}

	public void setXmlContractTypeId(Integer xmlContractTypeId) {
		this.xmlContractTypeId = xmlContractTypeId;
	}

	public String getXmlContractTypeName() {
		return xmlContractTypeName;
	}

	public void setXmlContractTypeName(String xmlContractTypeName) {
		this.xmlContractTypeName = xmlContractTypeName;
	}

}