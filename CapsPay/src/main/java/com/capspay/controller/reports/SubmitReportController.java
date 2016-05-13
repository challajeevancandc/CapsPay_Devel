package com.capspay.controller.reports;

import java.io.File;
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
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue) throws Exception {
		logger.info("SubmitReportController -> populateReportParamCombo");
		List<ParamsComboDto> paramsComboDtos = this.submitReportService.populateReportParamCombo(sourceTable, sourceDisplayValue, sourceReportValue, sourceSql, filter, searchValue);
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
		});

		/*
		 * LinkedHashMap<String, String> defaultParams = new
		 * LinkedHashMap<String, String>(); defaultParams.put("pClient_from",
		 * null); defaultParams.put("pClient_to", null);
		 * defaultParams.put("pProject_from", null);
		 * defaultParams.put("pProject_to", null);
		 * defaultParams.put("pCPJob_from", null);
		 * defaultParams.put("pCPJob_to", null);
		 * defaultParams.put("pInvoiceGroup_from", null);
		 * defaultParams.put("pInvoiceGroup_to", null);
		 * defaultParams.put("pInvoice_from", null);
		 * defaultParams.put("pInvoice_to", null);
		 * defaultParams.put("pBatch_from", "343090");
		 * defaultParams.put("pBatch_to", "343090");
		 * defaultParams.put("pInvoiceDate_from", null);
		 * defaultParams.put("pInvoiceDate_to", null);
		 * defaultParams.put("pSSN_from", null); defaultParams.put("pSSN_to",
		 * null); defaultParams.put("pAggregateBy", "Paycard");
		 * defaultParams.put("pRadioButton", "Contract Type");
		 * defaultParams.put("pPrintParams", "true");
		 * defaultParams.put("pRptFmt", "XLS"); defaultParams.put("pUserId",
		 * "7003"); defaultParams.put("peor", "1");
		 * defaultParams.put("reportId", "391"); defaultParams.put("userName",
		 * "jgosala"); defaultParams.put("isCrystal", "0");
		 * defaultParams.put("pdfOnly", "0");
		 * defaultParams.put("reportSubmitType", "USER_SUBMITTED");
		 * defaultParams.put("userViewable", "1");
		 * defaultParams.put("eorExportDir", "/mnt/capswin/prod/caps/");
		 * defaultParams.put("pWorkState", null);
		 * defaultParams.put("pWCCode_from", "9610");
		 * defaultParams.put("pWCCode_to", "9610");
		 * defaultParams.put("pCheckDate_from", "2016-02-01 00:00:00.000");
		 * defaultParams.put("pCheckDate_to", "2016-02-25 23:59:59.999");
		 * defaultParams.put("pPrintParams", "true");
		 * defaultParams.put("pRptFmt", "PDF"); defaultParams.put("pUserId",
		 * "7003"); defaultParams.put("peor", "1");
		 * defaultParams.put("reportId", "465"); defaultParams.put("userName",
		 * "jgosala"); defaultParams.put("isCrystal", "1");
		 * defaultParams.put("pdfOnly", "0");
		 * defaultParams.put("reportSubmitType", "USER_SUBMITTED");
		 * defaultParams.put("userViewable", "1");
		 * defaultParams.put("eorExportDir", "/mnt/capswin/prod/caps/");
		 */

		return this.submitReportService.buildReport(parameterMap);
	}

	@RequestMapping(produces = "application/pdf", value = "/submitReportController/displayReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource displayReport(Integer auditReportId, Integer userId, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> displayReport");
		File report = submitReportService.displayReport(null, auditReportId, userId, response);
		return new FileSystemResource(report);
	}

	@RequestMapping(value = "/submitReportController/generateReports", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public PreInvoiceAuditDto generateReports(@RequestBody PreInvoiceAuditDto preInvoiceAudit) throws Exception {
		logger.info("SubmitReportController -> generateReports");
		/*
		 * PreInvoiceAuditDto preInvoiceAuditTemp = new PreInvoiceAuditDto();
		 * preInvoiceAuditTemp.setInvoiceGroupId(200690L);
		 * preInvoiceAuditTemp.setProjectId("24620");
		 * preInvoiceAuditTemp.setUserId("7003");
		 * preInvoiceAuditTemp.setExportDirectory("C:/var/capspay/");
		 * preInvoiceAuditTemp.setIsCheckReissue(0);
		 * preInvoiceAuditTemp.setIsCheckReIssue(0);
		 */

		preInvoiceAudit = submitReportService.generateReports(preInvoiceAudit, false);
		return preInvoiceAudit;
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
			if (!job.isReprintChecks() && (job.getErrorMessage() == null || job.getErrorMessage().trim().isEmpty())) {
				PreInvoiceAuditDto invoiceData = new PreInvoiceAuditDto();
				invoiceData.setInvoiceGroupId(job.getInvoiceGroupId());
				invoiceData.setInvoiceGroupStatus(InvoiceGroupStatusEnum.Processed.name());
				invoiceData.setReportGroupId((int) job.getReportGroupId());
				invoiceData.setProjectId(job.getProjectId());
				invoiceData.setIsCheckReissue(job.isCheckReissue() ? 1 : 0);
				invoiceData.setUserId(job.getUserId() + "");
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
