package com.capspay.model.projects;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Payroll_Input")
public class PayrollInput implements Serializable {

	private static final long serialVersionUID = -6757690168730572503L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Payroll_Input_Id")
	private Long payrollInputId;

	@Column(name = "Payroll_Input")
	private String payrollInput;
	
	@Column(name = "Payroll_Input_Type")
	private String payrollInputType;
	
	@Column(name = "Payroll_Input_Source")
	private String payrollInputSource;

	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Created_By", updatable = false)
	private Integer createdUser;
	
	@Column(name = "Package_Tracking_Id")
	private String packageTrackingId;

	@Column(name = "Is_Errored")
	private Integer isErrored;
	
	@Column(name="Is_Processed")
	private Integer isProcessed;
	
	@Column(name = "Payroll_Input_Sent")
	private String payrollInputSent;
	
	@Column(name = "Updated_On")
	private Date updatedOn;
	
	@Column(name = "Updated_By")
	private Integer updatedBy;
	
	@Column(name = "Child_Package_Tracking_Id")
	private String childPackageTrackingId;
	
	@Column(name = "Exception")
	private String exception;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "Batch_Id")
	private Long batchId;

	@Column(name = "SSN")
	private String ssn;

	@Column(name = "Eor_Employee_Master_Id")
	private Integer eorEmployeeMasterId;

	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;

	@Column(name = "External_Reference_Id")
	private String externalReferenceId;

	public Long getPayrollInputId() {
		return payrollInputId;
	}

	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}

	public String getPayrollInput() {
		return payrollInput;
	}

	public void setPayrollInput(String payrollInput) {
		this.payrollInput = payrollInput;
	}

	public String getPayrollInputType() {
		return payrollInputType;
	}

	public void setPayrollInputType(String payrollInputType) {
		this.payrollInputType = payrollInputType;
	}

	public String getPayrollInputSource() {
		return payrollInputSource;
	}

	public void setPayrollInputSource(String payrollInputSource) {
		this.payrollInputSource = payrollInputSource;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getCreatedUser() {
		return createdUser;
	}

	public void setCreatedUser(Integer createdUser) {
		this.createdUser = createdUser;
	}

	public String getPackageTrackingId() {
		return packageTrackingId;
	}

	public void setPackageTrackingId(String packageTrackingId) {
		this.packageTrackingId = packageTrackingId;
	}

	public Integer getIsErrored() {
		return isErrored;
	}

	public void setIsErrored(Integer isErrored) {
		this.isErrored = isErrored;
	}

	public Integer getIsProcessed() {
		return isProcessed;
	}

	public void setIsProcessed(Integer isProcessed) {
		this.isProcessed = isProcessed;
	}

	public String getPayrollInputSent() {
		return payrollInputSent;
	}

	public void setPayrollInputSent(String payrollInputSent) {
		this.payrollInputSent = payrollInputSent;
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

	public String getChildPackageTrackingId() {
		return childPackageTrackingId;
	}

	public void setChildPackageTrackingId(String childPackageTrackingId) {
		this.childPackageTrackingId = childPackageTrackingId;
	}

	public String getException() {
		return exception;
	}

	public void setException(String exception) {
		this.exception = exception;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public Integer getEorEmployeeMasterId() {
		return eorEmployeeMasterId;
	}

	public void setEorEmployeeMasterId(Integer eorEmployeeMasterId) {
		this.eorEmployeeMasterId = eorEmployeeMasterId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

    public String getExternalReferenceId() {
		return externalReferenceId;
	}

	public void setExternalReferenceId(String externalReferenceId) {
		this.externalReferenceId = externalReferenceId;
	}
}