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
@Table(name = "Rp_Report")
public class Report implements Serializable {

	private static final long serialVersionUID = 5158496055752954903L;

	public static final String GET_REPORT_COMBO_LIST_BY_REPORTS = "Report.getReportComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Report_Id")
	private Integer reportId;

	@Column(name = "Report_Code")
	private String reportCode;

	@Column(name = "Report_Name")
	private String reportName;

	@Column(name = "Is_Kodak_Report")
	private Integer isKodakReport;

	@Column(name = "Is_Usercol")
	private Integer isUserColumn;

	@Column(name = "Is_Exportpdf")
	private Integer isExportPdf;

	@Column(name = "Export_Dir")
	private String exportDirectory;

	@Column(name = "Is_Crystal")
	private Integer isCrystal;

	@Column(name = "File_Name")
	private String fileName;

	@Column(name = "Report_Formats")
	private String reportFormats;

	@Column(name = "Sproc")
	private String storeProcedureName;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Updated_By", referencedColumnName = "Security_User_Id", insertable = false, updatable = false)
	private User user;

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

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

}
