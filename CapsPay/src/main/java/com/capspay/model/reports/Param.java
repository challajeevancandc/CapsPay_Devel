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
	private Long parameterId;

	@Column(name = "param_name")
	private String parameterName;

	@Column(name = "param_type")
	private String parameterType;

	@Column(name = "param_prompt")
	private String parameterPrompt;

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
	private String parameterDependency;

	@Column(name = "is_fixed_dependent")
	private Integer isFixedDependent;

	@Column(name = "ignore_if_empty")
	private Integer ignoreIfEmpty;

	@Column(name = "default_sql")
	private String defaultSql;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	public Long getParameterId() {
		return parameterId;
	}

	public void setParameterId(Long parameterId) {
		this.parameterId = parameterId;
	}

	public String getParameterName() {
		return parameterName;
	}

	public void setParameterName(String parameterName) {
		this.parameterName = parameterName;
	}

	public String getParameterType() {
		return parameterType;
	}

	public void setParameterType(String parameterType) {
		this.parameterType = parameterType;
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

	public String getParameterDependency() {
		return parameterDependency;
	}

	public void setParameterDependency(String parameterDependency) {
		this.parameterDependency = parameterDependency;
	}

	public Integer getIsFixedDependent() {
		return isFixedDependent;
	}

	public void setIsFixedDependent(Integer isFixedDependent) {
		this.isFixedDependent = isFixedDependent;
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

}
