package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

public class ProjectBenefitGroupDto implements Serializable {

	private static final long serialVersionUID = 664892059624718957L;
	
	private Long projectBenefitGroupId;
	private Long projectId;
	private Long benefitGroupId; 
	private String benefitGroup;
	private String benefitGrpId;
	private String pictureLength;
	private String otherRate;
	private String benefitProject;
	private String benefitSubProject;
	private Integer deleted;
	private Integer updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Long updateUser;
	private String userId;
	private String description;

	public Long getProjectBenefitGroupId() {
		return projectBenefitGroupId;
	}

	public void setProjectBenefitGroupId(Long projectBenefitGroupId) {
		this.projectBenefitGroupId = projectBenefitGroupId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getBenefitGroupId() {
		return benefitGroupId;
	}

	public void setBenefitGroupId(Long benefitGroupId) {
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

	public String getBenefitSubProject() {
		return benefitSubProject;
	}

	public void setBenefitSubProject(String benefitSubProject) {
		this.benefitSubProject = benefitSubProject;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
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

}
