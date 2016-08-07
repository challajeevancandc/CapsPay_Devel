package com.capspay.controller.reports;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.File;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.InvoiceGroupStatusEnum;
import com.capspay.utils.PrintType;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * Reports - Submit Reports Controller
 * 
 * @author kshahu
 * 
 */

@RestController
public class SubmitReportController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SubmitReportController.class);

	@Autowired
	private SubmitReportService submitReportService;

	@Autowired
	private GtnCheckPrintService checkPrintService;

	/**
	 * Get report list for submit report combo in submit reports page of
	 * reports(main app) section
	 * 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value = "/submitReportController/getSubmitReportComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportController -> getSubmitReportComboList");
		List<ReportComboDto> reportComboDtos = this.submitReportService.getSubmitReportComboList();
		return reportComboDtos;
	}

	@RequestMapping(value = "/submitReportController/populateReportParamCombo", method = RequestMethod.GET)
	@ResponseBody
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue, String defaultSql) throws Exception {
		logger.info("SubmitReportController -> populateReportParamCombo");
		List<ParamsComboDto> paramsComboDtos = this.submitReportService.populateReportParamCombo(sourceTable, sourceDisplayValue, sourceReportValue, sourceSql, filter, searchValue, defaultSql);
		return paramsComboDtos;
	}

	/**
	 * Get report params list based upon reportCode (in submit reports page of
	 * reports) section
	 * 
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value = "/submitReportController/getSubmitReportParams", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception {
		logger.info("submitReportController -> getSubmitReportParams");
		List<ReportParamsDto> ReportParamsDtos = this.submitReportService.getSubmitReportParams(reportCode);
		return ReportParamsDtos;
	}

	@RequestMapping(value = "/submitReportController/submitReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> submitReport(String params) throws Exception {

		logger.info("SubmitReportController -> submitReport");
		Map<String, String> parameterMap = new ObjectMapper().readValue(params, new TypeReference<Map<String, String>>() {
			// Convert string of parameters to map
		});

		// Run submit report with all parameters
		return this.submitReportService.buildReport(parameterMap);
	}

	@RequestMapping(value = "/submitReportController/batchEntryAuditReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> batchEntryAuditReport(String batchId, String updateUser) throws Exception {
		logger.info("SubmitReportController -> batchEntryAuditReport");
		String reportName = "Batch Entry Audit";
		Integer reportId = submitReportService.getBatchEntryAuditReportId(reportName);
		Map<String, String> parameters = new HashMap<String, String>();
		parameters.put("pBatch_from", batchId);
		parameters.put("pBatch_to", batchId);
		parameters.put("reportId", reportId + EMPTY_STRING);
		parameters.put("rptFmt", "PDF");
		parameters.put("pUserId", updateUser);
		parameters.put("pAggregateBy", "Paycard");
		parameters.put("pPrintParams", "true");
		parameters.put("pRadioButton", "Contract Type");
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		parameters.put("peor", "1");
		parameters.put("reportSubmitType", "UserSubmitted");
		parameters.put("exportDirectory", "/var/export_dir");
		parameters.put("pReportId", "1");
		parameters.put("pIsGtnProcess", "0");
		return this.submitReportService.buildReport(parameters);
	}
	
	@RequestMapping(produces = "application/pdf", value = "/submitReportController/displayReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource displayReport(Integer auditReportId, Integer userId, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> displayReport");
		File report = submitReportService.displayReport(null, auditReportId, userId, response);
		return new FileSystemResource(report);
	}
	
	@RequestMapping(produces = "application/pdf", value = "/submitReportController/displaySubmitReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource displaySubmitReport(Integer auditReportId, Integer userId, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> displayReport");
		File report = submitReportService.displaySubmitReport(null, auditReportId, userId, response);
		return new FileSystemResource(report);
	}

	@RequestMapping(value = "/submitReportController/generateReports", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public PreInvoiceAuditDto generateReports(@RequestBody PreInvoiceAuditDto preInvoiceAudit) throws Exception {
		logger.info("SubmitReportController -> generateReports");
		preInvoiceAudit = submitReportService.generateReports(preInvoiceAudit, false);
		return preInvoiceAudit;
	}
	@RequestMapping(value = "/submitReportController/checkStubReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> checkStubReport(String checkNumber, Integer clientId, Integer isCheckStub, Integer userId, Integer eorId, String userName) throws Exception {
		logger.info("SubmitReportController -> generateReports");
		Integer reportId = 0;

		reportId = submitReportService.getCheckStubReportId(clientId);
		
		Map<String, String> params = new HashMap<String, String>();
		params.put("pCheckNumber_from", checkNumber.toString());
		params.put("pCheckNumber_to", checkNumber.toString());
		params.put("pUserId", userId + EMPTY_STRING);
		params.put("peor", eorId + EMPTY_STRING);
		params.put("pCheckStub", isCheckStub + EMPTY_STRING);
		params.put("reportId", reportId + EMPTY_STRING);
		params.put("exportDirectory", "/var/export_dir");
		params.put("isCrystal", "0");
		params.put("pdfOnly", "1");
		params.put("reportName", userName);
		params.put("reportSubmitType", "UserSubmitted");
		params.put("userViewable", "1");
		params.put("exportDirectory", "1");

		return this.submitReportService.buildReport(params);

	}
	@RequestMapping(value = "/submitReportController/getReportAuditIdByFuzzyName", method = RequestMethod.GET)
	@ResponseBody
	public Integer getReportAuditIdByFuzzyName(Integer invoiceGroupId) throws Exception {
		logger.info("SubmitReportController -> getPreInvoiceReport");
		return submitReportService.getReportAuditIdByFuzzyName(invoiceGroupId);
	}

	@RequestMapping(value = "submitReportController/getBatchEntryAuditIdByFuzzyName", method = RequestMethod.GET)
	@ResponseBody
	public Integer getBatchEntryAuditIdByFuzzyName(Long invoiceGroupId, String reportName) throws Exception {
		logger.info("SubmitReportController -> displayBatchEntryAuditReport");
		Integer batchEntryAuditId = submitReportService.getBatchEntryAuditIdByFuzzyName(invoiceGroupId, reportName);
		return batchEntryAuditId;
	}

	@RequestMapping(value = "/submitReportController/printChecks", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<PrintJobDto> printChecks(@RequestBody List<PrintJobDto> printJobs) {
		logger.info("SubmitReportController -> printChecks");
		

		for (PrintJobDto printJobDto : printJobs) {
			printJobDto.setPrintType(PrintType.CHECK);
		}

		/*
		 * List<PrintJobDto> printJobs = new ArrayList<PrintJobDto>();
		 * PrintJobDto printJob = new PrintJobDto();
		 * printJob.setPrintType(PrintType.CHECK);
		 * printJob.setInvoiceGroupId(invoiceGroupId);
		 * printJob.setProjectId(projectId); printJob.setUserId(7003);
		 * printJob.setEorId(1); printJob.setCheckSortOrder("Last, First");
		 * SystemPrinterDto printer = new SystemPrinterDto();
		 * printer.setPrinterName("NANCYOFFICE"); printer.setCheckPrinter(1);
		 * printer.setReportPrinter(0); printJob.setPrinter(printer);
		 * printJob.setOfficeId(1); printJob.setBankId(2);
		 * printJob.setCheckReissue(false); printJob.setCopies(1);
		 * printJob.setReprintChecks(false); printJobs.add(printJob);
		 */

		printJobs = checkPrintService.printChecks(printJobs);
		logger.info("Re-generating Reports after checks printed");
		for (PrintJobDto job : printJobs) {
			if (job.getIsReprintChecks() != 1 && (job.getErrorMessage() == null || job.getErrorMessage().trim().isEmpty())) {
				PreInvoiceAuditDto invoiceData = new PreInvoiceAuditDto();
				invoiceData.setInvoiceGroupId(job.getInvoiceGroupId());
				invoiceData.setInvoiceGroupStatus(InvoiceGroupStatusEnum.Processed.name());
				invoiceData.setReportGroupId((int) job.getReportGroupId());
				invoiceData.setProjectId(job.getProjectId());
				invoiceData.setIsCheckReissue(job.getCheckReissue());
				invoiceData.setUserId(job.getUserId() + EMPTY_STRING);
				invoiceData.setEorId((int) job.getEorId());
				try {
					submitReportService.generateReports(invoiceData, false);
				} catch (Exception e) {
					// TODO add proper error messages
					e.printStackTrace();
				}
			}
		}
		return printJobs;
	}

	public void setSubmitReportService(SubmitReportService submitReportService) {
		this.submitReportService = submitReportService;
	}

	public void setCheckPrintService(GtnCheckPrintService checkPrintService) {
		this.checkPrintService = checkPrintService;
	}

}
