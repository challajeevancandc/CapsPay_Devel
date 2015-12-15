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
@Table(name = "Rp_Param")
public class Param implements Serializable {

	private static final long serialVersionUID = 1547913844791095110L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Param_Id")
	private Integer parameterId;

	@Column(name = "Param_Name")
	private String parameterName;

	@Column(name = "Param_Type")
	private String parameterType;

	@Column(name = "Param_Prompt")
	private String parameterPrompt;

	@Column(name = "Source_Sql")
	private String sourceSql;

	@Column(name = "Source_Table")
	private String sourceTable;

	@Column(name = "Source_Display_Value")
	private String sourceDisplayValue;

	@Column(name = "Source_Report_Value")
	private String sourceReportValue;

	@Column(name = "Filter")
	private String filter;

	@Column(name = "Param_Dependent")
	private String parameterDependency;

	@Column(name = "Is_Fixed_Dependent")
	private Integer isFixedDependent;

	@Column(name = "Is_Ignore_If_Empty")
	private Integer ignoreIfEmpty;

	@Column(name = "Default_Sql")
	private String defaultSql;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	public Integer getParameterId() {
		return parameterId;
	}

	public void setParameterId(Integer parameterId) {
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
