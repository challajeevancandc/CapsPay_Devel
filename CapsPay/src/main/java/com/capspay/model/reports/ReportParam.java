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
 * Reports - ReportParam Model
 * 
 * @author kshahu
 *
 */

@Entity
@Table(name = "rp_report_param")
public class ReportParam implements Serializable {

	private static final long serialVersionUID = 3092622075980948568L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idreport_param")
	private Long idReportParam;

	@Column(name = "idreport")
	private Long idReport;

	@Column(name = "idParam")
	private Long idParam;

	@Column(name = "display_order")
	private Integer displayOrder;

	@Column(name = "param_prompt")
	private String paramPrompt;

	@Column(name = "source_sql")
	private String sourceSql;

	@Column(name = "ignore_if_empty")
	private Integer ignoreIfEmpty;

	@Column(name = "default_sql")
	private String defaultSql;

	@Column(name = "deleted")
	private Integer deleted;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idParam", referencedColumnName = "idParam", insertable = false, updatable = false)
	private Param param;

	@OneToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idreport", referencedColumnName = "idreport", insertable = false, updatable = false)
	private Report report;

	public Long getIdParam() {
		return idParam;
	}

	public void setIdParam(Long idParam) {
		this.idParam = idParam;
	}

	public Integer getDisplayOrder() {
		return displayOrder;
	}

	public void setDisplayOrder(Integer displayOrder) {
		this.displayOrder = displayOrder;
	}

	public String getParamPrompt() {
		return paramPrompt;
	}

	public void setParamPrompt(String paramPrompt) {
		this.paramPrompt = paramPrompt;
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

	public Long getIdReportParam() {
		return idReportParam;
	}

	public void setIdReportParam(Long idReportParam) {
		this.idReportParam = idReportParam;
	}

	public Long getIdReport() {
		return idReport;
	}

	public void setIdReport(Long idReport) {
		this.idReport = idReport;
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
