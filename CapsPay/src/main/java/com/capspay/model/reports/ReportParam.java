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
	private Long reportParameterId;

	@Column(name = "idreport")
	private Long reportId;

	@Column(name = "idParam")
	private Long parameterId;

	@Column(name = "display_order")
	private Integer displayOrder;

	@Column(name = "param_prompt")
	private String parameterPrompt;

	@Column(name = "source_sql")
	private String sourceSql;

	@Column(name = "ignore_if_empty")
	private Integer ignoreIfEmpty;

	@Column(name = "default_sql")
	private String defaultSql;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idParam", referencedColumnName = "idParam", insertable = false, updatable = false)
	private Param param;

	@OneToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "idreport", referencedColumnName = "idreport", insertable = false, updatable = false)
	private Report report;

	public Long getReportParameterId() {
		return reportParameterId;
	}

	public void setReportParameterId(Long reportParameterId) {
		this.reportParameterId = reportParameterId;
	}

	public Long getReportId() {
		return reportId;
	}

	public void setReportId(Long reportId) {
		this.reportId = reportId;
	}

	public Long getParameterId() {
		return parameterId;
	}

	public void setParameterId(Long parameterId) {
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
