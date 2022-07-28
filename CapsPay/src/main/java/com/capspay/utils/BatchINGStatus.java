package com.capspay.utils;

public enum BatchINGStatus {
	
	Open("Open"),
	Completed("Completed"),
	Submitted("Submitted"),
	SubmittedING("Submitted-ING"),
	ErroING("Error-ING"),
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

	BatchINGStatus(String status) {
		this.status=status;
	}
	public String getStatus() {
		return status;
	}
	
	public static String getPrcessTypeStatusByType(String type) {
		return BatchINGStatus.valueOf(type).name();
	}


}
