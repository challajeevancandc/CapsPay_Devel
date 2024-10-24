package com.capspay.controller.batch;

import static com.capspay.utils.HtgConstants.HOMESTATE;

import java.io.*;
import java.math.BigDecimal;
import java.net.URL;
import java.nio.channels.Channels;
import java.nio.channels.ReadableByteChannel;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.concurrent.CompletableFuture;
import java.util.stream.Collectors;
import java.util.zip.ZipOutputStream;
import java.util.Arrays;

import javax.servlet.http.HttpServletResponse;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.projects.BatchGrossDefaultDetailDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.timecard.*;
import com.capspay.model.eor.EorEmployeeDeduction;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.service.timecard.impl.HourTimecardServiceImpl;
import com.capspay.utils.*;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.io.FileUtils;
import org.apache.commons.lang3.RandomStringUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.joda.time.DateTime;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.multipart.MultipartFile;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.batch.ComputeBatchDto;
import com.capspay.dto.batch.LookupEmployeeData;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.OneDaySagTimecardService;
import com.capspay.service.timecard.TimecardIoService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

@RestController
public class TimecardController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(TimecardController.class);

	@Autowired
	TimecardService timecardService;

	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	EorEmployeeService eorEmployeeService;
	
	@Autowired
	CrewTimecardService crewTimecardService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	HourTimecardService  hourTimecardService;
	
	@Autowired
	FringeService fringeService;
	
	@Autowired
	private TimecardIoService timecardIoService;
	
	@Autowired
	OneDaySagTimecardService oneDaySagTimecardService;
	
	@Autowired
	HtgService htgService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	BatchService batchService;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	CrewTimecardDao crewTimecardDao;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	ClientCoordinatorDao coordinatorDao;

	@Autowired
	TimecardDao timecardDao;
	
	@RequestMapping(value = "/timecardController/getTimecardsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<TimecardDto>> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize, String filter) throws Exception {
		logger.info("TimecardController -> getTimecardsList");
		Integer totalRecords = 0;
		try {
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			lastName = escapeHtml(lastName);
			lastName = unescapeHtml(lastName);
			sortColumn = escapeHtml(sortColumn);
			sortColumn = unescapeHtml(sortColumn);
			sortOrder = escapeHtml(sortOrder);
			sortOrder = unescapeHtml(sortOrder); 
			List<TimecardDto> timecardsList = new ArrayList<TimecardDto>();
			TimecardDto timecardDto = new TimecardDto();
			timecardsList = timecardService.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filter);
			timecardDto = timecardsList.get(timecardsList.size() - 1);
			timecardsList.remove(timecardsList.size() - 1);
			totalRecords = timecardDto.getOffsetRecordCount();
			ResponseList<List<TimecardDto>> responseTimecardList = new ResponseList<List<TimecardDto>>(timecardsList, totalRecords, true);
			return responseTimecardList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return new ResponseList<List<TimecardDto>>(null, 0, false);
		}
	}
	
	@RequestMapping(value = "/timecardController/getUnmatchedTimecardsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<TimecardDto>> getUnmatchedTimecardsList(Long batchId, String lastName, Integer eorEmployeeId, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize) throws Exception {
		logger.info("TimecardController -> getUnmatchedTimecardsList");
		Integer totalRecords = 0;
		String filter = null;
		try {
			lastName = escapeHtml(lastName);
			sortColumn = escapeHtml(sortColumn);
			sortOrder = escapeHtml(sortOrder);
			List<TimecardDto> timecardsList = new ArrayList<TimecardDto>();			
			TimecardDto timecardDto = new TimecardDto();
			timecardsList = timecardService.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filter);
			timecardDto = timecardsList.get(timecardsList.size() - 1);
			for (TimecardDto timecard : timecardsList) {				
				if (timecard.getEorEmployeeId() == 0 || (eorEmployeeId != null && eorEmployeeId.equals(timecard.getEorEmployeeId()))) continue;				
				timecardsList.remove(timecard);				
			}
			timecardsList.remove(timecardsList.size() - 1);
			totalRecords = timecardDto.getOffsetRecordCount();
			ResponseList<List<TimecardDto>> responseTimecardList = new ResponseList<List<TimecardDto>>(timecardsList, totalRecords, true);
			return responseTimecardList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return new ResponseList<List<TimecardDto>>(null, 0, false);
		}
	}
	
	@RequestMapping(value = "/timecardController/getPossibleEorEmployeeMatchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<EorEmployeeDto> getPossibleEorEmployeeMatchList(String firstName, String lastName, String sscn, int eorId) throws Exception {
		logger.info("TimecardController -> getPossibleEorEmployeeMatchList");
		try {
			firstName = escapeHtml(firstName);
			lastName = escapeHtml(lastName);
			sscn = escapeHtml(sscn);
			firstName = unescapeHtml(firstName);
			lastName = unescapeHtml(lastName);
			return eorEmployeeService.getPossibleEorEmployeeMatchList(firstName, lastName, sscn, eorId);
		} catch (Exception e){
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/matchEorEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	String matchEorEmployee(int eorId, Long batchId, Long timecardHeaderId, Integer projectEmployeeId, Integer clientEmployeeId, Integer newEorEmployeeId, Integer updateUser) throws Exception {
		logger.info("TimecardController -> matchEorEmployee");
		try {
			String response = timecardService.matchEorEmployeeToTimecard(eorId, batchId, timecardHeaderId, projectEmployeeId, clientEmployeeId, newEorEmployeeId, updateUser);
			if (response.equals("Success")) {
				Map<String, Object> input = new HashMap<String, Object>();
				input.put("employee_id", newEorEmployeeId);
				input.put("userId", updateUser);
				input.put("action", "Update");
				input.put("batchId_emp", batchId);
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});
			}
			return response;
		} catch (Exception e){
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw new Exception("Error in match eor employee");
		}
	}
	
	@RequestMapping(value = "/timecardController/getTimecardHeaderDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception {
		logger.info("TimecardController -> getTimecardHeaderDetails");
		try {
			return timecardService.getTimecardHeaderDetails(batchId, isClientUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/deleteTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden) throws Exception {
		logger.info("TimecardController -> deleteTimecards");
		try {
			timecardHeaderIds = escapeHtml(timecardHeaderIds);

			return timecardService.deleteTimecards(updateUser, timecardHeaderIds, isOverriden);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/saveOrUpdateProjectEmployeeDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser) throws Exception {
		logger.info("TimecardController -> saveOrUpdateProjectEmployeeDetails");
		try {
			timecardService.saveOrUpdateProjectEmployeeDetails(batchId, projectEmployeeId, occupationId, timecardHeaderId, checkMemo, updateUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/updateBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action, String text) throws Exception {
		logger.info("TimecardController -> updateBatch");
		TimecardDto timecardDto= null;
		try {
			batchStatus = escapeHtml(batchStatus);
			action = escapeHtml(action);
			text = escapeHtml(text);
			List<Long> batchIdList =  new ArrayList<Long>();
			batchIdList.add(batchId);
			timecardDto = new TimecardDto();
			timecardDto = timecardService.updateBatch(batchIdList.get(0), updateUser, batchStatus, isFlagged, isErrored, isContainTimecards, isZeroGross, action, text);
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("batchId", batchId);
			input.put("action", "Update");
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
			return timecardDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/getOccupationCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OccupationcodeComboDto> getOccupationCodeList(@RequestParam Integer projectEmployeeId) throws Exception {
		logger.info("TimecardController -> getOccupationCodeList");
		try {
			return this.timecardService.getOccupationCodeList(projectEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/generateTcReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Map<String, String> generateTcReport(String params) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"generateTcReport", "TimecardController -> generateTcReport STARTS",null);
		logger.info("TimecardController -> generateTcReport");

		try {
			params = escapeHtml(params);
			params = unescapeHtml(params);
			commonDao.saveAPILog(methodName,"generateTcReport", "Parameters : "+params,null);
			Map<String, String> parameter = new ObjectMapper().readValue(params, new TypeReference<Map<String, String>>(){});
			Map<String, String> results = timecardService.generateTcReport(parameter);
			if(results.containsKey("ERROR") && results.get("ERROR") != null) {
				throw new Exception();
			}
			if (results.get("ERROR") != null && results.get("ERROR").length() < 1) {
				results.put("fileName", (String) parameter.get("reportName"));
			}
			commonDao.saveAPILog(methodName,"generateTcReport", "TimecardController -> generateTcReport ENDS",null);
			return results;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"generateTcReport", "Generating report failed due to : "+e.getMessage(),null);
			throw e;
		}
	}
	@RequestMapping(value = "/timecardController/batchEntryAuditReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> batchEntryAuditReport(String batchId, String updateUser, Integer eorId, Integer projectId) throws Exception {
		logger.info("timecardController -> batchEntryAuditReport");
		batchId = escapeHtml(batchId);
		updateUser = escapeHtml(updateUser);
		if(batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		if(updateUser != null) {
			updateUser = sanitizePathTraversal(updateUser);
		}
		if(eorId != null) {
			String streorid = sanitizePathTraversal(eorId.toString());
			eorId =  Integer.parseInt(streorid);
		}
		if(projectId != null) {
			String strprojectid = sanitizePathTraversal(projectId.toString());
			projectId =  Integer.parseInt(strprojectid);
		}
		String reportName = submitReportService.getBatchEntryAuditReportName(projectId);
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("pBatch_from", batchId);
		parameters.put("pBatch_to", batchId);
		parameters.put("pUserId", Long.valueOf(updateUser).longValue());
		parameters.put("pAggregateBy", "Timecard");
		parameters.put("pRadioButton", "Contract Type");
		parameters.put("peor", Long.valueOf(eorId.toString()).longValue());
		parameters.put("pReportId", 1);
		parameters.put("reportName", reportName);
		logger.info(" Parameters : " + parameters);
		Map<String, String> results = timecardService.generateBatchEntryAuditReport(parameters);
		logger.info(" Results : " + results);
		if (results.get("ERROR") != null && results.get("ERROR").length() < 1) {
			results.put("fileName", (String) parameters.get("reportName"));
		}
		return results;
	}
	
	
	@RequestMapping(value = "/timecardController/generateAllocationTcReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Map<String, String> generateAllocationTcReport(String params) throws Exception {
		logger.info("TimecardController -> generateAllocationTcReport");
		try {
			params = escapeHtml(params);
			params = unescapeHtml(params);
			Map<String, String> parameter = new ObjectMapper().readValue(params, new TypeReference<Map<String, String>>(){});
			Map<String, String> results = timecardService.generateTcReport(parameter);
			
			if(results.containsKey("ERROR") && results.get("ERROR") != null) {
				throw new Exception();
			}
			
			if (results.get("ERROR") != null && results.get("ERROR").length() < 1) {
				results.put("fileName", parameter.get("reportName"));
			}
			return results;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(produces = "application/pdf", value = "/timecardController/displayReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource displayReport(String reportName, Integer userId, HttpServletResponse response) throws Exception {
		logger.info("TimecardController -> displayReport");
		reportName = escapeHtml(reportName);
		reportName = unescapeHtml(reportName);
		File report = submitReportService.displayReport(reportName, userId, response);
		return new FileSystemResource(report);
	}
	
	@RequestMapping(produces = "application/pdf", value = "/timecardController/auditReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource auditReport(int batchId, int isOnlyFlagged, int userId, HttpServletResponse response) throws Exception {
		logger.info("TimecardController -> auditReport");
		Map<String, String> result = timecardService.auditReport(batchId, isOnlyFlagged);
		if(!result.containsKey("ERROR") && result.containsKey("reportName")) {
			File report = submitReportService.displayReport(result.get("reportName"), userId, response);
			return new FileSystemResource(report);
		} else {
			throw new Exception("Error generating Audit Report : " + result.get("ERROR"));
		}
	}
	
	@RequestMapping(produces = "application/xls", value = "/timecardController/pointZeroReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource pointZeroReport(int batchId, HttpServletResponse response) throws Exception {
		logger.info("TimecardController -> pointZeroReport");
		File report = submitReportService.pointZeroReport(batchId, response);
		FileSystemResource fileSystemResource = new FileSystemResource(report);
		response.setHeader("Content-Disposition", "attachment;filename=\"" + report.getName() + "\";");
		return fileSystemResource;
	}
	
	@RequestMapping(value = "/timecardController/getTargetBatchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchComboDto> getTargetBatchList(Integer isClientUser,Integer projectId, String batchType, Long batchId) throws Exception {
		logger.info("TimecardController -> getTargetBatchList");
		try {
			batchType = escapeHtml(batchType);
			return timecardService.getTargetBatchList(isClientUser,projectId, batchType, batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/moveTimecardsToOtherBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String moveTimecardsToOtherBatch(String timecardHeaderIds, Long sourceBatchId, Long targetBatchId, Integer updateUser) throws Exception {
		logger.info("TimecardController -> moveTimecardsToOtherBatch");
		String responce = "";
		try {
			timecardHeaderIds = escapeHtml(timecardHeaderIds);
			responce = timecardService.moveTimecardsToOtherBatch(timecardHeaderIds, sourceBatchId, targetBatchId, updateUser);

			if ("".equals(responce)) {
				List<Long> timCardIdList = Arrays.stream(timecardHeaderIds.split(","))
						.map(s -> Long.parseLong(s.replaceAll("'", "").trim()))
						.collect(Collectors.toList());
				for (Long timeCard : timCardIdList) {
					Map<String, Object> input = new HashMap<String, Object>();
					input.put("timecardHeaderId", timeCard);
					input.put("action", "Update");
					CompletableFuture.runAsync(() -> {
						try {
							payrollModificationsNotifierDao.payrollModificationsNotifier(input);
						} catch (Exception e) {
							logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
						}
					});
				}
			}
			return responce;
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/changeLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void changeLocation(String timecardHeaderIds, Integer targetLocationId , Integer targetProjectLocationId, String targetWorkState, Integer updateUser) throws Exception {
		logger.info("TimecardController -> changeLocation");
		try {
			timecardHeaderIds = escapeHtml(timecardHeaderIds);
			timecardService.changeLocation(timecardHeaderIds, targetLocationId, targetProjectLocationId, targetWorkState, updateUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/getLookupEmployeeSearchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<LookupEmployeeData> getLookupEmployeeSearchList(String sscn, String lastName, String firstName, final Integer projectId, final int isVenue) throws Exception {
		logger.info("TimecardController -> getTargetBatchList");
		firstName = escapeHtml(firstName);
		lastName = escapeHtml(lastName);
		sscn = escapeHtml(sscn);
		return timecardService.getLookupEmployeeSearchList(sscn, lastName, firstName, projectId, isVenue);
	}
	
	@RequestMapping(value = "/timecardController/saveOrUpdateLookupEmployeeDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public void saveOrUpdateLookupEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser, Integer contractId, Integer unionLocalId, Integer eorEmployeeId, Integer timecardTypeId, Integer isSickTimeAccrual) throws Exception {
		logger.info("TimecardController -> saveOrUpdateLookupEmployeeDetails");
		try {
			timecardService.saveOrUpdateLookupEmployeeDetails(batchId, projectEmployeeId, occupationId, timecardHeaderId, checkMemo, updateUser, contractId, unionLocalId, eorEmployeeId, timecardTypeId, isSickTimeAccrual);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/computeBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public ComputeBatchDto computeBatch(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize, Integer userId, Boolean onlyFlaggedTc, String batchStatus) throws Exception {
		logger.info("TimecardController -> computeBatch");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String updatedUser = userId+"";
		
		ComputeBatchDto computeBatchDto = new ComputeBatchDto();
		CrewTimecardHeaderDto resultCrewTimecardDto;
		List<TimeCardMessageDto> messageList = new ArrayList<TimeCardMessageDto>();
		List<MessageDto> htgMessageList = new ArrayList<MessageDto>();
		boolean isErrored = false;
		//htg log in compute Batch starts here
		Map<String,TcHtgLog> htgLog=new LinkedHashMap<String, TcHtgLog>();
		TcHtgLog logHtg=new TcHtgLog();
		try {
			logHtg.setBatchId(batchId);
			logHtg.setFirstName("");
			logHtg.setHeaderId(null);
			logHtg.setLast4Ssn(null);
			logHtg.setLastName(lastName);
			logHtg.setMessage("HTG-ComputeBatch starts");
			logHtg.setCreatedBy(userId != null ? userId.longValue() : null);
			logHtg.setStep(methodName + "-starts");
			logHtg.setCreatedOn(new Date());
			htgLog.put(logHtg.getStep(), logHtg);


			lastName = escapeHtml(lastName);
			sortColumn = escapeHtml(sortColumn);
			sortOrder = escapeHtml(sortOrder);
			List<CrewTimecardHeaderDto> crewTimecardDtoList = timecardService.getCrewTimecardDtoList(batchId, userId, onlyFlaggedTc, batchStatus);
			if (crewTimecardDtoList.size() > 0) {

				//String batchStatus = crewTimecardDtoList.get(0).getBatchStatus();
				// Update batch status to block multiple batch compute.
				timecardService.updateBatchStatus(batchId, userId, "Running");
				Long timecardHeaderId = null;
				for (CrewTimecardHeaderDto crewTimecardDto : crewTimecardDtoList) {
					if ("CREW".equalsIgnoreCase(crewTimecardDto.getTimecardType()))
						continue;

					TimecardPaidGrossHeaderDto timecardHeader = new TimecardPaidGrossHeaderDto();
					try {
						TcHtgLog logHtgStart = new TcHtgLog();
						logHtgStart.setBatchId(crewTimecardDto.getBatchId());
						logHtgStart.setFirstName(CommonUtil.nullCheck(crewTimecardDto.getFirstName()));
						logHtgStart.setHeaderId(crewTimecardDto.getTimecardHeaderId());
						logHtgStart.setLast4Ssn(CommonUtil.nullCheck(crewTimecardDto.getSsn().substring(crewTimecardDto.getSsn().length() - 4, crewTimecardDto.getSsn().length())));
						logHtgStart.setLastName(CommonUtil.nullCheck(crewTimecardDto.getLastName()));
						logHtgStart.setMessage("ComputeBatch Starts");
						logHtgStart.setCreatedBy(Long.valueOf(crewTimecardDto.getUpdateUser()));
						logHtgStart.setStep(methodName + "-" + crewTimecardDto.getTimecardHeaderId() + "-starts");
						logHtgStart.setCreatedOn(new Date());
						htgLog.put(logHtgStart.getStep(), logHtgStart);
						timecardHeaderId = crewTimecardDto.getTimecardHeaderId();

						timecardHeader.setTimecardHeaderId(timecardHeaderId);
						timecardHeader.setUpdateUser(crewTimecardDto.getUpdateUser());


						if (crewTimecardDto.getIsNegativeAdjustment() != 1) {
							if (crewTimecardDto.getIsHomeState() == 1) {
								crewTimecardDto.setLocationCode(HOMESTATE);
							}
							if (crewTimecardDto.getTimecardType() != null && crewTimecardDto.getTimecardType().equals("HRC")) {
								Integer isHomePlanContract = timecardService.isHomePlanContract(crewTimecardDto.getContractId());
								if (isHomePlanContract != null && isHomePlanContract == 0) {
									Integer isHomePlanPaid = timecardService.getHomePlanContract(crewTimecardDto.getUnionLocalId(),
											crewTimecardDto.getEorEmployeeId());
									if (isHomePlanPaid != null && isHomePlanPaid == 1) {
										timecardIoService.insertTimecardMessage(crewTimecardDto.getBatchId(), crewTimecardDto.getSsn(), crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser());
									}
								}

							}
							// should not compute negative timecards
							// No need to compute hour cards
							crewTimecardDto.setIsCalcError(0);
							if (!crewTimecardDto.getTimecardType().equals("HRC")) {
								resultCrewTimecardDto = new CrewTimecardHeaderDto();
								if (onlyFlaggedTc) {
									if (crewTimecardDto.getIsFlagged() == 1) {
										timecardService.processCrewTimecard(userId, crewTimecardDto);
										if (crewTimecardDto.getTimecardType().equals("1DSAG") || crewTimecardDto.getTimecardTypeId() == 1) {
											timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("RUNNING"));
											resultCrewTimecardDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTc(crewTimecardDto, htgLog);
											resultCrewTimecardDto = oneDaySagTimecardService.coiWarningMessage(resultCrewTimecardDto);
										} else {
											timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("RUNNING"));
											resultCrewTimecardDto = crewTimecardService.saveOrUpdateCrewTimecard(crewTimecardDto, htgLog);
											if (resultCrewTimecardDto.getMessageList().isEmpty()) {
												Map<String, Object> input = new HashMap<String, Object>();
												input.put("timecardHeaderId", resultCrewTimecardDto.getTimecardHeaderId());
												input.put("action", "Update");
												CompletableFuture.runAsync(() -> {
													try {
														payrollModificationsNotifierDao.payrollModificationsNotifier(input);
													} catch (Exception e) {
														logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
													}
												});
											}
										}
									}
								} else {
									timecardService.processCrewTimecard(userId, crewTimecardDto);
									if (crewTimecardDto.getTimecardType().equals("1DSAG") || crewTimecardDto.getTimecardTypeId() == 1) {
										timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("RUNNING"));
										resultCrewTimecardDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTc(crewTimecardDto, htgLog);
										resultCrewTimecardDto = oneDaySagTimecardService.coiWarningMessage(resultCrewTimecardDto);
										timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
									} else {
										timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("RUNNING"));
										resultCrewTimecardDto = crewTimecardService.saveOrUpdateCrewTimecard(crewTimecardDto, htgLog);
										if (resultCrewTimecardDto.getMessageList().isEmpty()) {
											Map<String, Object> input = new HashMap<String, Object>();
											input.put("timecardHeaderId", resultCrewTimecardDto.getTimecardHeaderId());
											input.put("action", "Update");
											CompletableFuture.runAsync(() -> {
												try {
													payrollModificationsNotifierDao.payrollModificationsNotifier(input);
												} catch (Exception e) {
													logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
												}
											});
										}
									}
									//Calculating Non-Discretionary Gross for MP
									crewTimecardService.calculateNonDiscretionaryGross(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser());
									//Calculating Non-Discretionary Gross for OT
									crewTimecardService.calculateNonDiscretionaryGrossforOverTime(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser());
								}

								if (resultCrewTimecardDto.getMessageList() != null && !resultCrewTimecardDto.getMessageList().isEmpty()) {
									// read HTG messages
									htgMessageList = resultCrewTimecardDto.getMessageList();
									TimeCardMessageDto htgDto;
									for (MessageDto htgMessage : htgMessageList) {
										if (htgMessage.getMessage().contains("Client COI is expired")) {
											continue;
										}
										htgDto = new TimeCardMessageDto();
										htgDto.setBatchId(batchId);
										htgDto.setTimecardHeaderId(timecardHeaderId);
										htgDto.setSSN(crewTimecardDto.getSsn());
										htgDto.setCreatedOn(new Date());
										htgDto.setProcessType("HTG");
										if (htgMessage.getIsError() == 1 || crewTimecardDto.getIsSucces() == 0) {
											htgDto.setSeverity("E");
											isErrored = true;
										} else {
											htgDto.setSeverity("W");
										}
										if (htgMessage.getMessage().contains("is expired. Please select another job title")) {
											continue;
										} else {
											htgDto.setComputeMessage(crewTimecardDto.getFirstName() + " " + crewTimecardDto.getLastName() + " FOR " + crewTimecardDto.getStartOfWeek() + " - " + htgMessage.getMessage());
										}
										htgDto.setDeleted(0);
										htgDto.setUpdateUser(crewTimecardDto.getUpdateUser());
										if (!(htgMessage.getMessage().equalsIgnoreCase(ApplicationConstants.HOME_PLAN_CONTRACT))) {
											messageList.add(htgDto);
										}
									}
								}
							} else {
								Map<String, Object> params = new HashMap<String, Object>();
								params = new HashMap<String, Object>();
								params.put("timecardHeaderId", crewTimecardDto.getTimecardHeaderId());
								hourTimecardService.deleteTimecardMessages(params);

								timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("RUNNING"));

								commonDao.saveAPILog(methodName, "Compute Batch", "Computing Hour Timecard Only for COI Warning Message, TCHeaderId : -" + crewTimecardDto.getTimecardHeaderId(), updatedUser);
								Map<String, String> result = new HashMap<String, String>();
								result = crewTimecardDao.getClientCOIErrorMessage(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
								if (result != null) {
									String coiWarningMsg = CommonUtil.nullCheck(result.get("coiWarningMsg").toString());
									Integer coiEmailSentOn = Integer.valueOf(CommonUtil.nullCheck(String.valueOf(result.get("coiExpireEmailSent"))));
									String amCustomerNumb = CommonUtil.nullCheck(result.get("amCustomerNum").toString());
									if (!"".equalsIgnoreCase(coiWarningMsg)) {
										commonDao.saveAPILog(methodName, "Compute Batch", "Client COI expired for TCHeaderId : -" + crewTimecardDto.getTimecardHeaderId(), updatedUser);
										if (0 == coiEmailSentOn) {
											commonDao.saveAPILog(methodName, "Computing Batch", "Sending COI expire email will sent on TCHeaderId" + crewTimecardDto.getTimecardHeaderId(), updatedUser);
											String emailStatus = crewTimecardService.sendCOIErrorEmail(crewTimecardDto.getClientId(), crewTimecardDto.getBatchId(), amCustomerNumb, crewTimecardDto.getTimecardHeaderId());
											if (emailStatus.contains("successfully")) {
												crewTimecardDao.updateCOIExpireMailSentOn(crewTimecardDto.getTimecardHeaderId());
												commonDao.saveAPILog(methodName, "Computing Batch", "mail sent and TCHeader table updated fro TCHeaderId" + crewTimecardDto.getTimecardHeaderId(), updatedUser);
											}

										}

										TimeCardMessageDto htgDto = new TimeCardMessageDto();
										htgDto.setBatchId(crewTimecardDto.getBatchId());
										htgDto.setComputeMessage(coiWarningMsg);
										htgDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
										htgDto.setSeverity("W");
										htgDto.setUpdateUser(crewTimecardDto.getUpdateUser());
										htgDto.setDeleted(0);
										htgDto.setCreatedOn(DateUtil.getFullDate());
										htgDto.setProcessType("HTG");
										messageList.add(htgDto);

									}
								}

								TimecardHeaderDto timecardHeaderDto = hourTimecardService.getHourTimecardHeaderDetail(crewTimecardDto.getTimecardHeaderId(), false);
								HourTimecardDto hourTimecardDto = new HourTimecardDto();
								if (timecardHeaderDto != null) {
									timecardHeaderDto.setIsMinWageError(hourTimecardDto.getIsMinWageError());
									org.springframework.beans.BeanUtils.copyProperties(timecardHeaderDto, hourTimecardDto);
								}
								hourTimecardDto = hourTimecardService.calculateHourlyPayRateForHourTimecard(hourTimecardDto);
								if (!hourTimecardDto.getMessageList().isEmpty()) {
									for (MessageDto messageDto : hourTimecardDto.getMessageList()) {
										String message = "";
										message = hourTimecardDto.getFirstName() + " " + hourTimecardDto.getLastName() + " - " + messageDto.getMessage();
										TimeCardMessageDto htgDto = new TimeCardMessageDto();
										isErrored = true;
										htgDto.setBatchId(crewTimecardDto.getBatchId());
										htgDto.setComputeMessage(message);
										htgDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
										htgDto.setSeverity("E");
										htgDto.setSSN(hourTimecardDto.getSsn());
										htgDto.setUpdateUser(crewTimecardDto.getUpdateUser());
										htgDto.setDeleted(0);
										htgDto.setCreatedOn(DateUtil.getFullDate());
										htgDto.setProcessType("HTG");
										messageList.add(htgDto);
									}
								}
							}
						}

						if (isErrored) {
							timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
						} else {
							timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("PROCESSED"));
						}


						TcHtgLog logHtgEnd = new TcHtgLog();
						String ssnE = CommonUtil.nullCheck(crewTimecardDto.getSsn());
						if (!"".equals(ssnE)) {
							logHtgEnd.setLast4Ssn(CommonUtil.nullCheck(crewTimecardDto.getSsn().substring(crewTimecardDto.getSsn().length() - 4, crewTimecardDto.getSsn().length())));
						}
						logHtgEnd.setBatchId(crewTimecardDto.getBatchId());
						logHtgEnd.setFirstName(CommonUtil.nullCheck(crewTimecardDto.getFirstName()));
						logHtgEnd.setHeaderId(crewTimecardDto.getTimecardHeaderId());
						logHtgEnd.setLastName(CommonUtil.nullCheck(crewTimecardDto.getLastName()));
						logHtgEnd.setMessage("ComputeBatch Ends");
						logHtgEnd.setCreatedBy(Long.valueOf(crewTimecardDto.getUpdateUser()));
						logHtgEnd.setStep(methodName + "-" + crewTimecardDto.getTimecardHeaderId() + "-ends");
						logHtgEnd.setCreatedOn(new Date());
						htgLog.put(logHtgEnd.getStep(), logHtgEnd);
					} catch (Exception e) {
						for (CrewTimecardHeaderDto errorCrewTimecardDto : crewTimecardDtoList) {
							if ("CREW".equalsIgnoreCase(crewTimecardDto.getTimecardType()))
								continue;

							TimecardPaidGrossHeaderDto errorTimecardHeader = new TimecardPaidGrossHeaderDto();
							errorTimecardHeader.setTimecardHeaderId(errorCrewTimecardDto.getTimecardHeaderId());
							errorTimecardHeader.setUpdateUser(errorCrewTimecardDto.getUpdateUser());
							timecardService.updateTimeCardStatus(timecardHeader, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
						}
						throw e;
					}
				}

				// save HTG messages
				if (messageList != null && !messageList.isEmpty()) {
					timecardService.insertHtgMessages(messageList);
				}

				for (CrewTimecardHeaderDto crewTimecardDto : crewTimecardDtoList) {
					if (crewTimecardDto.getIsSucces() == 1 || crewTimecardDto.getTimecardType().equals("HRC")) {
						if (crewTimecardDto.getIsNegativeAdjustment() != 1) {
							// Calculate fringes
							Integer result = -1;
							if ("ACCR-PAYOUT".equalsIgnoreCase(crewTimecardDto.getBatchType())) {
								result = fringeService.calculateTimeCardFringes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser(), true, false, htgLog);
								if (result < 0) {
									isErrored = true;
								}
							} else {
								result = fringeService.calculateTimeCardFringes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser(), true, true, htgLog);
								if (result < 0) {
									isErrored = true;
								}
							}

							if (result >= 0) {
								timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
							}

							// Calculate Deductions  
							HourTimecardDto hourTimecardDto = new HourTimecardDto();
							BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
							BeanUtils.copyProperties(hourTimecardDto, crewTimecardDto);
							hourTimecardDto.setTotalGross(crewTimecardDto.getTotalEmployeeGross());
							htgDeductionService.calculateHtgDeductions(hourTimecardDto, htgLog);
							// get call for employee 401K deductions rate
							if (!crewTimecardDto.getBatchType().equals("ACCR-PAYOUT")) {
								result = fringeService.calculateTimeCardFringes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser(), true, true, htgLog);
								if (result >= 0) {
									timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
								} else {
									isErrored = true;
								}
							}
						}
					}
				}
				//timecardService.updateBatchStatus(batchId, userId, batchStatus);

			}
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log = entry.getValue();
				this.crewTimecardDao.saveHtgLog(log);
			}
		} catch (Exception e) {
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName, "Compute Batch", "Exception "+e.getMessage(),updatedUser);
			TcHtgLog logHtgE=new TcHtgLog();
			logHtgE.setBatchId(batchId);
			logHtgE.setFirstName("");
			logHtgE.setHeaderId(null);
			logHtgE.setLast4Ssn(null);
			logHtgE.setLastName(lastName);
			logHtgE.setMessage("HTG-ComputeBatch Ends With EXception :"+ ExceptionUtils.getStackTrace(e));
			logHtgE.setCreatedBy(Long.valueOf(userId+""));
			logHtgE.setStep(methodName+"-ends");
			logHtgE.setCreatedOn(new Date());
			htgLog.put(logHtgE.getStep(),logHtgE);			
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				this.crewTimecardDao.saveHtgLog(log);
			}
			throw e;
		}
		if (isErrored) {
			computeBatchDto.setBatchErrorStatus("Errored");
		}
		computeBatchDto.setResponseList(getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, null));
		for (TimecardDto timecardDto : computeBatchDto.getResponseList().getData()) {
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("timecardHeaderId", timecardDto.getTimecardHeaderId());
			input.put("action", "Update");
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
		}
		return computeBatchDto;
	}
	
	@RequestMapping(value = "/timecardController/getMessagesOrWarnings", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId, Long batchId) throws Exception {
		logger.info("TimecardController -> getMessagesOrWarnings");
		return timecardService.getMessagesOrWarnings(invoiceGroupId, batchId);
	}
	
	
	@RequestMapping(value = "/timecardController/checkTimecardsHasNullEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public Integer checkTimecardsHasNullEmployeeId(Long batchId) throws Exception {
		logger.info("TimecardController -> checkTimecardsHasNullEmployeeId");
		Integer hasNullEmployeeId = 0;
		hasNullEmployeeId = timecardService.getTimecardsWithNullEorEmployee(batchId);
		return hasNullEmployeeId;
	}
	
	@RequestMapping(value = "/timecardController/getErrorsListForBatch", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimeCardMessageDto> getErrorsListForBatch(Long batchId) throws Exception {
		logger.info("TimecardController -> getErrorsListForBatch");
		
		try {
			return timecardService.getErrorsListForBatch(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/approveBatch", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ApproveBatchDto> approveBatch(Long batchId, String action, Integer userId) throws Exception {
		logger.info("TimecardController -> approveBatch");
		List<ApproveBatchDto> errorList = new ArrayList<ApproveBatchDto>();
		errorList = timecardService.approveBatch(batchId, userId);
		if (errorList == null || errorList.isEmpty() || errorList.size() == 0) {
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("batchId", batchId);
			input.put("action", "Update");
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
		}
		return errorList;
	}
	
	@RequestMapping(value = "/timecardController/ssnCloneTimecardSearch", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<EorEmployeeCloneSSNListDto> ssnCloneTimecardSearch(Integer eorId, String sscn) throws Exception {
		logger.info("TimecardController -> ssnCloneTimecardSearch");
		sscn = escapeHtml(sscn);
		List<EorEmployeeCloneSSNListDto> eorEmployeeCloneSSNList = null;
		eorEmployeeCloneSSNList = timecardService.ssnCloneTimecardSearch(eorId, sscn);
		return eorEmployeeCloneSSNList;
	}
	
	@RequestMapping(value = "/timecardController/cloneTimecards", method = RequestMethod.POST,headers = "Accept=application/json")
	@ResponseBody
	public String cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser) throws Exception {
		logger.info("TimecardController -> cloneSSNTimecard");
		eorEmployeeIds = escapeHtml(eorEmployeeIds);
		String msg = timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);
		return msg;
	}
	
	@RequestMapping(value = "/timecardController/automationIngestionReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> automationIngestionReport(String batchId, String reportCode) throws Exception {
		logger.info("TimecardController -> automationIngestionReport");
		batchId = escapeHtml(batchId);
		if(batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		Integer reportId = 0;
		Map<String, String> parameters = new LinkedHashMap<String, String>();
		if(ApplicationConstants.TJTR.equalsIgnoreCase(reportCode)) {
			reportId = submitReportService.getReportId(reportCode);
			parameters.put("reportName", "Auto Timecard Review Report");
		}else if(ApplicationConstants.AIR.equalsIgnoreCase(reportCode)){
			reportId = submitReportService.getReportId(reportCode);
			parameters.put("reportName", "Automation Ingestion Report");
		}
		parameters.put("batchId", batchId);
		parameters.put("reportId", reportId.toString());
		parameters.put("Rpt_Fmt", "PDF");
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		return this.submitReportService.buildReport(parameters);
	}
	@RequestMapping(value = "/timecardController/getPayrollBatchUrl", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getPayrollBatchUrl(Long batchId) throws Exception {
		commonDao.saveAPILog("getPayrollBatchUrl", "Starting", "batchId: "+batchId,null);
        try {
            if (batchId != null) {
                String fileId = null;
                String url = null;
                fileId = timecardService.getPayrollSourcePackageId(batchId);
                if(!(StringUtils.isBlank(fileId))) {
					commonDao.saveAPILog("getPayrollBatchUrl", "getPreSignedURLByFileID", "fileId: "+fileId,null);
                    url = timecardService.getPreSignedURLByFileID(fileId);
                }
                Map<String, Object> result = new HashMap<String, Object>();
                result.put("url", url);
                if(StringUtils.isBlank(url)) {
                    return null;
                }
				commonDao.saveAPILog("getPayrollBatchUrl", "End", "returning url",null);
                return result;
            }
            return null;
        } catch (Exception e) {
            logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
            return null;
        }
    }
	
	@RequestMapping(value = "/timecardController/getTcReviewBatchUrlByBatchId", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<FileInputDto> getTcReviewBatchUrlByBatchId(Long batchId) throws Exception {
		logger.info("TimecardController -> getTcReviewBatchUrlByBatchId");
		try {
			if (batchId != null) {
				String url = null;
				List<FileInputDto> result = new ArrayList<>();
				result = timecardService.getTcReviewBatchFileReferenceId(batchId);
				if(result.size() > 1) {
					logger.info("Multiple Files are present for given batch: "+batchId);
					return result;	
				}else if(result.size() == 1){
					logger.info("Single Files are present for given batch: "+batchId);
					url = getTcReviewBatchUrlByFileRefId(result.get(0).getFileRefId());
					result.get(0).setUrl(url);
					return result;
				}
			} 
			return null;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return null;
		}
	}
	
	@RequestMapping(value = "/timecardController/getTcReviewBatchUrlByFileRefId", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String getTcReviewBatchUrlByFileRefId(String fileRefId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "getTcReviewBatchUrlByFileRefId", "timecardController -> getTcReviewBatchUrlByFileRefId: "+fileRefId,null);
		try {
			
			fileRefId=escapeHtml(CommonUtil.nullCheck(fileRefId));
			if (!"".equals(fileRefId)) {
				String preSgndLnk = null;
				if(!(StringUtils.isBlank(fileRefId))) {
					commonDao.saveAPILog(methodName, "getTcReviewBatchUrlByFileRefId", "getPreSignedURLByFileID: "+fileRefId,null);
					preSgndLnk = timecardService.getPreSignedURLByFileID(fileRefId);
				}
				if(StringUtils.isBlank(preSgndLnk)) {
					commonDao.saveAPILog(methodName, "getTcReviewBatchUrlByFileRefId", "PresignedURL is blank for fileRefId: "+fileRefId,null);
					return null;
				}else {
					if(preSgndLnk.contains(fileRefId+".pdf")) {
						return preSgndLnk;
					}else {
						throw new Exception("File not avaliable in IPCP");
					}	
				}	
			} 
			return null;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "getTcReviewBatchUrlByFileRefId", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(),null);
			return null;
		}
	}

	@RequestMapping(value = "/timecardController/uploadReviewTimecardFile", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody 
	public JSONObject uploadReviewTimecardFile(@RequestParam("fileList") MultipartFile file, HttpServletResponse response, @RequestParam("batchId") Long batchId, @RequestParam("createdBy") Integer createdBy,@RequestParam("iteration") Integer iteration) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "URTF","UploadReviewTimecardFile : " +batchId , CommonUtil.nullCheck(createdBy).toString());
		final JSONObject jsonVo = new JSONObject();
		String fileName = file.getOriginalFilename();
		fileName = escapeHtml(fileName);
		String newFileName = null;
		String subject = "";
		StringBuilder msg = new StringBuilder();
		List<ClientCoordinatorDto> coordList=null;
		final String rndchars = RandomStringUtils.randomAlphanumeric(8);
		if (fileName.indexOf(".") > 0) {
			newFileName = fileName.substring(0, fileName.lastIndexOf("."));
			newFileName += "_" + batchId + "_" + rndchars;
		}
		try {
			commonDao.saveAPILog(methodName, "URTF","File Initiated : " +newFileName , CommonUtil.nullCheck(createdBy).toString());
			timecardService.uploadReviewTimecardFile(newFileName, batchId, createdBy, ApplicationConstants.EMPTY_STRING);
			String pattern = ".*[a-zA-Z].*";
			if(!newFileName.matches(pattern)){
				throw new Exception("Invalid File name");
			}
			final File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), newFileName + ".pdf");
			// Ensure the file is created
			if (!resultFile.createNewFile()) {
				throw new IOException("Failed to create new file: " + resultFile.getAbsolutePath());
			}
			try (InputStream inputStream = file.getInputStream();
				 FileOutputStream fos = new FileOutputStream(resultFile);
				 BufferedOutputStream bos = new BufferedOutputStream(fos)) {
				 byte[] buffer = new byte[262144]; // 256 KB buffer
				 int bytesRead;
				 while ((bytesRead = inputStream.read(buffer)) != -1) {
					 bos.write(buffer, 0, bytesRead);
				 }
				 bos.flush(); // Ensure all data is written to disk
			} catch (IOException e) {
				// Handle exceptions
				commonDao.saveAPILog(methodName, "Input Stream","Error while input stream : " + e.getMessage(), CommonUtil.nullCheck(createdBy).toString());
				throw e;
			}
			automationTimecardService.updatedReviewLogByFileName(newFileName,
					FileStatusEnum.UploadedToCapspay.getStatus(), batchId, createdBy);
			commonDao.saveAPILog(methodName, "URTF","File uploaded to CapsPay : " +newFileName , CommonUtil.nullCheck(createdBy).toString());
			jsonVo.put("status", "Success");
			jsonVo.put("msg", "Files uploaded successfully for BatchId " + batchId);
			ClientUserEmailDto clientUserEmailDto = new ClientUserEmailDto();
			if(batchId!=null && iteration==0) {
				clientUserEmailDto = timecardDao.getBatchDetailsForClientAdmin(batchId,createdBy);
				if(clientUserEmailDto!=null) {
					subject = "Payroll uploaded on external portal for " + batchId;
					msg.append("Hello,\n\nThe client administrator for project ").append(clientUserEmailDto.getProjectName()).append(" has uploaded payroll for following batch").append("\n\n");
					msg.append("Client: ").append(clientUserEmailDto.getClientName()).append("\n\n");
					msg.append("Client ID: ").append(clientUserEmailDto.getClientId()).append("\n\n");
					msg.append("Batch Submitted By: ").append(clientUserEmailDto.getUserId()).append("\n\n");
					msg.append("Batch Description: ").append(clientUserEmailDto.getBatchDescription()).append("\n\n");
					msg.append("Batch Number: ").append(batchId).append("\n\n");
					msg.append("\nThanks\nCapsPay Team");
					coordList = coordinatorDao.getClientCoordinatorListForClient(clientUserEmailDto.getClientId());
                    if (coordList != null && !coordList.isEmpty()) {
						for (ClientCoordinatorDto coord : coordList) {
							automationTimecardService.sendEmail(coord.getEmail(), subject, msg.toString());
						}
					}
				}
			}
		} catch (final Exception e) {
			jsonVo.put("status", "Error");
			jsonVo.put("msg", e.getMessage());
			throw new Exception("Error while uploading file for " + batchId + "\n" + e.getMessage());
		}
		return jsonVo;
}
	
	@RequestMapping(value = "/timecardController/getWarningListForBatch", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TimeCardMessageDto> getWarningListForBatch(Long batchId) throws Exception {
		logger.info("TimecardController -> getWarningListForBatch");
		
		try {
			return timecardService.getWarningListForBatch(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/generateSelectTcrReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public JSONObject generateSelectTcrReport(String params) throws Exception{
		logger.info("TimecardController -> generateSelectTcrReport");
		params = escapeHtml(params);
		params = unescapeHtml(params);
		Map<String, String> parameter = new ObjectMapper().readValue(params, new TypeReference<Map<String, String>>(){});
		JSONObject jsonVo = new JSONObject();
		String batchId=parameter.get("batch_key");
		try {
			Map<String, String> results = timecardService.generateTcReport(parameter);
			timecardService.processSelectTcrReport(results, parameter);
			jsonVo.put("status", "Success" );
			jsonVo.put("msg", "Reports uploaded successfully for Batch "+batchId);
		} catch (Exception e) {
			jsonVo.put("status", "Error Uploading File for "+batchId);
			jsonVo.put("msg", e.getMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception("Error while uploading file for "+batchId+"\n"+e.getMessage());		
		}finally {
			return jsonVo;
		}	
	}
	
	@RequestMapping(value = "/timecardController/uploadNotesReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public JSONObject uploadNotesReport(String params) throws Exception{
		logger.info("TimecardController -> uploadNotesReport");
		params = escapeHtml(params);
		params = unescapeHtml(params);
		Map<String, String> parameter = new ObjectMapper().readValue(params, new TypeReference<Map<String, String>>(){});
		JSONObject jsonVo = new JSONObject();
		String batchId = parameter.get("batchId");
		String updateUser = parameter.get("updateUser");
		try {	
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
			Map<String, String> results = submitReportService.buildReport(parameters);		
			timecardService.processUploadNotes(results, parameter);
			jsonVo.put("status", "Success" );
			jsonVo.put("msg", "Notes Report uploaded successfully for Batch "+batchId);
		} catch (Exception e) {
			jsonVo.put("status", "Error Uploading Notes for "+batchId);
			jsonVo.put("msg", e.getMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception("Error while uploading file for "+batchId+"\n"+e.getMessage());		
		}finally {
			return jsonVo;
		}	
	}
	
	@RequestMapping(value = "/timecardController/tcReviewBatchFilesToZip", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String tcReviewBatchFilesToZip(Long batchId, String userId, Integer securityUserId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();		
		String zipFileName = ApplicationConstants.EMPTY_STRING;
		userId = escapeHtml(userId);
		commonDao.saveAPILog(methodName, "TcReviewBatchZip", "timecardController -> tcReviewBatchFilesToZip: "+batchId,securityUserId.toString());
		String downloadFilePath =environment.getProperty("FILESERVER_OUTPATH")+batchId;
		File directory = new File(downloadFilePath);
		if(!directory.exists()) {
		   directory.mkdir();
		}
		FileOutputStream fos = null;
		ZipOutputStream zos = null;
		ReadableByteChannel chh = null;
		try {
			List<FileInputDto> filesList = new ArrayList<>();
			// Fetching File List by passing batchId
			commonDao.saveAPILog(methodName, "TcReviewBatchZip", "getTcReviewBatchFileReferenceId: "+batchId,securityUserId.toString());
			filesList = timecardService.getTcReviewBatchFileReferenceId(batchId);
			for(FileInputDto fileCreate : filesList) {
				// retrieving presignedURL from IPCP by passing FileReferenceId
				commonDao.saveAPILog(methodName, "TcReviewBatchZip", "getTcReviewBatchUrlByFileRefId: "+batchId,securityUserId.toString());
				String result = this.getTcReviewBatchUrlByFileRefId(fileCreate.getFileRefId());
				if(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(result))) {
					throw new Exception("File not avaliable in IPCP");
				}
				String pattern = ".*[a-zA-Z].*";
				if(!result.toString().matches(pattern)){
					throw new Exception("Invalid file name");
				}

				URL linkFile = new URL(result);
			    chh = Channels.newChannel(linkFile.openStream());
			    File resFile = new File(directory,fileCreate.getUploadFileName() + ".pdf");
				fos = new FileOutputStream(resFile);
				fos.getChannel().transferFrom(chh, 0, Long.MAX_VALUE);

			}
			if (filesList.size() > 0) {
			    zipFileName = "TCReview_"+batchId+"_"+ userId + "_" + DateTime.now().toString("yyyyMMddHHmmss") +".zip";
				String pattern = ".*[a-zA-Z].*";
				if(!zipFileName.matches(pattern)){
					throw new Exception("Invalid File name");
				}
				fos = new FileOutputStream(escapeHtml(environment.getProperty("FILESERVER_OUTPATH")) + zipFileName);
				zos = new ZipOutputStream(fos);
				for (int i = 0; i < filesList.size(); i++) {
					String uploadFileName = filesList.get(i).getUploadFileName()+".pdf";			
					File file = new File(directory, uploadFileName);
					// ZIP Creation
					CommonUtil.addReportsToZipFile(uploadFileName, file, zos);
					file.delete();		
				}
			}
			FileUtils.deleteDirectory(directory);		
			return zipFileName;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "TcReviewBatchZip", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(),securityUserId.toString());
			FileUtils.deleteDirectory(directory);
			if(e.getMessage() != null && e.getMessage().contains("File not avaliable in IPCP")) {
				throw new Exception(e.getMessage());
			}else
			throw new Exception("Error while downloading file");
		}finally {
			if(fos != null) {
				fos.close();
			}
			if(zos != null) {
				zos.close();
			}
			if(chh != null) {
				chh.close();
			}
		}
	}
	@RequestMapping(value = "/timecardController/saveAPILog", method = RequestMethod.GET,headers = "Accept=application/json")
	public void saveAPILog(@RequestParam String methodName,@RequestParam String step,@RequestParam String msg,@RequestParam String createdBy) {
		try {
			commonDao.saveAPILog(methodName, step, msg, createdBy);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "timecardController/isFileUploaded", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody  void isFileUploaded(Long batchId) throws Exception {
		timecardService.isFileUploaded(batchId);
	}

    @RequestMapping(value = "timecardController/computeBatchNotifier", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody  List<Map<String, Object>> computeBatchNotifier(Long batchId, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, Integer isClientUser, Integer pageSize, Integer userId, Boolean onlyFlaggedTc, String batchStatus) throws Exception {

		List<Map<String, Object>> timecardHeaderList = timecardDao.getTimecardHedaerIdList(batchId);

		CompletableFuture.runAsync(() -> {
			try {
				this.computeBatch(batchId, null,isShowFlagged, isShowErrored, isShowNotes, startIndex, null, null, isClientUser, pageSize, userId, onlyFlaggedTc, batchStatus);
			} catch (Exception e) {
				logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			}
		});
		try {
			if (timecardHeaderList != null && timecardHeaderList.size() > 0) {
				timecardService.updateBatchStatus(batchId, userId, "Running");
				timecardHeaderList.stream().forEach(tch -> {
					TimecardPaidGrossHeaderDto timecardHeaderDto = new TimecardPaidGrossHeaderDto();
					List<Long> timecardHeaderId = new ArrayList<>();
					Boolean isSent = false;

					timecardHeaderId.add((Long) tch.get("timecardHeaderId"));
					timecardHeaderDto.setTimecardHeaderId(timecardHeaderId.get(0));
					timecardHeaderDto.setUpdateUser(userId);

					try {
						timecardService.updateTimeCardStatus(timecardHeaderDto, TimecardHeaderStatusUtils.getStatusValue("QUEUE"));
						isSent = timecardService.computeBatchNotifier(timecardHeaderId, userId, (Integer) tch.get("projectId"));
						if (!isSent) {
							timecardService.updateTimeCardStatus(timecardHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
						}
					} catch (Exception e) {
						try {
							timecardService.updateTimeCardStatus(timecardHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
						} catch (Exception ex) {
							commonDao.saveAPILog("computeBatchNotifier","computeBatch","Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(),userId+"");
							throw new RuntimeException(ex);
						}
						commonDao.saveAPILog("computeBatchNotifier","computeBatch","Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(),userId+"");
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}

				});
			}else {
				timecardService.updateBatchStatus(batchId, userId, "Open");
				commonDao.saveAPILog("computeBatchNotifier","computeBatch","No Timecard Founf for batch "+batchId,userId+"");
			}
			return timecardHeaderList;
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			commonDao.saveAPILog("computeBatchNotifier","computeBatch","Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(),userId+"");
			throw e;
		}
	}

	@RequestMapping(value = "timecardController/checkTimecardsComputed", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody Map<String, String> checkTimecardsComputed(Long batchId, Integer userId, String batchStatus) throws Exception {
		try {
			Map<String, String> response = new HashMap<>();
			String batchErrorStatus = "";

			Map<String, Integer> result = timecardService.checkTimecardsComputed(batchId);
			Integer errored = CommonUtil.nullCheck(result.get("errored"));

			if(errored > 0){
				List<TimeCardMessageDto> batchErrorList = timecardService.getErrorsListForBatch(batchId);
				if(batchErrorList.isEmpty()){
					batchErrorStatus = "Errored";
				}
			}

			response.put("batchErrorStatus", batchErrorStatus);

			timecardService.updateBatchStatus(batchId, userId, batchStatus);

			return response;

		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}
}
