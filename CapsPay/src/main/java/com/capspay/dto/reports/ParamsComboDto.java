package com.capspay.dto.reports;

import java.io.Serializable;

public class ParamsComboDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private String sourceReportValue;
	
	private String sourceDisplayValue;
	
	private String defaultValue;

	public String getSourceReportValue() {
		return sourceReportValue;
	}

	public void setSourceReportValue(String sourceReportValue) {
		this.sourceReportValue = sourceReportValue;
	}

	public String getSourceDisplayValue() {
		return sourceDisplayValue;
	}

	public void setSourceDisplayValue(String sourceDisplayValue) {
		this.sourceDisplayValue = sourceDisplayValue;
	}

	public String getDefaultValue() {
		return defaultValue;
	}

	public void setDefaultValue(String defaultValue) {
		this.defaultValue = defaultValue;
	}
	
	

}
