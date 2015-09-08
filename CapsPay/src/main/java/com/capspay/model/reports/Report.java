package com.capspay.model.reports;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

import com.capspay.model.security.User;

/**
 * Reports - Report Model
 * 
 * @author kshahu
 *
 */
@NamedQueries({
	@NamedQuery(name="Report.getReportComboList" , 
  	                      query="SELECT r FROM Report r WHERE r.deleted = 0  ORDER BY r.reportName ")	                      
})


@Entity
@Table(name = "rp_report")
public class Report implements Serializable {

	private static final long serialVersionUID = 5158496055752954903L;

	public static final String GET_REPORT_COMBO_LIST_BY_REPORTS = "Report.getReportComboList";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idreport")
	private Long reportId;

	@Column(name = "report_code")
	private String reportCode;

	@Column(name = "report_name")
	private String reportName;

	@Column(name = "is_kodak_report")
	private Integer isKodakReport;

	@Column(name = "is_usercol")
	private Integer isUserColumn;

	@Column(name = "is_exportPDF")
	private Integer isExportPdf;

	@Column(name = "deleted")
	private Integer deleted;

	@Column(name = "export_dir")
	private String exportDirectory;
	
	@Column(name = "IS_CRYSTAL")
	private Integer isCrystal;
	
	@Column(name = "FILE_NAME")
	private String fileName;
	
	@Column(name = "reportFormats")
	private String reportFormats;
	
	@Column(name = "sproc")
	private String storeProcedureName;
	
	@Column(name = "UPDATE_COUNT")
	private Integer updateCount;
	
	@Column(name = "UPDATE_USER")
	private Long updateUser;
		
	@Column(name = "UPDATE_DATETIME")
	private Date updateDatetime;
	
	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "update_user", referencedColumnName = "idSecurity_user", insertable = false, updatable = false )
	private User user;
	

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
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

}
