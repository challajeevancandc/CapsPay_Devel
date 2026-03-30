package com.capspay.model.eor;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;

@Entity
@Table(name = "Eo_Eor_Employee_Mapping_Errors_Audit")
public class EorEmployeeMappingErrorsAudit implements Serializable {

	private static final long serialVersionUID = -438096186826307716L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Mapping_Erorrs_Audit_Id")
	private Integer eorEmployeeMappingErrorAuditId;

	@Column(name = "Request_Id")
	private String requestId;

	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;

	@Column(name = "Request")
	private String request;

	@Column(name = "Response")
	private String response;

	@Column(name = "Status")
	private Integer status;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "External_Reference_Id")
	private String externalReferenceId;

	@Column(name = "Created_On", updatable = false)
	private Date createdOn;

	@Column(name = "Created_By", updatable = false)
	private Integer createdBy;

	@Column(name = "Updated_On")
	private Date updatedOn;

	@Column(name = "Updated_By")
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
		final StringBuilder sb = new StringBuilder("EorEmployeeMappingErrorsAudit{");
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