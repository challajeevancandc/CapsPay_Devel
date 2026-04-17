package com.capspay.service.reports;

import java.io.File;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;

import javax.servlet.http.HttpServletResponse;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.utils.ProcessTypeEnum;

public interface SubmitReportService {

	List<ReportComboDto> getSubmitReportComboList() throws Exception;

	List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception;

	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String reportCode, String filter, String searchValue, String parameterId, Integer eorId) throws Exception;

	Map<String, String> buildReport(Map<String, String> parameters) throws Exception;

	<T> T executorWithTimeout(Callable<T> task, String method) throws Exception ;

	File displayReport(String tcReportName, Integer userId,Long invoiceNumber,String requestFrom,Long eorId, HttpServletResponse response,String rptExt, PrintJobDto job, boolean fromPayroll);
	
	File displaySubmitReport(String tcReportName, Integer auditReportId, Integer userId, HttpServletResponse response);

	PreInvoiceAuditDto generateReports(PreInvoiceAuditDto preInvoiceAudit, boolean isAutomated) throws Exception;
	
	Integer getReportAuditIdByFuzzyName(Integer invoiceGroupId);

	Integer getBatchEntryAuditIdByFuzzyName(Long invoiceGroupId, String reportName);

	File pointZeroReport(int batchId, HttpServletResponse response);
	
	Integer getCheckStubReportId (Long checkNumber);
	
	String getBatchEntryAuditReportName (Integer projectId);

	void exportReportToClientDisk(List<PrintJobDto> printJobs, HttpServletResponse response, Boolean isPreInvoice) throws Exception;

	void exportReportToEmail(List<PrintJobDto> printJobs, HttpServletResponse response, Boolean isPreInvoice) throws Exception;
	
	void updateBatchInvoiceOffice(Long invoiceGroupId) throws Exception;
	
	Integer getReportId (String reportCode);

	public void updateDDEffectiveDateInInvoiceGroup(Long invoiceGroupId) throws Exception;

	public Map<String, Object> getReportAuditIdByFuzzyNameForPreinvoice(String invoiceNumber, String batchNumber, Integer invoiceGroupId, String reportName) throws Exception;

	public Map<String, Object> getReportAuditIdByFuzzyNameForInvoice(String invoiceNumber, String batchNumber, Integer invoiceGroupId, String reportName) throws Exception;

	public Map<String, Object> getBatchEntryAuditIdByFuzzyNameNew(Long invoiceGroupId, String reportName)throws Exception;

	public File displayReportNew(String tcReportName, Integer userId, String reportName,
			HttpServletResponse response);

	public boolean IsAdjustmentsConsolidatedInvoiceData(Integer invoiceGrpId) throws Exception;

	public ReportAuditDto getReportAuditDataByFuzzyName(Integer invoiceGroupId) throws Exception;

	public ReportAuditDto getBatchEntryAuditDataByFuzzyName(Long invoiceGroupId, String reportName) throws Exception;

	public Map<String, String> buildReportForFMS(Map<String, String> parameters) throws Exception;

	String fetchFileReferenceIdByCheckNumber(String checkNumber, Integer eorEmployeeId);

	void saveErrorLogData(ScheduleErrorLog scheduleErrorLog, String scheduleJob);

	void updateInvoiceStatusAsQueue(Long invoiceGroupId, boolean isAutomated, Integer updatedUser, ProcessTypeEnum processTypeEnum) throws Exception;

	int updateInvoiceReportName(PreInvoiceAuditDto preInvoiceAudit);

	List<String> getFilesByInvoiceIds(List<PrintJobDto> printJobs);
	
	String zipAllReportFiles(boolean isPreinvoice, String userId, List<String> files,String requestFrom,Long eorId) throws Exception;

	Map<String, Object> checkReportFileExistOrNot(String invoiceNumber, String batchNumber,
			Integer invoiceGroupId, String reportName) throws Exception;

	Map<String, Object> prepareReportNameForConsolidate(Integer invoiceGroupId) throws Exception;

	void updateBatchInvoiceOfficeDDEffectiveDate(List<Long> invoiceGroups);

	void updateInvoiceStatusAsQueue(List<Long> invoiceGroupIds, boolean isAutomated, Integer updatedUser,
			ProcessTypeEnum processTypeEnum) throws Exception;
	
	public PreInvoiceAuditDto generateInvoicePacketReports(PreInvoiceAuditDto preInvoiceAudit, boolean isAutomated) throws Exception;

	List<Long> getInvoiceGroupIdsByProcessStatus(List<Long> invoiceGroupIds) throws Exception;

	public Map<String, String> fetchFileReferenceIdByCheckNum(String checkNumber);

	List<ParamsComboDto> populateReportParam(Integer reportId, String searchValue, Integer parameterId,
			Integer eorId) throws Exception;


	List<Map<String, String>> getCheckNumbersBasedOnParams(String sscn, String startDate, String endDate) throws Exception;

	String isDiskFormatAvailable(final Integer clientId,final Integer projectId) throws Exception;

	void buildExportClientDiskReport(Long invoiceGroupId, String clientDiskFromat, Long eorId,String userId) throws Exception;

	File hotBudgetReport(Long batchId, Long invoiceGroupId,Long invoiceNumber, Integer isTcRequest, HttpServletResponse response);
}
