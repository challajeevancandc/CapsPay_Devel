package com.capspay.controller.reports;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.UnsupportedEncodingException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.capspay.config.RedisTokenService;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.security.UserDto;
import com.capspay.utils.*;
import org.apache.commons.io.FileUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.pdfbox.multipdf.PDFMergerUtility;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.*;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.BatchInquiryDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.DuplicatePaymentDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;
import com.capspay.dto.inquiry.MonthlyWageCountDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.PayrollHistoryDetailDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.quartz.schedule.AutomateCheckStubService;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.inquiry.BatchInquiryService;
import com.capspay.service.inquiry.DuplicatePaymentService;
import com.capspay.service.inquiry.EmployeeCheckService;
import com.capspay.service.inquiry.EmployeeInquiryService;
import com.capspay.service.inquiry.EmployeeWorkedByStateService;
import com.capspay.service.inquiry.MonthlyWageCountService;
import com.capspay.service.inquiry.PayrollHistoryService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@RestController
public class SubmitReportController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SubmitReportController.class);

	@Autowired
	private SubmitReportService submitReportService;
	
	@Autowired
	MonthlyWageCountService monthlyWageCountService;
	
	@Autowired
	private EmployeeInquiryService employeeInquiryService;
	
	@Autowired
	BatchInquiryService batchInquiryService;
	
	@Autowired
	EmployeeCheckService employeeCheckService;
	
	@Autowired
	EmployeeWorkedByStateService employeeWorkedByStateService;
	
	@Autowired
	private DuplicatePaymentService duplicatePaymentService;
	
	@Autowired
	private PayrollHistoryService payrollHistoryService;
	
	@Autowired
	ExcelExportService excelExportService;
	
	@Autowired
	UploadAPIService uploadAPIService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	AutomateCheckStubService automateCheckStubService;

	@Autowired
	CommonController commonController ;

	@Autowired
	CommonDao commonDao;

	@Autowired
	RedisTokenService redisTokenService;


	@RequestMapping(value = "/submitReportController/getSubmitReportComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportController -> getSubmitReportComboList");
		List<ReportComboDto> reportComboDtos = this.submitReportService.getSubmitReportComboList();
		return reportComboDtos;
	}

/*	@RequestMapping(value = "/submitReportController/populateReportParamCombo", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String reportCode, String filter, String searchValue, String parameterId, Integer eorId) throws Exception {
		logger.info("SubmitReportController -> populateReportParamCombo");
		sourceTable = escapeHtml(sourceTable);
		parameterId = escapeHtml(parameterId);
		searchValue = escapeHtml(searchValue);
		reportCode = escapeHtml(reportCode);
		reportCode = unescapeHtml(reportCode);
		filter = escapeHtml(filter);	
		sourceReportValue = escapeHtml(sourceReportValue);
		sourceDisplayValue = escapeHtml(sourceDisplayValue);
		//validatiing sql injection
		ExcludeSQLInjectionKeys[] avdSql = ExcludeSQLInjectionKeys.values();
			for (ExcludeSQLInjectionKeys avdSqlInj : avdSql) {
				String[] comb=avdSqlInj.excludeSQLInjectionKeys();
				if (searchValue.toUpperCase().contains(comb[0]) && searchValue.toUpperCase().contains(comb[1]))
				{
					List<ParamsComboDto> paramCombo =new ArrayList<ParamsComboDto>();
					return paramCombo;
				}
				}
		List<ParamsComboDto> paramsComboDtos = this.submitReportService.populateReportParamCombo(sourceTable, sourceDisplayValue, sourceReportValue, reportCode, filter, searchValue, parameterId, eorId);
		return paramsComboDtos;
	}*/
	@RequestMapping(value = "/submitReportController/populateReportParam", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ParamsComboDto> populateReportParam(Integer reportId, String searchValue, Integer parameterId, Integer eorId) throws Exception {
		
		searchValue = escapeHtml(searchValue);			
		
		/*validatiing sql injection*/
		ExcludeSQLInjectionKeys[] avdSql = ExcludeSQLInjectionKeys.values();
			for (ExcludeSQLInjectionKeys avdSqlInj : avdSql) {
				String[] comb=avdSqlInj.excludeSQLInjectionKeys();
				if (searchValue.toUpperCase().contains(comb[0]) && searchValue.toUpperCase().contains(comb[1]))
				{
					List<ParamsComboDto> paramCombo =new ArrayList<ParamsComboDto>();
					return paramCombo;
				}
				}
		List<ParamsComboDto> paramsComboDtos = this.submitReportService.populateReportParam(reportId, searchValue, parameterId, eorId);
		return paramsComboDtos;
	}

	@RequestMapping(value = "/submitReportController/getSubmitReportParams", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception {
		logger.info("submitReportController -> getSubmitReportParams");
		reportCode = escapeHtml(reportCode);
		List<ReportParamsDto> ReportParamsDtos = this.submitReportService.getSubmitReportParams(reportCode);
		return ReportParamsDtos;
	}

	@RequestMapping(value = "/submitReportController/submitReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> submitReport(String params) throws Exception {

		logger.info("SubmitReportController -> submitReport");
		params = escapeHtml(params);
		params = unescapeHtml(params);
		Map<String, String> parameterMap = new ObjectMapper().readValue(params, new TypeReference<Map<String, String>>() {
			// Convert string of parameters to map
		});
		parameterMap.put("exportDirectory" , "/var/export_dir");
		parameterMap.put("isAutomated", "true");

		parameterMap.put("submitReportT", null);
		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReport(parameterMap), "buildReport"
		);
	}

	@RequestMapping(value = "/submitReportController/timeSheetReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> timeSheetReport(String batchId, String updateUser, Integer eorId, Integer projectId) throws Exception {

		logger.info("SubmitReportController -> timeSheetReport");
		batchId = escapeHtml(batchId);
		updateUser = escapeHtml(updateUser);
		if(batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		if(updateUser != null) {
			updateUser = sanitizePathTraversal(updateUser);
		}
		if(eorId != null) {
			String str = sanitizePathTraversal(eorId.toString());
			eorId =  Integer.parseInt(str);
		}
		Integer reportId = 0;
		Map<String, String> parameters = new LinkedHashMap<String, String>();

		reportId = submitReportService.getReportId("TJ_TIME_SHEET");
		parameters.put("p_Client_Id", null);
		parameters.put("p_Project_Id", null);
		parameters.put("p_Invoice_Group_Id_From", null);
		parameters.put("p_Invoice_Group_Id_To", null);
		parameters.put("p_Invoice_Number_From", null);
		parameters.put("p_Invoice_Number_To", null);
		parameters.put("pBatch_from", batchId);
		parameters.put("pBatch_to", batchId);
		parameters.put("p_Invoice_Date_From", null);
		parameters.put("p_Invoice_Date_To", null);
		parameters.put("p_Ssn_From", null);
		parameters.put("p_Ssn_To", null);
		parameters.put("reportId", reportId.toString());
		parameters.put("pRptFmt", "CSV");
		parameters.put("peor", eorId.toString());
		parameters.put("pUserId", updateUser);
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		parameters.put("reportName", "Timesheet Report");
		
		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReport(parameters), "buildReport"
				);
	}
	
	@RequestMapping(value = "/submitReportController/notesReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> notesReport(String batchId, String updateUser) throws Exception {
		logger.info("SubmitReportController -> notesReport");
		batchId = escapeHtml(batchId);
		updateUser = escapeHtml(updateUser);
		if(batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		if(updateUser != null) {
			updateUser = sanitizePathTraversal(updateUser);
		}
		Integer reportId = 0;
		Map<String, String> parameters = new LinkedHashMap<String, String>();
		reportId = submitReportService.getReportId("TJ_NOTES");
		parameters.put("Batch_Id", batchId);
		parameters.put("reportId", reportId.toString());
		parameters.put("Rpt_Fmt", "DOCX");
		parameters.put("User_Id", updateUser);
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		parameters.put("reportName", "Notes Report");
		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReport(parameters), "buildReport"
		);
	}
	@RequestMapping(produces = "application/pdf", value = "/submitReportController/displaySubmitReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource displaySubmitReport(Integer auditReportId, Integer userId, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> displayReport");
		File report = submitReportService.displaySubmitReport(null, auditReportId, userId, response);
		return new FileSystemResource(report);
	}
	@RequestMapping(value = "/submitReportController/checkStubReportFromFMS", method = RequestMethod.POST, headers = "Accept=application/json")	
	@ResponseBody
	public String checkStubReportFromFMS(String checkNumber, String sscn) throws Exception  {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		checkNumber = escapeHtml(checkNumber);
		commonDao.saveAPILog(methodName, "getEmployeeCheck", "SubmitReportController -> checkStubReportFromFMS for check: "+checkNumber,null);
		sscn = escapeHtml(sscn);
		try {
			commonDao.saveAPILog(methodName, "getEmployeeCheck", "before Auth call: "+checkNumber,null);
			AuthResponse authResponse = commonController.fmsAuthentication("CheckStubReport");
			if(authResponse == null || authResponse.getAccessToken() == null) {
				commonDao.saveAPILog(methodName,"FMS Authentication", "no auth response found ","");
				throw new AuthenticationException();
			}
			commonDao.saveAPILog(methodName, "getEmployeeCheck", "after Auth call: "+checkNumber,null);
	            	ResponseData responseData = null;
	            	Object[] res = null;
	            	LinkedHashMap<String,Object> result=new LinkedHashMap<String,Object>();
	            	CloseableHttpClient client = HttpClients.createDefault();
			        commonDao.saveAPILog(methodName, "getEmployeeCheck", "before getEmployeeCheckImageInfo api call for check: "+checkNumber,null);
			        HttpPost httpPost = new HttpPost(environment.getProperty("FMS_BASE_URL") + URLConstants.EMPLOYEE_CHECK_IMG_INFO);
				    URI uri = new URIBuilder(httpPost.getURI()).build();
				    httpPost.setURI(uri);
				    JSONObject json = new JSONObject();
				    json.put("CheckSequence", checkNumber);
				    json.put("SSN", sscn);
				    HttpEntity e = new StringEntity(json.toString());
				    httpPost.setEntity(e);
				    httpPost.setHeader("Authorization", "Bearer " + URLEncoder.encode(authResponse.getAccessToken()));
				    httpPost.setHeader("Content-type", "application/json");
				    CloseableHttpResponse httpResponse = client.execute(httpPost);
				    HttpEntity responseEntity  = httpResponse.getEntity();			   
					ObjectMapper objectMapper = new ObjectMapper(); 
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					responseData = objectMapper.readValue(responseEntity.getContent(), ResponseData.class);
					res =objectMapper.convertValue(responseData.getResult(),Object[].class);
			        commonDao.saveAPILog(methodName, "getEmployeeCheck", "after getEmployeeCheckImageInfo api call for check: "+checkNumber,null);
                    if(res != null) {
					for(Object obj:res) {
						result.putAll((Map<String,Object>)obj);
					}				
					client.close();
					String filePath = result.get("filePath").toString();
					if(filePath != null) {
						commonDao.saveAPILog(methodName, "getEmployeeCheck", "filepath exists for checknumber: "+checkNumber,null);
						return filePath;
					}else {
						commonDao.saveAPILog(methodName, "exception", "Unable to get the report from S3, filepath is null",null);
						throw new Exception("Unable to get the report from S3, filepath is null");
					}
					
					}else {						
						if(responseData.getError()!=null) {
							commonDao.saveAPILog(methodName, "exception", "Response Error msg: "+responseData.getError().getMessage().substring(0,responseData.getError().getMessage().length()>99?99:responseData.getError().getMessage().length()),null);
                        }
						throw new Exception("Unsuccessful Response");
					}
				} catch (Exception e) {
			        commonDao.saveAPILog(methodName, "exception", "Unable to get the report from S3"+e.getMessage(),null);
                    throw new Exception("Unable to get the report from S3");
				}
		
	}

	@RequestMapping(value = "/submitReportController/checkStubReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> checkStubReport(String checkNumber, Integer clientId, Integer projectId, Integer isCheckStub, Integer userId, Integer eorId, String userName, String sscn) throws Exception {
		logger.info("SubmitReportController -> generateReports");
		checkNumber = escapeHtml(checkNumber);
		sscn = escapeHtml(sscn);
		userName = escapeHtml(userName);
		if(checkNumber != null) {
			checkNumber = sanitizePathTraversal(checkNumber);
		}
		if(sscn != null) {
			sscn = sanitizePathTraversal(sscn);
		}
		if(userName != null) {
			userName = sanitizePathTraversal(userName);
		}
		Integer reportId = 0;

		reportId = submitReportService.getCheckStubReportId(Long.parseLong(checkNumber));
		if (reportId==null) {
			reportId=-1;
		}
		Map<String, String> params = new HashMap<String, String>();
		params.put("pCheckNumber_from", checkNumber.toString());
		params.put("pCheckNumber_to", checkNumber.toString());
		params.put("pUserId", userId + EMPTY_STRING);
		params.put("pSSN_from", sscn);
		params.put("pSSN_to", sscn);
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

		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReport(params), "buildReport"
		);

	}
	@RequestMapping(value = "/submitReportController/getReportAuditIdByFuzzyName", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public Map<String, Object> getReportAuditIdByFuzzyName(Integer invoiceGroupId, String invoiceNumber, String batchNumber, Integer isFinalized) throws Exception {
		logger.info("SubmitReportController -> getPreInvoiceReport");
		invoiceNumber = escapeHtml(invoiceNumber);
		batchNumber = escapeHtml(batchNumber);
		if(invoiceGroupId != null) {
			String invGroupId = sanitizePathTraversal(invoiceGroupId.toString());
			invoiceGroupId =  Integer.parseInt(invGroupId);
		}
		boolean isConsolidatedAdjustment = submitReportService.IsAdjustmentsConsolidatedInvoiceData(invoiceGroupId);
		if(isConsolidatedAdjustment) {
			ReportAuditDto reportAuditDto = submitReportService.getReportAuditDataByFuzzyName(invoiceGroupId);
			Map<String, Object> map = new HashMap<String, Object>();
			map.put("AUDIT_ID", reportAuditDto.getReportAuditId());
			map.put("REPORT_NAME", "");
			return map;
		}
		if(isFinalized == 0 ) {
			return submitReportService.getReportAuditIdByFuzzyNameForPreinvoice(invoiceNumber, batchNumber, invoiceGroupId,null);
		} else {
			return submitReportService.getReportAuditIdByFuzzyNameForInvoice(invoiceNumber, batchNumber, invoiceGroupId,null);
		}
	}

	@RequestMapping(value = "submitReportController/getBatchEntryAuditIdByFuzzyName", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public Map<String, Object> getBatchEntryAuditIdByFuzzyName(Long invoiceGroupId, String reportName, String invoiceNumber) throws Exception {
		logger.info("SubmitReportController -> displayBatchEntryAuditReport");
		reportName = escapeHtml(reportName);
		invoiceNumber = escapeHtml(invoiceNumber);
		if(invoiceGroupId != null) {
			String invGroupId = sanitizePathTraversal(invoiceGroupId.toString());
			invoiceGroupId =  Long.parseLong(invGroupId);
		}
		boolean isConsolidatedAdjustment = submitReportService.IsAdjustmentsConsolidatedInvoiceData(invoiceGroupId.intValue());
		if(isConsolidatedAdjustment) {
			ReportAuditDto reportAuditDto = submitReportService.getBatchEntryAuditDataByFuzzyName(invoiceGroupId, reportName);
			Map<String, Object> map = new HashMap<String, Object>();
			map.put("AUDIT_ID", reportAuditDto.getReportAuditId());
			map.put("REPORT_NAME", "");
			return map;
		} else {
			Map<String, Object> batchEntryAuditIdMap = submitReportService.getBatchEntryAuditIdByFuzzyNameNew(invoiceGroupId, reportName);
			return batchEntryAuditIdMap;
		}
		
	}

	@RequestMapping(value = "/submitReportController/getMonthlyWageCountList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) throws Exception {
		logger.info("SubmitReportController -> getMonthlyWageCountList");
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		workEndDate = escapeHtml(workEndDate);
		workStartDate = escapeHtml(workStartDate);
		return this.monthlyWageCountService.getMonthlyWageCountList(eorId, workStartDate, workEndDate, isAllWorkDates, checkDateFrom, checkDateTo, isAllCheckDates);
	}
	
	@RequestMapping(value = "/submitReportController/getMonthlyWageCountListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getMonthlyWageCountListCsv(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> getMonthlyWageCountListCsv");
		workStartDate = escapeHtml(workStartDate);
		workEndDate = escapeHtml(workEndDate);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		List<MonthlyWageCountDto> monthlyWageCountList = monthlyWageCountService.getMonthlyWageCountList(eorId, workStartDate, workEndDate, isAllWorkDates, checkDateFrom, checkDateTo, isAllCheckDates);
		
		if (monthlyWageCountList != null && !monthlyWageCountList.isEmpty()) {
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work State");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Month to Date Gross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Month to Date Count");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			// Create respective rows
			for (MonthlyWageCountDto monthlyWageCount : monthlyWageCountList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(monthlyWageCount.getWorkState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(monthlyWageCount.getMonthToDateGross() == null ? null : monthlyWageCount.getMonthToDateGross().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(monthlyWageCount.getMonthToDateCount() == null ? null : monthlyWageCount.getMonthToDateCount().toString());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("MonthlyWageCount_", "Monthly Wage Count", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/submitReportController/getEmployeeInquiryList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId,
			Integer clientId, Integer projectId, Integer unionLocalId,
			String occupationCode, Integer payType, Long batchId,
			String voucherNumber, String checkNumber, Integer isAllWorkDates,
			String workStartDateFrom, String workStartDateTo,
			Integer isAllCheckDates, String checkDateFrom, String checkDateTo,
			Integer consolidatedBy, Integer paymentStatus, Integer startIndex,
			String sortColumn, String sortOrder, Integer pageSize, String batchType,Integer isTaxable,Integer isWorkedHours) throws Exception {
		logger.info("SubmitReportController -> getEmployeeInquiryList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		checkDateTo = escapeHtml(checkDateTo);
		checkDateFrom = escapeHtml(checkDateFrom);
		workStartDateFrom = escapeHtml(workStartDateFrom);
		workStartDateTo = escapeHtml(workStartDateTo);
		checkNumber = escapeHtml(checkNumber);
		voucherNumber = escapeHtml(voucherNumber);
		occupationCode = escapeHtml(occupationCode);
		EmployeeInquiryDto employeeInquiryDto = new EmployeeInquiryDto();
		Integer totalRecords = 0;
		List<EmployeeInquiryDto> employeeInquirydetailsList = this.employeeInquiryService.getEmployeeInquiryList(eorEmployeeId, clientId, projectId, unionLocalId,
				occupationCode, payType, batchId, voucherNumber,
						checkNumber, isAllWorkDates, workStartDateFrom,
						workStartDateTo, isAllCheckDates, checkDateFrom,
						checkDateTo, consolidatedBy, paymentStatus, startIndex,
						sortColumn, sortOrder, pageSize, batchType, isTaxable, isWorkedHours);
		employeeInquiryDto = employeeInquirydetailsList.get(employeeInquirydetailsList.size() - 1);
		employeeInquirydetailsList.remove(employeeInquirydetailsList.size() - 1);
		totalRecords = employeeInquiryDto.getOffsetRecordsCount();
		ResponseList<EmployeeInquiryDto> employeeInquiryList = new ResponseList<EmployeeInquiryDto>(employeeInquirydetailsList, totalRecords, employeeInquiryDto, true);
		return employeeInquiryList;
	}
	
	@RequestMapping(value = "/submitReportController/getClientListOfEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) throws Exception {
		logger.info("SubmitReportController -> getClientListOfEmployee");
		return this.employeeInquiryService.getClientListOfEmployee(eorEmployeeId);
	}
	
	@RequestMapping(value = "/submitReportController/getProjectListOfEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) throws Exception {
		logger.info("SubmitReportController -> getProjectListOfEmployee");
		return this.employeeInquiryService.getProjectListOfEmployee(eorEmployeeId, clientId);
	}
	
	@RequestMapping(value = "/submitReportController/getBatchListOfEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) throws Exception {
		logger.info("SubmitReportController -> getBatchListOfEmployee");
		return this.employeeInquiryService.getBatchListOfEmployee(eorEmployeeId, clientId, projectId);
	}
	
	@RequestMapping(value = "/submitReportController/getUnionComboDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) throws Exception {
		logger.info("SubmitReportController -> getUnionComboDetails");
		contractType = escapeHtml(contractType);
		return this.employeeInquiryService.getUnionComboDetails(contractType, eorEmployeeId);
	}
	
	@RequestMapping(value = "/submitReportController/getPerformanceTypeComboDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId) throws Exception {
		logger.info("SubmitReportController -> getPerformanceTypeComboDetails");
		return this.employeeInquiryService.getPerformanceTypeComboDetails(eorEmployeeId);
	}
	
	@RequestMapping(value = "/submitReportController/getPayTypeComboDetails", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId) throws Exception {
		logger.info("SubmitReportController -> getPayTypeComboDetails");
		description = escapeHtml(description);
		return this.employeeInquiryService.getPayTypeComboDetails(description, eorEmployeeId);
	}
	

	@RequestMapping(value = "/submitReportController/getEmployeeInquiryForCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getEmployeeInquiryForCsv(Integer eorEmployeeId,
			Integer clientId, Integer projectId, Integer unionLocalId,
			String occupationCode, Integer payType, Long batchId,
			String voucherNumber, String checkNumber, Integer isAllWorkDates,
			String workStartDateFrom, String workStartDateTo,
			Integer isAllCheckDates, String checkDateFrom, String checkDateTo,
			Integer consolidatedBy, Integer paymentStatus, Integer startIndex,
			String sortColumn, String sortOrder, Integer pageSize, String batchType,Integer isTaxable,Integer isWorkedHours, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> getEmployeeInquiryList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		checkDateTo = escapeHtml(checkDateTo);
		checkDateFrom = escapeHtml(checkDateFrom);
		workStartDateTo = escapeHtml(workStartDateTo);
		workStartDateFrom = escapeHtml(workStartDateFrom);
		checkNumber = escapeHtml(checkNumber);
		voucherNumber = escapeHtml(voucherNumber);
		occupationCode = escapeHtml(occupationCode);
		List<EmployeeInquiryDto> employeeInquiryDetailList = new ArrayList<EmployeeInquiryDto>();
		
		employeeInquiryDetailList = employeeInquiryService.getEmployeeInquiryList(eorEmployeeId, clientId, projectId, unionLocalId, occupationCode, payType, batchId, voucherNumber, checkNumber, isAllWorkDates, workStartDateFrom, workStartDateTo, isAllCheckDates, checkDateFrom, checkDateTo, consolidatedBy, paymentStatus, startIndex, sortColumn, sortOrder, pageSize, batchType, isTaxable, isWorkedHours);
		
		if (employeeInquiryDetailList != null && !employeeInquiryDetailList.isEmpty()) {
			
			employeeInquiryDetailList.remove(employeeInquiryDetailList.size() - 1);
			
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Project");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("SSN");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work Start Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work End Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Loc");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Occ Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Taxable");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Worked Hours");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Code Description");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Units");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Hourly Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Union");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Contract Type");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Agent");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Exp Mask Corp");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Rev Mask");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Job Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Customer Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Voucher");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pension Hours");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pension Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Payment Status");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			

			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (EmployeeInquiryDto employeeInquiry : employeeInquiryDetailList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getProjectName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getBatchId() == null ? null : employeeInquiry.getBatchId().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeInquiry.getSsn()); //SSN
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getEmployeeName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getWorkStartDate() == null ? null : DateUtil.getFormatDate(employeeInquiry.getWorkStartDate()).toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getWorkEndDate() == null ? null : DateUtil.getFormatDate(employeeInquiry.getWorkEndDate()).toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getClientName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getLocationCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getOccupationCode());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getIsTaxable() != null && employeeInquiry.getIsTaxable() == 1 ? "Y" : "N");
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getIsTaxable() != null && employeeInquiry.getIsWorkedHours() == 1 ? "Y" : "N");
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getPayCode());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getPayTypeDescription());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getPayUnits() == null ? null : employeeInquiry.getPayUnits().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getPayAmount() == null ? null : employeeInquiry.getPayAmount().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getHourlyScaleRate() == null ? null : employeeInquiry.getHourlyScaleRate().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getPayRate() == null ? null : employeeInquiry.getPayRate().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getUnionId());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getContractType());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getAgentNumber());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getInvoiceNumber() == null ? null : employeeInquiry.getInvoiceNumber().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getCheckNumber() == null ? null : employeeInquiry.getCheckNumber().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getCheckDate() == null ? null : DateUtil.getFormatDate(employeeInquiry.getCheckDate()).toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getRevMaskCorp());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getProjectName());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getJobNumber());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getCustomerNumber());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getVoucherNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getPensionHours() == null ? null : employeeInquiry.getPensionHours().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getPensionAmount() == null ? null : employeeInquiry.getPensionAmount().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getPaymentStatus());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
				
			}
			File excelFile = excelExportService.exportToExcel("EmployeeInquiry_", "Employee Inquiry", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/submitReportController/getBatchInquiryList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom, String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("SubmitReportController -> getBatchInquiryList");
		sortDirection = escapeHtml(sortDirection);
		sortColumn = escapeHtml(sortColumn);
		transactionDateFrom = escapeHtml(transactionDateFrom);
		transactionDateTo = escapeHtml(transactionDateTo);
		dueDateFrom = escapeHtml(dueDateFrom);
		dueDateTo = escapeHtml(dueDateTo);
		invoiceDateFrom = escapeHtml(invoiceDateFrom);
		invoiceDateTo = escapeHtml(invoiceDateTo);
		invoiceNumber = escapeHtml(invoiceNumber);
		batchStatus = escapeHtml(batchStatus);
		Integer total = 0;
		List<BatchInquiryDto> batchInquiryDtoList = batchInquiryService.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueDateFrom, dueDateTo, allTrans, transactionDateFrom, transactionDateTo, sortColumn, sortDirection, startIndex, pageSize);
		BatchInquiryDto batchInquiryDto = new BatchInquiryDto();
		if (batchInquiryDtoList.size() > 0) {
			batchInquiryDto = batchInquiryDtoList.get(batchInquiryDtoList.size() - 1);
			batchInquiryDtoList.remove(batchInquiryDtoList.size() - 1);
		}
		total = batchInquiryDto.getOffsetRecordsCount();
		ResponseList<BatchInquiryDto> response = new ResponseList<BatchInquiryDto>(batchInquiryDtoList, total, batchInquiryDto, true);
		return response;
	}
	
	@RequestMapping(value = "/submitReportController/getProjectComboListByClientId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectComboListByClientId(Integer clientId) throws Exception {
		logger.info("SubmitReportController -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = this.batchInquiryService.getProjectComboListByClientId(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/submitReportController/getBatchInquiryListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody
	FileSystemResource getBatchInquiryListCsv(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom, String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> getBatchInquiryListCsv");
		batchStatus = escapeHtml(batchStatus);
		invoiceNumber = escapeHtml(invoiceNumber);
		invoiceDateFrom = escapeHtml(invoiceDateFrom);
		invoiceDateTo = escapeHtml(invoiceDateTo);
		dueDateFrom = escapeHtml(dueDateFrom);
		dueDateTo = escapeHtml(dueDateTo);
		transactionDateFrom = escapeHtml(transactionDateFrom);
		transactionDateTo = escapeHtml(transactionDateTo);
		sortColumn = escapeHtml(sortColumn); 
		sortDirection = escapeHtml(sortDirection);
		List<BatchInquiryDto> batchInquiryDtoList = batchInquiryService.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueDateFrom, dueDateTo, allTrans, transactionDateFrom, transactionDateTo, sortColumn, sortDirection, startIndex, pageSize);
		
		if (batchInquiryDtoList != null && !batchInquiryDtoList.isEmpty()) {
			batchInquiryDtoList.remove(batchInquiryDtoList.size() - 1);
			
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Project");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Timecard Count");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Status");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Created");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Due Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Customer Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("P/R Total");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice total");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Amount Paid");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Job Product");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Signatory");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Taxable Wages");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Non-Taxable Wages");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Corporate Wages");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("First work Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Last Work Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (BatchInquiryDto batchInquiryDto : batchInquiryDtoList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getProjectName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getBatchId() == null ? null : batchInquiryDto.getBatchId().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getTimecardCount().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getBatchStatus());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getBatchCreatedDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getInvoiceDateFrom());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getDueDateFrom());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getCustomerNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(batchInquiryDto.getInvoiceNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getPrTotal() == null ? null : batchInquiryDto.getPrTotal().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getInvoiceTotal() == null ? null : batchInquiryDto.getInvoiceTotal().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(batchInquiryDto.getPayAmount() == null ? "0" : batchInquiryDto.getPayAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getClientName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getJobProduct());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getSignatory());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getTaxableWages());
				columnDataList.add(columnData);
				 
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getNonTaxableWages());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getCorporateWages());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getFirstWorkDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getLastWorkDate());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("BatchInquiry_", "Batch Inquiry", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/submitReportController/getEmployeeCheckList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checkStatus, String sortColumn, String sortOrder, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("SubmitReportController -> getEmployeeCheckList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		quarter = escapeHtml(quarter);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		checkNumber = escapeHtml(checkNumber);
		checkStatus = escapeHtml(checkStatus);
		List<EmployeeCheckDto> employeeCheckList = employeeCheckService.getEmployeeCheckList(eorId, eorEmployeeId, checkNumber, allCheckDates, checkDateFrom, checkDateTo, taxYear, quarter, checkStatus, sortColumn, sortOrder, startIndex, pageSize);
		EmployeeCheckDto employeeCheckDto = new EmployeeCheckDto();
		employeeCheckDto = employeeCheckList.get(employeeCheckList.size() - 1);
		employeeCheckList.remove(employeeCheckList.size() - 1);
		ResponseList<EmployeeCheckDto> response = new ResponseList<EmployeeCheckDto>(employeeCheckList, employeeCheckDto.getOffsetRecordsCount(), employeeCheckDto, true);
		return response;
	}
	
	@RequestMapping(value = "/submitReportController/getEmployeeCheckListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getEmployeeCheckListCsv(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checkStatus, String sortColumn, String sortOrder, Integer startIndex, Integer pageSize, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> getEmployeeCheckListCsv");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		checkStatus = escapeHtml(checkStatus);
		quarter = escapeHtml(quarter);
		checkDateTo = escapeHtml(checkDateTo);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkNumber = escapeHtml(checkNumber);
		List<EmployeeCheckDto> employeeCheckList = employeeCheckService.getEmployeeCheckList(eorId, eorEmployeeId, checkNumber, allCheckDates, checkDateFrom, checkDateTo, taxYear, quarter, checkStatus, sortColumn, sortOrder, startIndex, pageSize);
		
		if (employeeCheckList != null && employeeCheckList.size() > 1) {
			
			employeeCheckList.remove(employeeCheckList.size() - 1);
			
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check #");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Bank #");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Start Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("End Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("EFT Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Paid");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Paid Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Voided");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Void Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Taxable Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Non Tax Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("CheckType");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch#");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice#");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Status");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (EmployeeCheckDto employeeCheckDto : employeeCheckList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeCheckDto.getCheckNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getBankNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getCheckDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getStartDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getEndDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getCheckAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getEftAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getPaid());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getPaidDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getVoided());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getVoidDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getTaxAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getNontaxAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getCheckType());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getBatchId());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeCheckDto.getInvoiceNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getCheckStatus());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("EmployeeCheck_", "Employee Check", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/submitReportController/getEmployeeWorkedByStateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<EmployeeWorkedByStateDto> getEmployeeWorkedByStateList(Integer eorEmployeeId, Integer officeId, String searchState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidateBy,
			Integer weekStartDay, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("SubmitReportController -> getEmployeeWorkedByStateList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		workDateTo = escapeHtml(workDateTo);
		workDateFrom = escapeHtml(workDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		checkDateFrom = escapeHtml(checkDateFrom);
		searchState = escapeHtml(searchState);
		List<EmployeeWorkedByStateDto> employeeWorkedByStateDtoList = employeeWorkedByStateService.getEmployeeWorkedByStateList(eorEmployeeId, officeId, searchState, allCheckDates, checkDateFrom, checkDateTo, allWorkDates, workDateFrom, workDateTo, sortColumn, sortOrder, consolidateBy, weekStartDay, startIndex, pageSize);
		EmployeeWorkedByStateDto employeeWorkedByStateDto = new EmployeeWorkedByStateDto();
		employeeWorkedByStateDto = employeeWorkedByStateDtoList.get(employeeWorkedByStateDtoList.size() - 1);
		employeeWorkedByStateDtoList.remove(employeeWorkedByStateDtoList.size() - 1);
		ResponseList<EmployeeWorkedByStateDto> response = new ResponseList<EmployeeWorkedByStateDto>(employeeWorkedByStateDtoList, employeeWorkedByStateDto.getOffsetRecordsCount(), employeeWorkedByStateDto, true);
		return response;
	}
	
	@RequestMapping(value = "/submitReportController/getEmployeeWorkedByStateListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody
	FileSystemResource getEmployeeWorkedByStateListCsv(Integer eorEmployeeId, Integer officeId, String searchState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidateBy, Integer weekStartDay, Integer startIndex, Integer pageSize, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> getEmployeeWorkedByStateList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		workDateTo = escapeHtml(workDateTo);
		workDateFrom = escapeHtml(workDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		checkDateFrom = escapeHtml(checkDateFrom);
		searchState = escapeHtml(searchState);
		List<EmployeeWorkedByStateDto> employeeWorkedByStateDtoList = employeeWorkedByStateService.getEmployeeWorkedByStateList(eorEmployeeId, officeId, searchState, allCheckDates, checkDateFrom, checkDateTo, allWorkDates, workDateFrom, workDateTo, sortColumn, sortOrder, consolidateBy, weekStartDay, startIndex, pageSize);
		
		if (employeeWorkedByStateDtoList != null && !employeeWorkedByStateDtoList.isEmpty() && employeeWorkedByStateDtoList.size() > 1) {
			employeeWorkedByStateDtoList.remove(employeeWorkedByStateDtoList.size() - 1);
			
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("SSN");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkStartDate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkEndDate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkState");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Units");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("GrossAmount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkDays");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("TaxableGross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("NonTaxableGross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			for (EmployeeWorkedByStateDto employeeWorkedByState : employeeWorkedByStateDtoList) {
				
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeWorkedByState.getSsn());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.DATE);
				columnData.setColumnValue(employeeWorkedByState.getWorkStartDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.DATE);
				columnData.setColumnValue(employeeWorkedByState.getWorkEndDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeWorkedByState.getWorkState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getPayUnits());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getGrossAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getWorkDays());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getTaxableGross());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getNonTaxableGross());
				columnDataList.add(columnData);

				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
				
			}
			File excelFile = excelExportService.exportToExcel("EmployeeWorkedByState_", "Employee Worked By State", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/submitReportController/getDuplicatePaymentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody ResponseList<List<DuplicatePaymentDto>> getDuplicatePaymentList(Integer clientId, Integer projectId, Long batchId, Integer isCheckPaymentType, Integer isShowAllBatches, Integer isCheckPerformanceType, Integer isCheckCostCode, Integer isCheckCpjn, Integer isShowAllProjects, String workStartDateFrom, String workStartDateTo, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("SubmitReportController -> getDuplicatePaymentList");
		filter = escapeHtml(filter);
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		workStartDateFrom = escapeHtml(workStartDateFrom);
		workStartDateTo = escapeHtml(workStartDateTo);
		DuplicatePaymentDto duplicatePaymentDto = new DuplicatePaymentDto();
		Integer totalRecords = 0;
		List<DuplicatePaymentDto> duplicatePaymentList = this.duplicatePaymentService.getDuplicatePaymentList(clientId, projectId, batchId, isCheckPaymentType, isShowAllBatches, isCheckPerformanceType, isCheckCostCode, isCheckCpjn, isShowAllProjects, workStartDateFrom, workStartDateTo, startIndex, pageSize, sortColumn, sortOrder, filter);
		duplicatePaymentDto = duplicatePaymentList.get(duplicatePaymentList.size() - 1);
		duplicatePaymentList.remove(duplicatePaymentList.size() - 1);
		totalRecords = duplicatePaymentDto.getTotalCount();
		ResponseList<List<DuplicatePaymentDto>> responseDuplicatePaymentList = new ResponseList<List<DuplicatePaymentDto>>(duplicatePaymentList, totalRecords, true);
		return responseDuplicatePaymentList;
	}
	
	@RequestMapping(value = "/submitReportController/getPayrollHistoryDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody PayrollHistoryDetailDto getPayrollHistoryDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception {
		logger.info("SubmitReportController -> getPayrollHistoryDetails");
		checkDateTo = escapeHtml(checkDateTo);
		checkDateFrom = escapeHtml(checkDateFrom);
		return this.payrollHistoryService.getPayrollHistoryDetails(eorEmployeeId, null, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
	}
	

	@RequestMapping(value = "/submitReportController/fetchFileFromFMS", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody Map<String, String> fetchFileFromFMS(String checkNumber, Integer clientId, Integer isCheckStub, Integer userId, Integer eorId, String userName, Integer eorEmployeeId, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> fetchFileFromFMS");
		checkNumber = escapeHtml(checkNumber);
		if(checkNumber!= null) {
			checkNumber = sanitizePathTraversal(checkNumber);
		}
		Map<String, String> result = new HashMap<String, String>();
		result.put("isFMSFile", "true");
		try {
			String fileReferenceId = this.fetchFileReferenceIdByCheckNumber(checkNumber, eorEmployeeId);
			System.out.println("fileReferenceId : "  + fileReferenceId);
			if(fileReferenceId == null) {
				//generate report and get file ref id
				String pattern = ".*\\d+.*";
				if(!checkNumber.toString().matches(pattern)){
					throw new Exception("Invalid file name");
				}
				fileReferenceId = automateCheckStubService.processCheckstubGenerateAutomation(escapeHtml(checkNumber), eorEmployeeId);
				if(fileReferenceId != null && fileReferenceId.contains(ApplicationConstants.CAPS_FILE)) {
					result.put("isFMSFile", "false");
					result.put("auditReportId", fileReferenceId.split("#")[1]);
					return result;
				} else {
					if(fileReferenceId == null) {
						throw new Exception("File generation failed due to internal error");
					}
				}
				
			} 
			String url = uploadAPIService.getPreSignedURLByReferenceID(fileReferenceId);
			result.put("url", url);
			return result;
		}catch (Exception e) {
			throw new Exception("File generation failed due to internal error");
		}
	}


	private String fetchFileReferenceIdByCheckNumber(String checkNumber, Integer eorEmployeeId) {
		return submitReportService.fetchFileReferenceIdByCheckNumber(checkNumber, eorEmployeeId);
	}
	
	public void setSubmitReportService(SubmitReportService submitReportService) {
		this.submitReportService = submitReportService;
	}
	
	
	@RequestMapping(value = "/submitReportController/logout", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public void logout(HttpServletResponse response, HttpServletRequest request) throws Exception {
		logger.info("LoginController -> logout");
		HttpSession session= request.getSession(false);
		logger.info("Session from logout : " + session);
		if(session != null) {
			session.invalidate();
		}
		request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
		request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
		this.eraseCookie(request, response);
	}
	
	public  void eraseCookie(HttpServletRequest req, HttpServletResponse resp) throws UnsupportedEncodingException {
	    Cookie[] cookies = req.getCookies();
	    if (cookies != null)
	        for (Cookie cookie : cookies) {
	            cookie.setValue("");
	            cookie.setPath("/");
	            cookie.setMaxAge(0);
	            resp.addCookie(cookie);
	        }
	}
	
	@RequestMapping(value = "/submitReportController/batchCoverSheetReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> batchCoverSheetReport(String batchId, String updateUser, Integer isPDF) throws Exception {
		logger.info("SubmitReportController -> batchCoverSheetReport");
		batchId = escapeHtml(batchId);
		updateUser = escapeHtml(updateUser);
		if(batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		if(updateUser != null) {
			updateUser = sanitizePathTraversal(updateUser);
		}
		Integer reportId = 0;
		Map<String, String> parameters = new LinkedHashMap<String, String>();
		reportId = submitReportService.getReportId("BATCH_COVER_SHEET");
		parameters.put("Batch_Id", batchId);
		parameters.put("reportId", reportId.toString());
		if (isPDF != null && isPDF == 0) {
			parameters.put("Rpt_Fmt", "XLS");
		} else {
			parameters.put("Rpt_Fmt", "PDF");
		}
		parameters.put("User_Id", updateUser);
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		parameters.put("reportName", "Batch Cover Sheet");
		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReport(parameters), "buildReport"
		);
	}

	@RequestMapping(value = "/submitReportController/downloadChecksFromFMS", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String downloadChecksFromFMS(@RequestBody Map<String,Object> request) throws Exception {
		String sscn=request.get("sscn")+"", startDate=request.get("startDate")+"",  endDate=request.get("endDate")+"";
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if("".equals(CommonUtil.nullCheck(sscn)) || "".equals(CommonUtil.nullCheck(startDate)) || "".equals(CommonUtil.nullCheck(endDate)) ){
			throw new Exception("All parameters are mandatory");
		}
		if(DateUtil.differenceTwoDatesInDays(startDate,endDate)>365){
			throw new Exception("Date range cannot be more than 365 days");
		}
		List<String> checkFiles = new ArrayList<>();
		List<Map<String, String>> checkNumbs = null;
		String collatedName = "";
		//String mountPath = "/var/tmp/";
		String mountPath=environment.getProperty("MOUNT_PATH");
		int count=0;
		String msg="";
		PDFMergerUtility pdfMerger = new PDFMergerUtility();
		commonDao.saveAPILog(methodName, "downloadChecks", "downloadChecks started:  ", null);
		try {
			checkNumbs = submitReportService.getCheckNumbersBasedOnParams(sscn, startDate, endDate);
			//print checknumbers in api log checkNumbers
			//String timestamp=new SimpleDateFormat("yyyy.MM.dd.HH.mm.ss").format(new Timestamp());

			if (!checkNumbs.isEmpty()) {
				commonDao.saveAPILog(methodName, "downloadChecks", " No of Checks :  "+checkNumbs.size(), null);
				collatedName += checkNumbs.get(0).get("fileName") + "_"+startDate+"_"+endDate+"_"+DateUtil.getCurrentDateByFormat("yyyy.MM.dd.HH.mm.ss");
				for (Map<String, String> checkNumber : checkNumbs) {
					Object chk = checkNumber.get("checkNumbers");
					String chkNmbr = CommonUtil.nullCheck(chk + "");
					String filePath = this.checkStubReportFromFMS(chkNmbr, sscn + "");
					checkFiles.add(filePath);
				}
				commonDao.saveAPILog(methodName, "downloadChecks", "collatedName :  "+collatedName, null);
			}else{
				commonDao.saveAPILog(methodName, "downloadChecks", "check list is empty", null);
				msg = "check list is empty";
				return msg;
			}
			if (!checkFiles.isEmpty()) {
				commonDao.saveAPILog(methodName, "downloadChecks", "sourceDestination set up:  "+collatedName, null);
				for (String chks : checkFiles) {
					count++;
					File collatedFile = new File(mountPath, collatedName + ".pdf");
					pdfMerger.setDestinationFileName(mountPath + collatedFile.getName());
					FileOutputStream fos = null;
					FileInputStream fis = null;
					try {
						URL ipURL = new URL(chks);
						File opFile = new File("chk"+count + ".pdf");
						FileUtils.copyURLToFile(ipURL, opFile);
						pdfMerger.addSource(opFile);
						commonDao.saveAPILog(methodName, "downloadChecks", "No of file added:  "+count, null);
					} catch (Exception e) {
						commonDao.saveAPILog(methodName, "downloadChecks", "Exception in downloading checks from FMS: "+ ExceptionUtils.getStackTrace(e), null);
						msg = "Exception in downloading checks from FMS";
						return msg;
					}
				}
				commonDao.saveAPILog(methodName, "downloadChecks", "files added successfully: "+count, null);
			}
			else {
				commonDao.saveAPILog(methodName, "downloadChecks", "Checks not found", null);
				msg= "Checks not found";
				return msg;
			}
			pdfMerger.mergeDocuments();
			commonDao.saveAPILog(methodName, "downloadChecks", "files merged into single file successfully", null);
			msg = count+" checks have been downloaded successfully" ;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "downloadChecks", "Exception in fetching/merging checks from FMS:  "+ ExceptionUtils.getStackTrace(e), null);
			msg = "Exception in fetching/merging checks from FMS";
			return msg;
		}
		return msg;
	}

	@RequestMapping(value = "/submitReportController/init", method = RequestMethod.GET,headers = "Accept=application/json")
	public Map<String, String> initSubmitReport(HttpServletRequest request) throws Exception {
		UserDto userDto =
				(UserDto) request.getSession()
						.getAttribute(ApplicationConstants.USER_INFO);

		if (userDto == null) {
			throw new RuntimeException("Session expired");
		}

		String token = UUID.randomUUID().toString();
		redisTokenService.storeToken(token, userDto);

		Map<String, String> response = new HashMap<>();
		response.put("submitReportT", token);

		return response;
	}
}
