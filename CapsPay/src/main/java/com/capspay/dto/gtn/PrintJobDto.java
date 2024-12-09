package com.capspay.dto.gtn;

import java.io.Serializable;
import java.util.List;

import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.system.SystemPrinterDto;
import com.capspay.utils.PrintStatus;
import com.capspay.utils.PrintType;

public class PrintJobDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -1439918718468983211L;
	private long invoiceGroupId;
	private Integer projectId;
	private Integer clientId;
	private long reportAuditId;
	private long reportGroupId;
	private List<ReportGroupAutomationDetailDto> reports;
	private int officeId;
	private String reportName;
	private String fileName;
	private String dueDate;
	private String payDate;
	private PrintStatus printStatus;
	private PrintType printType;
	private SystemPrinterDto printer;
	private String errorMessage;
	private int userId;
	private int bankId = 0;
	private long eorId;
	private long firstCheckNumber = 0;
	private long lastCheckNumber = 0;
	private int countOfChecks = 0;
	private int copies = 1;
	private String sumNetAmount = null;
	private String totalNetAmount = null;
	private String checkSortOrder = null;
	private int isReprintChecks;
	private int checkReissue;
	private String batchType;
	private String userName = "";
	private String ddEffectiveDate;
	private String batchList;
	private String invoiceList;
	private String checkPrintDate;
	private String approvalStatus;
	private String isAutoMode;
	private String invoiceRptName;
	private String invoiceGroupStatus;

	private Long invoiceNumber;

	private String requestFrom;

	public long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public long getReportAuditId() {
		return reportAuditId;
	}

	public void setReportAuditId(long reportAuditId) {
		this.reportAuditId = reportAuditId;
	}

	public long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public List<ReportGroupAutomationDetailDto> getReports() {
		return reports;
	}

	public void setReports(List<ReportGroupAutomationDetailDto> reports) {
		this.reports = reports;
	}

	public int getOfficeId() {
		return officeId;
	}

	public void setOfficeId(int officeId) {
		this.officeId = officeId;
	}

	public String getReportName() {
		return reportName;
	}

	public void setReportName(String reportName) {
		this.reportName = reportName;
	}

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public String getDueDate() {
		return dueDate;
	}

	public void setDueDate(String dueDate) {
		this.dueDate = dueDate;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public PrintStatus getPrintStatus() {
		return printStatus;
	}

	public void setPrintStatus(PrintStatus printStatus) {
		this.printStatus = printStatus;
	}

	public PrintType getPrintType() {
		return printType;
	}

	public void setPrintType(PrintType printType) {
		this.printType = printType;
	}

	public SystemPrinterDto getPrinter() {
		return printer;
	}

	public void setPrinter(SystemPrinterDto printer) {
		this.printer = printer;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}

	public int getUserId() {
		return userId;
	}

	public void setUserId(int userId) {
		this.userId = userId;
	}

	public int getBankId() {
		return bankId;
	}

	public void setBankId(int bankId) {
		this.bankId = bankId;
	}

	public long getEorId() {
		return eorId;
	}

	public void setEorId(long eorId) {
		this.eorId = eorId;
	}

	public long getFirstCheckNumber() {
		return firstCheckNumber;
	}

	public void setFirstCheckNumber(long firstCheckNumber) {
		this.firstCheckNumber = firstCheckNumber;
	}

	public long getLastCheckNumber() {
		return lastCheckNumber;
	}

	public void setLastCheckNumber(long lastCheckNumber) {
		this.lastCheckNumber = lastCheckNumber;
	}

	public int getCountOfChecks() {
		return countOfChecks;
	}

	public void setCountOfChecks(int countOfChecks) {
		this.countOfChecks = countOfChecks;
	}

	public int getCopies() {
		return copies;
	}

	public void setCopies(int copies) {
		this.copies = copies;
	}

	public String getSumNetAmount() {
		return sumNetAmount;
	}

	public void setSumNetAmount(String sumNetAmount) {
		this.sumNetAmount = sumNetAmount;
	}

	public String getTotalNetAmount() {
		return totalNetAmount;
	}

	public void setTotalNetAmount(String totalNetAmount) {
		this.totalNetAmount = totalNetAmount;
	}

	public String getCheckSortOrder() {
		return checkSortOrder;
	}

	public void setCheckSortOrder(String checkSortOrder) {
		this.checkSortOrder = checkSortOrder;
	}

	public int getIsReprintChecks() {
		return isReprintChecks;
	}

	public void setIsReprintChecks(int isReprintChecks) {
		this.isReprintChecks = isReprintChecks;
	}

	public int getCheckReissue() {
		return checkReissue;
	}

	public void setCheckReissue(int checkReissue) {
		this.checkReissue = checkReissue;
	}

	public String getBatchType() {
		return batchType;
	}

	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}

	public String getUserName() {
		return userName;
	}

	public void setUserName(String userName) {
		this.userName = userName;
	}

	public String getDdEffectiveDate() {
		return ddEffectiveDate;
	}

	public void setDdEffectiveDate(String ddEffectiveDate) {
		this.ddEffectiveDate = ddEffectiveDate;
	}
	
	public String getBatchList() {
		return batchList;
	}

	public void setBatchList(String batchList) {
		this.batchList = batchList;
	}

	public String getInvoiceList() {
		return invoiceList;
	}

	public void setInvoiceList(String invoiceList) {
		this.invoiceList = invoiceList;
	}

	public String getCheckPrintDate() {
		return checkPrintDate;
	}

	public void setCheckPrintDate(String checkPrintDate) {
		this.checkPrintDate = checkPrintDate;
	}

	public String getApprovalStatus() {
		return approvalStatus;
	}

	public void setApprovalStatus(String approvalStatus) {
		this.approvalStatus = approvalStatus;
	}

	public String getIsAutoMode() {
		return isAutoMode;
	}

	public void setIsAutoMode(String isAutoMode) {
		this.isAutoMode = isAutoMode;
	}

	public String getInvoiceRptName() {
		return invoiceRptName;
	}

	public void setInvoiceRptName(String invoiceRptName) {
		this.invoiceRptName = invoiceRptName;
	}

	public String getInvoiceGroupStatus() {
		return invoiceGroupStatus;
	}

	public void setInvoiceGroupStatus(String invoiceGroupStatus) {
		this.invoiceGroupStatus = invoiceGroupStatus;
	}

	public Long getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(Long invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public String getRequestFrom() {
		return requestFrom;
	}

	public void setRequestFrom(String requestFrom) {
		this.requestFrom = requestFrom;
	}
}
