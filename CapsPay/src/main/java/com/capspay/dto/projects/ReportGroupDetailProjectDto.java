package com.capspay.dto.projects;

import java.io.Serializable;
import java.util.Date;

public class ReportGroupDetailProjectDto implements Serializable {

	private static final long serialVersionUID = 1360009142555617376L;

	private Integer reportGroupDetailProjectId;
	private Integer reportGroupId;
	private Integer reportId;
	private Integer projectId;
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
	private Integer updateUser;
	private String userId;
	private String id;
	public Integer getReportGroupDetailProjectId() {
		return reportGroupDetailProjectId;
	}
	public void setReportGroupDetailProjectId(Integer reportGroupDetailProjectId) {
		this.reportGroupDetailProjectId = reportGroupDetailProjectId;
	}
	public Integer getReportGroupId() {
		return reportGroupId;
	}
	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}
	public Integer getReportId() {
		return reportId;
	}
	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}
	public Integer getProjectId() {
		return projectId;
	}
	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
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
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	public String getId() {
		return id;
	}
	public void setId(String id) {
		this.id = id;
	}
	
}
