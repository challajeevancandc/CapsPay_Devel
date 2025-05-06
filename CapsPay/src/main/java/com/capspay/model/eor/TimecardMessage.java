package com.capspay.model.eor;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Tc_Timecard_Msgs")
public class TimecardMessage implements Serializable {

	/**
	 *
	 */
	private static final long serialVersionUID = 797704311141565840L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Message_Id")
	private Long messageId;

	@Column(name = "Batch_Id")
	private Long batchId;

	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "SSN")
	private String SSN;

	@Column(name = "Created_On", updatable = false)
	private Date createdOn;

	@Column(name = "Process_Type")
	private String processType;

	@Column(name = "Severity")
	private String severity;

	@Column(name = "Compute_Msg")
	private String computeMessage;

	@Column(name = "Is_Deleted")
	private Integer isDeleted;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Is_Resolved")
	private Integer isResolved;

	@Column(name = "category")
	private String category;

	public Long getMessageId() {
		return messageId;
	}

	public void setMessageId(Long messageId) {
		this.messageId = messageId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getSSN() {
		return SSN;
	}

	public void setSSN(String sSN) {
		SSN = sSN;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public String getProcessType() {
		return processType;
	}

	public void setProcessType(String processType) {
		this.processType = processType;
	}

	public String getSeverity() {
		return severity;
	}

	public void setSeverity(String severity) {
		this.severity = severity;
	}

	public String getComputeMessage() {
		return computeMessage;
	}

	public void setComputeMessage(String computeMessage) {
		this.computeMessage = computeMessage;
	}

	public Integer getIsDeleted() {
		return isDeleted;
	}

	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getCategory() {
		return category;
	}

	public void setCategory(String category) {
		this.category = category;
	}

	public Integer getIsResolved() {
		return isResolved;
	}

	public void setIsResolved(Integer isResolved) {
		this.isResolved = isResolved;
	}
}
