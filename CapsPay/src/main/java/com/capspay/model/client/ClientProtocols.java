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
	
	@Column(name= "Sftp_Folder_Name")
	private String sftpFolderName;
	
	@Column(name= "Is_Accepts_Non_Union_Guarantees")
	private String isAcceptsNonUnionGuarantees;
	
	@Column(name= "Is_Round_To_The_Penny")
	private String isRoundToThePenny;
	
	@Column(name= "Is_Set_Work_Week_Processing")
	private String isSetWorkWeekProcessing;
	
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

	public String getSftpFolderName() {
		return sftpFolderName;
	}

	public void setSftpFolderName(String sftpFolderName) {
		this.sftpFolderName = sftpFolderName;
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

	public String getIsSetWorkWeekProcessing() {
		return isSetWorkWeekProcessing;
	}

	public void setIsSetWorkWeekProcessing(String isSetWorkWeekProcessing) {
		this.isSetWorkWeekProcessing = isSetWorkWeekProcessing;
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
	
}