package com.capspay.model.client;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Cl_Client_Protocol")
public class ClientProtocols implements Serializable {

	private static final long serialVersionUID = 3106235928608849935L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Client_Protocol_Id")
	private Integer clientProtocolId;

	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name= "Client_Contacts")
	private String clientContacts;
	
	@Column(name= "Check_Delivery")
	private String checkDelivery;
	
	@Column(name= "Other_Check_Delivery")
	private String otherCheckDelivery;
	
	@Column(name= "Invoice_Delivery")
	private String invoiceDelivery;
	
	@Column(name= "Other_Invoice_Delivery")
	private String otherInvoiceDelivery;
	
	@Column(name= "Is_Non_Union_Only")
	private String isNonUnionOnly;
	
	@Column(name= "Signatory_To")
	private String signatoryTo;
	
	@Column(name= "Is_Upload_Files")
	private String isUploadFiles;
	
	@Column(name= "Upload_File_Type")
	private String uploadFileType;
	
	@Column(name= "Is_Line_Numbers")
	private String isLineNumbers;
	
	@Column(name= "Is_Uses_Interface")
	private String isUsesInterface;
	
	@Column(name= "Interface_Format")
	private String interfaceFormat;
	
	@Column(name= "Uses_Software")
	private String usesSoftware;
	
	@Column(name= "Etc_Used_For")
	private String etcUsedFor;
	
	@Column(name= "Is_Set_Work_Week")
	private String isSetWorkWeek;
	
	@Column(name= "Work_Week")
	private String workWeek;
	
	@Column(name= "Egnyte_Folder_Name")
	private String egnyteFolderName;
	
	@Column(name= "Client_Terms")
	private String clientTerms;
	
	@Column(name= "Is_Accepts_Non_Union_Guarantees")
	private String isAcceptsNonUnionGuarantees;
	
	@Column(name= "Is_Round_To_The_Penny")
	private String isRoundToThePenny;
	
	@Column(name= "Regular_Payroll_Release_Date")
	private String regularPayrollReleaseDate;
	
	@Column(name= "Additional_Processing_Protocol")
	private String additionalProcessingProtocol;
	
	@Column(name= "Questions_Sent_To")
	private String questionsSentTo;
	
	@Column(name= "Audit_Is_Sent_To")
	private String auditIsSentTo;
	
	@Column(name= "Find_Approval_Is_From")
	private String findApprovalIsFrom;
	
	@Column(name= "Invoice_Is_Sent_To")
	private String invoiceIsSentTo;

	@Column(name= "Description")
	private String invoiceProtocol;
	
	@Column(name= "Client_Setup_Notes")
	private String clientSetupNotes;
	
	@Column(name= "Clerks")
	private String clerks;
	
	@Column(name= "Coordinators")
	private String coordinators;
	
	@Column(name= "Duplicate_Checking_For_All")
	private String duplicateCheckingForAll;
	
	@Column(name= "Notes_Processing")
	private String notesProcessing;
	
	@Column(name= "FR_First_Follow_Up_Hours")
	private String frFirstFollowUpHours;
	
	@Column(name= "FR_Follow_Up_Hours")
	private String frFollowUpHours;
	
	@Column(name= "Client_Services_Notes")
	private String clientServicesNotes;

	@Column(name= "Caps_Ext_Timecards")
	private Integer capsExtTimecards;

	@Column(name= "Caps_Ext_Onboarding")
	private Integer capsExtOnboarding;

	@Column(name= "Etc_Timecards")
	private Integer etcTimecards;

	@Column(name= "Etc_Onboarding")
	private Integer etcOnboarding;

	@Column(name= "Fps_Timecards")
	private Integer fpsTimecards;

	@Column(name= "Fps_Onboarding")
	private Integer fpsOnboarding;

	@Column(name= "Ttco_Timecards")
	private Integer ttcoTimecards;

	@Column(name= "Ttco_Onboarding")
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