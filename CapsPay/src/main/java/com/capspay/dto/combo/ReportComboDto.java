package com.capspay.dto.combo;

import java.io.Serializable;
import java.util.Date;

/**
 * Reports - Report combo Dto
 * 
 * @author kshahu
 *
 */

public class ReportComboDto implements Serializable {
	
	private static final long serialVersionUID = 8038620491540354101L;

	private Integer reportId;
	private String reportCode;
	private String reportName;
	private Integer isKodakReport;
	private Integer isUserColumn;
	private Integer isExportPdf;
	private String exportDirectory;
	private Integer isCrystal;
	private String fileName;
	private Integer isDatabaseConnection; //
	private String reportFormats;
	private String storeProcedureName; 
	private Integer isGenericDiskExport; //
	private Integer updateCount;
	private Integer updateUser;
	private Date updateDatetime;
	private String userId;
	private Integer deleted;
	private boolean child; //
	private boolean diskExport = false;
	private int isTcReport = 0;
	private String resultFileName;

	public Integer getReportId() {
		return reportId;
	}

	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}

	public String getReportCode() {
		return reportCode;
	}

	public void setReportCode(String reportCode) {
		this.reportCode = reportCode;
	}

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public Integer getIsKodakReport() {
		return isKodakReport;
	}

	public void setIsKodakReport(Integer isKodakReport) {
		this.isKodakReport = isKodakReport;
	}

	public Integer getIsUserColumn() {
		return isUserColumn;
	}

	public void setIsUserColumn(Integer isUserColumn) {
		this.isUserColumn = isUserColumn;
	}

	public Integer getIsExportPdf() {
		return isExportPdf;
	}

	public void setIsExportPdf(Integer isExportPdf) {
		this.isExportPdf = isExportPdf;
	}

	public String getExportDirectory() {
		return exportDirectory;
	}

	public void setExportDirectory(String exportDirectory) {
		this.exportDirectory = exportDirectory;
	}

	public Integer getIsCrystal() {
		return isCrystal;
	}

	public void setIsCrystal(Integer isCrystal) {
		this.isCrystal = isCrystal;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public Integer getIsDatabaseConnection() {
		return isDatabaseConnection;
	}

	public void setIsDatabaseConnection(Integer isDatabaseConnection) {
		this.isDatabaseConnection = isDatabaseConnection;
	}

	public String getReportFormats() {
		return reportFormats;
	}

	public void setReportFormats(String reportFormats) {
		this.reportFormats = reportFormats;
	}

	public String getStoreProcedureName() {
		return storeProcedureName;
	}

	public void setStoreProcedureName(String storeProcedureName) {
		this.storeProcedureName = storeProcedureName;
	}

	public Integer getIsGenericDiskExport() {
		return isGenericDiskExport;
	}

	public void setIsGenericDiskExport(Integer isGenericDiskExport) {
		this.isGenericDiskExport = isGenericDiskExport;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public boolean isChild() {
		return child;
	}

	public void setChild(boolean child) {
		this.child = child;
	}

	public boolean isDiskExport() {
		return diskExport;
	}

	public void setDiskExport(boolean diskExport) {
		this.diskExport = diskExport;
	}

	public int getIsTcReport() {
		return isTcReport;
	}

	public void setIsTcReport(int isTcReport) {
		this.isTcReport = isTcReport;
	}

	public String getResultFileName() {
		return resultFileName;
	}

	public void setResultFileName(String resultFileName) {
		this.resultFileName = resultFileName;
	}

	
}
