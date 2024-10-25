package com.capspay.dto.projects;

import java.io.Serializable;

public class ReportGroupAutomationDetailDto implements Serializable {

	private static final long serialVersionUID = -4083460140211537827L;

	private Long reportId;
	private Long reportGroupId;
	private Long projectId;
	private String reportName;
	private String reportCode;
	private String fileName;
	private int isCrystal;

	private int isGenericDiskExport;

	private String childReportCode;

	private Integer reportOrder;
	private String projectName;

	private int isEditCopies;
	private int isInvoiceCopies;
	private int isBatchCopies;

	private int isRunByCPJN;
	private int isRunByInvoice;

	private int isCheck;

	private int isGroupEditCopies;
	private int isGroupInvoiceCopies;
	
	private String diskFormat;
	private String status;

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
		this.reportId = reportId;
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

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public int getIsGenericDiskExport() {
		return isGenericDiskExport;
	}

	public void setIsGenericDiskExport(int isGenericDiskExport) {
		this.isGenericDiskExport = isGenericDiskExport;
	}

	public String getChildReportCode() {
		return childReportCode;
	}

	public void setChildReportCode(String childReportCode) {
		this.childReportCode = childReportCode;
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

	public int getIsEditCopies() {
		return isEditCopies;
	}

	public void setIsEditCopies(int isEditCopies) {
		this.isEditCopies = isEditCopies;
	}

	public int getIsInvoiceCopies() {
		return isInvoiceCopies;
	}

	public void setIsInvoiceCopies(int isInvoiceCopies) {
		this.isInvoiceCopies = isInvoiceCopies;
	}

	public int getIsBatchCopies() {
		return isBatchCopies;
	}

	public void setIsBatchCopies(int isBatchCopies) {
		this.isBatchCopies = isBatchCopies;
	}

	public int getIsRunByCPJN() {
		return isRunByCPJN;
	}

	public void setIsRunByCPJN(int isRunByCPJN) {
		this.isRunByCPJN = isRunByCPJN;
	}

	public int getIsRunByInvoice() {
		return isRunByInvoice;
	}

	public void setIsRunByInvoice(int isRunByInvoice) {
		this.isRunByInvoice = isRunByInvoice;
	}

	public int getIsCheck() {
		return isCheck;
	}

	public void setIsCheck(int isCheck) {
		this.isCheck = isCheck;
	}

	public int getIsGroupEditCopies() {
		return isGroupEditCopies;
	}

	public void setIsGroupEditCopies(int isGroupEditCopies) {
		this.isGroupEditCopies = isGroupEditCopies;
	}

	public int getIsGroupInvoiceCopies() {
		return isGroupInvoiceCopies;
	}

	public void setIsGroupInvoiceCopies(int isGroupInvoiceCopies) {
		this.isGroupInvoiceCopies = isGroupInvoiceCopies;
	}

	public String getDiskFormat() {
		return diskFormat;
	}

	public void setDiskFormat(String diskFormat) {
		this.diskFormat = diskFormat;
	}

	public int getIsCrystal() {
		return isCrystal;
	}

	public void setIsCrystal(int isCrystal) {
		this.isCrystal = isCrystal;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getReportCode() {
		return reportCode;
	}

	public void setReportCode(String reportCode) {
		this.reportCode = reportCode;
	}
}
