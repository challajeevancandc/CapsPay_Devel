package com.capspay.model.reports;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.OneToOne;
import javax.persistence.Table;

/**
 * 
 * @author kshahu
 *
 */

@Entity
@Table(name = "Rp_Report_Param")
public class ReportParam implements Serializable {

	private static final long serialVersionUID = 3092622075980948568L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Report_Param_Id")
	private Integer reportParameterId;

	@Column(name = "Report_Id")
	private Integer reportId;

	@Column(name = "Param_Id")
	private Integer parameterId;

	@Column(name = "Display_Order")
	private Integer displayOrder;

	@Column(name = "Param_Prompt")
	private String parameterPrompt;

	@Column(name = "Source_Sql")
	private String sourceSql;

	@Column(name = "Is_Ignore_If_Empty")
	private Integer ignoreIfEmpty;

	@Column(name = "Default_Sql")
	private String defaultSql;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Param_Id", referencedColumnName = "Param_Id", insertable = false, updatable = false)
	private Param param;

	@OneToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "Report_Id", referencedColumnName = "Report_Id", insertable = false, updatable = false)
	private Report report;

	public Integer getReportParameterId() {
		return reportParameterId;
	}

	public void setReportParameterId(Integer reportParameterId) {
		this.reportParameterId = reportParameterId;
	}

	public Integer getReportId() {
		return reportId;
	}

	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}

	public Integer getParameterId() {
		return parameterId;
	}

	public void setParameterId(Integer parameterId) {
		this.parameterId = parameterId;
	}

	public Integer getDisplayOrder() {
		return displayOrder;
	}

	public void setDisplayOrder(Integer displayOrder) {
		this.displayOrder = displayOrder;
	}

	public String getParameterPrompt() {
		return parameterPrompt;
	}

	public void setParameterPrompt(String parameterPrompt) {
		this.parameterPrompt = parameterPrompt;
	}

	public String getSourceSql() {
		return sourceSql;
	}

	public void setSourceSql(String sourceSql) {
		this.sourceSql = sourceSql;
	}

	public Integer getIgnoreIfEmpty() {
		return ignoreIfEmpty;
	}

	public void setIgnoreIfEmpty(Integer ignoreIfEmpty) {
		this.ignoreIfEmpty = ignoreIfEmpty;
	}

	public String getDefaultSql() {
		return defaultSql;
	}

	public void setDefaultSql(String defaultSql) {
		this.defaultSql = defaultSql;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Param getParam() {
		return param;
	}

	public void setParam(Param param) {
		this.param = param;
	}

	public Report getReport() {
		return report;
	}

	public void setReport(Report report) {
		this.report = report;
	}
}
