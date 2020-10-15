package com.capspay.dto.eor;

import java.io.Serializable;

public class BatchCoverSheetDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Integer batchId;
	private String  workStartDate;
	private String  amCustomerNum;
	private String  clientCoordinatorName;
	private String  creditTerms;
	private String  clientName;
	private String	createdUser;
	private String	projectName;
	private String	arrivalDate;
	private Integer	clientProductionJobNumberId;
	private String	dueDate;
	private String	officeName;
	private Integer	payrollSourceId;
	private String	contractType;
	private String	masterfiledUpdatedUser;
	private Integer	numberOfCorp;
	private String	keyedUpdatedUser;
	private Integer	numberOfTimecards;
	private String	city;
	private String	state;
	private String	qcqaUpdatedUser;
	private String	clientContacts;
	private String	psuInfo;
	private String	checkDelivery;
	private String	invoiceDelivery;
	private String	isNonUnionOnly;
	private String	signatoryTo;
	private String	isUploadFiles;
	private String	uploadFileType;
	private String	isLineNumbers;
	private String	usesSoftware;
	private String	isAcceptsNonUnionGuarantees;
	private String	questionsSentTo;
	private String	auditIsSentTo;
	private String	findApprovalIsFrom;
	private String	invoiceIsSentTo;
	private String	clientSetupNotes;
	private String	clerks;
	private String	coordinators;
	private String	duplicateCheckingForAll;
	private String	notesProcessing;
	private String	questionsSent;
	private String	auditSentUpdatedOn;
	private String	invoiceCopies;
	private String	officeAbbreviation;
	private String	updateUser;
	
	public Integer getBatchId() {
		return batchId;
	}
	public void setBatchId(Integer batchId) {
		this.batchId = batchId;
	}
	public String getWorkStartDate() {
		return workStartDate;
	}
	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}
	public String getAmCustomerNum() {
		return amCustomerNum;
	}
	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}
	public String getClientCoordinatorName() {
		return clientCoordinatorName;
	}
	public void setClientCoordinatorName(String clientCoordinatorName) {
		this.clientCoordinatorName = clientCoordinatorName;
	}
	public String getCreditTerms() {
		return creditTerms;
	}
	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public String getCreatedUser() {
		return createdUser;
	}
	public void setCreatedUser(String createdUser) {
		this.createdUser = createdUser;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	public String getArrivalDate() {
		return arrivalDate;
	}
	public void setArrivalDate(String arrivalDate) {
		this.arrivalDate = arrivalDate;
	}
	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}
	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}
	public String getDueDate() {
		return dueDate;
	}
	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}
	public String getOfficeName() {
		return officeName;
	}
	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}
	public Integer getPayrollSourceId() {
		return payrollSourceId;
	}
	public void setPayrollSourceId(Integer payrollSourceId) {
		this.payrollSourceId = payrollSourceId;
	}
	public String getContractType() {
		return contractType;
	}
	public void setContractType(String contractType) {
		this.contractType = contractType;
	}
	public String getMasterfiledUpdatedUser() {
		return masterfiledUpdatedUser;
	}
	public void setMasterfiledUpdatedUser(String masterfiledUpdatedUser) {
		this.masterfiledUpdatedUser = masterfiledUpdatedUser;
	}
	public Integer getNumberOfCorp() {
		return numberOfCorp;
	}
	public void setNumberOfCorp(Integer numberOfCorp) {
		this.numberOfCorp = numberOfCorp;
	}
	public String getKeyedUpdatedUser() {
		return keyedUpdatedUser;
	}
	public void setKeyedUpdatedUser(String keyedUpdatedUser) {
		this.keyedUpdatedUser = keyedUpdatedUser;
	}
	public Integer getNumberOfTimecards() {
		return numberOfTimecards;
	}
	public void setNumberOfTimecards(Integer numberOfTimecards) {
		this.numberOfTimecards = numberOfTimecards;
	}
	public String getCity() {
		return city;
	}
	public void setCity(String city) {
		this.city = city;
	}
	public String getState() {
		return state;
	}
	public void setState(String state) {
		this.state = state;
	}
	public String getQcqaUpdatedUser() {
		return qcqaUpdatedUser;
	}
	public void setQcqaUpdatedUser(String qcqaUpdatedUser) {
		this.qcqaUpdatedUser = qcqaUpdatedUser;
	}
	public String getClientContacts() {
		return clientContacts;
	}
	public void setClientContacts(String clientContacts) {
		this.clientContacts = clientContacts;
	}
	public String getPsuInfo() {
		return psuInfo;
	}
	public void setPsuInfo(String psuInfo) {
		this.psuInfo = psuInfo;
	}
	public String getCheckDelivery() {
		return checkDelivery;
	}
	public void setCheckDelivery(String checkDelivery) {
		this.checkDelivery = checkDelivery;
	}
	public String getInvoiceDelivery() {
		return invoiceDelivery;
	}
	public void setInvoiceDelivery(String invoiceDelivery) {
		this.invoiceDelivery = invoiceDelivery;
	}
	public String getIsNonUnionOnly() {
		return isNonUnionOnly;
	}
	public void setIsNonUnionOnly(String isNonUnionOnly) {
		this.isNonUnionOnly = isNonUnionOnly;
	}
	public String getSignatoryTo() {
		return signatoryTo;
	}
	public void setSignatoryTo(String signatoryTo) {
		this.signatoryTo = signatoryTo;
	}
	public String getIsUploadFiles() {
		return isUploadFiles;
	}
	public void setIsUploadFiles(String isUploadFiles) {
		this.isUploadFiles = isUploadFiles;
	}
	public String getUploadFileType() {
		return uploadFileType;
	}
	public void setUploadFileType(String uploadFileType) {
		this.uploadFileType = uploadFileType;
	}
	public String getIsLineNumbers() {
		return isLineNumbers;
	}
	public void setIsLineNumbers(String isLineNumbers) {
		this.isLineNumbers = isLineNumbers;
	}
	public String getUsesSoftware() {
		return usesSoftware;
	}
	public void setUsesSoftware(String usesSoftware) {
		this.usesSoftware = usesSoftware;
	}
	public String getIsAcceptsNonUnionGuarantees() {
		return isAcceptsNonUnionGuarantees;
	}
	public void setIsAcceptsNonUnionGuarantees(String isAcceptsNonUnionGuarantees) {
		this.isAcceptsNonUnionGuarantees = isAcceptsNonUnionGuarantees;
	}
	public String getQuestionsSentTo() {
		return questionsSentTo;
	}
	public void setQuestionsSentTo(String questionsSentTo) {
		this.questionsSentTo = questionsSentTo;
	}
	public String getAuditIsSentTo() {
		return auditIsSentTo;
	}
	public void setAuditIsSentTo(String auditIsSentTo) {
		this.auditIsSentTo = auditIsSentTo;
	}
	public String getFindApprovalIsFrom() {
		return findApprovalIsFrom;
	}
	public void setFindApprovalIsFrom(String findApprovalIsFrom) {
		this.findApprovalIsFrom = findApprovalIsFrom;
	}
	public String getInvoiceIsSentTo() {
		return invoiceIsSentTo;
	}
	public void setInvoiceIsSentTo(String invoiceIsSentTo) {
		this.invoiceIsSentTo = invoiceIsSentTo;
	}
	public String getClientSetupNotes() {
		return clientSetupNotes;
	}
	public void setClientSetupNotes(String clientSetupNotes) {
		this.clientSetupNotes = clientSetupNotes;
	}
	public String getClerks() {
		return clerks;
	}
	public void setClerks(String clerks) {
		this.clerks = clerks;
	}
	public String getCoordinators() {
		return coordinators;
	}
	public void setCoordinators(String coordinators) {
		this.coordinators = coordinators;
	}
	public String getDuplicateCheckingForAll() {
		return duplicateCheckingForAll;
	}
	public void setDuplicateCheckingForAll(String duplicateCheckingForAll) {
		this.duplicateCheckingForAll = duplicateCheckingForAll;
	}
	public String getNotesProcessing() {
		return notesProcessing;
	}
	public void setNotesProcessing(String notesProcessing) {
		this.notesProcessing = notesProcessing;
	}
	public String getQuestionsSent() {
		return questionsSent;
	}
	public void setQuestionsSent(String questionsSent) {
		this.questionsSent = questionsSent;
	}
	public String getAuditSentUpdatedOn() {
		return auditSentUpdatedOn;
	}
	public void setAuditSentUpdatedOn(String auditSentUpdatedOn) {
		this.auditSentUpdatedOn = auditSentUpdatedOn;
	}
	public String getInvoiceCopies() {
		return invoiceCopies;
	}
	public void setInvoiceCopies(String invoiceCopies) {
		this.invoiceCopies = invoiceCopies;
	}
	public String getOfficeAbbreviation() {
		return officeAbbreviation;
	}
	public void setOfficeAbbreviation(String officeAbbreviation) {
		this.officeAbbreviation = officeAbbreviation;
	}
	public String getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(String updateUser) {
		this.updateUser = updateUser;
	}

}
