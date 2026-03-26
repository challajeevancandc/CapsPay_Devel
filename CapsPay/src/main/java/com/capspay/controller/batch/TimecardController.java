package com.capspay.controller.batch;

import static com.capspay.utils.ApplicationConstants.CapsPayOneSource;
import static com.capspay.utils.HtgConstants.HOMESTATE;

import java.io.*;
import java.math.BigDecimal;
import java.net.URL;
import java.nio.channels.Channels;
import java.nio.channels.ReadableByteChannel;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.zip.ZipOutputStream;

import javax.servlet.http.HttpServletResponse;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.batch.*;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.common.ApiResponse;
import com.capspay.dto.eor.EorEmployeeDetailedDataDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.BatchGrossDefaultDetailDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.utils.*;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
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
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.dto.timecard.HourTimecardDto;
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
	AutomationTimecardService automationTimecardService;

	@Autowired
	BatchService batchService;

	@Autowired
	CrewTimecardService crewTimecardService;

	@Autowired
	Environment environment;

	@Autowired
	EorEmployeeService eorEmployeeService;

	@Autowired
	FringeService fringeService;

	@Autowired
	HourTimecardService hourTimecardService;

	@Autowired
	HtgDeductionService htgDeductionService;

	@Autowired
	HtgService htgService;

	@Autowired
	OneDaySagTimecardService oneDaySagTimecardService;

	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	private TimecardIoService timecardIoService;

	@Autowired
	TimecardService timecardService;
	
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

	@Autowired
	BatchDao batchDao;

	@Autowired
	private TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;

	@Autowired
	private BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;


	@RequestMapping(value = "/timecardController/approveBatch", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ApproveBatchDto> approveBatch(Long batchId, String action, Integer userId) throws Exception {
		logger.info("TimecardController -> approveBatch");
		List<ApproveBatchDto> errorList = new ArrayList<ApproveBatchDto>();
		errorList = timecardService.approveBatch(batchId, userId);
		return errorList;
	}

	@RequestMapping(produces = "application/pdf", value = "/timecardController/auditReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource auditReport(int batchId, int isOnlyFlagged, int userId, HttpServletResponse response)
			throws Exception {
		logger.info("TimecardController -> auditReport");
		final Map<String, String> result = timecardService.auditReport(batchId, isOnlyFlagged);
		if (!result.containsKey("ERROR") && result.containsKey("reportName")) {
			PrintJobDto printJobDto = new PrintJobDto();
			final File report = submitReportService.displayReport(result.get("reportName"), userId,null,null,null, response,ApplicationConstants.EMPTY_STRING,printJobDto, false);
			return new FileSystemResource(report);
		}
		throw new Exception("Error generating Audit Report : " + result.get("ERROR"));
	}

	@RequestMapping(value = "/timecardController/automationIngestionReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> automationIngestionReport(String batchId, String reportCode) throws Exception {
		logger.info("SubmitReportController -> automationIngestionReport");
		batchId = escapeHtml(batchId);
		if (batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		Integer reportId = 0;
		final Map<String, String> parameters = new LinkedHashMap<String, String>();
		if (ApplicationConstants.TJTR.equalsIgnoreCase(reportCode)) {
			reportId = submitReportService.getReportId(reportCode);
			parameters.put("reportName", "Auto Timecard Review Report");
		} else if (ApplicationConstants.AIR.equalsIgnoreCase(reportCode)) {
			reportId = submitReportService.getReportId(reportCode);
			parameters.put("reportName", "Automation Ingestion Report");
	}
		parameters.put("batchId", batchId);
		parameters.put("reportId", reportId.toString());
		parameters.put("Rpt_Fmt", "PDF");
		parameters.put("isCrystal", "0");
		parameters.put("pdfOnly", "0");
		parameters.put("userViewable", "1");
		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReport(parameters), "buildReport"
				);
	}

	@RequestMapping(value = "/timecardController/batchEntryAuditReport", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Map<String, String> batchEntryAuditReport(String batchId, String updateUser, Integer eorId,
			Integer projectId) throws Exception {
		logger.info("timecardController -> batchEntryAuditReport");
		batchId = escapeHtml(batchId);
		updateUser = escapeHtml(updateUser);
		if (batchId != null) {
			batchId = sanitizePathTraversal(batchId);
		}
		if (updateUser != null) {
			updateUser = sanitizePathTraversal(updateUser);
		}
		if (eorId != null) {
			final String streorid = sanitizePathTraversal(eorId.toString());
			eorId = Integer.parseInt(streorid);
		}
		if (projectId != null) {
			final String strprojectid = sanitizePathTraversal(projectId.toString());
			projectId = Integer.parseInt(strprojectid);
		}
		final String reportName = submitReportService.getBatchEntryAuditReportName(projectId);
		final Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("pBatch_from", batchId);
		parameters.put("pBatch_to", batchId);
		parameters.put("pUserId", Long.valueOf(updateUser).longValue());
		parameters.put("pAggregateBy", "Timecard");
		parameters.put("pRadioButton", "Contract Type");
		parameters.put("peor", Long.valueOf(eorId.toString()).longValue());
		parameters.put("pReportId", 1);
		parameters.put("reportName", reportName);
		logger.info(" Parameters : " + parameters);
		final Map<String, String> results = timecardService.generateBatchEntryAuditReport(parameters);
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
		PrintJobDto printJobDto = new PrintJobDto();
		File report = submitReportService.displayReport(reportName, userId,null,null,null, response,ApplicationConstants.EMPTY_STRING, printJobDto, false);
		return new FileSystemResource(report);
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
					TimecardEventDto timecardEventDto = new TimecardEventDto(timeCard);
					timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
				}
				BatchEventDto sourceBatchEventDto = new BatchEventDto(sourceBatchId);
				batchEventProducerFPSProxy.sendEvent(sourceBatchEventDto, ActionType.UPDATE);
				BatchEventDto targetBatchEventDto = new BatchEventDto(targetBatchId);
				batchEventProducerFPSProxy.sendEvent(targetBatchEventDto, ActionType.UPDATE);

			}
			return responce;
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/changeLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody void changeLocation(String timecardHeaderIds, Integer targetLocationId,
			Integer targetProjectLocationId, String targetWorkState, Integer updateUser) throws Exception {
		logger.info("TimecardController -> changeLocation");
		try {
			timecardHeaderIds = escapeHtml(timecardHeaderIds);
			timecardService.changeLocation(timecardHeaderIds, targetLocationId, targetProjectLocationId,
					targetWorkState, updateUser);
		} catch (final Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@RequestMapping(value = "/timecardController/checkTimecardsHasNullEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public Integer checkTimecardsHasNullEmployeeId(Long batchId) throws Exception {
		logger.info("TimecardController -> checkTimecardsHasNullEmployeeId");
		Integer hasNullEmployeeId = 0;
		hasNullEmployeeId = timecardService.getTimecardsWithNullEorEmployee(batchId);
		return hasNullEmployeeId;
	}

    @RequestMapping(value = "/timecardController/cloneTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public List<TimecardHeader> cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser) throws Exception {
        logger.info("TimecardController -> cloneTimecards");
        eorEmployeeIds = escapeHtml(eorEmployeeIds);

        // Get the list of cloned timecards from the service
        List<TimecardHeader> clonedTimecards = timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        // Send Kafka CREATE events for each cloned timecard and UPDATE event for batch
        if (clonedTimecards != null && !clonedTimecards.isEmpty()) {
            // Get the original timecard to obtain the batch ID
            TimecardHeader originalTimecard = timecardDao.getTimecardHeaderById(timecardHeaderId);

            // Send CREATE event for each cloned timecard
            for (TimecardHeader clonedTimecard : clonedTimecards) {
                try {
                    TimecardEventDto timecardEventDto = new TimecardEventDto(clonedTimecard.getTimecardHeaderId());
                    timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.CREATE);
                    logger.info("Sent CREATE Kafka event for cloned timecard: " + clonedTimecard.getTimecardHeaderId());
                } catch (Exception e) {
                    logger.error("Error sending CREATE event for timecard: " + clonedTimecard.getTimecardHeaderId(), e);
                }
            }

            // Send UPDATE event for the batch
            if (originalTimecard != null && originalTimecard.getBatchId() != null) {
                try {
                    BatchEventDto batchEventDto = new BatchEventDto(originalTimecard.getBatchId());
                    batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
                    logger.info("Sent UPDATE Kafka event for batch: " + originalTimecard.getBatchId());
                } catch (Exception e) {
                    logger.error("Error sending batch UPDATE event", e);
                }
            }
        }

        return clonedTimecards;
    }


    @RequestMapping(value = "/timecardController/computeBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public ComputeBatchDto computeBatch(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored,
			Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser,
			Integer pageSize, Integer userId, Boolean onlyFlaggedTc) throws Exception {
		logger.info("TimecardController -> computeBatch");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String updatedUser = userId+"";
		
		ComputeBatchDto computeBatchDto = new ComputeBatchDto();
		CrewTimecardHeaderDto resultCrewTimecardDto;
		final List<TimeCardMessageDto> messageList = new ArrayList<TimeCardMessageDto>();
		List<MessageDto> htgMessageList = new ArrayList<MessageDto>();
		boolean isErrored = false;
		try {
			lastName = escapeHtml(lastName);
			sortColumn = escapeHtml(sortColumn);
			sortOrder = escapeHtml(sortOrder);
			final List<CrewTimecardHeaderDto> crewTimecardDtoList = timecardService.getCrewTimecardDtoList(batchId,
					userId, onlyFlaggedTc);
			if (crewTimecardDtoList.size() > 0) {

				final String batchStatus = crewTimecardDtoList.get(0).getBatchStatus();
				// Update batch status to block multiple batch compute.
				timecardService.updateBatchStatus(batchId, userId, "Running");
				Long timecardHeaderId = null;
				for (final CrewTimecardHeaderDto crewTimecardDto : crewTimecardDtoList) {
					timecardHeaderId = crewTimecardDto.getTimecardHeaderId();
					if (crewTimecardDto.getIsNegativeAdjustment() != 1) {
						if (crewTimecardDto.getIsHomeState() == 1) {
							crewTimecardDto.setLocationCode(HOMESTATE);
						}

						if (crewTimecardDto.getTimecardType() != null
								&& crewTimecardDto.getTimecardType().equals("HRC")) {
							resultCrewTimecardDto = new CrewTimecardHeaderDto();
							final Integer isHomePlanContract = timecardService
									.isHomePlanContract(crewTimecardDto.getContractId());
							if (isHomePlanContract != null && isHomePlanContract == 0) {
								final Integer isHomePlanPaid = timecardService.getHomePlanContract(
										crewTimecardDto.getUnionLocalId(), crewTimecardDto.getEorEmployeeId());
								if (isHomePlanPaid != null && isHomePlanPaid == 1) {
									timecardIoService.insertTimecardMessage(crewTimecardDto.getBatchId(),
											crewTimecardDto.getSsn(), crewTimecardDto.getTimecardHeaderId(),
											crewTimecardDto.getUpdateUser());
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
										resultCrewTimecardDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTc(crewTimecardDto);
									} else {
										resultCrewTimecardDto = crewTimecardService
												.saveOrUpdateCrewTimecard(crewTimecardDto);
										if(resultCrewTimecardDto.getMessageList().isEmpty()) {
											TimecardEventDto timecardEventDto = new TimecardEventDto(resultCrewTimecardDto.getTimecardHeaderId());
											timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
										}
									}
								}
							} else {
								timecardService.processCrewTimecard(userId, crewTimecardDto);
								if (crewTimecardDto.getTimecardType().equals("1DSAG") || crewTimecardDto.getTimecardTypeId() == 1) {
									resultCrewTimecardDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTc(crewTimecardDto);
									resultCrewTimecardDto=oneDaySagTimecardService.coiWarningMessage(resultCrewTimecardDto);
									timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
								} else {
									resultCrewTimecardDto = crewTimecardService
											.saveOrUpdateCrewTimecard(crewTimecardDto);
									if(resultCrewTimecardDto.getMessageList().isEmpty()) {
										TimecardEventDto timecardEventDto = new TimecardEventDto(resultCrewTimecardDto.getTimecardHeaderId());
										timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
									}
								}
								crewTimecardService.calculateNonDiscretionaryGrossOT(crewTimecardDto.getTimecardHeaderId(),crewTimecardDto.getUpdateUser());
								crewTimecardService.calculateNonDiscretionaryGrossMP(crewTimecardDto.getTimecardHeaderId(),crewTimecardDto.getUpdateUser());
							}

							if (resultCrewTimecardDto.getMessageList() != null
									&& !resultCrewTimecardDto.getMessageList().isEmpty()) {
								// read HTG messages
								htgMessageList = resultCrewTimecardDto.getMessageList();
								TimeCardMessageDto htgDto;
								for (MessageDto htgMessage : htgMessageList) {
									if(htgMessage.getMessage().contains("Client COI is expired")) {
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
									if(htgMessage.getMessage().contains("is expired. Please select another job title")) {
										continue;
									}else {
									  htgDto.setComputeMessage(crewTimecardDto.getFirstName() + " " + crewTimecardDto.getLastName() + " FOR " + crewTimecardDto.getStartOfWeek() + " - " + htgMessage.getMessage());
									}
									htgDto.setDeleted(0);
									htgDto.setUpdateUser(crewTimecardDto.getUpdateUser());
									if(!(htgMessage.getMessage().equalsIgnoreCase(ApplicationConstants.HOME_PLAN_CONTRACT))) {
										messageList.add(htgDto);
									}
								}
							}
						}else {

//							Map<String, Object> params = new HashMap<String, Object>();
//							params = new HashMap<String, Object>();
//							params.put("timecardHeaderId", crewTimecardDto.getTimecardHeaderId());
//							hourTimecardService.deleteTimecardMessages(params);

							commonDao.saveAPILog(methodName, "Compute Batch", "Computing Hour Timecard Only for COI Warning Message, TCHeaderId : -" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
							Map<String,String> result = new HashMap<String,String>();
							result = crewTimecardDao.getClientCOIErrorMessage(crewTimecardDto.getTimecardHeaderId(),crewTimecardDto.getBatchId());
							if(result != null) {
								String coiWarningMsg = CommonUtil.nullCheck(result.get("coiWarningMsg").toString());
								Integer coiEmailSentOn = Integer.valueOf(CommonUtil.nullCheck(String.valueOf(result.get("coiExpireEmailSent"))));
								String amCustomerNumb = CommonUtil.nullCheck(result.get("amCustomerNum").toString());
								if(!"".equalsIgnoreCase(coiWarningMsg)) {
									commonDao.saveAPILog(methodName, "Compute Batch", "Client COI expired for TCHeaderId : -" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
									if(0==coiEmailSentOn){
										commonDao.saveAPILog(methodName, "Computing Batch", "Sending COI expire email will sent on TCHeaderId" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
										String emailStatus = crewTimecardService.sendCOIErrorEmail(crewTimecardDto.getClientId(), crewTimecardDto.getBatchId(),amCustomerNumb, crewTimecardDto.getTimecardHeaderId());
										if(emailStatus.contains("successfully")) {
											crewTimecardDao.updateCOIExpireMailSentOn(crewTimecardDto.getTimecardHeaderId());
											commonDao.saveAPILog(methodName, "Computing Batch", "mail sent and TCHeader table updated fro TCHeaderId" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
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
							/*hourTimecardDto = hourTimecardService.calculateHourlyPayRateForHourTimecard(hourTimecardDto);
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
							}*/
						}
					}
				}


				// save HTG messages
				if (messageList != null && !messageList.isEmpty()) {
					timecardService.insertHtgMessages(messageList);
				}

				for (final CrewTimecardHeaderDto crewTimecardDto : crewTimecardDtoList) {
					if (crewTimecardDto.getIsSucces() == 1 || crewTimecardDto.getTimecardType().equals("HRC")) {
						if (crewTimecardDto.getIsNegativeAdjustment() != 1) {
							// Calculate fringes
							Integer result = -1;
							if (crewTimecardDto.getBatchType() == "ACCR-PAYOUT") {
								result = fringeService.calculateTimeCardFringes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser(), true, false);
								if (result < 0) {
									isErrored = true;
								}
							} else {
								result = fringeService.calculateTimeCardFringes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser(), true, true);
								if (result < 0) {
									isErrored = true;
								}
							}

							if (result >= 0) {
								timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(),
										crewTimecardDto.getBatchId());
							}

							// Calculate Deductions
							final HourTimecardDto hourTimecardDto = new HourTimecardDto();
							BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
							BeanUtils.copyProperties(hourTimecardDto, crewTimecardDto);
							hourTimecardDto.setTotalGross(crewTimecardDto.getTotalEmployeeGross());
							htgDeductionService.calculateHtgDeductions(hourTimecardDto);
							// get call for employee 401K deductions rate
							if (!crewTimecardDto.getBatchType().equals("ACCR-PAYOUT")) {
								result = fringeService.calculateTimeCardFringes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser(), true, true);
								if (result >= 0) {
									timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
								}else{
									isErrored = true;
								}
							}

						}
					}
				}
				timecardService.updateBatchStatus(batchId, userId, batchStatus);
				BatchEventDto batchEventDto = new BatchEventDto(batchId);
				batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
			}
		} catch (final Exception e) {
			commonDao.saveAPILog(methodName, "Compute Batch", "Exception in Compute Batch : " + ExceptionUtils.getStackTrace(e),updatedUser);
			if("You must enter a Crew Call Time on the Batch screen if there is NDB".equals(e.getMessage())){
				timecardService.updateBatchStatus(batchId, userId, "Open");
				BatchEventDto batchEventDto = new BatchEventDto(batchId);
				batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
				isErrored=true;
			}else{
				throw e;
			}
		}
		if (isErrored) {
			computeBatchDto.setBatchErrorStatus("Errored");
		}
		computeBatchDto.setResponseList(getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes,
				startIndex, sortColumn, sortOrder, isClientUser, pageSize, null));
		for (TimecardDto timecardDto : computeBatchDto.getResponseList().getData()) {
			TimecardEventDto timecardEventDto = new TimecardEventDto(timecardDto.getTimecardHeaderId());
			timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
		}
		return computeBatchDto;
	}

	@RequestMapping(value = "/timecardController/deleteTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden) throws Exception {
		logger.info("TimecardController -> deleteTimecards");
		try {
			timecardHeaderIds = escapeHtml(timecardHeaderIds);
			return timecardService.deleteTimecards(updateUser, timecardHeaderIds, isOverriden, ApplicationConstants.EMPTY_SOURCE);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/timecardController/generateTcReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody Map<String, String> generateTcReport(String params) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"generateTcReport", "TimecardController -> generateTcReport STARTS",null);
		logger.info("TimecardController -> generateTcReport");
		try {
			params = escapeHtml(params);
			params = unescapeHtml(params);
			commonDao.saveAPILog(methodName,"generateTcReport", "Parameters : "+params,null);
			final Map<String, String> parameter = new ObjectMapper().readValue(params,
					new TypeReference<Map<String, String>>() {
					});
			final Map<String, String> results = timecardService.generateTcReport(parameter);
			if(results.containsKey("ERROR") && results.get("ERROR") != null) {
				throw new Exception();
			}
			if (results.get("ERROR") != null && results.get("ERROR").length() < 1) {
				results.put("fileName", parameter.get("reportName"));
			}
			commonDao.saveAPILog(methodName,"generateTcReport", "TimecardController -> generateTcReport ENDS",null);
			return results;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"generateTcReport", "Generating report failed due to : "+e.getMessage(),null);
			throw e;
		}
	}
	@RequestMapping(value = "/timecardController/getErrorsListForBatch", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimeCardMessageDto> getErrorsListForBatch(Long batchId) throws Exception {
		logger.info("TimecardController -> getErrorsListForBatch");

		try {
			return timecardService.getErrorsListForBatch(batchId);
		} catch (final Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@RequestMapping(value = "/timecardController/getLookupEmployeeSearchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<LookupEmployeeData> getLookupEmployeeSearchList(String sscn, String lastName,
			String firstName, final Integer projectId, final int isVenue) throws Exception {
		logger.info("TimecardController -> getTargetBatchList");
		firstName = escapeHtml(firstName);
		lastName = escapeHtml(lastName);
		sscn = escapeHtml(sscn);
		return timecardService.getLookupEmployeeSearchList(sscn, lastName, firstName, projectId, isVenue);
	}

	@RequestMapping(value = "/timecardController/getMessagesOrWarnings", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId, Long batchId) throws Exception {
		logger.info("TimecardController -> getMessagesOrWarnings");
		return timecardService.getMessagesOrWarnings(invoiceGroupId, batchId);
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
	@RequestMapping(value = "/timecardController/getPossibleEorEmployeeMatchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<EorEmployeeDto> getPossibleEorEmployeeMatchList(String firstName, String lastName, String sscn, int eorId, Integer alternateEmployeeId, int clientId) throws Exception {
		logger.info("TimecardController -> getPossibleEorEmployeeMatchList");
		try {
			firstName = escapeHtml(firstName);
			lastName = escapeHtml(lastName);
			sscn = escapeHtml(sscn);
			firstName = unescapeHtml(firstName);
			lastName = unescapeHtml(lastName);
			return eorEmployeeService.getPossibleEorEmployeeMatchList(firstName, lastName, sscn, eorId, alternateEmployeeId, clientId);
		} catch (Exception e){
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw e;
		}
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
			Map<String, String> results = submitReportService.executorWithTimeout(
					() -> submitReportService.buildReport(parameters), "buildReport"
					);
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
	
	@RequestMapping(value = "/timecardController/getTimecardHeaderDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception {
		logger.info("TimecardController -> getTimecardHeaderDetails batchId: "+batchId);
		try {
			return timecardService.getTimecardHeaderDetails(batchId, isClientUser);
		} catch (final Exception e) {
		    commonDao.saveAPILog("getTimecardHeaderDetails", "Exception", ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}


	@RequestMapping(value = "/timecardController/getTimecardsList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody ResponseList<List<TimecardDto>> getTimecardsList(Long batchId, String lastName,
			Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn,
			String sortOrder, Integer isClientUser, Integer pageSize, String filter) throws Exception {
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
			timecardsList = timecardService.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored,
					isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filter);
			timecardDto = timecardsList.get(timecardsList.size() - 1);
			timecardsList.remove(timecardsList.size() - 1);
			totalRecords = timecardDto.getOffsetRecordCount();
			final ResponseList<List<TimecardDto>> responseTimecardList = new ResponseList<List<TimecardDto>>(
					timecardsList, totalRecords, true);
			return responseTimecardList;
		} catch (final Exception e) {
			e.printStackTrace();
			return new ResponseList<List<TimecardDto>>(null, 0, false);
		}
	}

	@RequestMapping(value = "/timecardController/getUnmatchedTimecardsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody ResponseList<List<TimecardDto>> getUnmatchedTimecardsList(Long batchId, String lastName,
			Integer eorEmployeeId, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes,
			Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize)
			throws Exception {
		logger.info("TimecardController -> getUnmatchedTimecardsList");
		Integer totalRecords = 0;
		final String filter = null;
		try {
			lastName = escapeHtml(lastName);
			sortColumn = escapeHtml(sortColumn);
			sortOrder = escapeHtml(sortOrder);
			List<TimecardDto> timecardsList = new ArrayList<TimecardDto>();
			TimecardDto timecardDto = new TimecardDto();
			timecardsList = timecardService.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored,
					isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filter);
			timecardDto = timecardsList.get(timecardsList.size() - 1);
			Iterator<TimecardDto> iterator = timecardsList.iterator();
			while (iterator.hasNext()) {
				TimecardDto timecard = iterator.next();
				if (timecard.getEorEmployeeId() == 0
						|| (eorEmployeeId != null && eorEmployeeId.equals(timecard.getEorEmployeeId()))) {
					continue;
				}
				iterator.remove(); // ✅ Safe removal during iteration
			}
			timecardsList.remove(timecardsList.size() - 1);
			totalRecords = timecardDto.getOffsetRecordCount();
			final ResponseList<List<TimecardDto>> responseTimecardList = new ResponseList<List<TimecardDto>>(
					timecardsList, totalRecords, true);
			return responseTimecardList;
		} catch (final Exception e) {
			e.printStackTrace();
			return new ResponseList<List<TimecardDto>>(null, 0, false);
		}
	}

	@RequestMapping(value = "/timecardController/matchEorEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	String matchEorEmployee(int eorId, Long batchId, Long timecardHeaderId, Integer projectEmployeeId, Integer clientEmployeeId, Integer newEorEmployeeId, Integer updateUser, Integer clientId) throws Exception {
		logger.info("TimecardController -> matchEorEmployee");
		try {
			String response = timecardService.matchEorEmployeeToTimecard(eorId, batchId, timecardHeaderId, projectEmployeeId, clientEmployeeId, newEorEmployeeId, updateUser, clientId);
			if (response.equals("Success")) {
				TimecardEventDto timecardEventDto = new TimecardEventDto(timecardHeaderId);
				timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
				BatchEventDto sourceBatchEventDto = new BatchEventDto(batchId);
				batchEventProducerFPSProxy.sendEvent(sourceBatchEventDto, ActionType.UPDATE);
			}
			return response;
		} catch (Exception e){
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw new Exception("Error in match eor employee");
		}
	}


	@RequestMapping(value = "/timecardController/saveOrUpdateLookupEmployeeDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public void saveOrUpdateLookupEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId,
			Long timecardHeaderId, String checkMemo, Integer updateUser, Integer contractId, Integer unionLocalId,
			Integer eorEmployeeId, Integer timecardTypeId, Integer isSickTimeAccrual) throws Exception {
		logger.info("TimecardController -> saveOrUpdateLookupEmployeeDetails");
		try {
			timecardService.saveOrUpdateLookupEmployeeDetails(batchId, projectEmployeeId, occupationId,
					timecardHeaderId, checkMemo, updateUser, contractId, unionLocalId, eorEmployeeId, timecardTypeId,
					isSickTimeAccrual);
		} catch (final Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@RequestMapping(value = "/timecardController/saveOrUpdateProjectEmployeeDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId,
			Long timecardHeaderId, String checkMemo, Integer updateUser,Integer contractUnionScheduleOccupationId, String employeeName, String ssnn) throws Exception {
		logger.info("TimecardController -> saveOrUpdateProjectEmployeeDetails");
		try {
			timecardService.saveOrUpdateProjectEmployeeDetails(batchId, projectEmployeeId, occupationId,
					timecardHeaderId, checkMemo, updateUser, contractUnionScheduleOccupationId, employeeName, ssnn);
		} catch (final Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@RequestMapping(value = "/timecardController/ssnCloneTimecardSearch", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<EorEmployeeCloneSSNListDto> ssnCloneTimecardSearch(Integer eorId, String sscn,Integer clientId) throws Exception {
		logger.info("TimecardController -> ssnCloneTimecardSearch");
		sscn = escapeHtml(sscn);
		List<EorEmployeeCloneSSNListDto> eorEmployeeCloneSSNList = null;
		eorEmployeeCloneSSNList = timecardService.ssnCloneTimecardSearch(eorId, sscn,clientId);
		return eorEmployeeCloneSSNList;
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
			BatchEventDto batchEventDto = new BatchEventDto(batchId);
			batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
			return timecardDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/timecardController/uploadReviewTimecardFile", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody JSONObject uploadReviewTimecardFile(@RequestParam("fileList") MultipartFile file,
			 HttpServletResponse response, @RequestParam("batchId") Long batchId,
			 @RequestParam("createdBy") Integer createdBy, @RequestParam("iteration") Integer iteration, @RequestParam("fileInputId") Integer fileInputId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		final JSONObject jsonVo = new JSONObject();
		try {
			commonDao.saveAPILog(methodName, "URTF","UploadReviewTimecardFile : " +batchId , CommonUtil.nullCheck(createdBy).toString());
			String fileName = file.getOriginalFilename();
			fileName = escapeHtml(fileName);
			String newFileName = null;
			String subject = "";
			StringBuilder msg = new StringBuilder();
			List<ClientCoordinatorDto> coordList=null;
			String pattern = "[^a-zA-Z0-9_\\- .]";
			Pattern compiledPattern = Pattern.compile(pattern);
			Matcher matcher = compiledPattern.matcher(fileName);
			if (matcher.find()) {
				fileName = fileName.replaceAll(pattern, "");
			}
			final String rndchars = RandomStringUtils.randomAlphanumeric(8);
			if (fileName.indexOf(".") > 0) {
				newFileName = fileName.substring(0, fileName.lastIndexOf("."));
				newFileName += "_" + batchId + "_" + rndchars;
			}
			FileInput fileInput = new FileInput();
			commonDao.saveAPILog(methodName, "URTF","File Initiated : " +newFileName , CommonUtil.nullCheck(createdBy).toString());
			// Entity call for File_Input table
			fileInput = commonDao.getEntityById(FileInput.class, Long.valueOf(fileInputId));
			fileInput.setUploadFileName(newFileName);
			fileInput.setIsFileUploadInProgress(0);
			fileInput.setUpdatedBy(createdBy);
			fileInput.setUpdatedOn(new Date());
			commonDao.saveFileInputData(fileInput); // Saving into File_Input table
			batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.FileUploadInitiated.getStatus(), batchId.toString(), FileStatusEnum.Batch.getStatus(), createdBy);
			final File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), escapeHtml(newFileName) + escapeHtml(".pdf"));
			commonDao.saveAPILog(methodName, "URTF","File Initiated with the result file name :  " +resultFile, CommonUtil.nullCheck(createdBy).toString());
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
			batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.UploadedToCapspay.getStatus(), batchId.toString(), FileStatusEnum.Batch.getStatus(), createdBy);
			commonDao.saveAPILog(methodName, "URTF","File uploaded to CapsPay : " +newFileName , CommonUtil.nullCheck(createdBy).toString());
			jsonVo.put("status", "Success");
			jsonVo.put("msg", "Files uploaded successfully for BatchId " + batchId);
			ClientUserEmailDto clientUserEmailDto = new ClientUserEmailDto();
			if(batchId!=null && iteration==0) {
				clientUserEmailDto = timecardDao.getBatchDetailsForClientAdmin(batchId,createdBy);
				if(clientUserEmailDto!=null) {
					subject = "Payroll uploaded on external portal for " + batchId;
					msg.append("Hello,\n\nThe client administrator for project " + clientUserEmailDto.getProjectName() + " has uploaded payroll for following batch").append("\n\n");
					msg.append("Client: " + clientUserEmailDto.getClientName()).append("\n\n");
					msg.append("Client ID: " + clientUserEmailDto.getClientId()).append("\n\n");
					msg.append("Batch Submitted By: " + clientUserEmailDto.getUserId()).append("\n\n");
					msg.append("Batch Description: " + clientUserEmailDto.getBatchDescription()).append("\n\n");
					msg.append("Batch Number: " + batchId).append("\n\n");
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
			    ReadableByteChannel chh = Channels.newChannel(linkFile.openStream());
			    File resFile = new File(directory,fileCreate.getUploadFileName() + ".pdf");
				FileOutputStream fos = new FileOutputStream(resFile);
				fos.getChannel().transferFrom(chh, 0, Long.MAX_VALUE);
				fos.close();
				chh.close();
			}
			if (filesList.size() > 0) {
			    zipFileName = "TCReview_"+batchId+"_"+ userId + "_" + DateTime.now().toString("yyyyMMddHHmmss") +".zip";
				String pattern = ".*[a-zA-Z].*";
				if(!zipFileName.matches(pattern)){
					throw new Exception("Invalid File name");
				}
				FileOutputStream fos = new FileOutputStream(escapeHtml(environment.getProperty("FILESERVER_OUTPATH")) + zipFileName);
				ZipOutputStream zos = new ZipOutputStream(fos);
				for (int i = 0; i < filesList.size(); i++) {
					String uploadFileName = filesList.get(i).getUploadFileName()+".pdf";
					File file = new File(directory, uploadFileName);
					// ZIP Creation
					CommonUtil.addReportsToZipFile(uploadFileName, file, zos);
					file.delete();
				}
				zos.close();
				fos.close();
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

	@RequestMapping(value = "/timecardController/saveUploadFileDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<Long> fileInputIds (@RequestBody Map<String, Object> requestData) throws Exception {
		List<Long> fileInputIds = new ArrayList<>();
		try {
			List<String> fileNames = (List<String>) requestData.get("fileNames");
			Long batchId = ((Number) requestData.get("batchId")).longValue();
			Integer userId = (Integer) requestData.get("userId");
			for ( String fileName : fileNames) {
				FileInput fileInput = new FileInput();
				fileName = escapeHtml(fileName);
				fileName = unescapeHtml(fileName);
				fileInput.setUploadFileName(fileName);
				fileInput.setBatchId(batchId);
				fileInput.setFileType(ReviewFileUploadUtilEnum.payrollInputType2.getStatus());
				fileInput.setIsFileUploadInProgress(1);
				fileInput.setIsReviewed(0);
				fileInput.setCreatedBy(userId);
				fileInput.setCreatedOn(new Date());
				fileInput.setIsDeleted(0);
				fileInput = commonDao.saveFileInputData(fileInput);
				fileInputIds.add(fileInput.getFileInputId());
			}
			return fileInputIds;
		} catch (Exception e) {
			commonDao.saveAPILog("saveUploadFileDetails", "Exception", "Exception in Class : "+ExceptionUtils.getStackTrace(e),null);
			throw new Exception("Error while saving file details");
		}
	}

	@RequestMapping(value = "/timecardController/getImportFileByBatchId", method = RequestMethod.POST,headers = "Accept=application/json")
		@ResponseBody
		public String getImportFileByBatchId(@RequestBody Map<String, Object> fileReference ) throws Exception {

			String methodName = new Throwable().getStackTrace()[0].getMethodName();
			String presignedUrl="";
			String referenceString = fileReference.get("importFileReference")+"";

			
			try {
              presignedUrl =  studioPlusOrganizationService.getPresinedURL(referenceString);
            if(presignedUrl == null || "".equals(presignedUrl)){
                commonDao.saveAPILog(methodName, "Exception", "Recieved empty presigned url from Studio+.",null);
                throw new Exception("File is not available in Studio+.");
         	   }
       		 } catch (Exception e) {
            commonDao.saveAPILog(methodName, "Exception", "Exception in Class : "+ExceptionUtils.getStackTrace(e),null);
                throw new Exception("Unable to import file from Studio+.");
      			  			}
			return presignedUrl;
	}

	@GetMapping(value = "/timecardController/getInheritMpApprovedStatus", produces = "application/json")
	@ApiOperation(
			value = "Get the Inherit MP Approved Status",
			notes = "Retrieves the inherited MP approved status for the specified batch ID."
	)
	public ApiResponse<InheritMpApprovedStatusDto> getInheritMpApprovedStatus(
			@ApiParam(value = "Batch ID (Required)", required = true)
			@RequestParam(name = "batchId") Integer batchId
	) throws Exception {
		ApiResponse<InheritMpApprovedStatusDto> response = new ApiResponse<>();

		// Validate batchId
		if (batchId == null || batchId <= 0) {
			throw CommonUtil.invalidParams;
		}

		try {
			InheritMpApprovedStatusDto result = timecardService.getInheritMpApprovedStatus(batchId);

			if (result == null) {
				response.setSuccess(false);
				response.setMessage(String.format("No MP inheritance data found for batchId %d.", batchId));
				return response;
			}

			response.setSuccess(true);
			response.setMessage(String.format("MP inheritance data found for batchId %d.", batchId));
			response.setData(result);
			return response;

		} catch (Exception e) {
			// Log the full stack trace
			commonDao.saveAPILog(
					"getInheritMpApprovedStatus",
					"Exception",
					ExceptionUtils.getStackTrace(e),
					batchId.toString()
			);

			response.setSuccess(false);

			// Clean and user-friendly error message
			String msg = e.getMessage();
			if (msg == null) {
				response.setMessage("Inherit MP Approved Status data not found.");
			} else if (msg.toLowerCase().contains("exception")) {
				response.setMessage("Internal Server Error");
			} else {
				response.setMessage(msg);
			}

			return response;
		}
	}
}
