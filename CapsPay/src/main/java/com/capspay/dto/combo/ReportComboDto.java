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

	private Long id;
	
	private String reportCode;
	
	private String reportName;
	
	private Integer isKodakReport;
	
	private Integer isUserCol;
	
	private Integer isExportPdf;
	
	private String exportDir;
	
	private Integer isCrystal;
	
	private String fileName;
	
	private String reportFormats;
	
	private String sproc;
	
	private Integer updateCount;
	
	private Long updateUser;
	
	private Date updateDatetime;
	
	private String userId;
	
	private Integer deleted;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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

	public Integer getIsUserCol() {
		return isUserCol;
	}

	public void setIsUserCol(Integer isUserCol) {
		this.isUserCol = isUserCol;
	}

	public Integer getIsExportPdf() {
		return isExportPdf;
	}

	public void setIsExportPdf(Integer isExportPdf) {
		this.isExportPdf = isExportPdf;
	}

	public String getExportDir() {
		return exportDir;
	}

	public void setExportDir(String exportDir) {
		this.exportDir = exportDir;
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

	public String getReportFormats() {
		return reportFormats;
	}

	public void setReportFormats(String reportFormats) {
		this.reportFormats = reportFormats;
	}

	public String getSproc() {
		return sproc;
	}

	public void setSproc(String sproc) {
		this.sproc = sproc;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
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

}
