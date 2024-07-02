package com.capspay.dto.timecard;

import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Objects;

public class BatchFileUploadDto {
	
	private Long batchId;
	private Integer clientId;
	private Integer projectId;
	private String clientName;
	private String projectName;
	private Integer isStudioPlusClientFolderCreated;
	private Integer isStudioPlusProjectFolderCreated;
	private String workStartDate;
	private Integer fileInputId;
	private List<String> fileList;
	private Integer updateUser;
	private Integer isEnabledForAutomation;

	private boolean isFMSUpload;

   private MultipartFile file;
   private Integer createdBy;
   private String fileName;

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public MultipartFile getFile() {
		return file;
	}

	public void setFile(MultipartFile file) {
		this.file = file;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}


	
	public BatchFileUploadDto() {}
	
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clinetId) {
		this.clientId = clinetId;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	public List<String> getFileList() {
		return fileList;
	}
	public void setFileList(List<String> fileList) {
		this.fileList = fileList;
	}
	public Integer getIsStudioPlusClientFolderCreated() {
		return isStudioPlusClientFolderCreated;
	}
	public void setIsStudioPlusClientFolderCreated(Integer isStudioPlusClientFolderCreated) {
		this.isStudioPlusClientFolderCreated = isStudioPlusClientFolderCreated;
	}
	public Integer getIsStudioPlusProjectFolderCreated() {
		return isStudioPlusProjectFolderCreated;
	}
	public void setIsStudioPlusProjectFolderCreated(Integer isStudioPlusProjectFolderCreated) {
		this.isStudioPlusProjectFolderCreated = isStudioPlusProjectFolderCreated;
	}
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public Integer getFileInputId() {
		return fileInputId;
	}
	public void setFileInputId(Integer fileInputId) {
		this.fileInputId = fileInputId;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	

	@Override
	public int hashCode() {
		return Objects.hash(batchId);
	}
	
	@Override
	public boolean equals(Object obj) {
		if (this == obj)
			return true;
		if (obj == null)
			return false;
		if (getClass() != obj.getClass())
			return false;
		BatchFileUploadDto other = (BatchFileUploadDto) obj;
		return Objects.equals(batchId, other.batchId);
	}

	public Integer getIsEnabledForAutomation() {
		return isEnabledForAutomation;
	}

	public void setIsEnabledForAutomation(Integer isEnabledForAutomation) {
		this.isEnabledForAutomation = isEnabledForAutomation;
	}

	public boolean isFMSUpload() {
		return isFMSUpload;
	}

	public void setFMSUpload(boolean FMSUpload) {
		isFMSUpload = FMSUpload;
	}
}
