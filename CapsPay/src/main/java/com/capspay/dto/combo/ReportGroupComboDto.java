package com.capspay.dto.combo;

import java.io.Serializable;

public class ReportGroupComboDto implements Serializable {

	private static final long serialVersionUID = -431543321004364909L;

	private Long id;
	private String reportGroupCode;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getReportGroupCode() {
		return reportGroupCode;
	}

	public void setReportGroupCode(String reportGroupCode) {
		this.reportGroupCode = reportGroupCode;
	}


}
