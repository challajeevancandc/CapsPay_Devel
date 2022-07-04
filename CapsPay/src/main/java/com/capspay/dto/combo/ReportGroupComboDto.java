package com.capspay.dto.combo;

import java.io.Serializable;
import java.math.BigInteger;

public class ReportGroupComboDto implements Serializable {

	private static final long serialVersionUID = -431543321004364909L;

	private BigInteger reportGroupId;
	private Integer autoInvoiceReportGroupId;
	private String reportGroupCode;

	public BigInteger getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(BigInteger reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public String getReportGroupCode() {
		return reportGroupCode;
	}

	public void setReportGroupCode(String reportGroupCode) {
		this.reportGroupCode = reportGroupCode;
	}

	public Integer getAutoInvoiceReportGroupId() {
		return autoInvoiceReportGroupId;
	}

	public void setAutoInvoiceReportGroupId(Integer autoInvoiceReportGroupId) {
		this.autoInvoiceReportGroupId = autoInvoiceReportGroupId;
	}

}
