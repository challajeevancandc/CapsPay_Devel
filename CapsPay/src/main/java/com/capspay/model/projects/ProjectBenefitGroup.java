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
@Table(name = "cl_project_benefit_grp")
public class ProjectBenefitGroup implements Serializable {

	private static final long serialVersionUID = 3153491027586046314L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idproject_benefit_grp")
	private Long projectBenefitGroupId;
	
	@Column(name = "idProject")
	private Long projectId;
	
	@Column(name = "idbenefit_group")
	private Long benefitGroupId; // Should be int
	
	@Column(name = "zz_benefit_grp")
	private String benefitGroup;
	
	@Column(name = "benefit_grp_id")
	private String benefitGrpId; // Should be Long/Int
	
	@Column(name = "picture_length")
	private String pictureLength; // Should be int
	
	@Column(name = "other_rate")
	private String otherRate;
	
	@Column(name = "benefit_project")
	private String benefitProject;
	
	@Column(name = "benefit_sub_project")
	private String benefitSubProject;
	
	@Column(name = "Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "create_datetime")
	private Date createDatetime;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;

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

}
