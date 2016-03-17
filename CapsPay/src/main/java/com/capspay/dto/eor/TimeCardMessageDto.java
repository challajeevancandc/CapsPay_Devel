package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class TimeCardMessageDto implements Serializable {

	private static final long serialVersionUID = -6990181406801280858L;

	private Integer messageId;
	private Long batchId;
	private Long timecardHeaderId;
	private String SSN;
	private Date createdOn;
	private String computeMessage;
	private String processType;
	private String severity;
	private Integer isDeleted;
	private Integer updateUser;

	public Integer getMessageId() {
		return messageId;
	}

	public void setMessageId(Integer messageId) {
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

	public String getComputeMessage() {
		return computeMessage;
	}

	public void setComputeMessage(String computeMessage) {
		this.computeMessage = computeMessage;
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

	public Integer getDeleted() {
		return isDeleted;
	}

	public void setDeleted(Integer deleted) {
		this.isDeleted = deleted;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
