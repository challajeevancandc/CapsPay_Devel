package com.capspay.dto.combo;

import java.io.Serializable;

public class ReportGroupComboDto implements Serializable {

	private static final long serialVersionUID = -431543321004364909L;

	private Long reportGroupId;
	private String reportGroupCode;

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getReportGroupCode() {
		return reportGroupCode;
	}

	public void setReportGroupCode(String reportGroupCode) {
		this.reportGroupCode = reportGroupCode;
	}

}
