package com.capspay.utils;

public enum FileStatusEnum {
	Batch("Batch"),
	Started("Started"),
	UploadedToCapspay("UploadedToCapspay"),
	UploadedToStudioPlus("UploadedToStudioPlus"),
	In_Progress("In_Progress"),
	Submitted_to_IPCP("Submitted_to_IPCP"),
	Received_from_IPCP("Received_from_IPCP"),
	Completed("Completed"),
	Errored("Errored"),
	Cancelled("Cancelled");
	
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
