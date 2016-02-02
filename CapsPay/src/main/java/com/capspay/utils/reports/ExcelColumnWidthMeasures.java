package com.capspay.utils.reports;

public enum ExcelColumnWidthMeasures {
	WHOLE_REPORT("Whole Report")
	,PAGE_HEADER("Page Header")
	,DETAILS("Details")
	,GROUP_FOOTER("Group Footer #1")
	,REPORT_FOOTER("Report Footer");

	private String description;
	public String getDescription() {
		return description;
	}

	private ExcelColumnWidthMeasures(String description){
		this.description = description;
	}
}