package com.capspay.controller.etc;

import static com.capspay.utils.ApplicationConstants.*;
import static com.capspay.utils.HtgConstants.HOMESTATE;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.net.URI;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.channels.Channels;
import java.nio.channels.ReadableByteChannel;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.concurrent.CompletableFuture;

import javax.servlet.http.HttpServletResponse;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.utils.*;
import com.google.gson.Gson;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.io.FileUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.util.ObjectUtils;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.EorEmployeeAlternateClientDto;
import com.capspay.dto.etc.EtcAddressVerficationDto;
import com.capspay.dto.etc.EtcReportParameters;
import com.capspay.dto.etc.EtcTimecardDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.model.projects.PayrollInput;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardIoService;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.symmetry.ste.STEException;

@RestController
public class EtcController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EtcController.class);
	

	static String STR_ONE = "1";
	static String STR_ZERO = "0";
	static String STR_FALSE = "false";

	static String STR_USER_NAME = "ETC"; // hard coded user id. later we will create a system generated user to process it.
	static String STR_USER_ID = "9"; // hard coded user id. later we will create a system generated user to process it.
	static int INT_USER_ID = 9; // hard coded user id. later we will create a system generated user to process it.
	private static String REPORT_ID = "716";
	private static String CHECK_REGISTER_REPORT_ID = "994";
	
	
	@Autowired
	CrewTimecardService crewTimecardService;
	
	@Autowired
	TimecardService timecardService;

	
	@Autowired
	FringeService fringeService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	ProjectLocationService projectLocationService;
	
	@Autowired
	private SubmitReportService submitReportService;
	
	@Autowired
	private TimecardIoService timecardIoService;
	
	@Autowired
	HtgService htgService;
	
	@Autowired
    private EorEmployeeService eorEmployeeService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	PayrollInputDao payrollInputDao;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;
	
	@Autowired
	CrewTimecardDao crewTimecardDao;
	
	@Autowired
	CommonController commonController;

	
	@RequestMapping(value = "/etcController/getGeocodeByAddress", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody AddressVerificationData getGeocodeByAddress(@RequestBody EtcAddressVerficationDto etcAddress) throws STEException {
		
		AddressVerificationData avd = new AddressVerificationData();
		etcAddress = encodeClass(EtcAddressVerficationDto.class, etcAddress);
		if (StringUtils.isBlank(etcAddress.getCity())) {
			String zipCode = etcAddress.getZip();
			
			if (zipCode.length() > 5) {
				zipCode = zipCode.substring(0, 5);
			}
			String geocode = projectLocationService.getGeocodeByZip(zipCode);
			
			if (StringUtils.isNotBlank(geocode)) {
				avd.setGeoCoded(true);
				avd.setAddressGeocode(geocode);
				avd.setLocationCode(geocode);
				return avd;
			}
		}
		if (StringUtils.isNotBlank(etcAddress.getAddress1()) && (etcAddress.getAddress1().startsWith("PO") || etcAddress.getAddress1().startsWith("P.O."))) {
			avd.setOriginalAddress1(EMPTY_STRING);
		} else {
			avd.setOriginalAddress1(etcAddress.getAddress1());
		}
		avd.setOriginalAddress1(etcAddress.getAddress1());
		avd.setOriginalAddress2(EMPTY_STRING);
		avd.setOriginalCity(etcAddress.getCity());
		avd.setOriginalState(etcAddress.getState());
		avd.setOriginalZip(etcAddress.getZip());

		avd.setOriginalAddress(etcAddress.getAddress1()
				+ STR_COMMA_SPACE
				+ EMPTY_STRING
				+ STR_COMMA_SPACE
				+ etcAddress.getCity()
				+ STR_COMMA_SPACE
				+ etcAddress.getState()
				+ STR_COMMA_SPACE
				+ etcAddress.getZip());
		avd = projectLocationService.getSymmetryAddress(avd);
		avd.setAddressGeocode(avd.getLocationCode());
		return avd;
	}
	
	@RequestMapping(value = "/etcController/getInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody Map<String, String> getInvoice(@RequestBody EtcReportParameters etcReportParams) throws Exception {
		Map<String, String> parameters = new HashMap<String, String>();
		etcReportParams = encodeClass(EtcReportParameters.class, etcReportParams);
		parameters.put("pOffice", null);
		parameters.put("pClient_from", null);
		parameters.put("pClient_to", null);
		parameters.put("pProject_from", null);
		parameters.put("pProject_to", null);
		parameters.put("pInvoiceGroup_from", etcReportParams.getInvoiceGroupId());
		parameters.put("pInvoiceGroup_to", etcReportParams.getInvoiceGroupId());
		parameters.put("pInvoice_from", null);
		parameters.put("pInvoice_to", null);
		parameters.put("pBatch_from", null);
		parameters.put("pBatch_to", null);
		parameters.put("pInvoiceDate_from", null);		
		parameters.put("pInvoiceDate_to", null);
		parameters.put("pWorkDate_from", null);
		parameters.put("pWorkDate_to", null);
		parameters.put("pInvoiceState", STR_ZERO);
		parameters.put("pRadioButton", STR_ZERO);
		parameters.put("pOrderBy", "Invoice");
		parameters.put("pPrintParams", STR_FALSE);
		parameters.put("pRptFmt", "PDF");
		parameters.put("pUserId",STR_USER_ID);
		parameters.put("peor", etcReportParams.getEorId());
		parameters.put("reportId", REPORT_ID);
		parameters.put("userName", STR_USER_NAME); // hard coded user id. later we will create a system generated user to process it.
		parameters.put("isCrystal", STR_ZERO);		
		parameters.put("pdfOnly", STR_ZERO);
		parameters.put("reportSubmitType", "USER_SUBMITTED");
		parameters.put("userViewable", STR_ONE);
		
		return submitReportService.buildReport(parameters);
	}
	
	@RequestMapping(value = "/etcController/getEmpoyeeCheck", method = RequestMethod.POST, headers = "Accept=application/json")
	public byte[] getEmpoyeeCheck(@RequestBody EtcReportParameters etcReportParams, HttpServletResponse response) throws Exception {
		logger.info("SubmitReportController -> generateReports");
		Integer reportId = 0;
		etcReportParams = encodeClass(EtcReportParameters.class, etcReportParams);
		reportId = submitReportService.getCheckStubReportId(Long.parseLong(CommonUtil.nullCheck(etcReportParams.getCheckNumber())));
		Map<String, String> params = new HashMap<String, String>();
		params.put("pCheckNumber_from", etcReportParams.getCheckNumber());
		params.put("pCheckNumber_to", etcReportParams.getCheckNumber());
		params.put("pUserId", etcReportParams.getUserId());
		params.put("peor", etcReportParams.getEorId());
		//params.put("pCheckStub", etcReportParams.getIsCheckStub());
		params.put("pCheckStub", "1");
		params.put("reportId", reportId + EMPTY_STRING);
		params.put("exportDirectory", "/var/export_dir");
		params.put("isCrystal", "0");
		params.put("pdfOnly", "1");
		params.put("reportName", STR_USER_NAME);
		params.put("reportSubmitType", "UserSubmitted");
		params.put("userViewable", "1");
		params.put("exportDirectory", "1");				
	
		Map<String, String> map = submitReportService.fetchFileReferenceIdByCheckNum(etcReportParams.getCheckNumber());
        String fileRefID = map.get("file_reference_id");
        String ssn = map.get("Ssn");
        commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "fileRefId is: "+fileRefID);
       if(fileRefID == null) {
			commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "Generate new report frm capspay,fileRefId is: "+fileRefID);
			Map<String, String> resultParam = this.submitReportService.buildReport(params);
			// Get PDF file.
			if (resultParam != null) {
				File report = submitReportService.displaySubmitReport(null, Integer.parseInt(resultParam.get("reportAuditId")), 4, response);
				commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "report generated from capspay");
				if (report != null && report.canRead()) {
					return getBytesFromFile(report);
				}
			} 
		}else {
		   FileOutputStream fos = null;
		   CloseableHttpClient client= null;
		   ReadableByteChannel chh = null;
            try {
            	commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "Fetching report from S3 fileRefId is: "+fileRefID);

            	AuthResponse authResponse = commonController.fmsAuthentication("ETC");

            	ResponseData responseData = null;
            	Object[] res = null;
            	LinkedHashMap<String,Object> result=new LinkedHashMap<String,Object>();
				client = HttpClients.createDefault();
				HttpPost httpPost = new HttpPost(environment.getProperty("FMS_BASE_URL") + URLConstants.EMPLOYEE_CHECK_IMG_INFO);
			    URI uri = new URIBuilder(httpPost.getURI()).build();
			    httpPost.setURI(uri);
			    JSONObject json = new JSONObject();
			    json.put("CheckSequence", CommonUtil.nullCheck(etcReportParams.getCheckNumber()));
			    json.put("SSN",CommonUtil.nullCheck(ssn));
			    HttpEntity e = new StringEntity(json.toString());
			    httpPost.setEntity(e);
			    httpPost.setHeader("Authorization", "Bearer " + URLEncoder.encode(authResponse.getAccessToken()));
			    httpPost.setHeader("Content-type", "application/json");
			    CloseableHttpResponse httpResponse = client.execute(httpPost);
			    HttpEntity responseEntity  = httpResponse.getEntity();			   
				ObjectMapper objectMapper = new ObjectMapper(); 
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				responseData = objectMapper.readValue(responseEntity.getContent(), ResponseData.class);
				commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "ResponseData Success Status:"+responseData.getSuccess());
				res =objectMapper.convertValue(responseData.getResult(),Object[].class);
				if(res != null || !ObjectUtils.isEmpty(res)) {
					commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "retrieving data from res object");
					for(Object obj:res) {
					result.putAll((Map<String,Object>)obj);					
				}
				String fileLink = (String) result.get("filePath");		
				if(fileLink != null) {
				URL link = new URL(fileLink);			      
			    chh = Channels.newChannel(link.openStream());
			    File resFile = new File(environment.getProperty("FILESERVER_OUTPATH")+escapeHtml(etcReportParams.getCheckNumber())+".pdf");
				String resFilePath = resFile.getCanonicalPath();
				if(!resFile.getCanonicalPath().startsWith(resFilePath)) {
					throw new IOException("Invalid file path: " + resFile.getCanonicalPath());
				}
				fos = new FileOutputStream(resFile);
				fos.getChannel().transferFrom(chh, 0, Long.MAX_VALUE);
				if (resFile != null && resFile.canRead()) {
					commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "report exist in s3 bucket");
					return getBytesFromFile(resFile);
				}			   
				}else {
					commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "S3 filePath is null");
					throw new Exception("Unable to read the report from S3" ); 
				}
				}else {
					commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "Unsuccessful Response");
					if(responseData.getError()!=null) {
						commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", "Response Error msg:"+responseData.getError().getMessage().substring(0,responseData.getError().getMessage().length()>99?99:responseData.getError().getMessage().length()));
					}
				}
			} catch (Exception e) {
				commonDao.saveScheduleJobLog(etcReportParams.getCheckNumber(), "getEmpoyeeCheck", e.getMessage().substring(0,e.getMessage().length()>99?99:e.getMessage().length()));
				throw new Exception("Error occurred in API : " + e.getMessage());
			}finally {
				if(fos != null) {
					fos.close();
				}
				if(client != null) {
					client.close();
				}
				if(chh != null) {
					chh.close();
				}
			}
		} 
		
		return "Not able to generate report. Please contact ETC support".getBytes();
		
	}
	
	@RequestMapping(value = "/etcController/getEmployeeEarningReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody byte[] getEmployeeEarningReport(@RequestBody EtcReportParameters etcReportParams, HttpServletResponse response) throws Exception {
		Map<String, String> params = new HashMap<String, String>();
		etcReportParams = encodeClass(EtcReportParameters.class, etcReportParams);
		params.put("pOffice", null);
		
		if (StringUtils.isNotBlank(etcReportParams.getClientIds())) {
			params.put("pClient_Ids", etcReportParams.getClientIds());
		} else {
			params.put("pClient_Ids", null);
		}
		
		if (StringUtils.isNotBlank(etcReportParams.getProjectIds())) {
			params.put("pProject_Ids", etcReportParams.getProjectIds());
		} else {
			params.put("pProject_Ids", null);
		}
		
		if (StringUtils.isNotBlank(etcReportParams.getJobFrom())) {
			params.put("pJob_from", etcReportParams.getJobFrom());
			params.put("pJob_to", etcReportParams.getJobFrom());
		} else {
			params.put("pJob_from", null);
		}
		if (StringUtils.isNotBlank(etcReportParams.getJobTo())) {
			params.put("pJob_to", etcReportParams.getJobTo());
		} else {
			params.put("pJob_to", null);
		}

		
		if (StringUtils.isNotBlank(etcReportParams.getInvoiceGroupId())) {
			params.put("pInvoiceGroup_from", etcReportParams.getInvoiceGroupId());
			params.put("pInvoiceGroup_to", etcReportParams.getInvoiceGroupId());
		} else {
			params.put("pInvoiceGroup_from", null);
			params.put("pInvoiceGroup_to", null);
		}
		
		if (StringUtils.isNotBlank(etcReportParams.getInvoiceNumberFrom())) {
			params.put("pInvoice_from", etcReportParams.getInvoiceNumberFrom());
			params.put("pInvoice_to", etcReportParams.getInvoiceNumberFrom());
		} else {
			params.put("pInvoice_from", null);
		}
		if (StringUtils.isNotBlank(etcReportParams.getInvoiceNumberTo())) {
			params.put("pInvoice_to", etcReportParams.getInvoiceNumberFrom());
		} else {
			params.put("pInvoice_to", null);
		} 
		
		
		
		params.put("pBatch_from", null);
		params.put("pBatch_to", null);
		
		
		if (StringUtils.isNotBlank(etcReportParams.getSsnFrom())) {
			params.put("pSSN_from", etcReportParams.getSsnFrom());
			params.put("pSSN_to", etcReportParams.getSsnFrom());
		} else {
			params.put("pSSN_from", null);
		}
		if (StringUtils.isNotBlank(etcReportParams.getSsnTo())) {
			params.put("pSSN_to", etcReportParams.getSsnTo());
		} else {
			params.put("pSSN_to", null);
		} 
		
		
		if (StringUtils.isNotBlank(etcReportParams.getInvoiceDateFrom())) {
			params.put("pInvoiceDate_from", etcReportParams.getInvoiceDateFrom());
			params.put("pInvoiceDate_to", etcReportParams.getInvoiceDateFrom());
		} else {
			params.put("pInvoiceDate_from", null);
		}
		
		if (StringUtils.isNotBlank(etcReportParams.getInvoiceDateTo())) {
			params.put("pInvoiceDate_to", etcReportParams.getInvoiceDateTo());
		} else {
			params.put("pInvoiceDate_to", null);
		} 
		
		if (StringUtils.isNotBlank(etcReportParams.getWorkDateFrom())) {
			params.put("pWorkDate_from", etcReportParams.getWorkDateFrom());
			params.put("pWorkDate_to", etcReportParams.getWorkDateTo());
		} else {
			params.put("pWorkDate_from", null);
		}
		if (StringUtils.isNotBlank(etcReportParams.getWorkDateTo())) {
			params.put("pWorkDate_to", etcReportParams.getWorkDateTo());
		} else {
			params.put("pWorkDate_to", null);
		} 
		
		
		if (StringUtils.isNotBlank(etcReportParams.getCheckDateFrom())) {
			params.put("pCheckDate_from", etcReportParams.getCheckDateFrom());
			params.put("pCheckDate_to", etcReportParams.getCheckDateFrom());
		} else {
			params.put("pCheckDate_from", null);
		}
		if (StringUtils.isNotBlank(etcReportParams.getCheckDateTo())) {
			params.put("pWorkDate_to", etcReportParams.getCheckDateTo());
		} else {
			params.put("pWorkDate_to", null);
		} 
		
		
		if (StringUtils.isNotBlank(etcReportParams.getAggregateBy())) {
			params.put("pAggregateBy", etcReportParams.getAggregateBy());
		} else {
			params.put("pAggregateBy", "Invoice");  // Default - Invoice
		} 
		
		
		if (StringUtils.isNotBlank(etcReportParams.getOrderBy())) {
			params.put("pOrderBy", etcReportParams.getOrderBy());
		} else {
			params.put("pOrderBy", "Employee Name");  // Default - Employee Name
		} 
		
		
		params.put("peor", etcReportParams.getEorId());
		
		params.put("pUserId",STR_USER_ID);
		
		params.put("idReport", CHECK_REGISTER_REPORT_ID);
		params.put("userName", STR_USER_NAME); // hard coded user id. later we will create a system generated user to process it.
		params.put("isCrystal", STR_ZERO);		
		params.put("pdfOnly", STR_ZERO);
		params.put("reportSubmitType", "USER_SUBMITTED");
		params.put("userViewable", STR_ONE);
		
		Map<String, String> resultParam = this.submitReportService.buildReport(params);
		
		// Get PDF file.
		if (resultParam != null) {
			File report = submitReportService.displaySubmitReport(null, Integer.parseInt(resultParam.get("reportAuditId")), 4, response);
			
			if (report != null && report.canRead()) {
				return getBytesFromFile(report);
			}
		} 
		
		return "Not able to generate report. Please contact ETC support".getBytes();
	}
	
	@RequestMapping(value = "/etcController/generatedTimeCardReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody byte[] generatedTimeCardReport(@RequestBody  EtcTimecardDto etcTimecardDto, HttpServletResponse response) throws Exception {
		Map<String, String> parameters = new HashMap<String, String>();
		
		// {"reportName":"caps_tc_batch","batch_key":419354,"header_key":3594607,"only_flagged":0,"only_having_notes":0,"hide_gross":0}
		if ("COMMALLOC".equalsIgnoreCase(etcTimecardDto.getCardType())) {
			parameters.put("reportName", "caps_tc_batch_Alloc");
		} else {
			parameters.put("reportName", "caps_tc_batch");
		}
		parameters.put("batch_key", etcTimecardDto.getBatchId());
		parameters.put("header_key", etcTimecardDto.getTimecardHeaderId());
		parameters.put("only_flagged", "0");
		parameters.put("only_having_notes", "0");
		parameters.put("hide_gross", etcTimecardDto.getIsHideGross());
		
		try {
			byte[] tcReport = timecardService.generateTcReportForEtc(parameters);
			logger.debug("Timecard Report has been generated");
			return tcReport;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/etcController/generatePointZeroReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody byte[] generatePointZeroReport(@RequestBody  EtcTimecardDto etcTimecardDto, HttpServletResponse response) throws Exception {
		etcTimecardDto = encodeClass(EtcTimecardDto.class, etcTimecardDto);
		File report = submitReportService.pointZeroReport(Integer.parseInt(etcTimecardDto.getBatchId()), response);
		return getBytesFromFile(report);
	}

	@RequestMapping(value = "/etcController/computeTimeCard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CrewTimecardHeaderDto computeTimeCard(@RequestBody CrewTimecardHeaderDto crewTimecardHeaderDto) throws Exception {
		Integer updateUser;
		//logger.info("CrewTimecardController -> saveOrUpdateCrewTimecard");
		try {
			updateUser = crewTimecardHeaderDto.getUpdateUser() == 0 ?
					CommonUtil.nullCheck(Integer.parseInt(crewTimecardHeaderDto.getUserId())) == 0 ? null :
							Integer.parseInt(crewTimecardHeaderDto.getUserId()) : crewTimecardHeaderDto.getUpdateUser();
			crewTimecardHeaderDto.setUpdateUser(updateUser);
		} catch (Exception e) {
			updateUser = null;
		}

		PayrollInput payrollInput = new PayrollInput();
		//logger.info("Printing crewTimecardHeaderDto obeject values");
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		//logger.info(objectMapper.writeValueAsString(crewTimecardHeaderDto));
		
		payrollInput.setPayrollInput(objectMapper.writeValueAsString(crewTimecardHeaderDto));	
		 payrollInput.setPayrollInputSource(crewTimecardHeaderDto.getUpdateUser()+"");
		 payrollInput.setPayrollInputType("EtcComputeTC");
		 payrollInput.setPayrollInputSource((4==CommonUtil.nullCheck(updateUser) ? "ETC" : null));
		 payrollInput.setIsProcessed(1);
		 payrollInput.setIsErrored(0);
		 payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
	
		crewTimecardHeaderDto = encodeClass(CrewTimecardHeaderDto.class, crewTimecardHeaderDto);
		List<CrewTimecardDayDto> timecardDayList = crewTimecardHeaderDto.getTimecardDayList();
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		boolean isFirstCompute = false;
		//htg log in FMS starts here
		Map<String,TcHtgLog> htgLog=new LinkedHashMap<String, TcHtgLog>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtg=new TcHtgLog();
		try {
		String ssn=CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn());
		if(!"".equals(ssn)) {
		logHtg.setLast4Ssn(CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn().substring(crewTimecardHeaderDto.getSsn().length()-4,crewTimecardHeaderDto.getSsn().length())));
			}
		logHtg.setBatchId(crewTimecardHeaderDto.getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(crewTimecardHeaderDto.getFirstName()));
		logHtg.setHeaderId(crewTimecardHeaderDto.getTimecardHeaderId());
		logHtg.setLastName(CommonUtil.nullCheck(crewTimecardHeaderDto.getLastName()));
		logHtg.setMessage("HTG-ETC starts");
		logHtg.setCreatedBy(Long.valueOf(crewTimecardHeaderDto.getUpdateUser()));
		logHtg.setStep("ETC-"+methodName+"-Start");
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
			crewTimecardHeaderDto.setSource(SourceUtil.getSourceByValue(3));
		
			if (crewTimecardHeaderDto.getTimecardHeaderId() == null || crewTimecardHeaderDto.getTimecardHeaderId() < 1) {
				isFirstCompute = true;
			}
			
			for (CrewTimecardDayDto crewTimecardDayDto : timecardDayList) {
				if (crewTimecardDayDto.getLocationCode() != null && crewTimecardDayDto.getLocationCode().equals(HOMESTATE)) {
					crewTimecardHeaderDto.setIsHomeState(1);
					break;
				}
			}
			if (crewTimecardHeaderDto.getWorkLocation() != null && crewTimecardHeaderDto.getWorkLocation().equals(HOMESTATE)) {
				crewTimecardHeaderDto.setLocationCode(HOMESTATE);
			}
			crewTimecardHeaderDto = crewTimecardService.saveOrUpdateCrewTimecard(crewTimecardHeaderDto,htgLog);
			if(crewTimecardHeaderDto.getMessageList().isEmpty()) {
				Map<String, Object> input = new HashMap<String, Object>();
				input.put("timecardHeaderId", crewTimecardHeaderDto.getTimecardHeaderId());
				input.put("action", "Update");
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});
			}
			//Calculating Fringes
			if (crewTimecardHeaderDto.getTimecardHeaderId() != null) {
				Integer result = -1;
				if ("ACCR-PAYOUT".equalsIgnoreCase(crewTimecardHeaderDto.getBatchType())) {
					result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, false,htgLog);
					if (result < 0) {
						crewTimecardHeaderDto.setFringeStatus("fringeError");
					}
				} else {
					result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, true,htgLog);
					if (result < 0) {
						crewTimecardHeaderDto.setFringeStatus("fringeError");
					}
				}
				
				if (result >= 0) {
					timecardIoService.updatePayCodes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getBatchId());
				}
				
				int isSuccess = crewTimecardHeaderDto.getIsSucces();
				
				List<MessageDto> messages = crewTimecardHeaderDto.getMessageList();
				if (crewTimecardHeaderDto.getIsSucces() == 1) {
					List<ExpenseDto> expenseList = crewTimecardHeaderDto.getExpenseList();
					crewTimecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getTimecardType(), isFirstCompute);
					crewTimecardHeaderDto.setIsSucces(isSuccess);
					crewTimecardHeaderDto.setExpenseList(expenseList);
					if (messages != null && !messages.isEmpty()) {
						if (crewTimecardHeaderDto.getMessageList() != null) {
							crewTimecardHeaderDto.getMessageList().addAll(messages);	
						} else {
							crewTimecardHeaderDto.setMessageList(messages);
						}
					}
					crewTimecardHeaderDto.setTotalList(crewTimecardService.getTotalWindowData(crewTimecardHeaderDto.getTimecardHeaderId()));
				}
				
				if (crewTimecardHeaderDto != null && crewTimecardHeaderDto.getBatchStatus().equalsIgnoreCase(STATUS_OPEN)) {
					// Re-Calculate Deductions  
					BeanUtils.copyProperties(hourTimecardDto, crewTimecardHeaderDto);
					hourTimecardDto.setTotalGross(crewTimecardHeaderDto.getTotalEmployeeGross());
					htgDeductionService.calculateHtgDeductions(hourTimecardDto,htgLog);
				}
			}
			payrollInput.setPayrollInputSent(objectMapper.writeValueAsString(crewTimecardHeaderDto));
			payrollInput.setIsProcessed(1);
			payrollInput.setIsErrored(0);
			 payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
				Long headerId=null;
				headerId=crewTimecardHeaderDto.getTimecardHeaderId();
				for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
					TcHtgLog log=entry.getValue();
					log.setHeaderId(headerId);
					this.crewTimecardDao.saveHtgLog(log);
				}

			return crewTimecardHeaderDto;
		} catch (Exception e) {
			payrollInput.setException(e.getMessage()==null ? "Exception in class :"+e.getStackTrace()[0].getClassName() + " in line -> "+e.getStackTrace()[0].getLineNumber() : e.getMessage());
			payrollInput.setIsErrored(1);
			payrollInput.setIsProcessed(0);
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getMessage());
			TcHtgLog logHtgE=new TcHtgLog();
			String ssnE=CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn());
			if(!"".equals(ssnE)) {
			logHtg.setLast4Ssn(CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn().substring(crewTimecardHeaderDto.getSsn().length()-4,crewTimecardHeaderDto.getSsn().length())));
			}
			logHtgE.setBatchId(crewTimecardHeaderDto.getBatchId());
			logHtgE.setFirstName(CommonUtil.nullCheck(crewTimecardHeaderDto.getFirstName()));
			logHtgE.setHeaderId(crewTimecardHeaderDto.getTimecardHeaderId());
			logHtgE.setLastName(CommonUtil.nullCheck(crewTimecardHeaderDto.getLastName()));
			logHtgE.setMessage("HTG-ETC Ends with Exception - "+ ExceptionUtils.getStackTrace(e));
			logHtgE.setCreatedBy(Long.valueOf(crewTimecardHeaderDto.getUpdateUser()));
			logHtg.setStep("ETC-"+methodName+"-End");
			logHtgE.setCreatedOn(new Date());
			htgLog.put(logHtgE.getStep(),logHtgE);
			Long headerId=null;
			if(CommonUtil.nullCheck(crewTimecardHeaderDto.getTimecardHeaderId())==0) {
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				headerId=log.getHeaderId();
				if(CommonUtil.nullCheck(headerId)!=0)
					break;
				else
					continue;
			}
			}
			else {
				headerId=crewTimecardHeaderDto.getTimecardHeaderId();	
			}		
				for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
					TcHtgLog log=entry.getValue();
					log.setHeaderId(headerId);
					this.crewTimecardDao.saveHtgLog(log);
				}
			throw e;
		}
	}
	
	// generates byte array for the file.
	private byte[] getBytesFromFile(File reportFile) throws Exception {
		try {
			byte[] b = FileUtils.readFileToByteArray(reportFile);
			return b;
		} catch (FileNotFoundException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		} catch (IOException e1) {
			ExceptionUtils.getStackTrace(e1);
			throw e1;
		}
		
	}
	
	@RequestMapping(value = "/etcController/saveAlternateEmployeeID", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	String saveAlternateEmployeeID(@RequestBody EorEmployeeAlternateClientDto eorEmployeeAlternateClientDto) throws Exception {
		logger.info("EtcController -> saveAlternateEmployeeID");
		ObjectMapper mapper = new ObjectMapper();
		PayrollInput payrollInput = new PayrollInput();
		payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeAlternateClientDto));
		payrollInput.setPayrollInputSource(eorEmployeeAlternateClientDto.getUpdateUser()+"");
		payrollInput.setPayrollInputType("AlternateEmployeeID");
		try {
			String errorMessage = null;
			eorEmployeeAlternateClientDto = encodeClass(EorEmployeeAlternateClientDto.class, eorEmployeeAlternateClientDto);
			if (StringUtils.isEmpty(eorEmployeeAlternateClientDto.getSsn())
					&& (eorEmployeeAlternateClientDto.getClientEmployeeAlternateID() == null || eorEmployeeAlternateClientDto.getClientEmployeeAlternateID() == 0)
					&& (eorEmployeeAlternateClientDto.getClientId() == null || eorEmployeeAlternateClientDto.getClientId() == 0)
					&& (eorEmployeeAlternateClientDto.getUpdateUser() == null || eorEmployeeAlternateClientDto.getUpdateUser() == 0)
					&& (eorEmployeeAlternateClientDto.getCreatedBy() == null || eorEmployeeAlternateClientDto.getCreatedBy() == 0)) {
				throw new Exception("You have passed invalid parameters");
			} else {
				errorMessage = this.eorEmployeeService.saveEorEmployeeAlternateClientData(eorEmployeeAlternateClientDto);
				payrollInput.setIsErrored(0);
				payrollInput.setIsProcessed(1);
				payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeAlternateClientDto));
				payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeAlternateClientDto.getUpdateUser());
			}
			return escapeHtml(errorMessage);
		} catch (Exception e) {
			payrollInput.setIsErrored(1);
			payrollInput.setIsProcessed(0);
			payrollInput.setException(ExceptionUtils.getStackTrace(e));
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeAlternateClientDto.getUpdateUser());
			throw e;
		}
	}
	
}
