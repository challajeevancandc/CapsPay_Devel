package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigInteger;

/**
 * Reports - Report combo Dto
 * 
 * @author kshahu
 *
 */

public class ReportsComboDto implements Serializable {
	
	private static final long serialVersionUID = 8038620491540354101L;

	private BigInteger reportId;
	
	private String reportCode;
	
	private String reportName;
	
	private Short isKodakReport;

	public BigInteger getReportId() {
		return reportId;
	}

	public void setReportId(BigInteger reportId) {
		this.reportId = reportId;
	}

	public String getReportCode() {
		return reportCode;
	}

	public void setReportCode(String reportCode) {
		this.reportCode = reportCode;
	}

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public Short getIsKodakReport() {
		return isKodakReport;
	}

	public void setIsKodakReport(Short isKodakReport) {
		this.isKodakReport = isKodakReport;
	}
}
