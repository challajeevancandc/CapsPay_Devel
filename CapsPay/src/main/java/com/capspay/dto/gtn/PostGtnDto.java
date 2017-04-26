package com.capspay.dto.gtn;

import java.io.Serializable;

public class PostGtnDto implements Serializable {

	private static final long serialVersionUID = -6531051887306913648L;

	private long invoiceGroupId;

	private int isFinalized;

	private long updateUser;

	private int procedureReturnCode;

	private String errorMessage;
	
	private int isCheckPrinting;

	public long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public int getIsFinalized() {
		return isFinalized;
	}

	public void setIsFinalized(int isFinalized) {
		this.isFinalized = isFinalized;
	}

	public long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(long updateUser) {
		this.updateUser = updateUser;
	}

	public int getProcedureReturnCode() {
		return procedureReturnCode;
	}

	public void setProcedureReturnCode(int procedureReturnCode) {
		this.procedureReturnCode = procedureReturnCode;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public int getIsCheckPrinting() {
		return isCheckPrinting;
	}

	public void setIsCheckPrinting(int isCheckPrinting) {
		this.isCheckPrinting = isCheckPrinting;
	}

}
