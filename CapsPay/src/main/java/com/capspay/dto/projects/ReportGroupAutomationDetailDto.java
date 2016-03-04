package com.capspay.dto.projects;

import java.io.Serializable;

public class ReportGroupAutomationDetailDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -4083460140211537827L;

	private Long reportId;
	private String reportName;
	private boolean isCrystal;
	private String fileName;
	private boolean isCheck;
	private String childReportCode;
	private boolean isGenericDiskExport;
	private boolean isRunByCPJN;
	private boolean isRunByInvoice;
	private Long reportGroupId;
	private Long projectId;
	private boolean isGroupEditCopies;
	private Integer groupInvoiceCopies;
	private boolean isEditCopies;
	private Integer invoiceCopies;
	private boolean isBatchCopies;
	private Integer reportOrder;
	private String projectName;

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
		this.reportId = reportId;
	}

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public boolean isCrystal() {
		return isCrystal;
	}

	public void setCrystal(boolean isCrystal) {
		this.isCrystal = isCrystal;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public boolean isCheck() {
		return isCheck;
	}

	public void setCheck(boolean isCheck) {
		this.isCheck = isCheck;
	}

	public String getChildReportCode() {
		return childReportCode;
	}

	public void setChildReportCode(String childReportCode) {
		this.childReportCode = childReportCode;
	}

	public boolean isGenericDiskExport() {
		return isGenericDiskExport;
	}

	public void setGenericDiskExport(boolean isGenericDiskExport) {
		this.isGenericDiskExport = isGenericDiskExport;
	}

	public boolean isRunByCPJN() {
		return isRunByCPJN;
	}

	public void setRunByCPJN(boolean isRunByCPJN) {
		this.isRunByCPJN = isRunByCPJN;
	}

	public boolean isRunByInvoice() {
		return isRunByInvoice;
	}

	public void setRunByInvoice(boolean isRunByInvoice) {
		this.isRunByInvoice = isRunByInvoice;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public boolean isGroupEditCopies() {
		return isGroupEditCopies;
	}

	public void setGroupEditCopies(boolean isGroupEditCopies) {
		this.isGroupEditCopies = isGroupEditCopies;
	}

	public Integer getGroupInvoiceCopies() {
		return groupInvoiceCopies;
	}

	public void setGroupInvoiceCopies(Integer groupInvoiceCopies) {
		this.groupInvoiceCopies = groupInvoiceCopies;
	}

	public boolean isEditCopies() {
		return isEditCopies;
	}

	public void setEditCopies(boolean isEditCopies) {
		this.isEditCopies = isEditCopies;
	}

	public Integer getInvoiceCopies() {
		return invoiceCopies;
	}

	public void setInvoiceCopies(Integer invoiceCopies) {
		this.invoiceCopies = invoiceCopies;
	}

	public boolean isBatchCopies() {
		return isBatchCopies;
	}

	public void setBatchCopies(boolean isBatchCopies) {
		this.isBatchCopies = isBatchCopies;
	}

	public Integer getReportOrder() {
		return reportOrder;
	}

	public void setReportOrder(Integer reportOrder) {
		this.reportOrder = reportOrder;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

}
