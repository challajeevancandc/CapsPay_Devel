package com.capspay.utils;

public enum BatchStatus {
	
	Open("Open"),
	Completed("Completed"),
	Submitted("Submitted"),
	SubmittedING("Submitted-ING"),
	ErrorING("Error-ING"),
	InProgressING("In Progress-ING"),
	CimpletedING("Completed-ING"),
	Approved("Approved"),
	PreInvoiced("Pre-invoiced"),
	Invoiced("Invoiced"),
	InvoicedCP("Invoiced-cp"),
	SentTOGL("Sent to GL"),
	Existing("Existing"),
	New("New");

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
