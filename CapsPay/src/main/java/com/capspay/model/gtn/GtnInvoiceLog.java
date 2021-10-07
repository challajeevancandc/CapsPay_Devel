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
@Table(name = "Pr_Gtn_Invoice_Log")
public class GtnInvoiceLog implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Gtn_Invoice_Log_Id")
	private Integer invoiceLogId;

	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;

	@Column(name = "Process_Type")
	private String processType;

	@Column(name = "Process_Start_Time")
	private Date processStartTime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Approval_Status")
	private Integer approvalStatus;
	
	@Column(name = "Check_Print_Date")
	private String checkPrintDate;

	
	public Integer getInvoiceLogId() {
		return invoiceLogId;
	}

	public void setInvoiceLogId(Integer invoiceLogId) {
		this.invoiceLogId = invoiceLogId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getProcessType() {
		return processType;
	}

	public void setProcessType(String processType) {
		this.processType = processType;
	}

	public Date getProcessStartTime() {
		return processStartTime;
	}

	public void setProcessStartTime(Date processStartTime) {
		this.processStartTime = processStartTime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getApprovalStatus() {
		return approvalStatus;
	}

	public void setApprovalStatus(Integer approvalStatus) {
		this.approvalStatus = approvalStatus;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}
	
}
