package com.capspay.utils.reports;

public enum ExcelHeaderFooterOptionsEnum {
	NONE("None")
	,ONCE_PER_REPORT("Once Per Report")
	,ON_EACH_PAGE("On Each Page")
	;

	private String description;
	public String getDescription() {
		return description;
	}

	private ExcelHeaderFooterOptionsEnum(String description){
		this.description = description;
	}
}
