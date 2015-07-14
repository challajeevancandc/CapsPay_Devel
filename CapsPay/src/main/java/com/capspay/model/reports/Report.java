package com.capspay.model.reports;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * Reports - Report Model
 * 
 * @author kshahu
 *
 */

@Entity
@Table(name = "rp_report")
public class Report implements Serializable {

	private static final long serialVersionUID = 5158496055752954903L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idreport")
	private Long id;

	@Column(name = "report_code")
	private String reportCode;

	@Column(name = "report_name")
	private String reportName;

	@Column(name = "is_kodak_report")
	private Integer isKodakReport;

	@Column(name = "is_usercol")
	private Integer isUserCol;

	@Column(name = "is_exportPDF")
	private Integer isExportPdf;
	
	@Column(name = "deleted")
	private Integer deleted;

	@Column(name = "export_dir")
	private String exportDir;

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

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
