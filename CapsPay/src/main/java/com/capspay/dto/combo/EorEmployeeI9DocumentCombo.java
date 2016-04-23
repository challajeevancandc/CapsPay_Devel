package com.capspay.dto.combo;

import java.io.Serializable;

public class EorEmployeeI9DocumentCombo implements Serializable {

	private static final long serialVersionUID = -3524703119926807977L;
	
	private String documentId;
	private String documentDescription;
	
	public String getDocumentId() {
		return documentId;
	}
	public void setDocumentId(String documentId) {
		this.documentId = documentId;
	}
	public String getDocumentDescription() {
		return documentDescription;
	}
	public void setDocumentDescription(String documentDescription) {
		this.documentDescription = documentDescription;
	}

}
