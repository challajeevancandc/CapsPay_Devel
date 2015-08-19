package com.capspay.model.reports;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * Reports - Param Model
 * 
 * @author kshahu
 *
 */

@Entity
@Table(name = "rp_param")
public class Param implements Serializable {

	private static final long serialVersionUID = 1547913844791095110L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idparam")
	private Long idParam;

	@Column(name = "param_name")
	private String paramName;

	@Column(name = "param_type")
	private String paramType;

	@Column(name = "param_prompt")
	private String paramPrompt;

	@Column(name = "source_sql")
	private String sourceSql;

	@Column(name = "source_table")
	private String sourceTable;

	@Column(name = "source_display_value")
	private String sourceDisplayValue;

	@Column(name = "source_report_value")
	private String sourceReportValue;

	@Column(name = "filter")
	private String filter;

	@Column(name = "param_dependent")
	private String dependency;

	@Column(name = "is_fixed_dependent")
	private Integer isFixed;

	@Column(name = "ignore_if_empty")
	private Integer ignoreIfEmpty;

	@Column(name = "default_sql")
	private String defaultSql;
	
	@Column(name = "deleted")
	private Integer deleted;

	public String getParamName() {
		return paramName;
	}

	public void setParamName(String paramName) {
		this.paramName = paramName;
	}

	public String getParamType() {
		return paramType;
	}

	public void setParamType(String paramType) {
		this.paramType = paramType;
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

	public String getSourceTable() {
		return sourceTable;
	}

	public void setSourceTable(String sourceTable) {
		this.sourceTable = sourceTable;
	}

	public String getSourceDisplayValue() {
		return sourceDisplayValue;
	}

	public void setSourceDisplayValue(String sourceDisplayValue) {
		this.sourceDisplayValue = sourceDisplayValue;
	}

	public String getSourceReportValue() {
		return sourceReportValue;
	}

	public void setSourceReportValue(String sourceReportValue) {
		this.sourceReportValue = sourceReportValue;
	}

	public String getFilter() {
		return filter;
	}

	public void setFilter(String filter) {
		this.filter = filter;
	}

	public String getDependency() {
		return dependency;
	}

	public void setDependency(String dependency) {
		this.dependency = dependency;
	}

	public Integer getIsFixed() {
		return isFixed;
	}

	public void setIsFixed(Integer isFixed) {
		this.isFixed = isFixed;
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

	public Long getIdParam() {
		return idParam;
	}

	public void setIdParam(Long idParam) {
		this.idParam = idParam;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

}
