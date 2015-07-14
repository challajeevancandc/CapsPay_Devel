package com.capspay.dto.combo;

import java.io.Serializable;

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

}
