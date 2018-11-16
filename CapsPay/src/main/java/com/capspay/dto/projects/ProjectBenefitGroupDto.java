package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

public class ProjectBenefitGroupDto implements Serializable {

	private static final long serialVersionUID = 664892059624718957L;
	
	private Integer projectBenefitGroupId;
	private Integer projectId;
	private Integer benefitGroupId; 
	private String benefitGroup;
	private String benefitGrpId;
	private String pictureLength;
	private String otherRate;
	private String benefitProject;
	private Integer benefitProjectId;
	private String benefitSubProject;
	private Integer benefitSubProjectId;
	private Integer deleted;
	private Integer updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	private String description;
	private Integer xmlContractTypeId;
	private String xmlContractTypeName;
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

	public String getBenefitGroup() {
		return benefitGroup;
	}

	public void setBenefitGroup(String benefitGroup) {
		this.benefitGroup = benefitGroup;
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

	public String getBenefitProject() {
		return benefitProject;
	}

	public void setBenefitProject(String benefitProject) {
		this.benefitProject = benefitProject;
	}

	public Integer getBenefitProjectId() {
		return benefitProjectId;
	}

	public void setBenefitProjectId(Integer benefitProjectId) {
		this.benefitProjectId = benefitProjectId;
	}

	public String getBenefitSubProject() {
		return benefitSubProject;
	}

	public void setBenefitSubProject(String benefitSubProject) {
		this.benefitSubProject = benefitSubProject;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public String getSignatoryName() {
		return signatoryName;
	}

	public void setSignatoryName(String signatoryName) {
		this.signatoryName = signatoryName;
	}

}