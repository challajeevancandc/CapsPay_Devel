package com.capspay.utils.reports;

public enum ExcelHdrFtrOptionsEnum {
	NONE("None")
	,ONCE_PER_REPORT("Once Per Report")
	,ON_EACH_PAGE("On Each Page")
	;

	private String description;
	public String getDescription() {
		return description;
	}

	private ExcelHdrFtrOptionsEnum(String description){
		this.description = description;
	}
}
