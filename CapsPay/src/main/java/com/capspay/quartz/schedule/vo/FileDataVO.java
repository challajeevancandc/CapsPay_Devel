package com.capspay.quartz.schedule.vo;

import java.util.Map;

import org.springframework.web.multipart.MultipartFile;

import com.capspay.utils.UploadTypeEnum;

public class FileDataVO {
	
	private String fileName;
	private String projectName;
	private String clientName;
	private Integer projectId;
	private Integer clientId;
	private Integer clientOrganizationId;
	private Integer projectOrganizationId;
	private Integer invoiceNumber;
	private Integer invoiceGroupNumber;
	private String invoiceDate;
	private String fileRefId;
	private Integer batchId;
	private Long reportAuditId;
	private Integer projectOrganizationEditsId;
	private Integer projectOrganizationInvoicesId;
	
	private String reportName;
	private String ssn;
	private String firstName;
	private String lastName;
	private String workStartDate;
	private String workEndDate;
	private String eorEmployeeID;
	private String checkDate;
	private String checkNumber;
	private String checkAmount;
	private String alternateEmployeeID;
	private String taxYear;
	private String isVoid;
	private String eorId;
	private Long paySheetId;
	private Boolean isOverride;
	private Long invoiceGroupId;
	private Boolean isInvoiceReport;
	private Integer clientParentId;
	private String clientParentName;
	private Integer clientParentOrgId;
	private String token;
	private String batchEntryAuditFileName;
	private String clientBatchEntryAuditFileName;
	private Boolean isCBEAReport;
	
	private MultipartFile file;
	
	private Map<String, Object> invoiceAuditMetadataMap;
	private Map<String, Object> batchAuditMetadataMap;
	private String batchEntryAuditMetadata;
	private String clientBatchEntryAuditMetadata;
	private String preInvoiceAuditMetadata;
	private String costCodeMetadata;
	private String costCodeAuditFileName;
	private UploadTypeEnum type;
	private boolean isStudioPlusRequest;
	private String metadata;
	private String templateId;
	private String defaultOrganizationId;
	private String studioPlusToken;
	private Integer destinationSourceId;
	private boolean isCostCodeUpload;
	private String costCodeExportPath;
	private boolean isStudioPlusUserRequest;
	private boolean isFileUploadedtoStudioPlus;
	private Map<String, String> studioPlusMetadataMap;
	private Integer createdBy;
	
	private String uploadFileName;
	private Boolean isReviewFile;
	private String fileExtn;

	private String batchEntryFileRefId;
	private String costCodeFileRefId;
	private Integer officeId;
	private String amcustomerNumber;
	private String batchList;


	private String jobType;

	private boolean isClientRequest=false;

	private boolean isProjectRequest=false;

	private Integer isDeleted=0;

	public String getFileName() {
		return fileName;
	}
	public void setFileName(String fileName) {
		this.fileName = fileName;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public Integer getClientOrganizationId() {
		return clientOrganizationId;
	}
	public void setClientOrganizationId(Integer clientOrganizationId) {
		this.clientOrganizationId = clientOrganizationId;
	}
	public Integer getProjectOrganizationId() {
		return projectOrganizationId;
	}
	public void setProjectOrganizationId(Integer projectOrganizationId) {
		this.projectOrganizationId = projectOrganizationId;
	}
	public Integer getInvoiceNumber() {
		return invoiceNumber;
	}
	public void setInvoiceNumber(Integer invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}
	public Integer getInvoiceGroupNumber() {
		return invoiceGroupNumber;
	}
	public void setInvoiceGroupNumber(Integer invoiceGroupNumber) {
		this.invoiceGroupNumber = invoiceGroupNumber;
	}
	public String getInvoiceDate() {
		return invoiceDate;
	}
	public void setInvoiceDate(String invoiceDate) {
		this.invoiceDate = invoiceDate;
	}
	public String getFileRefId() {
		return fileRefId;
	}
	public void setFileRefId(String fileRefId) {
		this.fileRefId = fileRefId;
	}
	public Integer getBatchId() {
		return batchId;
	}
	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}
	public Long getReportAuditId() {
		return reportAuditId;
	}
	public void setReportAuditId(Long reportAuditId) {
		this.reportAuditId = reportAuditId;
	}
	public String getSsn() {
		return ssn;
	}
	public void setSsn(String ssn) {
		this.ssn = ssn;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public String getWorkEndDate() {
		return workEndDate;
	}
	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}
	public String getEorEmployeeID() {
		return eorEmployeeID;
	}
	public void setEorEmployeeID(String eorEmployeeID) {
		this.eorEmployeeID = eorEmployeeID;
	}
	public String getCheckDate() {
		return checkDate;
	}
	public void setCheckDate(String checkDate) {
		this.checkDate = checkDate;
	}
	public String getCheckNumber() {
		return checkNumber;
	}
	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
	}
	public String getCheckAmount() {
		return checkAmount;
	}
	public void setCheckAmount(String checkAmount) {
		this.checkAmount = checkAmount;
	}
	public String getAlternateEmployeeID() {
		return alternateEmployeeID;
	}
	public void setAlternateEmployeeID(String alternateEmployeeID) {
		this.alternateEmployeeID = alternateEmployeeID;
	}
	public String getTaxYear() {
		return taxYear;
	}
	public void setTaxYear(String taxYear) {
		this.taxYear = taxYear;
	}
	public String getIsVoid() {
		return isVoid;
	}
	public void setIsVoid(String isVoid) {
		this.isVoid = isVoid;
	}
	public String getEorId() {
		return eorId;
	}
	public void setEorId(String eorId) {
		this.eorId = eorId;
	}
	public Long getPaySheetId() {
		return paySheetId;
	}
	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}
	public Boolean getIsOverride() {
		return isOverride;
	}
	public void setIsOverride(Boolean isOverride) {
		this.isOverride = isOverride;
	}
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public Boolean getIsInvoiceReport() {
		return isInvoiceReport;
	}
	public void setIsInvoiceReport(Boolean isInvoiceReport) {
		this.isInvoiceReport = isInvoiceReport;
	}
	public Integer getClientParentId() {
		return clientParentId;
	}
	public void setClientParentId(Integer clientParentId) {
		this.clientParentId = clientParentId;
	}
	public String getClientParentName() {
		return clientParentName;
	}
	public void setClientParentName(String clientParentName) {
		this.clientParentName = clientParentName;
	}
	public Integer getClientParentOrgId() {
		return clientParentOrgId;
	}
	public void setClientParentOrgId(Integer clientParentOrgId) {
		this.clientParentOrgId = clientParentOrgId;
	}
	public String getToken() {
		return token;
	}
	public void setToken(String token) {
		this.token = token;
	}
	public MultipartFile getFile() {
		return file;
	}
	public void setFile(MultipartFile file) {
		this.file = file;
	}
	public String getBatchEntryAuditFileName() {
		return batchEntryAuditFileName;
	}
	public void setBatchEntryAuditFileName(String batchEntryAuditFileName) {
		this.batchEntryAuditFileName = batchEntryAuditFileName;
	}
	public Map<String, Object> getInvoiceAuditMetadataMap() {
		return invoiceAuditMetadataMap;
	}
	public void setInvoiceAuditMetadataMap(Map<String, Object> invoiceAuditMetadataMap) {
		this.invoiceAuditMetadataMap = invoiceAuditMetadataMap;
	}
	public String getBatchEntryAuditMetadata() {
		return batchEntryAuditMetadata;
	}
	public void setBatchEntryAuditMetadata(String batchEntryAuditMetadata) {
		this.batchEntryAuditMetadata = batchEntryAuditMetadata;
	}
	public String getClientBatchEntryAuditFileName() {
		return clientBatchEntryAuditFileName;
	}
	public void setClientBatchEntryAuditFileName(String clientBatchEntryAuditFileName) {
		this.clientBatchEntryAuditFileName = clientBatchEntryAuditFileName;
	}
	public Boolean getIsCBEAReport() {
		return isCBEAReport;
	}
	public void setIsCBEAReport(Boolean isCBEAReport) {
		this.isCBEAReport = isCBEAReport;
	}
	public String getCostCodeMetadata() {
		return costCodeMetadata;
	}
	public void setCostCodeMetadata(String costCodeMetadata) {
		this.costCodeMetadata = costCodeMetadata;
	}
	public String getCostCodeAuditFileName() {
		return costCodeAuditFileName;
	}
	public void setCostCodeAuditFileName(String costCodeAuditFileName) {
		this.costCodeAuditFileName = costCodeAuditFileName;
	}
	public Integer getProjectOrganizationEditsId() {
		return projectOrganizationEditsId;
	}
	public void setProjectOrganizationEditsId(Integer projectOrganizationEditsId) {
		this.projectOrganizationEditsId = projectOrganizationEditsId;
	}
	public Integer getProjectOrganizationInvoicesId() {
		return projectOrganizationInvoicesId;
	}
	public void setProjectOrganizationInvoicesId(Integer projectOrganizationInvoicesId) {
		this.projectOrganizationInvoicesId = projectOrganizationInvoicesId;
	}
	public String getClientBatchEntryAuditMetadata() {
		return clientBatchEntryAuditMetadata;
	}
	public void setClientBatchEntryAuditMetadata(String clientBatchEntryAuditMetadata) {
		this.clientBatchEntryAuditMetadata = clientBatchEntryAuditMetadata;
	}
	public String getPreInvoiceAuditMetadata() {
		return preInvoiceAuditMetadata;
	}
	public void setPreInvoiceAuditMetadata(String preInvoiceAuditMetadata) {
		this.preInvoiceAuditMetadata = preInvoiceAuditMetadata;
	}
	public UploadTypeEnum getType() {
		return type;
	}
	public void setType(UploadTypeEnum type) {
		this.type = type;
	}
	public boolean isStudioPlusRequest() {
		return isStudioPlusRequest;
	}
	public void setStudioPlusRequest(boolean isStudioPlusRequest) {
		this.isStudioPlusRequest = isStudioPlusRequest;
	}
	public String getMetadata() {
		return metadata;
	}
	public void setMetadata(String metadata) {
		this.metadata = metadata;
	}
	public String getTemplateId() {
		return templateId;
	}
	public void setTemplateId(String templateId) {
		this.templateId = templateId;
	}
	public String getDefaultOrganizationId() {
		return defaultOrganizationId;
	}
	public void setDefaultOrganizationId(String defaultOrganizationId) {
		this.defaultOrganizationId = defaultOrganizationId;
	}
	public String getStudioPlusToken() {
		return studioPlusToken;
	}
	public void setStudioPlusToken(String studioPlusToken) {
		this.studioPlusToken = studioPlusToken;
	}
	public Integer getDestinationSourceId() {
		return destinationSourceId;
	}
	public void setDestinationSourceId(Integer destinationSourceId) {
		this.destinationSourceId = destinationSourceId;
	}
	public boolean isCostCodeUpload() {
		return isCostCodeUpload;
	}
	public void setCostCodeUpload(boolean isCostCodeUpload) {
		this.isCostCodeUpload = isCostCodeUpload;
	}
	public String getCostCodeExportPath() {
		return costCodeExportPath;
	}
	public void setCostCodeExportPath(String costCodeExportPath) {
		this.costCodeExportPath = costCodeExportPath;
	}
	public boolean isStudioPlusUserRequest() {
		return isStudioPlusUserRequest;
	}
	public void setStudioPlusUserRequest(boolean isStudioPlusUserRequest) {
		this.isStudioPlusUserRequest = isStudioPlusUserRequest;
	}
	public boolean isFileUploadedtoStudioPlus() {
		return isFileUploadedtoStudioPlus;
	}
	public void setFileUploadedtoStudioPlus(boolean isFileUploadedtoStudioPlus) {
		this.isFileUploadedtoStudioPlus = isFileUploadedtoStudioPlus;
	}
	public Map<String, String> getStudioPlusMetadataMap() {
		return studioPlusMetadataMap;
	}
	public void setStudioPlusMetadataMap(Map<String, String> studioPlusMetadataMap) {
		this.studioPlusMetadataMap = studioPlusMetadataMap;
	}
	public Integer getCreatedBy() {
		return createdBy;
	}
	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}
	public String getUploadFileName() {
		return uploadFileName;
	}
	public void setUploadFileName(String uploadFileName) {
		this.uploadFileName = uploadFileName;
	}
	public Boolean getIsReviewFile() {
		return isReviewFile;
	}
	public void setIsReviewFile(Boolean isReviewFile) {
		this.isReviewFile = isReviewFile;
	}
	public String getFileExtn() {
		return fileExtn;
	}
	public void setFileExtn(String fileExtn) {
		this.fileExtn = fileExtn;
	}
	public String getBatchEntryFileRefId() {
		return batchEntryFileRefId;
	}
	public void setBatchEntryFileRefId(String batchEntryFileRefId) {
		this.batchEntryFileRefId = batchEntryFileRefId;
	}
	public String getCostCodeFileRefId() {
		return costCodeFileRefId;
	}
	public void setCostCodeFileRefId(String costCodeFileRefId) {
		this.costCodeFileRefId = costCodeFileRefId;
	}

	public Map<String, Object> getBatchAuditMetadataMap() {
		return batchAuditMetadataMap;
	}
	public void setBatchAuditMetadataMap(Map<String, Object> batchAuditMetadataMap) {
		this.batchAuditMetadataMap = batchAuditMetadataMap;
	}
	public String getReportName() {
		return reportName;
	}
	public void setReportName(String reportName) {
		this.reportName = reportName;
	}
	public Integer getOfficeId() {
		return officeId;
	}
	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}
	public String getAmcustomerNumber() {
		return amcustomerNumber;
	}
	public void setAmcustomerNumber(String amcustomerNumber) {
		this.amcustomerNumber = amcustomerNumber;
	}
	public String getBatchList() {
		return batchList;
	}
	public void setBatchList(String batchList) {
		this.batchList = batchList;
	}


	public String getJobType() {
		return jobType;
	}

	public void setJobType(String jobType) {
		this.jobType = jobType;
	}

	public boolean getIsClientRequest() {
		return isClientRequest;
	}

	public void setIsClientRequest(boolean isClientRequest) {
		this.isClientRequest = isClientRequest;
	}

	public boolean getIsProjectRequest() {
		return isProjectRequest;
	}

	public void setIsProjectRequest(boolean isProjectRequest) {
		this.isProjectRequest = isProjectRequest;
	}

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}
}
