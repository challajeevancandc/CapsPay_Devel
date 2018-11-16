package com.capspay.model.projects;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Cl_Project_Benefit_Grp")
public class ProjectBenefitGroup implements Serializable {

	private static final long serialVersionUID = 3153491027586046314L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Project_Benefit_Grp_Id")
	private Integer projectBenefitGroupId;

	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "Benefit_Group_Id")
	private Integer benefitGroupId;

	@Column(name = "Benefit_Grp_Id")
	private String benefitGrpId;

	@Column(name = "Picture_Length")
	private String pictureLength;

	@Column(name = "Other_Rate")
	private String otherRate;

	@Column(name = "Benefit_Project_Id")
	private Integer benefitProjectId;

	@Column(name = "Benefit_Sub_Project_Id")
	private Integer benefitSubProjectId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Sag_Xml_Contract_Type_Id")
	private Integer xmlContractTypeId;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Signatory_Name")
	private String signatoryName;

	public Integer getProjectBenefitGroupId() {
		return projectBenefitGroupId;
	}

	public void setProjectBenefitGroupId(Integer projectBenefitGroupId) {
		this.projectBenefitGroupId = projectBenefitGroupId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Integer benefitGroupId) {
		this.benefitGroupId = benefitGroupId;
	}

	public String getBenefitGrpId() {
		return benefitGrpId;
	}

	public void setBenefitGrpId(String benefitGrpId) {
		this.benefitGrpId = benefitGrpId;
	}

	public String getPictureLength() {
		return pictureLength;
	}

	public void setPictureLength(String pictureLength) {
		this.pictureLength = pictureLength;
	}

	public String getOtherRate() {
		return otherRate;
	}

	public void setOtherRate(String otherRate) {
		this.otherRate = otherRate;
	}

	public Integer getBenefitProjectId() {
		return benefitProjectId;
	}

	public void setBenefitProjectId(Integer benefitProjectId) {
		this.benefitProjectId = benefitProjectId;
	}

	public Integer getBenefitSubProjectId() {
		return benefitSubProjectId;
	}

	public void setBenefitSubProjectId(Integer benefitSubProjectId) {
		this.benefitSubProjectId = benefitSubProjectId;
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

	public Integer getXmlContractTypeId() {
		return xmlContractTypeId;
	}

	public void setXmlContractTypeId(Integer xmlContractTypeId) {
		this.xmlContractTypeId = xmlContractTypeId;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public String getSignatoryName() {
		return signatoryName;
	}

	public void setSignatoryName(String signatoryName) {
		this.signatoryName = signatoryName;
	}
}