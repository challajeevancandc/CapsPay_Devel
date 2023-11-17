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

	private Integer parameterId;

	private Integer displayOrder;

	private String parameterName;

	private String parameterType;

	private String parameterPrompt;

	private String sourceSql;

	private String sourceTable;

	private String sourceDisplayValue;

	private String sourceReportValue;

	private String filter;

	private String parameterDependency;

	private Integer isFixedDependent;

	private Integer isIgnoreIfEmpty;

	private String defaultSql;
	
	private String defaultValue;
	
	private Integer reportId;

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

	public Integer getIsIgnoreIfEmpty() {
		return isIgnoreIfEmpty;
	}

	public void setIsIgnoreIfEmpty(Integer isIgnoreIfEmpty) {
		this.isIgnoreIfEmpty = isIgnoreIfEmpty;
	}

	public String getDefaultSql() {
		return defaultSql;
	}

	public void setDefaultSql(String defaultSql) {
		this.defaultSql = defaultSql;
	}

	public String getDefaultValue() {
		return defaultValue;
	}

	public void setDefaultValue(String defaultValue) {
		this.defaultValue = defaultValue;
	}

	public Integer getReportId() {
		return reportId;
	}

	public void setReportId(Integer reportId) {
		this.reportId = reportId;
	}

}
