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
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.service.reports.SubmitReportService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

@RestController
public class SubmitReportController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SubmitReportController.class);

	@Autowired
	private SubmitReportService submitReportService;

	@RequestMapping(value = "/submitReportController/getSubmitReportComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportController -> getSubmitReportComboList");
		List<ReportComboDto> reportComboDtos = this.submitReportService.getSubmitReportComboList();
		return reportComboDtos;
	}

	@RequestMapping(value = "/submitReportController/populateReportParamCombo", method = RequestMethod.GET)
	@ResponseBody
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue, String defaultSql, Integer eorId) throws Exception {
		logger.info("SubmitReportController -> populateReportParamCombo");
		List<ParamsComboDto> paramsComboDtos = this.submitReportService.populateReportParamCombo(sourceTable, sourceDisplayValue, sourceReportValue, sourceSql, filter, searchValue, defaultSql, eorId);
		return paramsComboDtos;
	}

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
		return this.submitReportService.buildReport(parameterMap);
	}

	@RequestMapping(value = "/submitReportController/batchEntryAuditReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> batchEntryAuditReport(String batchId, String updateUser, Integer eorId, Integer projectId) throws Exception {
		logger.info("SubmitReportController -> batchEntryAuditReport");
		
		Integer reportId = submitReportService.getBatchEntryAuditReportId(projectId);
		Map<String, String> parameters = new HashMap<String, String>();
		parameters.put("pBatch_from", batchId);
		parameters.put("pBatch_to", batchId);
		parameters.put("reportId", reportId.toString());
		parameters.put("pRptFmt", "PDF");
		parameters.put("pUserId", updateUser);
		parameters.put("pAggregateBy", "Timecard");
		parameters.put("pPrintParams", "true");
		parameters.put("pRadioButton", "Contract Type");
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		parameters.put("peor", eorId.toString());
		parameters.put("reportSubmitType", "UserSubmitted");
		parameters.put("exportDirectory", "/var/export_dir");
		parameters.put("pReportId", "1");
		parameters.put("pIsGtnProcess", "0");
		return this.submitReportService.buildReport(parameters);
	}
	
	@RequestMapping(produces = "application/pdf", value = "/submitReportController/displaySubmitReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource displaySubmitReport(Integer auditReportId, Integer userId, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> displayReport");
		File report = submitReportService.displaySubmitReport(null, auditReportId, userId, response);
		return new FileSystemResource(report);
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

	public void setSubmitReportService(SubmitReportService submitReportService) {
		this.submitReportService = submitReportService;
	}
}
