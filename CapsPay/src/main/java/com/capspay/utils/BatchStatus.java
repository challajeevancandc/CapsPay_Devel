package com.capspay.utils;

public enum BatchStatus {
	
	Open("Open"),
	Completed("Completed"),
	Submitted("Submitted"),
	SubmittedING("Submitted-ING"),
	ErrorING("Error-ING"),
	InProgressING("In Progress-ING"),
	CompletedING("Completed-ING"),
	Approved("Approved"),
	PreInvoiced("Pre-invoiced"),
	Invoiced("Invoiced"),
	InvoicedCP("Invoiced-cp"),
	SentTOGL("Sent to GL"),
	Sent("Sent"),
	InReview("InReview"),
	Unclaimed("Unclaimed");

	private String status;

	BatchStatus(String status) {
		this.status=status;
	}
	public String getStatus() {
		return status;
	}
	
	public static String getPrcessTypeStatusByType(String type) {
		return BatchStatus.valueOf(type).name();
	}


}
