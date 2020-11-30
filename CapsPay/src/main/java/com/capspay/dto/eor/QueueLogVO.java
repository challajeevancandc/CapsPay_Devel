package com.capspay.dto.eor;

public class QueueLogVO {
	
	private String queueName;
	
	private String message;
	
	private String uniqueId;
	
	private String status;
	
	private String invoiceGroupId;

	public String getQueueName() {
		return queueName;
	}

	public void setQueueName(String queueName) {
		this.queueName = queueName;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public String getUniqueId() {
		return uniqueId;
	}

	public void setUniqueId(String uniqueId) {
		this.uniqueId = uniqueId;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(String invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
}
