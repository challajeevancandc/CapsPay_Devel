package com.capspay.model.gtn;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pr_Invoice_Messages")
public class InvoiceMessage implements Serializable {

	private static final long serialVersionUID = -3541552541406224139L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Invoice_Messages_Id")
	private Integer invoiceMessageId;
	
	@Column(name = "Invoice_Id")
	private Long invoiceId;
	
	@Column(name = "Invoice_Sheet_Id")
	private Integer invoiceSheetId;
	
	@Column(name = "Message_Type")
	private String messageType;
	
	@Column(name = "Message")
	private String message;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Created_On")
	private Date createdDatetime;
	
	@Column(name = "Created_By")
	private Integer createdUser;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;
	
	@Column(name = "Severity")
	private String severity;

	public Integer getInvoiceMessageId() {
		return invoiceMessageId;
	}

	public void setInvoiceMessageId(Integer invoiceMessageId) {
		this.invoiceMessageId = invoiceMessageId;
	}

	public Long getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Long invoiceId) {
		this.invoiceId = invoiceId;
	}

	public Integer getInvoiceSheetId() {
		return invoiceSheetId;
	}

	public void setInvoiceSheetId(Integer invoiceSheetId) {
		this.invoiceSheetId = invoiceSheetId;
	}

	public String getMessageType() {
		return messageType;
	}

	public void setMessageType(String messageType) {
		this.messageType = messageType;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getCreatedDatetime() {
		return createdDatetime;
	}

	public void setCreatedDatetime(Date createdDatetime) {
		this.createdDatetime = createdDatetime;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getSeverity() {
		return severity;
	}

	public void setSeverity(String severity) {
		this.severity = severity;
	}

}
