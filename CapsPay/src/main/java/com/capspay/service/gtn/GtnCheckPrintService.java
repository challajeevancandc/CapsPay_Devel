package com.capspay.service.gtn;

import java.io.File;
import java.util.List;

import com.capspay.dto.gtn.PrintJobDto;

public interface GtnCheckPrintService {
	
	public List<PrintJobDto> printChecks(List<PrintJobDto> jobs) throws Exception;

	void printInvoiceReports(PrintJobDto job, File reportFile) throws Exception;
	
	void updateChecksPrintedDate(List<Long> invoiceGroupIds);

	void printChecksFromQueue(List<PrintJobDto> printJobs) throws Exception;
	
	PrintJobDto printAutochecks(PrintJobDto job) throws Exception;

	public String getLockNotificationEmail(int bankId);
	
	Boolean isBankMappingValid(Long invoiceGroupId);

	void updatePaySheetPayPeriodsAndReportIds(Long invoiceGroupId, Long reportId, Long reportGroupId);

}
