package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientProtocolsDto implements Serializable {

	private static final long serialVersionUID = -3524176258971881209L;

	private Integer clientProtocolId;
	private Integer clientId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	private String clientContacts;
	private String checkDelivery;
	private String otherCheckDelivery;
	private String invoiceDelivery;
	private String otherInvoiceDelivery;
	private String isNonUnionOnly;
	private String signatoryTo;
	private String isUploadFiles;
	private String uploadFileType;
	private String isLineNumbers;
	private String isUsesInterface;
	private String interfaceFormat;
	private String usesSoftware;
	private String etcUsedFor;
	private String isSetWorkWeek;
	private String workWeek;
	private String egnyteFolderName;
	private String clientTerms;

	private String isAcceptsNonUnionGuarantees;
	private String isRoundToThePenny;
	private String regularPayrollReleaseDate;
	private String additionalProcessingProtocol;
	private String questionsSentTo;
	private String auditIsSentTo;
	private String findApprovalIsFrom;
	private String invoiceIsSentTo;

	private String invoiceProtocol;
	
	private String clientSetupNotes;
	private String clerks;
	private String coordinators;
	private String duplicateCheckingForAll;
	private String notesProcessing;
	private String frFirstFollowUpHours;
	private String frFollowUpHours;
	private String clientServicesNotes;

	private Integer capsExtTimecards;
	private Integer capsExtOnboarding;
	private Integer etcTimecards;
	private Integer etcOnboarding;
	private Integer fpsTimecards;
	private Integer fpsOnboarding;
	private Integer ttcoTimecards;
	private Integer ttcoOnboarding;
	
	public Integer getClientProtocolId() {
		return clientProtocolId;
	}

	public void setClientProtocolId(Integer clientProtocolId) {
		this.clientProtocolId = clientProtocolId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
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

	public String getClientContacts() {
		return clientContacts;
	}

	public void setClientContacts(String clientContacts) {
		this.clientContacts = clientContacts;
	}

	public String getCheckDelivery() {
		return checkDelivery;
	}

	public void setCheckDelivery(String checkDelivery) {
		this.checkDelivery = checkDelivery;
	}

	public String getOtherCheckDelivery() {
		return otherCheckDelivery;
	}

	public void setOtherCheckDelivery(String otherCheckDelivery) {
		this.otherCheckDelivery = otherCheckDelivery;
	}

	public String getInvoiceDelivery() {
		return invoiceDelivery;
	}

	public void setInvoiceDelivery(String invoiceDelivery) {
		this.invoiceDelivery = invoiceDelivery;
	}

	public String getOtherInvoiceDelivery() {
		return otherInvoiceDelivery;
	}

	public void setOtherInvoiceDelivery(String otherInvoiceDelivery) {
		this.otherInvoiceDelivery = otherInvoiceDelivery;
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

	public String getIsUsesInterface() {
		return isUsesInterface;
	}

	public void setIsUsesInterface(String isUsesInterface) {
		this.isUsesInterface = isUsesInterface;
	}

	public String getInterfaceFormat() {
		return interfaceFormat;
	}

	public void setInterfaceFormat(String interfaceFormat) {
		this.interfaceFormat = interfaceFormat;
	}

	public String getUsesSoftware() {
		return usesSoftware;
	}

	public void setUsesSoftware(String usesSoftware) {
		this.usesSoftware = usesSoftware;
	}

	public String getEtcUsedFor() {
		return etcUsedFor;
	}

	public void setEtcUsedFor(String etcUsedFor) {
		this.etcUsedFor = etcUsedFor;
	}

	public String getIsSetWorkWeek() {
		return isSetWorkWeek;
	}

	public void setIsSetWorkWeek(String isSetWorkWeek) {
		this.isSetWorkWeek = isSetWorkWeek;
	}

	public String getWorkWeek() {
		return workWeek;
	}

	public void setWorkWeek(String workWeek) {
		this.workWeek = workWeek;
	}

	public String getEgnyteFolderName() {
		return egnyteFolderName;
	}

	public void setEgnyteFolderName(String egnyteFolderName) {
		this.egnyteFolderName = egnyteFolderName;
	}

	public String getClientTerms() {
		return clientTerms;
	}

	public void setClientTerms(String clientTerms) {
		this.clientTerms = clientTerms;
	}

	public String getIsAcceptsNonUnionGuarantees() {
		return isAcceptsNonUnionGuarantees;
	}

	public void setIsAcceptsNonUnionGuarantees(String isAcceptsNonUnionGuarantees) {
		this.isAcceptsNonUnionGuarantees = isAcceptsNonUnionGuarantees;
	}

	public String getIsRoundToThePenny() {
		return isRoundToThePenny;
	}

	public void setIsRoundToThePenny(String isRoundToThePenny) {
		this.isRoundToThePenny = isRoundToThePenny;
	}

	public String getRegularPayrollReleaseDate() {
		return regularPayrollReleaseDate;
	}

	public void setRegularPayrollReleaseDate(String regularPayrollReleaseDate) {
		this.regularPayrollReleaseDate = regularPayrollReleaseDate;
	}

	public String getAdditionalProcessingProtocol() {
		return additionalProcessingProtocol;
	}

	public void setAdditionalProcessingProtocol(String additionalProcessingProtocol) {
		this.additionalProcessingProtocol = additionalProcessingProtocol;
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

	public String getInvoiceProtocol() {
		return invoiceProtocol;
	}

	public void setInvoiceProtocol(String invoiceProtocol) {
		this.invoiceProtocol = invoiceProtocol;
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

	public String getFrFirstFollowUpHours() {
		return frFirstFollowUpHours;
	}

	public void setFrFirstFollowUpHours(String frFirstFollowUpHours) {
		this.frFirstFollowUpHours = frFirstFollowUpHours;
	}

	public String getFrFollowUpHours() {
		return frFollowUpHours;
	}

	public void setFrFollowUpHours(String frFollowUpHours) {
		this.frFollowUpHours = frFollowUpHours;
	}

	public String getClientServicesNotes() {
		return clientServicesNotes;
	}

	public void setClientServicesNotes(String clientServicesNotes) {
		this.clientServicesNotes = clientServicesNotes;
	}

	public Integer getCapsExtTimecards() {
		return capsExtTimecards;
	}

	public void setCapsExtTimecards(Integer capsExtTimecards) {
		this.capsExtTimecards = capsExtTimecards;
	}

	public Integer getCapsExtOnboarding() {
		return capsExtOnboarding;
	}

	public void setCapsExtOnboarding(Integer capsExtOnboarding) {
		this.capsExtOnboarding = capsExtOnboarding;
	}

	public Integer getEtcTimecards() {
		return etcTimecards;
	}

	public void setEtcTimecards(Integer etcTimecards) {
		this.etcTimecards = etcTimecards;
	}

	public Integer getEtcOnboarding() {
		return etcOnboarding;
	}

	public void setEtcOnboarding(Integer etcOnboarding) {
		this.etcOnboarding = etcOnboarding;
	}

	public Integer getFpsTimecards() {
		return fpsTimecards;
	}

	public void setFpsTimecards(Integer fpsTimecards) {
		this.fpsTimecards = fpsTimecards;
	}

	public Integer getFpsOnboarding() {
		return fpsOnboarding;
	}

	public void setFpsOnboarding(Integer fpsOnboarding) {
		this.fpsOnboarding = fpsOnboarding;
	}

	public Integer getTtcoTimecards() {
		return ttcoTimecards;
	}

	public void setTtcoTimecards(Integer ttcoTimecards) {
		this.ttcoTimecards = ttcoTimecards;
	}

	public Integer getTtcoOnboarding() {
		return ttcoOnboarding;
	}

	public void setTtcoOnboarding(Integer ttcoOnboarding) {
		this.ttcoOnboarding = ttcoOnboarding;
	}
}