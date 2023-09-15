package com.capspay.utils;

public enum FileStatusEnum {
	Batch("Batch"),
	Started("Started"),
	FileUploadInitiated("File Upload Initiated"),
	UploadedToCapspay("Uploaded To Capspay"),
	UploadedToStudioPlus("Uploaded To StudioPlus"),
	In_Progress("In Progress"),
	Submitted_to_IPCP("Submitted to IPCP"),
	Received_from_IPCP("Received from IPCP"),
	Completed("Finished Processing"),
	Errored("Errored"),
	Cancelled("Cancelled"),
	ApproveC("ApproveC"),
	Completed_Auth("Auth"),
	Prepared_METADATA("MetaData"),
	File_uploaded_To_FMS("File upload to FMS"),
	Created_org("Org Created"),
	DD_Started("Direct Deposit Started"),
	Inactivating_DD("Inactivating Direct Deposit"),
	DD_Completed("Direct Deposit Completed"),
	DD_Errored("Direct Deposit Errored"),
	DD_Skipped("Direct Deposit Skipped/ReviewRequired");;
	
	private String status;
	
	
	FileStatusEnum(String status) {
		this.status=status;
	}
	public String getStatus() {
		return status;
	}
	public static String getFileStatusByType(String type) {
		return FileStatusEnum.valueOf(type).name();
	}
	
}
