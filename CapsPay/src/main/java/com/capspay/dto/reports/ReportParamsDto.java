package com.capspay.dto.reports;

import java.io.Serializable;

/**
 * Reports - Report params Dto
 * 
 * @author kshahu
 * 
 */

public class ReportParamsDto implements Serializable {

	private static final long serialVersionUID = -4991199876303688305L;

	private String reportName;

	private String reportCode;

	private Long idParam;

	private Integer displayOrder;

	private String paramName;

	private String paramType;

	private String paramPrompt;

	private String sourceSql;

	private String sourceTable;

	private String sourceDisplayValue;

	private String sourceReportValue;

	private String filter;

	private String dependency;

	private Integer isFixed;

	private Integer ignoreIfEmpty;

	private String defaultSql;

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public String getReportCode() {
		return reportCode;
	}

	public void setReportCode(String reportCode) {
		this.reportCode = reportCode;
	}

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
}
