package com.capspay.dto.combo;

import java.io.Serializable;
import java.util.Date;

public class ClientProdCoHierarchyDto implements Serializable {

	private static final long serialVersionUID = 6863646066153727474L;

	private Long prodCoHierarchyId;
	private Long ccProdCo;
	private Long ccProject;
	private String clientName;
	private String projName;
	private Long clientId;
	private Long projectId;
	private String source;
	private Integer deleted;
	private Date createdOn;
	private Date updatedOn;
	private Integer updatedBy;
	private String productionCompanyName;
	private String producerName;
	private Long producerNumber;
	private String majorClientName;
	private Long majorClientNumber;
	private String orgType;
	private String companyId;

	public Long getProdCoHierarchyId() {
		return prodCoHierarchyId;
	}

	public void setProdCoHierarchyId(Long prodCoHierarchyId) {
		this.prodCoHierarchyId = prodCoHierarchyId;
	}

	public Long getCcProdCo() {
		return ccProdCo;
	}

	public void setCcProdCo(Long ccProdCo) {
		this.ccProdCo = ccProdCo;
	}

	public Long getCcProject() {
		return ccProject;
	}

	public void setCcProject(Long ccProject) {
		this.ccProject = ccProject;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getProjName() {
		return projName;
	}

	public void setProjName(String projName) {
		this.projName = projName;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

	public String getProductionCompanyName() {
		return productionCompanyName;
	}

	public void setProductionCompanyName(String productionCompanyName) {
		this.productionCompanyName = productionCompanyName;
	}

	public String getProducerName() {
		return producerName;
	}

	public void setProducerName(String producerName) {
		this.producerName = producerName;
	}

	public Long getProducerNumber() {
		return producerNumber;
	}

	public void setProducerNumber(Long producerNumber) {
		this.producerNumber = producerNumber;
	}

	public String getMajorClientName() {
		return majorClientName;
	}

	public void setMajorClientName(String majorClientName) {
		this.majorClientName = majorClientName;
	}

	public Long getMajorClientNumber() {
		return majorClientNumber;
	}

	public void setMajorClientNumber(Long majorClientNumber) {
		this.majorClientNumber = majorClientNumber;
	}

	public String getOrgType() {
		return orgType;
	}

	public void setOrgType(String orgType) {
		this.orgType = orgType;
	}

	public String getCompanyId() {
		return companyId;
	}

	public void setCompanyId(String companyId) {
		this.companyId = companyId;
	}

}
