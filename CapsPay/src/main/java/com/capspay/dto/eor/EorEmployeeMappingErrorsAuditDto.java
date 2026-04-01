package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeMappingErrorsAuditDto implements Serializable {

	private static final long serialVersionUID = -438096186826307716L;

	private Integer eorEmployeeMappingErrorAuditId;
	private String requestId;
	private Long timecardHeaderId;
	private String request;
	private String response;
	private Integer status;
	private Integer deleted;
	private String externalReferenceId;
	private Date createdOn;
	private Integer createdBy;
	private Date updatedOn;
	private Integer updatedBy;

	public Integer getEorEmployeeMappingErrorAuditId() {
		return eorEmployeeMappingErrorAuditId;
	}

	public void setEorEmployeeMappingErrorAuditId(Integer eorEmployeeMappingErrorAuditId) {
		this.eorEmployeeMappingErrorAuditId = eorEmployeeMappingErrorAuditId;
	}

	public String getRequestId() {
		return requestId;
	}

	public void setRequestId(String requestId) {
		this.requestId = requestId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getRequest() {
		return request;
	}

	public void setRequest(String request) {
		this.request = request;
	}

	public String getResponse() {
		return response;
	}

	public void setResponse(String response) {
		this.response = response;
	}

	public Integer getStatus() {
		return status;
	}

	public void setStatus(Integer status) {
		this.status = status;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public String getExternalReferenceId() {
		return externalReferenceId;
	}

	public void setExternalReferenceId(String externalReferenceId) {
		this.externalReferenceId = externalReferenceId;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Integer getCreatedBy() {
		return createdBy;
	}

	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}

	public Date getUpdatedOn() {
		return updatedOn;
	}

	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}

	public Integer getUpdatedBy() {
		return updatedBy;
	}

	public void setUpdatedBy(Integer updatedBy) {
		this.updatedBy = updatedBy;
	}

	@Override
	public String toString() {
		final StringBuilder sb = new StringBuilder("EorEmployeeMappingErrorsAuditDto{");
		sb.append("eorEmployeeMappingErrorAuditId=").append(eorEmployeeMappingErrorAuditId);
		sb.append(", requestId='").append(requestId).append('\'');
		sb.append(", timecardHeaderId=").append(timecardHeaderId);
		sb.append(", request='").append(request).append('\'');
		sb.append(", response='").append(response).append('\'');
		sb.append(", status=").append(status);
		sb.append(", deleted=").append(deleted);
		sb.append(", externalReferenceId='").append(externalReferenceId).append('\'');
		sb.append(", createdOn=").append(createdOn);
		sb.append(", createdBy=").append(createdBy);
		sb.append(", updatedOn=").append(updatedOn);
		sb.append(", updatedBy=").append(updatedBy);
		sb.append('}');
		return sb.toString();
	}
}