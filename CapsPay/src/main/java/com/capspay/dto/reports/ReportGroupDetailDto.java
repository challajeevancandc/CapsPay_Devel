package com.capspay.dto.reports;

import java.io.Serializable;
import java.util.Date;

public class ReportGroupDetailDto implements Serializable {

	private static final long serialVersionUID = 3999124220098002190L;

	private Long reportGroupDetailId;

	private Long reportGroupId;

	private Long reportId;

	private String reportName;

	private String reportCode;

	private Integer reportOrder;

	private Integer isBreakOnCostCode;

	private Integer editCopies;

	private Integer invoiceCopies;

	private Integer batchCopies;

	private Integer deleted;

	private Integer updateCount;

	private Date updateDatetime;

	private Long updateUser;

	private String userId;

	private Boolean success = false;

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public String getReportCode() {
		return reportCode;
	}

	public void setReportCode(String reportCode) {
		this.reportCode = reportCode;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Long getReportGroupDetailId() {
		return reportGroupDetailId;
	}

	public void setReportGroupDetailId(Long reportGroupDetailId) {
		this.reportGroupDetailId = reportGroupDetailId;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
		this.reportId = reportId;
	}

	public Integer getReportOrder() {
		return reportOrder;
	}

	public void setReportOrder(Integer reportOrder) {
		this.reportOrder = reportOrder;
	}

	public Integer getIsBreakOnCostCode() {
		return isBreakOnCostCode;
	}

	public void setIsBreakOnCostCode(Integer isBreakOnCostCode) {
		this.isBreakOnCostCode = isBreakOnCostCode;
	}

	public Integer getEditCopies() {
		return editCopies;
	}

	public void setEditCopies(Integer editCopies) {
		this.editCopies = editCopies;
	}

	public Integer getInvoiceCopies() {
		return invoiceCopies;
	}

	public void setInvoiceCopies(Integer invoiceCopies) {
		this.invoiceCopies = invoiceCopies;
	}

	public Integer getBatchCopies() {
		return batchCopies;
	}

	public void setBatchCopies(Integer batchCopies) {
		this.batchCopies = batchCopies;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
