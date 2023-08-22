package com.capspay.model.common;

import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Htg_Log")
public class TcHtgLog {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tc_Htg_Log_Id")
	private Long HtgLogId;

	@Column(name = "Batch_Id")
	private Long batchId;
	
	@Column(name = "Timecard_Header_Id")
	private Long headerId;
	
	@Column(name = "First_Name")
	private String firstName;
	
	@Column(name = "Last_Name")
	private String lastName;
	
	@Column(name = "Last_4_SSN")
	private String last4Ssn;
	
	@Column(name = "Step")
	private String step;
	
	@Column(name = "Msg")
	private String message;
	
	@Column(name = "Exception_Message")
	private String exceptionMessage;
	
	@Column(name = "Created_By")
	private Long createdBy;
	
	@Column(name = "Creation_On")
	private Date createdOn;
	
	public Long getHtgLogId() {
		return HtgLogId;
	}
	public void setHtgLogId(Long htgLogId) {
		HtgLogId = htgLogId;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public Long getHeaderId() {
		return headerId;
	}
	public void setHeaderId(Long headerId) {
		this.headerId = headerId;
	}
	public String getFirstName() {
		return firstName;
	}
	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}
	public String getLastName() {
		return lastName;
	}
	public void setLastName(String lastName) {
		this.lastName = lastName;
	}
	public String getLast4Ssn() {
		return last4Ssn;
	}
	public void setLast4Ssn(String last4Ssn) {
		this.last4Ssn = last4Ssn;
	}
	public String getStep() {
		return step;
	}
	public void setStep(String step) {
		this.step = step;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public String getExceptionMessage() {
		return exceptionMessage;
	}
	public void setExceptionMessage(String exceptionMessage) {
		this.exceptionMessage = exceptionMessage;
	}
	public Long getCreatedBy() {
		return createdBy;
	}
	public void setCreatedBy(Long createdBy) {
		this.createdBy = createdBy;
	}
	public Date getCreatedOn() {
		return createdOn;
	}
	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}
	
	
}
