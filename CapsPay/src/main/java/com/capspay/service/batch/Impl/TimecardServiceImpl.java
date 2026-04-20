package com.capspay.service.batch.Impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.controller.common.CommonController;
import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dao.system.WorkZoneDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.*;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.client.IpcpResponseDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.combo.SagTypeDto;
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.common.PayrollInputCrewTimecardDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.CoordinatorDataDto;
import com.capspay.dto.projects.ETCProjectAdminDataDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.HomeStateDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.ImportTimecardMessageDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.Note;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileReferenceVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.setup.ContractUnionScheduleService;
import com.capspay.service.timecard.*;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.utils.*;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.export.ooxml.JRDocxExporter;
import net.sf.jasperreports.engine.util.JRLoader;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.util.EntityUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.io.File;
import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.sql.Clob;
import java.sql.SQLException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.atomic.AtomicReference;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.*;
import static com.capspay.utils.HtgConstants.HOMESTATE;

@Service("timecardService")
@Transactional
public class TimecardServiceImpl extends TimecardReportServiceImpl implements TimecardService {

	private static final Logger logger = LoggerFactory.getLogger(TimecardServiceImpl.class);

	@Autowired
	TimecardDao timecardDao;

	@Autowired
	HourTimecardDao hourTimecardDao;

	@Autowired
	private ProjectEmployeeDao projectEmployeeDao;

	@Autowired
	private ClientEmployeeDao clientEmployeeDao;

	@Autowired
	private CrewTimecardService crewTimecardService;

	@Autowired
	private EorEmployeeDao eorEmployeeDao;

	@Autowired
	private BatchDao batchDao;

	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	NoteDao noteDao;
	
	@Autowired
	ProjectLocationDao projectLocationDao;
	
	@Autowired
	TimecardMessageDao timecardMsgeDao;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;
	
	@Autowired
	SubmitReportDao submitReportDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	CommonController commonController;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	FringeDao fringeDao;

	@Autowired
	FringeService fringeService;

	@Autowired
	TimecardIoService timecardIoService;

	@Autowired
	ContractUnionDao contractUnionDao;

	@Autowired
	HourTimecardController hourTimecardController;

	@Autowired
	ContractUnionScheduleService contractUnionScheduleService;

	@Autowired
	TimecardService timecardService;

	@Autowired
	HourTimecardService hourTimecardService;

	@Autowired
	HtgDeductionService htgDeductionService;

	@Autowired
	TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@Autowired
	WorkZoneDao workZoneDao;

	@Autowired
	WorkStatusDao workStatusDao;

	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize, String filter) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsList");
		try {
			List<TimecardDto> tcList = new ArrayList<TimecardDto>();
			StringBuilder filterParams = getFilterParams(filter);
			tcList = timecardDao.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filterParams.toString());
			return tcList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	private StringBuilder getFilterParams(String filterParam) {

		StringBuilder filterParams = new StringBuilder();

		if (filterParam != null && !filterParam.isEmpty()) {

			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);

			for (Filter filter : filterList) {
				if ("lastName".equals(filter.getProperty())) {
					filterParams.append(" AND lastName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("firstName".equals(filter.getProperty())) {
					filterParams.append(" AND firstName LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("ssn".equals(filter.getProperty())) {
					filterParams.append(" AND ssn LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("unions".equals(filter.getProperty())) {
					filterParams.append(" AND unions LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("occupationCode".equals(filter.getProperty())) {
					filterParams.append(" AND occupationCode LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("jobTitle".equals(filter.getProperty())) {
					filterParams.append(" AND jobTitle LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("timecardHeaderId".equals(filter.getProperty())) {
					filterParams.append(" AND timecardHeaderId LIKE '%" ).append(filter.getValue()).append("%'");
				}else if ("clientEmployeeAlternateID".equals(filter.getProperty())) {
					filterParams.append(" AND clientEmployeeAlternateID LIKE '%" ).append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);
		}
		return filterParams;
	}

	@Override
	public TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardHeaderDetails batchId : "+batchId);
		try {
			TimecardDto timecardDto = new TimecardDto();
			//  get Batch Status
			TimecardHeaderDetailsDto timecardHeaderDetailsDto = timecardDao.getTimecardStatus(batchId, isClientUser);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setBatchId(batchId);
				timecardDto.setBatchStatus(timecardHeaderDetailsDto.getBatchStatus());
				timecardDto.setProcessStatus(timecardHeaderDetailsDto.getProcessStatus());
				timecardDto.setDueDate(timecardHeaderDetailsDto.getDueDate());
				timecardDto.setCreatedDate(timecardHeaderDetailsDto.getCreatedDate());
				timecardDto.setBatchType(timecardHeaderDetailsDto.getBatchType());
				timecardDto.setIsChecksPrinted(timecardHeaderDetailsDto.getIsChecksPrinted());
				timecardDto.setBatchAdjustedFrom(timecardHeaderDetailsDto.getBatchAdjustedFrom());
				timecardDto.setBatchAdjustedTo(timecardHeaderDetailsDto.getBatchAdjustedTo());
				if (timecardHeaderDetailsDto.getReportAuditId() != null) {
					timecardDto.setReportAuditId(timecardHeaderDetailsDto.getReportAuditId());
				}
				timecardDto.setOfficeId(timecardHeaderDetailsDto.getOfficeId());
				timecardDto.setOfficeInvoiceId(timecardHeaderDetailsDto.getOfficeInvoiceId());
				timecardDto.setIsEtcBatch(timecardHeaderDetailsDto.getIsEtcBatch());
				timecardDto.setIsReviewed(timecardHeaderDetailsDto.getIsReviewed());
				timecardDto.setInvoiceGroupId(timecardHeaderDetailsDto.getInvoiceGroupId());
				timecardDto.setIsPensionAdjustment(timecardHeaderDetailsDto.getIsPensionAdjustment());
				timecardDto.setPayrollSourceId(timecardHeaderDetailsDto.getPayrollSourceId());
				timecardDto.setTimecardPayrollSource(timecardHeaderDetailsDto.getPayrollSource());
				// Batch totals
				timecardDto.setTimecardCount(timecardHeaderDetailsDto.getTimecardCount());
				timecardDto.setBatchTotalGross(timecardHeaderDetailsDto.getBatchTotalGross());
				timecardDto.setBatchTotalEstimatedGross(timecardHeaderDetailsDto.getBatchTotalEstimatedGross());
				//  Count of Flags and Errors
				timecardDto.setBatchFlaggedCount(timecardHeaderDetailsDto.getBatchFlaggedCount());
				timecardDto.setBatchErrorCount(timecardHeaderDetailsDto.getBatchErrorCount());
				timecardDto.setImportFileReference(timecardHeaderDetailsDto.getImportFileReference());
                timecardDto.setExpectedTimecardGross(timecardHeaderDetailsDto.getExpectedTimecardGross());
                timecardDto.setExpectedTimecardCount(timecardHeaderDetailsDto.getExpectedTimecardCount());
				Integer warningCount = hourTimecardDao.getDistinctWarningTimecardCount(batchId);


				/*Integer warningMessagesCount = 0;
				for (Long timecardHeaderId : timecardHeaderIds) {
					Integer messagesCount = 0;
					List<ImportTimecardMessageDto> importTimecardMessageDtos = hourTimecardDao.getHourTimecardIssues(timecardHeaderId);
					if (importTimecardMessageDtos != null) {
						if (importTimecardMessageDtos.size() > 0) {
							for (ImportTimecardMessageDto importTimecardMessageDto : importTimecardMessageDtos) {
								if (importTimecardMessageDto.getSeverity() != null && importTimecardMessageDto.getSeverity().equalsIgnoreCase("W") && importTimecardMessageDto.getIsResolved() == 0) {
									if (messagesCount < 1)
										messagesCount++;
								}
							}
						}
					}
					warningMessagesCount += messagesCount;
				}*/
				timecardDto.setBatchWarningCount(warningCount);
			}
			return timecardDto;
		} catch (Exception e) {
			commonDao.saveAPILog("getTimecardHeaderDetails", "Exception", ExceptionUtils.getStackTrace(e), null);
			throw e;
		}
	}

	@Override
	public TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action, String text) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Update Batch Process :"+action, "Update Batch :"+batchStatus+"|"+batchId,updateUser.toString());
		TimecardDto timecardDto = new TimecardDto();
		Note note = new Note();
		try {
			Batch batch = getEntityById(Batch.class, batchId);
			 if (action.equalsIgnoreCase("Approve") || action.equalsIgnoreCase("approveF")) {
				// Fee only batches approval
				if (batch.getBatchStatus().equalsIgnoreCase("Open") || batch.getBatchStatus().equalsIgnoreCase("Submitted")) {
					if("".equals(CommonUtil.nullCheck(batch.getArrivalDate())) || "".equals(CommonUtil.nullCheck(batch.getArrivalTime()))){
						timecardDto.setErrorMessage("Cannot approve batch. Batch cannot be empty for Submitted Date and Time OR Arrival Date and Time fields");
					}
					timecardDao.approveBatch(batchId, updateUser);
				} else if (batch.getBatchStatus().equalsIgnoreCase("Approved")) {
					timecardDto.setErrorMessage("Approved");
				}
			} else if (action.equalsIgnoreCase("submit") || action.equalsIgnoreCase("submitC")) {
				// Submit to CAPS (Received by CAPS)
				timecardDao.submitBatch(batchId, updateUser);
				timecardDao.updateSubmittedDateInBatch(batchId);
				// send email
				if (action.equalsIgnoreCase("submit") || action.equalsIgnoreCase("submitC")) {
					sendMail(batchId, "submit", EMPTY_STRING);
				}
				
			} else if (action.equalsIgnoreCase("submitF")) {
				//Received by CAPS
				timecardDao.submitInternalBatch(batchId, updateUser);
				timecardDao.updateSubmittedDateInBatch(batchId);
			}else if (action.equalsIgnoreCase("complete") || action.equalsIgnoreCase("completeF")) {
				timecardDao.completeBatch(batchId, updateUser);
				timecardDao.updateSubmittedDateInBatch(batchId);
				// send mail
				sendMail(batchId, "complete", EMPTY_STRING);
				
			} else if (action.equalsIgnoreCase("reviewBatch")) {
				timecardDao.reviewBatch(batchId, updateUser);
			} else if (action.equalsIgnoreCase("ReOpen") || action.equalsIgnoreCase("reopenApp")) {
				// Reopen Approved Batch
				commonDao.saveAPILog(methodName, "Reopen Batch", "ReOpen Batch :"+batchId,updateUser.toString());
				timecardDao.reOpenBatch(batchId, updateUser);
			} else if ((FileStatusEnum.Cancelled+EMPTY_STRING).equalsIgnoreCase(action)|| (FileStatusEnum.ApproveC+EMPTY_STRING).equalsIgnoreCase(action)) {
				// Reopen Cancelled Batch
				commonDao.saveAPILog(methodName, "Reopen Cancelled Batch", "Cancelled Batch :"+batchId,updateUser.toString());
				timecardDao.reOpenBatch(batchId, updateUser);
				automationTimecardService.updatedReviewLogForBatchFiles(batchId, FileStatusEnum.Cancelled.getStatus(), updateUser);
				timecardDao.reOpenCancelledBatch(batchId, updateUser);
				String packageTrackingId = getPayrollSourcePackageId(batchId);
				commonDao.saveAPILog(methodName, "Reopen Cancelled Batch", "cancelledTimecardReview :"+packageTrackingId,updateUser.toString());
	            cancelledTimecardReview(packageTrackingId,batchId, updateUser);
			} else if (action.equalsIgnoreCase("reject")) {
				if (batch.getIsEtcBatch() == 1) {
					String subject = EMPTY_STRING;
					StringBuilder message = new StringBuilder();
					String toAddresses = EMPTY_STRING;
					String ccAddresses = EMPTY_STRING;
					List<ETCProjectAdminDataDto> list = timecardDao.rejectEtcBatch(batchId, updateUser);
					if (list != null && !list.isEmpty()) {
						for (ETCProjectAdminDataDto coordinator : list) {
							if (StringUtils.isNotBlank(toAddresses)) {
								toAddresses = toAddresses.concat(STR_COMMA);
							} else {
								toAddresses = EMPTY_STRING;
							}
							if (coordinator.getProjectadminemail() != null
									&& !(coordinator.getProjectadminemail().isEmpty())) {
								toAddresses = toAddresses.concat(coordinator.getProjectadminemail());
							}
						}
						message.append("Hi,\n\n"
								).append( "Batch " ).append( batchId ).append( " has been rejected by your CAPS Coordinator and has been reopened in ETC so changes can be made. Please login to ETC, make the necessary changes and re-submit to CAPS. \n\n");

						if (list.get(0).getSubject() != null && !(list.get(0).getSubject().isEmpty())) {
							subject = "Batch " + batchId + " is now ReOpen " + list.get(0).getSubject();
							if(list.get(0).getSubject().equalsIgnoreCase("in DEV")) {
								message.append( "https://dev-etc.capspayroll.com/ETC/Batch/View/").append(list.get(0).getEtcBatchId()).append(" \n\n");
							}
							else if(list.get(0).getSubject().equalsIgnoreCase("in TEST")) {
								message.append( "https://qa-etc.capspayroll.com/ETC/Batch/View/").append(list.get(0).getEtcBatchId()).append(" \n\n");
							}
							else {
								message.append( "https://etc-stg.capspayroll.com/ETC/Batch/View/").append(list.get(0).getEtcBatchId()).append(" \n\n");
							}
						} else {
							subject = "Batch " + batchId + " is now ReOpen ";
							message.append( "https://etc.capspayroll.com/ETC/Batch/View/").append(list.get(0).getEtcBatchId()).append(" \n\n");						
						}
						message.append( "Thank You \n"
								).append( "Your CAPS Team  " );
					emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
					timecardDto.setBatchStatus("Rejected");
					}
				} else {
					timecardDao.rejectBatch(batchId, updateUser);
					timecardDto.setBatchStatus("Open");
					sendMail(batchId, "reject", text);
				}
				note.setDeleted(0);
				note.setNote(text);
				note.setParentTable("BAT");
				note.setUpdateCount(0);
				note.setUpdateUser(updateUser);
				note.setUpdateDatetime(new Date());
				note.setParentKey(batchId);
				note.setIsShowOnInvoice(0);
				noteDao.saveOrUpdateNote(note);
			}
			//update review log here
			try{
				List<Integer> fileInputIds=batchDao.getFileInputIds(batchId);
				for(Integer fiID:fileInputIds) {
					batchDao.saveFileReviewLog(fiID, action, String.valueOf(batchId), "Batch", updateUser);
				}
			}catch(Exception e){
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			return timecardDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}


	private void sendMail(Long batchId, String action, String reason) {
		
		String subject = EMPTY_STRING;
		String message = EMPTY_STRING;
		String toAddresses = EMPTY_STRING;
		String ccAddresses = EMPTY_STRING;
		
		List<CoordinatorDataDto> clientcoordinators = new ArrayList<CoordinatorDataDto>();
		
		ClientUserEmailDto clientUserEmailDto = new ClientUserEmailDto();
		clientUserEmailDto = timecardDao.getBatchDetails(batchId);
		toAddresses = clientUserEmailDto.getClientEmail();
		
		if (action.equals("complete")) {
			// both Client user and project User will get emails
			ccAddresses = clientUserEmailDto.getProjectEmail();
			subject = "CapsPay Batch " + batchId + " is now Completed";
			message = "CapsPay Batch " + batchId + " is now Completed. This batch is for Client: " + clientUserEmailDto.getClientName() + ", Project: " + clientUserEmailDto.getProjectName();
		} else if (action.equals("submit")) {
			// Only Client User will get email
			subject = "CapsPay Batch " + batchId + " is now Submitted";
			message = "CapsPay Batch " + batchId + " is now Submitted. This batch is for Client: " + clientUserEmailDto.getClientName() + ", Project: " + clientUserEmailDto.getProjectName();
		} else if (action.equals("reject")) {
			// Client User and client Coordinators will get email
			clientcoordinators = projectLocationDao.getClientCoOrdinatorEmailsByProjectId(clientUserEmailDto.getProjectId());
			
			if (clientcoordinators != null && !clientcoordinators.isEmpty()) {
				for (CoordinatorDataDto coordinator : clientcoordinators) {
					if (StringUtils.isNotBlank(toAddresses)) {
						toAddresses = toAddresses.concat(STR_COMMA);
					} else {
						toAddresses = EMPTY_STRING;
					}
					toAddresses = toAddresses.concat(coordinator.getClientCoOrdinaterEmail());
				}
			}
			subject = "CapsPay Batch " + batchId + " is now Open";
			message = "CapsPay Batch " + batchId + " is now Open. This batch is for Client: " + clientUserEmailDto.getClientName() + ", Project: " + clientUserEmailDto.getProjectName() +" \n" + "\n" +
					  "CAPS have rejected the batch for this reason: " + " \n" + reason;
		}
		
		emailService.sendEmail(toAddresses, ccAddresses, subject, message);
	}

	@Override
	public TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden, String source) throws Exception {
		logger.info("TimecardServiceImpl -> deleteTimecards");
		TimecardDto timecardDto = new TimecardDto();
		Integer isDeleted = 0;
		isDeleted = timecardDao.deleteTimecards(updateUser, timecardHeaderIds, isOverriden);
		if (isDeleted != null && isDeleted == 1) {
			timecardDto.setErrorMessage("deleted");
		} else {
			timecardDto.setErrorMessage("Cannot be deleted");
		}
		List<Long> timCardIdList = Arrays.stream(timecardHeaderIds.split(","))
				.map(s -> Long.parseLong(s.replaceAll("'", "").trim()))
				.collect(Collectors.toList());
		Long timecardHeaderId = null;
		if (!CapsPayOneSource.equalsIgnoreCase(source)) {
			for (Long timeCard : timCardIdList) {
				if(LongUtils.isNullOrZero(timecardHeaderId) && LongUtils.isPositive(timeCard)) {
					timecardHeaderId = timeCard;
				}
				TimecardEventDto timecardEventDto = new TimecardEventDto(timeCard);
				timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.DELETE);
			}
			TimecardHeader timecardHeaderById = timecardDao.getTimecardHeaderById(timecardHeaderId);
			BatchEventDto batchEventDto = new BatchEventDto(timecardHeaderById.getBatchId());
			batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
		}
		return timecardDto;
	}

	@Override
	public List<OccupationcodeComboDto> getOccupationCodeList(Integer projectEmployeeId) throws Exception {
		logger.info("TimecardServiceImpl -> getOccupationCodeList");
		return timecardDao.getOccupationCodeList(projectEmployeeId);
	}

	@Override
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser, Integer contractUnionScheduleOccupationId, String employeeName, String ssnn) throws Exception {
		logger.info("TimecardServiceImpl -> saveOrUpdateProjectEmployeeDetails");
		try {

			timecardDao.updateExistingMessagesForTimecard(timecardHeaderId);

			timecardDao.updateTchOccupation(occupationId, updateUser, timecardHeaderId);
			List<GrossDto> grossList = crewTimecardDao.getTimecardGrossList(timecardHeaderId);
			if (grossList != null && !grossList.isEmpty()) {
				for (GrossDto grossDto : grossList) {
					TimecardGross timecardGross = null;
					timecardGross = getEntityById(TimecardGross.class, grossDto.getTimecardGrossId());
					timecardGross.setOccupationId(occupationId);
					timecardGross.setContractUnionScheduleOccupationId(contractUnionScheduleOccupationId);
					hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
				}
			}

			List<CrewTimecardDayDto> crewTimecardDayDtoList = crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
			if (crewTimecardDayDtoList != null && !crewTimecardDayDtoList.isEmpty()) {
				for (CrewTimecardDayDto timecardDayObj: crewTimecardDayDtoList) {
					TimecardDay timecardDay = new TimecardDay();
					timecardDay = getEntityById(TimecardDay.class, timecardDayObj.getTimecardDayId());
					timecardDay.setOccupationId(occupationId);
					timecardDay.setContractUnionScheduleOccupationId(contractUnionScheduleOccupationId);
					hourTimecardDao.saveOrUpdateTimecardDay(timecardDay);
				}
			}
			List<CrewTimecardHeaderDto> crewTimecardDtoList = timecardDao.checkJobTitleExpiryForHourCard(timecardHeaderId);

			if(crewTimecardDtoList != null && !crewTimecardDtoList.isEmpty()) {
				for(CrewTimecardHeaderDto crewTimecardHeaderDto : crewTimecardDtoList) {
					if(crewTimecardHeaderDto.getJobTitle() != null && crewTimecardHeaderDto.getWorkStartDate() != null) {
						String message = "";
						if(crewTimecardHeaderDto.getWorkStartDate().equalsIgnoreCase(crewTimecardHeaderDto.getWorkEndDate())) {
							message =  "Job title "+ crewTimecardHeaderDto.getJobTitle()+" on "+crewTimecardHeaderDto.getWorkStartDate()+" is expired. Please select another job title";
						} else {
							message = "Job title "+ crewTimecardHeaderDto.getJobTitle()+" on "+crewTimecardHeaderDto.getWorkStartDate()+" to "+crewTimecardHeaderDto.getWorkEndDate()+" is expired. Please select another job title";
						}

						TimecardMessage timecardMessage = new TimecardMessage();
						timecardMessage.setBatchId(batchId);
						timecardMessage.setComputeMessage(employeeName + " - " + message);
						timecardMessage.setTimecardHeaderId(timecardHeaderId);
						timecardMessage.setSSN(ssnn);
						timecardMessage.setSeverity("E");
						timecardMessage.setUpdateUser(updateUser);
						timecardMessage.setIsDeleted(0);
						timecardMessage.setCreatedOn(DateUtil.getFullDate());
						timecardMessage.setProcessType("HTG");
						timecardMsgeDao.insertTimecardMessageData( timecardMessage);

						// Updating TimeCard Status to ERRORED
						TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
						timecardPaidGrossHeaderDto.setTimecardHeaderId(timecardHeaderId);
						timecardPaidGrossHeaderDto.setUpdateUser(updateUser);
						timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, 5);
					}
				}
			} else {
				if (timecardHeaderId != null) {
					Integer messagesCheck = 0;
					List<ImportTimecardMessageDto> importTimecardMessageDtos = hourTimecardDao.getHourTimecardIssues(timecardHeaderId);
					if (importTimecardMessageDtos != null) {
						if (importTimecardMessageDtos.size() > 0) {
							for (ImportTimecardMessageDto importTimecardMessageDto : importTimecardMessageDtos) {
								if (importTimecardMessageDto.getSeverity() != null && importTimecardMessageDto.getSeverity().equalsIgnoreCase("E") && importTimecardMessageDto.getIsResolved() == 0) {
									messagesCheck = 1;
									break;
								}
							}
						}
					}
					if (messagesCheck != 1) {
						TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderId);
						timecardHeader.setStatus(null);
						timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
					}
				}
			}
			timecardEventProducerFPSProxy.sendEvent(new TimecardEventDto(timecardHeaderId), ActionType.UPDATE);
			TimecardHeader timecardHeaderById = timecardDao.getTimecardHeaderById(timecardHeaderId);
			BatchEventDto batchEventDto = new BatchEventDto(timecardHeaderById.getBatchId());
			batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public Map<String, String> generateTcReport(Map<String, String> parameters) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"generateTcReport", "TimecardServiceImpl -> generateTcReport STARTS",null);
		logger.info("TimecardServiceImpl -> generateTcReport");
		try {
			Map<String, String> result = new HashMap<String, String>();
			ReportComboDto report = new ReportComboDto();
			report.setReportName((String) parameters.get("reportName"));
			report.setFileName(report.getReportName());
			report.setIsTcReport(1);
			report.setIsCrystal(0);
			report.setIsKodakReport(0);
			commonDao.saveAPILog(methodName,"generateTcReport", "Parameters to build jasper report : "+CommonUtil.convertObjectToStr(report),null);
			result = buildJasperReport(report, parameters);
			commonDao.saveAPILog(methodName,"generateTcReport", "Result : "+CommonUtil.convertObjectToStr(result),null);
			commonDao.saveAPILog(methodName,"generateTcReport", "TimecardServiceImpl -> generateTcReport ENDS",null);
			return result;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName,"generateTcReport", "Generating report failed due to : "+e.getMessage(),null);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional(readOnly = true)
	public Map<String, String> generateBatchEntryAuditReport(Map<String, Object> parameters) throws Exception {
		logger.info("TimecardServiceImpl -> generateBatchEntryAuditReport");
		try {
			ReportComboDto report = new ReportComboDto();
			report.setReportName((String) parameters.get("reportName"));
			return buildBatchEntryAuditReport(report, parameters);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	@Transactional(readOnly = true)
	public byte[] generateTcReportForEtc(Map<String, String> parameters) throws Exception {
		logger.info("TimecardServiceImpl -> generateTcReportForEtc");
		try {
			ReportComboDto report = new ReportComboDto();
			report.setReportName((String) parameters.get("reportName"));
			report.setFileName(report.getReportName());
			report.setIsTcReport(1);
			report.setIsCrystal(0);
			report.setIsKodakReport(0);
			byte[] jsReport = buildJasperReportForEtc(report, parameters);
			logger.info("Jasper report has generated");
			return jsReport;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional(readOnly = true)
	public Map<String, String> auditReport(int batchId, int isOnlyFlagged) throws Exception {
		logger.info("TimecardServiceImpl -> auditReport");
		try {
			Map<String, String> parameters = new HashMap<String, String>();
			ReportComboDto report = new ReportComboDto();
			report.setReportName("caps_batch_audit");
			report.setFileName(report.getReportName());
			parameters.put("batch_key", String.valueOf(batchId));
			parameters.put("only_flagged", String.valueOf(isOnlyFlagged));
			return buildJasperReport(report, parameters);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	
	/**
	 *  This method matches timecards to EOR employee. update new project employee to all relative tables  
	 * @param eorId
	 * @param timecardHeaderId
	 * @param projectEmployeeId
	 * @param clientEmployeeId
	 * @param newEorEmployeeId
	 * @param updateUser
	 * @return
	 * @throws Exception
	 */
	@Override
	public String matchEorEmployeeToTimecard(int eorId, Long batchId, Long timecardHeaderId, Integer projectEmployeeId,
			Integer clientEmployeeId, Integer newEorEmployeeId, Integer updateUser, Integer clientId) throws Exception {
		logger.info("TimecardServiceImpl -> matchEorEmployeeToTimecard");
		try {
			ProjectEmployeeDto oldProjectEmployeeDto = null;
			Integer newClientEmployeeId = null;
			Integer newProjectEmployeeId = null;
			ClientEmployeeDto newClientEmployeeDto = null;
			EorEmployeeDataDto newEorEmployeeDto = null;
		
			List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeDao.getProjectEmployeeOccupationList(projectEmployeeId);
			oldProjectEmployeeDto = projectEmployeeDao.getProjectEmployeeById(projectEmployeeId);
			
			newEorEmployeeDto = eorEmployeeDao.getEorEmployeeDataDetails(eorId, newEorEmployeeId, clientId).get(0);
			newClientEmployeeDto = clientEmployeeDao.getClientEmployeeByClientIdAndEorEmployeeId(oldProjectEmployeeDto.getClientId(), newEorEmployeeId);
			
			if (newClientEmployeeDto == null) {
				
				// Create both client employee and project employee
				newClientEmployeeDto = new ClientEmployeeDto();
				ClientEmployee newClientEmployee = new ClientEmployee();
				newClientEmployee.setAmEmployeeNumber(newEorEmployeeDto.getSsn());
				newClientEmployee.setClientId(oldProjectEmployeeDto.getClientId());
				newClientEmployee.setDeleted(0);
				newClientEmployee.setEmail(newEorEmployeeDto.getEmail());
				newClientEmployee.setEorEmployeeId(newEorEmployeeId);
				newClientEmployee.setFirstName(newEorEmployeeDto.getFirstName());
				newClientEmployee.setIsCorpInd(newEorEmployeeDto.getEorEmployeeCorporationId() != null ? 1 : 0);
				newClientEmployee.setLastName(newEorEmployeeDto.getLastName());
				newClientEmployee.setSscn(newEorEmployeeDto.getSsn());
				newClientEmployee.setSutaState(newEorEmployeeDto.getW4FederalSuiState());
				newClientEmployee.setUpdateCount(0);
				newClientEmployee.setUpdateDatetime(new Date());
				newClientEmployee.setUpdateUser(updateUser);
				newClientEmployee.setClientEmployeeId(null);
				newClientEmployee.setSource(ApplicationConstants.MATCH);
				newClientEmployee.setClientEmployeeAlternateId(newEorEmployeeDto.getClientEmployeeAlternateID());
				newClientEmployee = clientEmployeeDao.saveOrUpdateClientEmployee(newClientEmployee);
				/*Map<String, Object> input = new HashMap<String, Object>();
				input.put("client_employee_id", newClientEmployee.getClientEmployeeId().longValue());
				input.put("userId", newClientEmployee.getUpdateUser());
				input.put("action", "Add");
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});*/
				newClientEmployeeId = newClientEmployee.getClientEmployeeId();
				// create only Project Employee and all occupations
				newProjectEmployeeId = createProjectAndOccupations(newClientEmployeeId, oldProjectEmployeeDto, projectEmployeeOccupationList, updateUser);
				
			} else {
				newClientEmployeeId = newClientEmployeeDto.getClientEmployeeId();
				// Load project employee for the same contract, union
				newProjectEmployeeId = projectEmployeeDao.getProjectEmployeeIdByContractId(oldProjectEmployeeDto.getProjectId(), newClientEmployeeId, oldProjectEmployeeDto.getContractId(), 
						oldProjectEmployeeDto.getContractUnionId(), oldProjectEmployeeDto.getContractUnionScheduleId());
				
				if (newProjectEmployeeId == null || newProjectEmployeeId == 0) {
					// create only Project Employee and all occupations
					newProjectEmployeeId = createProjectAndOccupations(newClientEmployeeId, oldProjectEmployeeDto, projectEmployeeOccupationList, updateUser);
				} else {

					// TODO: check occupation already exists for this project employee
				}
			}
			projectEmployeeDao.matchNewEmployee(batchId, projectEmployeeId, oldProjectEmployeeDto.getClientEmployeeId(), newProjectEmployeeId, timecardHeaderId, updateUser);
			// CPY-4353: Auto-update homestate location after match
			try {
				autoUpdateHomestateAfterMatch(timecardHeaderId, oldProjectEmployeeDto.getProjectId(), newEorEmployeeId, updateUser);
			} catch (Exception e) {
				logger.error("CPY-4353 homestate auto-update failed for timecardHeaderId: " + timecardHeaderId + " - " + e.getMessage());
			}
			// #18350 - TEAM:Recalculate fringes in Match functionality
			Integer recalculateFringes = fringeDao.calculateFringesFor401k(newEorEmployeeId, timecardHeaderId);
			if (CommonUtil.nullCheck(recalculateFringes)== 1) {
				fringeService.calculateTimeCardFringes(timecardHeaderId, updateUser, true, true);
				timecardIoService.updatePayCodes(timecardHeaderId, batchId);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return "Success";
	}

	private void autoUpdateHomestateAfterMatch(Long timecardHeaderId, Integer projectId, Integer newEorEmployeeId, Integer updateUser) throws Exception {
		List<ImportTimecardMessageDto> timecardIssues = hourTimecardDao.getHourTimecardIssues(timecardHeaderId);
		List<ImportTimecardMessageDto> homestateErrors = timecardIssues.stream()
				.filter(msg -> CommonUtil.nullCheck(msg.getIsResolved()) == 0
						&& msg.getMessage() != null
						&& msg.getMessage().toLowerCase().contains("home state"))
				.collect(Collectors.toList());

		if (homestateErrors.isEmpty()) {
			return;
		}

		HomeStateDto homeStateDto = new HomeStateDto();
		homeStateDto.setProjectId(projectId);
		homeStateDto.setEorEmployeeId(newEorEmployeeId);
		homeStateDto = hourTimecardService.validateHomeState(homeStateDto);

		if (homeStateDto.getIsError() == 0) {
			timecardDao.updateHomestateLocationAfterMatch(timecardHeaderId, homeStateDto.getLocationId(),
					homeStateDto.getProjectLocationId(), homeStateDto.getState(), updateUser);
			homestateErrors.forEach(err -> err.setUpdateUser(updateUser));
			hourTimecardService.resolveHourtimecardErrors(homestateErrors);
		}
	}

	private Integer createProjectAndOccupations(Integer newClientEmployeeId, ProjectEmployeeDto oldProjectEmployeeDto, List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList, Integer updateUser) throws Exception {
		Integer newProjectEmployeeId = null;
		// create only Project Employee
		ProjectEmployee newProjectEmployee = new ProjectEmployee();
		oldProjectEmployeeDto.setUpdateDatetime(DateUtil.getFullDate());
		
		BeanUtils.copyProperties(newProjectEmployee, oldProjectEmployeeDto);
		newProjectEmployee.setProjectEmployeeId(null);
		newProjectEmployee.setClientEmployeeId(newClientEmployeeId);
		newProjectEmployee.setUpdateCount(0);
		newProjectEmployee.setUpdateUser(updateUser);
		newProjectEmployee.setDepartmentId(null);
		newProjectEmployee.setDeleted(0);
		if (newProjectEmployee.getHireLocationId() == null || newProjectEmployee.getHireLocationId() == 0) {
			newProjectEmployee.setHireLocationId(null);
		}
		newProjectEmployee.setSource("MATCH");
		newProjectEmployee = projectEmployeeDao.saveOrUpdateProjectEmployee(newProjectEmployee);
		newProjectEmployeeId = newProjectEmployee.getProjectEmployeeId();
		Map<String, Object> input = new HashMap<String, Object>();
		input.put("proj_employee_id", newProjectEmployee.getProjectEmployeeId().longValue());
		input.put("userId", newProjectEmployee.getUpdateUser());
		input.put("action", "Add");
		CompletableFuture.runAsync(() -> {
			try {
				payrollModificationsNotifierDao.payrollModificationsNotifier(input);
			} catch (Exception e) {
				logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			}
		});
		// Create all occupations
		for (ProjectEmployeeOccupationDto projectEmployeeOccupationDto : projectEmployeeOccupationList) {
			ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
			projectEmployeeOccupationDto.setUpdateDatetime(DateUtil.getFullDate());
			
			BeanUtils.copyProperties(projectEmployeeOccupation, projectEmployeeOccupationDto);
			projectEmployeeOccupation.setProjectEmployeeId(newProjectEmployeeId);
			projectEmployeeOccupation.setOccupationId(null);
			projectEmployeeOccupation.setUpdateCount(0);
			projectEmployeeOccupation.setUpdateUser(updateUser);
			projectEmployeeDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
		}
		
		return newProjectEmployeeId;
	}

	public void checkAndRemoveUnusedClientAndProjectEmployee(Integer updateUser, Integer oldProjectEmployeeId, Integer oldClientEmployeeId) {
		String projectEmployeeBatches = projectEmployeeDao.checkEmployeeInUse(oldProjectEmployeeId);
		if (projectEmployeeBatches.trim().isEmpty()) {
			projectEmployeeDao.deleteEmProjectEmployeeByPrimaryKey(oldProjectEmployeeId, updateUser);
			if (!clientEmployeeDao.checkClientEmployeeInUse(oldClientEmployeeId)) {
				clientEmployeeDao.deleteClientEmployeeById(oldClientEmployeeId);
			}
		}
	}

	@Override
	public String moveTimecardsToOtherBatch(String timecardHeaderIds, Long sourceBatchId, Long targetBatchId, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> moveTimecardsToOtherBatch");
		SagTypeDto sagType = new SagTypeDto();
		String message = EMPTY_STRING;

		try {
			// Checking whether SAG or not - Cannot copy SAG to CREW or vice
			// virsa
			sagType = timecardDao.checkHavingSagTimecards(targetBatchId, sourceBatchId);

			if (sagType.getIsSourceSag() != sagType.getIsTargetSag()) {
				
				String cards = (sagType.getIsSourceSag() == 1) ? "SAG" : "CREW";
				String batch = (sagType.getIsTargetSag() == 1) ? "SAG" : "CREW";
				message = "You cannot move " + cards + " cards to a " + batch + " batch.";



			}else {
				timecardDao.moveTimecardsToOtherBatch(timecardHeaderIds, targetBatchId, updateUser);
			}
			
			return message;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override

	public List<BatchComboDto> getTargetBatchList(Integer isClientUser,Integer projectId, String batchType, Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getTargetBatchList");
		return timecardDao.getTargetBatchList(isClientUser, projectId, batchType, batchId);
	}

	@Override
	public void changeLocation(String timecardHeaderIds, Integer targetLocationId, Integer targetProjectLocationId, String targetWorkState, Integer updateUser) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("TimecardServiceImpl -> changeLocation");
		timecardDao.changeLocation(timecardHeaderIds, targetLocationId, targetProjectLocationId, targetWorkState, updateUser);
		Long firstTimecardHeaderId = null;
		try {
			if (StringUtils.isNotEmpty(timecardHeaderIds)) {
				for (String timecardHeaderId : timecardHeaderIds.split(",")) {
					long headerId = Long.parseLong(timecardHeaderId.replace("'", "").trim());
					timecardEventProducerFPSProxy.sendEvent(new TimecardEventDto(headerId), ActionType.UPDATE);
					if (LongUtils.isNullOrZero(firstTimecardHeaderId) && LongUtils.isPositive(headerId)) {
						firstTimecardHeaderId = headerId;
					}
				}
				TimecardHeader timecardHeaderById = timecardDao.getTimecardHeaderById(firstTimecardHeaderId);
				BatchEventDto batchEventDto = new BatchEventDto(timecardHeaderById.getBatchId());
				batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Exception", "Exception in Class : " + ExceptionUtils.getStackTrace(e), updateUser + "");
		}
	}

	@Override
	public List<LookupEmployeeData> getLookupEmployeeSearchList(final String sscn, String lastName, String firstName, final Integer projectId, int isVenue) throws Exception {
		logger.info("TimecardServiceImpl -> getLookupEmployeeSearchList");
		try {
			List<LookupEmployeeData> lookupEmployeeList = new ArrayList<LookupEmployeeData>();
			List<LookupEmployeeData> resultLookupEmployeeList = new ArrayList<LookupEmployeeData>();
			int returnedRows = 0;
			firstName = firstName + PERCENT;
			lastName = lastName + PERCENT;
			lookupEmployeeList = timecardDao.getLookupEmployeeSearchList(sscn, lastName, firstName, projectId, isVenue);

			if (lookupEmployeeList != null) {
				for (LookupEmployeeData lookupEmployeeDto : lookupEmployeeList) {
					if (returnedRows > 0 && !projectId.equals(lookupEmployeeDto.getProjectId()) && lookupEmployeeDto.getIsDifferentProject() == 0) {
						break;
					}
					if (!projectId.equals(lookupEmployeeDto.getProjectId()) && returnedRows == 0) {
						lookupEmployeeDto.setIsDifferentProject(1);
					}
					resultLookupEmployeeList.add(lookupEmployeeDto);
					returnedRows++;
				}
			}
			return resultLookupEmployeeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public void saveOrUpdateLookupEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser, Integer contractId, Integer unionLocalId, Integer eorEmployeeId, Integer timecardTypeId, Integer isSickTimeAccrual) throws Exception {
		logger.info("TimecardServiceImpl -> saveOrUpdateLookupEmployeeDetails");

		TimecardHeader timecardHeader = new TimecardHeader();
		
		Batch batchDefaults = new Batch();
		batchDefaults = getEntityById(Batch.class, batchId);
		
		ProjectEmployeeOccupation occupation = new ProjectEmployeeOccupation();
		occupation = getEntityById(ProjectEmployeeOccupation.class, occupationId);
		
		// Batch defaults
		timecardHeader.setBatchId(batchId);
		timecardHeader.setStartOfWeek(batchDefaults.getWorkStartDate());
		timecardHeader.setIsCfwtExempt(batchDefaults.getIsCfwtExempt());
		timecardHeader.setCheckMemo(null);
		timecardHeader.setProjectLocationId(batchDefaults.getProjectLocationId());
		timecardHeader.setLocationId(batchDefaults.getLocationId());
		timecardHeader.setTimecardTypeId(timecardTypeId);
		timecardHeader.setPayRate(occupation.getPayRate());
		timecardHeader.setGuaranteeDays(occupation.getGuaranteeDays());
		timecardHeader.setRateUnit(occupation.getRateUnits());
		timecardHeader.setHourlyPayRate(occupation.getHourlyPayRate());
		timecardHeader.setHourlyOTRate(occupation.getHourlyOTRate());
		timecardHeader.setIsPayPremiumOT(occupation.getIsPayPremiumOT());
		timecardHeader.setOtPremiumBasedOn(occupation.getPayPremiumOTBasedOn());
		timecardHeader.setGuaranteeHours(occupation.getGuaranteeHours());
		
		timecardHeader.setProjectEmployeeId(projectEmployeeId);
		timecardHeader.setOccupationId(occupationId);
		timecardHeader.setCheckMemo(checkMemo);
		timecardHeader.setUpdateUser(updateUser);
		timecardHeader.setUpdateDatetime(new Date());
		timecardHeader.setIsFlagged(0);
		timecardHeader.setDeleted(0);
		timecardHeader.setUpdateCount(0);
		timecardHeader.setCreatedBy(updateUser);
		timecardHeader.setContractId(contractId);
		timecardHeader.setUnionLocalId(unionLocalId);
		timecardHeader.setEorEmployeeId(eorEmployeeId);
		timecardHeader.setCalcError(0);
		timecardHeader.setIsNoPension(0);
		timecardHeader.setIsSickTimeAccrual(isSickTimeAccrual);
		
		if (timecardHeader.getTimecardHeaderId() == null || timecardHeader.getTimecardHeaderId() == 0) {
			timecardHeader.setTimecardHeaderId(null);
		}
		if (timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0) {
			timecardHeader.setClientProductionJobNumberId(null);
		}
		if (timecardHeader.getContractId() == null || timecardHeader.getContractId() == 0) {
			timecardHeader.setContractId(null);
		}
		if (timecardHeader.getLocationId() == null || timecardHeader.getLocationId() == 0) {
			timecardHeader.setLocationId(null);
		}
		if (timecardHeader.getOccupationId() == null || timecardHeader.getOccupationId() == 0) {
			timecardHeader.setOccupationId(null);
		}
		if (timecardHeader.getProjectEmployeeId() == null || timecardHeader.getProjectEmployeeId() == 0) {
			timecardHeader.setProjectEmployeeId(null);
		}
		if (timecardHeader.getProjectLocationId() == null || timecardHeader.getProjectLocationId() == 0) {
			timecardHeader.setProjectLocationId(null);
		}
		if (timecardHeader.getUnionLocalId() == null || timecardHeader.getUnionLocalId() == 0) {
			timecardHeader.setUnionLocalId(null);
		}
		if (timecardHeader.getBatchId() == null || timecardHeader.getBatchId() == 0) {
			timecardHeader.setBatchId(null);
		}
		if (timecardHeader.getEorEmployeeId() == null || timecardHeader.getEorEmployeeId() == 0) {
			timecardHeader.setEorEmployeeId(null);
		}
		if (timecardHeader.getPrevTypeCardTypeId() == null || timecardHeader.getPrevTypeCardTypeId() == 0) {
			timecardHeader.setPrevTypeCardTypeId(null);
		}
		if (timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0) {
			timecardHeader.setTimecardHeaderAdjustedFromId(null);
		}
		if (timecardHeader.getTimecardTypeId() == null || timecardHeader.getTimecardTypeId() == 0) {
			timecardHeader.setTimecardTypeId(null);
		}
		timecardHeader.setCreateDatetime(new Date());
		timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
	}

	/*
	 * (non-Javadoc)
	 * 
	 * @see
	 * com.capspay.service.batch.TimecardService#computeBatch(java.lang.Long,
	 * java.lang.Integer, java.lang.Boolean)
	 */

	@Override
	public List<CrewTimecardHeaderDto> getCrewTimecardDtoList(Long batchId, Integer userId, Boolean onlyFlaggedTc) throws Exception {
		List<CrewTimecardHeaderDto> crewTimecardDtoList = new ArrayList<CrewTimecardHeaderDto>();
		try {
			String batchStatus = batchDao.getBatchStatus(batchId);
			if (batchStatus.equals("Open") || batchStatus.equals("Submitted") || batchStatus.equals("Completed-ING")) {
				crewTimecardDtoList = crewTimecardDao.getCrewTimecardHeaderDetailListByBatch(batchId);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return crewTimecardDtoList;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void processCrewTimecard(Integer userId, CrewTimecardHeaderDto crewTimecardDto) throws Exception, ParseException, IllegalAccessException, InvocationTargetException {
		crewTimecardDto.setUpdateUser(userId);
		crewTimecardDto = crewTimecardService.processCrewTimecardHeaderDetail(crewTimecardDto.getTimecardHeaderId(), "CREW", crewTimecardDto, false);
		if ((crewTimecardDto.getProjectLocationId() != null && crewTimecardDto.getProjectLocationId() > 0) && (crewTimecardDto.getGeocode() == null || crewTimecardDto.getGeocode().trim().isEmpty())) {
			String geocode = projectLocationDao.getGeoCodeByProjectLocationId(crewTimecardDto.getProjectLocationId());
			crewTimecardDto.setGeocode(geocode);
		}
		for (CrewTimecardDayDto crewTimecardDayDto : crewTimecardDto.getTimecardDayList()) {
			if (crewTimecardDayDto.getProjectLocationId() > 0 && (crewTimecardDayDto.getGeocode() == null || crewTimecardDayDto.getGeocode().trim().isEmpty())) {
				String geocode = projectLocationDao.getGeoCodeByProjectLocationId(crewTimecardDayDto.getProjectLocationId());
				crewTimecardDayDto.setGeocode(geocode);
			} 
			if (crewTimecardDayDto.getLocationCode() != null && crewTimecardDayDto.getLocationCode().equals(HOMESTATE)) {
				crewTimecardDto.setIsHomeState(1);
			}
		}
	}

	@Override
	public void updateBatchStatus(Long batchId, Integer updateUserId, String batchStatus) {
		logger.info("TimecardServiceImpl -> updateBatchStatus" + batchId);
		try {
			batchDao.updateBatchStatus(batchId, batchStatus, updateUserId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId, Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getMessagesOrWarnings");
		try {
			return timecardDao.getMessagesOrWarnings(invoiceGroupId, batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<TimeCardMessageDto> getErrorsListForBatch(Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getErrorsListForBatch");
		try {
			return timecardDao.getErrorsListForBatch(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void insertHtgMessages(List<TimeCardMessageDto> timecardMessageList) throws Exception {
		logger.info("TimecardServiceImpl -> insertHtgMessages");
		TimecardMessage timecardMessage = new TimecardMessage();
		for (TimeCardMessageDto timecardMessageDto : timecardMessageList) {
			BeanUtils.copyProperties(timecardMessage, timecardMessageDto);
			timecardMessage.setIsDeleted(0);
			timecardMessage.setCreatedOn(DateUtil.getFullDate());
			timecardMsgeDao.insertTimecardMessageData(timecardMessage);
		}
	}
	
	// For Batch Entry Audit Report
	@Override
	public Integer getTimecardsWithNullEorEmployee(Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsWithNullEorEmployee");
		try {
			return timecardDao.getTimecardsWithNullEorEmployee(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ApproveBatchDto> approveBatch(Long batchId, Integer userId) {
		logger.info("TimecardServiceImpl -> approveBatch");
		//#10647 To update Payroll source for only ETC batches
		timecardDao.updatePayrollSourceForETCBatch(batchId);
		List<ApproveBatchDto> errorList = new ArrayList<ApproveBatchDto>();
		errorList = timecardDao.getBatchErrors(batchId);
		Integer errorCount =0;
		for(ApproveBatchDto errors : errorList) {
			if(errors != null && (errors.getIsWarning()== null || errors.getIsWarning()==0)) {
				errorCount =1;
			}
		}
		if (errorList == null || errorList.isEmpty() || errorCount == 0) {
			timecardDao.approveBatch(batchId, userId);
			BatchEventDto dto = new BatchEventDto(batchId);
			batchEventProducerFPSProxy.sendEvent(dto, ActionType.UPDATE);
		}
		return errorList;
	}
	
	@Override
	public List<EorEmployeeCloneSSNListDto> ssnCloneTimecardSearch(Integer eorId, String sscn,Integer clientId) throws Exception {
		logger.info("TimecardServiceImpl -> ssnCloneTimecardSearch");
		List<EorEmployeeCloneSSNListDto> eorEmployeeCloneSSNList = new ArrayList<EorEmployeeCloneSSNListDto>();
		List<EorEmployeeCloneSSNListDto> eorEmployeeSSNForCloneList = new ArrayList<EorEmployeeCloneSSNListDto>();
		eorEmployeeCloneSSNList = timecardDao.getSSNListForCloneTimecards(sscn, eorId);
		if (eorEmployeeCloneSSNList != null) {
			for (EorEmployeeCloneSSNListDto eorEmployeeSSN : eorEmployeeCloneSSNList) {
				List<EorEmployeeSearchDto> employeeSearchDto = eorEmployeeDao.getEorEmployeeSearchByParams(eorId, "SSN", eorEmployeeSSN.getSscn(), 0, 100, "lastName asc", 1,clientId);
				EorEmployeeCloneSSNListDto eorEmployeeSSNCloneDto = new EorEmployeeCloneSSNListDto();
				eorEmployeeSSNCloneDto.setSscn(eorEmployeeSSN.getSscn());
				eorEmployeeSSNCloneDto.setIsMatch(eorEmployeeSSN.getIsMatch());
				eorEmployeeSSNCloneDto.setClientId(eorEmployeeSSN.getClientId());
				eorEmployeeSSNCloneDto.setEorEmployeeSearchDto(employeeSearchDto);
				eorEmployeeSSNForCloneList.add(eorEmployeeSSNCloneDto);
			}
		}
		return eorEmployeeSSNForCloneList;
	}

	@Override
	public List<TimecardHeader> cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> cloneTimecards");

		// Call DAO to clone timecards and get the list of cloned timecards
		List<TimecardHeader> clonedTimecards = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);


		return clonedTimecards;
	}

	@Override
	public Integer getHomePlanContract(Integer unionlocalId, Integer eorEmployeeId) throws Exception {
		return timecardDao.getHomePlanContract(unionlocalId,eorEmployeeId);
	}

	@Override
	public Integer isHomePlanContract(Integer contractId) throws Exception {
		return timecardDao.isHomePlanContract(contractId);
	}
	
	@Override
	public String getBatchStatus(Long batchId) throws Exception {
		return this.batchDao.getBatchStatus(batchId);
	}

	@Override
	public String getPreSignedURLByFileID(String fileId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Authentication", "File ID :"+fileId,"");
		AuthResponse authResponse = authenticate("getPreSignedURLByFileID");
		if(authResponse == null || authResponse.getAccessToken() == null) {
			throw new AuthenticationException();
		}
		Map<String, String> headers = new HashMap<String,String>();
		commonDao.saveAPILog(methodName, "pre-signed url get call", "File ID :"+fileId,"");
		try {
			headers.put("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID") );
			headers.put("Authorization", "Bearer " + URLEncoder.encode(authResponse.getAccessToken()));
			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("IPCP_BASE_URL") + URLConstants.GET_IPCP_PRE_SIGNED_URL + "?incomingFileDetailId="+fileId + "&expirationHours=24", headers);
			if(httpResponse == null) {
				throw new Exception("IPCP: presignedurl get call response is null");
			}else if(httpResponse.getStatusLine().getStatusCode() != 200) {
				commonDao.saveAPILog(methodName, "get call Status", "File ID :"+fileId+" Status: "+httpResponse.getStatusLine().getStatusCode()+" Reason: "+httpResponse.getStatusLine().getReasonPhrase(),"");
				throw new Exception("IPCP: presignedurl get call failed with the reason "+httpResponse.getStatusLine().getReasonPhrase());
			}
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper();

			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			FileReferenceVO FileReferenceVO = objectMapper.readValue(responseEntity.getContent(), FileReferenceVO.class);			
			commonDao.saveAPILog(methodName, "End", "return results"+FileReferenceVO.getResult(),"");
			return FileReferenceVO.getResult();
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Exception", "Error occurred in API :"+ e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(),"");
			throw e;
		}
	
	}
	
	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	@Override

	public  AuthResponse authenticate(String requestedBy) throws Exception {
		AuthResponse authResponse = commonController.getIPCPAuthToken(requestedBy);
		return authResponse;
	}

	@Override
	public String getPayrollSourcePackageId(Long batchId) throws Exception {
		return timecardDao.getPayrollSourcePackageId(batchId);
	}
	@Override
	public Integer validateBatch(Long batchId) 
	{
		logger.info("TimecardServiceImpl -> validateBatch" + batchId);
		return batchDao.validateBatch(batchId);
	}

	@Override
	public List<FileInputDto> getTcReviewBatchFileReferenceId(Long batchId) {
		logger.info("TimecardServiceImpl -> getTcReviewBatchFileReferenceId");
		return timecardDao.getTcReviewBatchFileReferenceId(batchId);
	}
	
	@Override
	public String cancelledTimecardReview(String packageTrackingId,Long batchId,Integer updateUser) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Cancelled TimecardReview", "Package TrackingID :"+packageTrackingId,updateUser.toString());
		AuthResponse authResponse = authenticate("cancelledTimecardReview");
		if(authResponse == null || authResponse.getAccessToken() == null) {
			throw new AuthenticationException();
		}
		String url = environment.getProperty("IPCP_BASE_URL") + URLConstants.CANCELLATION_CALL_FOR_IPCP; 
		IpcpResponseDto responseDetails=null;
		ObjectMapper objectMapper=CommonUtil.mapper;
		try {
			CloseableHttpClient client = HttpClients.createDefault();
			HttpPost httpPost = new HttpPost(url);
			httpPost.setHeader("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID"));
			httpPost.setHeader("Accept", "*/*");
	        httpPost.setHeader("Content-type", "application/json");
			httpPost.addHeader("Authorization", "Bearer " + URLEncoder.encode(authResponse.getAccessToken()));
			
			JSONObject jsonObj = new JSONObject();
			jsonObj.put("packageTrackingId", packageTrackingId);
			logger.info("cancellation request to IPCP is "+jsonObj.toString());
	        httpPost.setEntity(new StringEntity(jsonObj.toString()));
	        commonDao.saveAPILog(methodName, "Cancelled TimecardReview", "Cancellation Call To IPCP  :"+packageTrackingId,updateUser.toString());
	        CloseableHttpResponse response = client.execute(httpPost);
			if(response.getStatusLine().getStatusCode() == 200) {
				if(response.getEntity()!=null) {
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					responseDetails=objectMapper.readValue(EntityUtils.toString(response.getEntity()), IpcpResponseDto.class);	
				}
				automationTimecardService.updatedReviewLogForBatchFiles(batchId, "Cancellation Call To IPCP Success", updateUser);
				return responseDetails.getResult().getResponseMessage();
				
			} else {
				automationTimecardService.updatedReviewLogForBatchFiles(batchId, "Cancellation Call To IPCP Failed", updateUser);
				commonDao.saveAPILog(methodName, "Cancelled TimecardReview","IPCP Cancellation Process Failed, with status code "+ response.getStatusLine().getStatusCode(),updateUser.toString());
				return ("IPCP Cancellation Process Failed, with status code "+ response.getStatusLine().getStatusCode());				
				//throw new Exception(response.getStatusLine().getStatusCode()+"|"+response.getStatusLine().getReasonPhrase());
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Cancelled TimecardReview","Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(),updateUser.toString());
			throw e;
		}	
	}
	
	@Override
	public List<TimeCardMessageDto> getWarningListForBatch(Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getWarningListForBatch");
		try {
			return timecardDao.getWarningListForBatch(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public void processSelectTcrReport(Map<String, String> resultMap, Map<String, String> parameter) throws Exception {
		SubmitReportAuditDto auditRow = new SubmitReportAuditDto();
		File resultFile = null;
		String reportName=resultMap.get("reportName"), fileName="";
		if(Integer.parseInt(parameter.get("only_flagged"))==1 && Integer.parseInt(parameter.get("only_having_notes"))==1) {
			fileName=parameter.get("clientName")+"_"+parameter.get("projectName")+"_NOTES FLAGGED TCR_"+parameter.get("batch_key");
			auditRow.setFileName(fileName);
		}else if(Integer.parseInt(parameter.get("only_having_notes"))==1) {
			fileName=parameter.get("clientName")+"_"+parameter.get("projectName")+"_NOTES TCR_"+parameter.get("batch_key");
			auditRow.setFileName(fileName);
		}else if(Integer.parseInt(parameter.get("only_flagged"))==1) {
			fileName=parameter.get("clientName")+"_"+parameter.get("projectName")+"_FLAGGED TCR_"+parameter.get("batch_key");
			auditRow.setFileName(fileName);
		}else {
			fileName=parameter.get("clientName")+"_"+parameter.get("projectName")+"_TCR_"+parameter.get("batch_key");
			auditRow.setFileName(fileName);
		}
		auditRow.setFileExt("jprint");
		fileName = this.validateFilename(fileName);
		try {
			if(resultMap.containsKey("ERROR") && resultMap.get("ERROR") != null) {
				throw new Exception();
			}
			
			if(reportName.startsWith("caps_tc_batch")) {
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), reportName);
				if (jprintFile.exists() && jprintFile.canRead() && jprintFile.length() != 0) {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), fileName+".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
					logger.error(resultFile.getAbsolutePath());
					System.out.println(resultFile.getAbsolutePath());
				} else {
					// Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
					resultFile=new File("InvalidFile/path");
				}
			}
			StudioPlusFileUploadDto fileUploadDto = new StudioPlusFileUploadDto();
			fileUploadDto.setClientId(Integer.parseInt(parameter.get("clientId")));
			fileUploadDto.setProjectId(Integer.parseInt(parameter.get("projectId")));
			fileUploadDto.setSource("Batch");
			fileUploadDto.setSourceId(Integer.parseInt(parameter.get("batch_key")));
			fileUploadDto.setUploadType("Pre-Invoice");
			fileUploadDto.setFileName(fileName);
			fileUploadDto.setFileExtension(".pdf");
			studioPlusOrganizationService.uploadFileProcess(fileUploadDto);
			
			
		} catch (Exception e) {
			throw new Exception("Error while uploading file");
		}
		//return "{'success': true, 'msg': 'File uploded successfully'}";
	}
	
	@Override
	public void processUploadNotes(Map<String, String> resultMap, Map<String, String> parameter) throws Exception {
		SubmitReportAuditDto auditRow = new SubmitReportAuditDto();
		String fileName="";
		
		fileName = parameter.get("clientName")+"_"+parameter.get("projectName")+"_NOTES REPORT_"+parameter.get("batchId");
		fileName = this.validateFilename(fileName);
		auditRow = submitReportDao.getSubmitAuditRowById(Integer.parseInt(resultMap.get("reportAuditId")));
		
		
		try {
			File jPrintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), auditRow.getFileName()+ ".jprint");
			if (jPrintFile.exists() && jPrintFile.canRead() && jPrintFile.length() != 0) {
				
				JasperPrint resultFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + auditRow.getFileName()+ ".jprint");
				JRDocxExporter exporter = new JRDocxExporter();

				exporter.setExporterInput(new SimpleExporterInput(resultFile));
				exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(environment.getProperty("FILESERVER_OUTPATH") + fileName + ".docx"));
				exporter.exportReport();
				
				StudioPlusFileUploadDto fileUploadDto = new StudioPlusFileUploadDto();
				fileUploadDto.setClientId(Integer.parseInt(parameter.get("clientId")));
				fileUploadDto.setProjectId(Integer.parseInt(parameter.get("projectId")));
				fileUploadDto.setSource("Batch");
				fileUploadDto.setSourceId(Integer.parseInt(parameter.get("batchId")));
				fileUploadDto.setUploadType("Pre-Invoice");
				fileUploadDto.setFileName(fileName);
				fileUploadDto.setFileExtension(ApplicationConstants.STR_PERIOD + auditRow.getFileExt());
				studioPlusOrganizationService.uploadFileProcess(fileUploadDto);
			}else {
				jPrintFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				throw new Exception("Notes Report not found");
			}
		}catch (Exception e) {
			throw new Exception("Error while uploading file");
		}	
	}	
	
	@Override
	public String getBatchTypeByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "PensionOnly", "getBatchType",null);
	try {
		return this.batchDao.getBatchTypeByInvoiceGroupId(invoiceGroupId) ;
	}catch(Exception e) {
			commonDao.saveAPILog(methodName, "PensionOnly", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
		throw new Exception("methodName : "+methodName+" - Exception occured in retrieving batchType");
		}
	}
	@Override
	public String validateFilename(String filename) throws Exception {
		String validFilename = filename;
		if(validFilename != null) {
	        Pattern pattern = Pattern.compile(Valid_Name_Pattern);
	        Matcher matcher = pattern.matcher(validFilename);
	        validFilename = matcher.find() ? validFilename.replaceAll(Valid_Name_Pattern, " ").trim().replaceAll("\\s+", " ") : validFilename;
	        if(validFilename.isEmpty() || validFilename == null) {
	        	throw new Exception(Validated_Filename_Empty);
	        }
		}else {
			throw new Exception(Filename_Empty);
		}	
        return validFilename;
	}

	@Override
	public String getBatchTypeByBatchId(Long batchId) throws Exception {
		return this.batchDao.getBatchTypeByBatchId(batchId) ;
	}
	
	@Override
	public String validateMoveTimecards(Long targetBatchId, Long sourceBatchId, List<Long> timecardHeaderIds) {
		Map<String, Integer> result = new HashMap<String, Integer>();
		StringBuilder timecards = new StringBuilder();
		for (int i = 0; i < timecardHeaderIds.size(); i++) {
			timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", ".concat(timecardHeaderIds.get(i).toString()));
		}
		result = timecardDao.isBatchesValid(targetBatchId, sourceBatchId, timecards.toString());

		Integer isTargetBatchIdValid = result.get("targetBatch");
		Integer isSourceBatchIdValid = result.get("sourceBatch");
		Integer sourceTcCount = result.get("tcCount");
		Integer isSameProject = result.get("isSameProject");

		if (CommonUtil.nullCheck(isTargetBatchIdValid) == 0) {
			return "Target batch is not valid";
		}
		if (CommonUtil.nullCheck(isSourceBatchIdValid) == 0) {
			return "Source batch is not valid";
		}
		if (CommonUtil.nullCheck(isSameProject) == 0) {
			return "Source and target batch are in different projects";
		}
		if (timecardHeaderIds.size() != sourceTcCount) {
			return "The source batch does not contain all the timecards.";
		}
		return null;
	}

	@Override
	public String getTimcardDetails(Long timecardHeaderId) throws Exception {
		Integer tcOutputId = 1;
		Integer expenseOutputId = 2;
		ObjectMapper mapper = new ObjectMapper();
		Map<String, Object> result = new HashMap<String, Object>();
		List<Map<String, Object>> tcDetails = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> expenseLists = new ArrayList<Map<String, Object>>();
		tcDetails = timecardDao.getTimcardDetails(timecardHeaderId, tcOutputId);
		expenseLists = timecardDao.getTimcardDetails(timecardHeaderId, expenseOutputId);
        if((tcDetails==null || tcDetails.isEmpty()) && (expenseLists==null || expenseLists.isEmpty())) {
			return null;
		}
		List<Object> distExprnseDates = expenseLists.stream().map(o -> o.get("expenseDate")).distinct().collect(Collectors.toList());
		List<List<Map<String, Object>>> dateWiseExpenseList = new ArrayList<List<Map<String, Object>>>();
		for (Object date : distExprnseDates) {
			List<Map<String, Object>> distData = new ArrayList<Map<String, Object>>();
			for (Map<String, Object> expenseList : expenseLists) {
				if (date.equals(expenseList.get("expenseDate"))) {
					distData.add(expenseList);
				}
			}
			dateWiseExpenseList.add(distData);
		}
		List<Map<String, Object>> dateWiseExpenseResults = new ArrayList<Map<String, Object>>();
		for (List<Map<String, Object>> list : dateWiseExpenseList) {
			Map<String, Object> res = new LinkedHashMap<String, Object>();
			Object expenseDate = list!=null && !list.isEmpty() ? list.get(0).get("expenseDate"):null;
			res.put("expenseDate", expenseDate);
			for (Map<String, Object> ls : list) {
				ls.remove("expenseDate");
			}
			res.put("expenseDetails", list);
			dateWiseExpenseResults.add(res);
		}

		List<Object> distDates = tcDetails.stream().map(o -> o.get("workStartDate")).distinct().collect(Collectors.toList());
		List<List<Map<String, Object>>> dateWiseList = new ArrayList<List<Map<String, Object>>>(); 
		for(Object date : distDates) {
			List<Map<String, Object>> distData = new ArrayList<Map<String, Object>>();
			for(Map<String, Object> tcDetail : tcDetails) {
				if(date.equals(tcDetail.get("workStartDate"))){
					distData.add(tcDetail);
				}
			}
			dateWiseList.add(distData);
		}

		List<Map<String, Object>> dateWiseResults = new ArrayList<Map<String, Object>>();
		for(List<Map<String, Object>> list : dateWiseList) {
			Map<String, Object> res  = new HashMap<String, Object>();
			Object tcHeaderId=null,workStartDate=null,occCode=null;
			if(list!=null && !list.isEmpty()){
				tcHeaderId = list.get(0).get("timecardHeaderId");
				workStartDate  = list.get(0).get("workStartDate");
				occCode  = list.get(0).get("occCode");
			}
			res.put("timecardHeaderId", tcHeaderId);
			res.put("workStartDate", workStartDate);
			res.put("occCode", occCode);
			for(Map<String, Object> ls :list) {
				ls.remove("timecardHeaderId");
				ls.remove("workStartDate");
				ls.remove("occCode");
			}
			res.put("htgPayCodeDetails", list);
			dateWiseResults.add(res);
		}
		
		List<Object> distTcHeaderIds = dateWiseResults.stream().map(o -> o.get("timecardHeaderId")).distinct().collect(Collectors.toList());
		List<List<Map<String, Object>>> headerWiseList = new ArrayList<List<Map<String, Object>>>(); 
		for(Object tcHeaderId : distTcHeaderIds){
			List<Map<String, Object>> distData = new ArrayList<Map<String, Object>>();
			for(Map<String, Object> dateWiseResult : dateWiseResults) {
				if(tcHeaderId.equals(dateWiseResult.get("timecardHeaderId"))){
					distData.add(dateWiseResult);
				}
			}
			headerWiseList.add(distData);
		}
		List<Map<String, Object>> headerWiseResults = new ArrayList<Map<String, Object>>();
		for(List<Map<String, Object>> list : headerWiseList) {
			Map<String, Object> res  = new LinkedHashMap<String, Object>();
			Object tcHeaderId = list!=null && !list.isEmpty()? list.get(0).get("timecardHeaderId"):null;
			List<Map<String, Object>> finalList = list!=null && !list.isEmpty()? (List<Map<String, Object>>) list.get(0).get("htgPayCodeDetails") : null;
			Object laborTotal = finalList != null && !finalList.isEmpty() ? finalList.get(0).get("laborTotal") : null;
			Object nonLaborTotal = finalList != null && !finalList.isEmpty() ? finalList.get(0).get("nonLaborTotal") : null;
			Object grandTotal = finalList != null && !finalList.isEmpty() ? finalList.get(0).get("grandTotal") : null;
			res.put("timecardHeaderId", tcHeaderId);
			res.put("laborTotal", laborTotal);
			res.put("nonLaborTotal", nonLaborTotal);
			res.put("grandTotal", grandTotal);
			if (list!=null && !list.isEmpty()) {
				for (Map<String, Object> ls : list) {
					List<Map<String, Object>> htgList = ls != null && !ls.isEmpty() ? (List<Map<String, Object>>) ls.get("htgPayCodeDetails") : null;
					if(htgList!=null && !htgList.isEmpty()){
					for (Map<String, Object> htgLs : htgList) {
						if (htgLs.containsKey("laborTotal")) {
							htgLs.remove("laborTotal");
						}
						if (htgLs.containsKey("nonLaborTotal")) {
							htgLs.remove("nonLaborTotal");
						}
						if (htgLs.containsKey("grandTotal")) {
							htgLs.remove("grandTotal");
						}
					}
				    }
					ls.remove("timecardHeaderId");
				}
		    }
			res.put("timecardDayDetails", list);
			res.put("reimbursementDetails", dateWiseExpenseResults);
			headerWiseResults.add(res);
		}
		if(headerWiseResults!=null && !headerWiseResults.isEmpty()){
			result.put("timecardHeaderDetails", headerWiseResults);
		}
		String outResult = null;
		if(!result.isEmpty() && result.size()!=0){
			outResult =	mapper.writeValueAsString(result);
		}
		return outResult;
	}

	@Override
	public String getTimecardDetailsByBatchId(Long timecardHeaderId) throws Exception {
		Integer tcOutputId = 1;
		Integer expenseOutputId = 2;
		String batchStatus;
		Long batch;
		Integer isCalcError;
		String updatedOn;
		String updatedBy;
		String finalUpdatedOn;
		ObjectMapper mapper = new ObjectMapper();
		Map<String, Object> result = new HashMap<String, Object>();
		AtomicReference<String> results = new AtomicReference<>();
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");

		List<Map<String, Object>> tcDetails = new ArrayList<Map<String, Object>>();
		try {
			tcDetails = timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, tcOutputId);
			if(tcDetails.isEmpty()){
				throw new Exception("No Tc details avaliable");
			}
			List<Object> distTcHeaderIds = tcDetails.stream().map(o -> o.get("timecardHeaderId")).distinct().collect(Collectors.toList());
			List<PayrollInputCrewTimecardDto> timecards = new ArrayList<>();
			List<Map<String, Object>> finalTcDetails = tcDetails;
			batch =	 Long.parseLong(finalTcDetails.get(0).get("batchId").toString());
			batchStatus =  finalTcDetails.get(0).get("batchStatus").toString();
			updatedOn = finalTcDetails.get(0).get("updatedOn") == null ? null : finalTcDetails.get(0).get("updatedOn").toString();
			updatedBy = finalTcDetails.get(0).get("updatedBy") == null ? null : finalTcDetails.get(0).get("updatedBy").toString();
			if(updatedOn != null) {
				updatedOn = formatter.format(formatter.parse(updatedOn));
			}
			isCalcError = (Boolean) finalTcDetails.get(0).get("isCalcError") ? 1 :0;
			finalUpdatedOn = updatedOn;
			distTcHeaderIds.stream().forEach(tcHeaderId -> {
				List<Map<String, Object>> headerWise = new ArrayList<Map<String, Object>>();
				headerWise = finalTcDetails.stream().filter(o -> o.get("timecardHeaderId").equals(tcHeaderId)).collect(Collectors.toList());

				List<Map<String, Object>> expenseList;
				PayrollInputCrewTimecardDto timecard = new PayrollInputCrewTimecardDto();
				List<PayrollInputCrewTimecardDto.TimecardDetailsDto> timecardDetailsList = new ArrayList<>();
				PayrollInputCrewTimecardDto.EmployeeDto employee = new PayrollInputCrewTimecardDto.EmployeeDto();
				PayrollInputCrewTimecardDto.OccupationDto occupation = new PayrollInputCrewTimecardDto.OccupationDto();
				PayrollInputCrewTimecardDto.UnionDto union = new PayrollInputCrewTimecardDto.UnionDto();
				PayrollInputCrewTimecardDto.DealMemoDto dealMemo = new PayrollInputCrewTimecardDto.DealMemoDto();

				String negotiationRate = headerWise.get(0).get("negotiationRate") == null ? null : headerWise.get(0).get("negotiationRate").toString();
				String guaranteeHours = headerWise.get(0).get("guaranteeHours") == null ? null : headerWise.get(0).get("guaranteeHours").toString();

				timecard.setTimecardHeaderId(headerWise.get(0).get("timecardHeaderId") == null ? null : Long.parseLong(headerWise.get(0).get("timecardHeaderId").toString()));
				timecard.setHeaderItemId(headerWise.get(0).get("headerItemId") == null ? null : headerWise.get(0).get("headerItemId").toString());
				timecard.setTimecardType(headerWise.get(0).get("timecardType") == null ? null : headerWise.get(0).get("timecardType").toString());
				timecard.setStartOfWeek(headerWise.get(0).get("startOfWeek") == null ? null : headerWise.get(0).get("startOfWeek").toString());
				timecard.setProjectId(headerWise.get(0).get("projectId") == null ? null : Integer.parseInt(headerWise.get(0).get("projectId").toString()));
				timecard.setNotes(headerWise.get(0).get("notes") == null ? null : headerWise.get(0).get("notes").toString());
				timecard.setIsCfwtExempt(headerWise.get(0).get("isCfwtExempt") == null ? 0 : Boolean.valueOf(headerWise.get(0).get("isCfwtExempt").toString()) == true ? 1 : 0);
				timecard.setIsPayPremiumOt(headerWise.get(0).get("isPayPremiumOt") == null ? 0 : Boolean.valueOf(headerWise.get(0).get("isPayPremiumOt").toString()) == true ? 1 : 0);
				timecard.setProjectLocationId((headerWise.get(0).get("projectLocationId") == null || "0".equals(String.valueOf(headerWise.get(0).get("projectLocationId"))) ) ? null : Integer.parseInt(headerWise.get(0).get("projectLocationId").toString()));
				timecard.setRateUnit(headerWise.get(0).get("rateUnit") == null ? null : headerWise.get(0).get("rateUnit").toString());
				timecard.setGuaranteeDays((headerWise.get(0).get("guaranteeDays") == null  || "0".equals(String.valueOf(headerWise.get(0).get("guaranteeDays"))))  ? 0 : Integer.parseInt(headerWise.get(0).get("guaranteeDays").toString()));
				timecard.setHireLocationId((headerWise.get(0).get("hireLocationId") == null || "0".equals(String.valueOf(headerWise.get(0).get("hireLocationId")))) ? null : Integer.parseInt(headerWise.get(0).get("hireLocationId").toString()));
				timecard.setProjectLocationName(headerWise.get(0).get("projectLocationName") == null || String.valueOf(headerWise.get(0).get("projectLocationName")).isEmpty() ? null : headerWise.get(0).get("projectLocationName").toString());
				timecard.setHireLocationCode(headerWise.get(0).get("hireLocationCode") == null || String.valueOf(headerWise.get(0).get("hireLocationCode")).isEmpty() ? null : headerWise.get(0).get("hireLocationCode").toString());
				timecard.setHireLocationName(headerWise.get(0).get("hireLocationName") == null || String.valueOf(headerWise.get(0).get("hireLocationName")).isEmpty() ? null : headerWise.get(0).get("hireLocationName").toString());

				employee.setEorEmployeeId(headerWise.get(0).get("eorEmployeeId") == null ? null: Integer.parseInt(headerWise.get(0).get("eorEmployeeId").toString()));
				employee.setEorId(headerWise.get(0).get("eorId") == null ? null : Integer.parseInt(headerWise.get(0).get("eorId").toString()));
				employee.setEmployeeTypeId(headerWise.get(0).get("employeeTypeId") == null ? null : Integer.parseInt(headerWise.get(0).get("employeeTypeId").toString()));
				employee.setEmpType(headerWise.get(0).get("employeeType") == null ? null : headerWise.get(0).get("employeeType").toString());
				timecard.setEmployee(employee);

				occupation.setOccCode(headerWise.get(0).get("occCode") == null ? null : headerWise.get(0).get("occCode").toString());
				occupation.setOccDesc(headerWise.get(0).get("occDesc") == null ? null : headerWise.get(0).get("occDesc").toString());
				timecard.setOccupation(occupation);

				union.setUnionId(headerWise.get(0).get("unionId") == null ? null : headerWise.get(0).get("unionId").toString());
				union.setUnionLocalId(headerWise.get(0).get("unionLocalId") == null ? null : Integer.parseInt(headerWise.get(0).get("unionLocalId").toString()));
				union.setUnionDescription(headerWise.get(0).get("unionDescription") == null ? null : headerWise.get(0).get("unionDescription").toString());
				timecard.setUnion(union);

				dealMemo.setNegotiationRate((negotiationRate == null || negotiationRate.equals(BigDecimal.ZERO.setScale(2)+""))? null : new BigDecimal(negotiationRate));
				dealMemo.setGuaranteeHours((guaranteeHours == null || guaranteeHours.equals(BigDecimal.ZERO.setScale(2)+"")) ? null : new BigDecimal(guaranteeHours));
				timecard.setDealMemo(dealMemo);

				headerWise.stream().forEach(detail -> {
					PayrollInputCrewTimecardDto.TimecardDetailsDto timecardDetails = new PayrollInputCrewTimecardDto.TimecardDetailsDto();
					PayrollInputCrewTimecardDto.OccupationDto occDay = new PayrollInputCrewTimecardDto.OccupationDto();
					PayrollInputCrewTimecardDto.DealMemoDto dealDay = new PayrollInputCrewTimecardDto.DealMemoDto();

					String timeIn = detail.get("timeIn") == null? null : detail.get("timeIn").toString();
					String timeOut = detail.get("timeOut") == null ? null : detail.get("timeOut").toString();
					String meal1TimeIn = detail.get("meal1TimeIn") == null ? null : detail.get("meal1TimeIn").toString();
					String meal1TimeOut = detail.get("meal1TimeOut") == null ? null : detail.get("meal1TimeOut").toString();
					String meal2TimeIn = detail.get("meal2TimeIn") == null ? null : detail.get("meal2TimeIn").toString();
					String meal2TimeOut = detail.get("meal2TimeOut") == null ? null : detail.get("meal2TimeOut").toString();
					String unPaidTravelHoursFrom = detail.get("unPaidTravelHoursFrom") == null  ? null : detail.get("unPaidTravelHoursFrom").toString();
					String unPaidTravelHoursTo = detail.get("unPaidTravelHoursTo") == null ? null : detail.get("unPaidTravelHoursTo").toString();
					String dayGuaranteeHours = detail.get("dayGuaranteeHours") == null ? null : detail.get("dayGuaranteeHours").toString();
					String negotiationRate1 = detail.get("dayNegotiationRate") == null ? null : detail.get("dayNegotiationRate").toString();
					String travelHours = detail.get("travelHours") == null ? null : detail.get("travelHours").toString();
					String ndbIn = detail.get("ndbIn") == null ? null : detail.get("ndbIn").toString();
					String ndbOut = detail.get("ndbOut") == null ? null : detail.get("ndbOut").toString();

					timecardDetails.setTimecardDayId(detail.get("timecardDayId") == null ? null : Long.parseLong(detail.get("timecardDayId").toString()));
					timecardDetails.setTimecardHeaderId(detail.get("timecardHeaderId") == null ? null : Long.parseLong(detail.get("timecardHeaderId").toString()));
					timecardDetails.setGridDate(detail.get("gridDate") == null ? null : detail.get("gridDate").toString());
					timecardDetails.setIsHalfDay(detail.get("isHalfDay") == null ? 0 : Boolean.valueOf(detail.get("isHalfDay").toString()) == true ? 1 : 0);
					timecardDetails.setTimeIn(timeIn == null ? null : new BigDecimal(timeIn));
					timecardDetails.setIsNdb(detail.get("isNdb") == null ? 0 : Boolean.valueOf(detail.get("isNdb").toString()) == true ? 1 : 0);
					timecardDetails.setMeal1TimeIn(meal1TimeIn == null ? null : new BigDecimal(meal1TimeIn));
					timecardDetails.setMeal1TimeOut(meal1TimeOut == null ? null : new BigDecimal(meal1TimeOut));
					timecardDetails.setMeal2TimeIn(meal2TimeIn == null ? null : new BigDecimal(meal2TimeIn));
					timecardDetails.setMeal2TimeOut(meal2TimeOut == null ? null : new BigDecimal(meal2TimeOut));
					timecardDetails.setTimeOut(timeOut == null ? null : new BigDecimal(timeOut));
					timecardDetails.setTk1Value(detail.get("tk1Value") == null ? null : detail.get("tk1Value").toString());
					timecardDetails.setTk2Value(detail.get("tk2Value") == null ? null : detail.get("tk2Value").toString());
					timecardDetails.setTk3Value(detail.get("tk3Value") == null ? null : detail.get("tk3Value").toString());
					timecardDetails.setTk4Value(detail.get("tk4Value") == null ? null : detail.get("tk4Value").toString());
					timecardDetails.setTk5Value(detail.get("tk5Value") == null ? null : detail.get("tk5Value").toString());
					timecardDetails.setTk6Value(detail.get("tk6Value") == null ? null : detail.get("tk6Value").toString());
					timecardDetails.setTk7Value(detail.get("tk7Value") == null ? null : detail.get("tk7Value").toString());
					timecardDetails.setTk8Value(detail.get("tk8Value") == null ? null : detail.get("tk8Value").toString());
					timecardDetails.setTk9Value(detail.get("tk9Value") == null ? null : detail.get("tk9Value").toString());
					timecardDetails.setTk10Value(detail.get("tk10Value") == null ? null : detail.get("tk10Value").toString());
					timecardDetails.setProjectLocationId(detail.get("dayProjectLocationId") == null ? null : Integer.parseInt(detail.get("dayProjectLocationId").toString()));
					timecardDetails.setProjectLocationName(detail.get("dayProjectLocationName") == null ? null : detail.get("dayProjectLocationName").toString());
					timecardDetails.setWorkStatus(detail.get("workStatus") == null ? null : detail.get("workStatus").toString());
					timecardDetails.setWorkZone(detail.get("workZone") == null ? null : detail.get("workZone").toString());
					timecardDetails.setUnPaidTravelHoursFrom(unPaidTravelHoursFrom == null ? null : new BigDecimal(unPaidTravelHoursFrom));
					timecardDetails.setUnPaidTravelHoursTo(unPaidTravelHoursTo == null  ? null : new BigDecimal(unPaidTravelHoursTo));
					timecardDetails.setIsApplyGracePeriod1(detail.get("isApplyGracePeriod1") == null ? 0 : Boolean.valueOf(detail.get("isApplyGracePeriod1").toString()) == true ? 1 : 0);
					timecardDetails.setIsApplyWrapPeriod(detail.get("isApplyWrapPeriod") == null ? 0 : Boolean.valueOf(detail.get("isApplyWrapPeriod").toString()) == true ? 1 : 0);
					timecardDetails.setIsApplyGracePeriod2(detail.get("isApplyGracePeriod2") == null ? 0 : Boolean.valueOf(detail.get("isApplyGracePeriod2").toString()) == true ? 1 : 0);
					timecardDetails.setIsWalkingMeal1(detail.get("isWalkingMeal1") == null ? 0 : Boolean.valueOf(detail.get("isWalkingMeal1").toString()) == true ? 1 : 0);
					timecardDetails.setTravelHours(travelHours == null ? null : new BigDecimal(travelHours));
					timecardDetails.setNdbIn(ndbIn == null ? null : new BigDecimal(ndbIn));
					timecardDetails.setNdbOut(ndbOut == null ? null : new BigDecimal(ndbOut));
					timecardDetails.setIsWalkingMeal2(detail.get("isWalkingMeal2") == null ? 0 : Boolean.valueOf(detail.get("isWalkingMeal2").toString()) == true ? 1 : 0);
					timecardDetails.setIsHoliday(detail.get("isHoliday") == null ? 0 : Boolean.parseBoolean(detail.get("isHoliday").toString())  ? 1 : 0);
					occDay.setOccDesc(detail.get("dayOccDesc") == null ? null : detail.get("dayOccDesc").toString());
					occDay.setOccCode(detail.get("dayOccCode") == null ? null : detail.get("dayOccCode").toString());
					timecardDetails.setOccupation(occDay);

					dealDay.setGuaranteeHours(dayGuaranteeHours == null ? null : new BigDecimal(dayGuaranteeHours));
					dealDay.setNegotiationRate(negotiationRate1 == null ? null :  new BigDecimal(negotiationRate1));
					timecardDetails.setDealMemo(dealDay);
					timecardDetails.setOnProd(detail.get("isOnProd") == null ? 0 : Boolean.parseBoolean(detail.get("isOnProd").toString()) ? 1 : 0);

					//additional fields
					Optional.ofNullable(timecardDetails.getWorkZone())
							.filter(StringUtils::isNotEmpty)
							.map(workZone -> workZoneDao.getWorkZoneByProjectIdAndUnionIdAndWorkZone(timecard.getProjectId(), timecard.getUnion().getUnionId(), workZone))
							.filter(CollectionUtils::isNotEmpty)
							.map(list -> list.get(0))
							.map(WorkZoneDto::getWorkZoneId)
							.ifPresent(timecardDetails::setWorkZoneId);

					Optional.ofNullable(timecardDetails.getWorkStatus())
							.filter(StringUtils::isNotEmpty)
							.map(workStatus -> workStatusDao.getWorkStatusByProjectIdAndUnionIdAndWorkStatus(timecard.getProjectId(), timecard.getUnion().getUnionId(), 0, workStatus))
							.filter(CollectionUtils::isNotEmpty)
							.map(list -> list.get(0))
							.map(TCWorkStatusComboDto::getWorkStatusId)
							.ifPresent(timecardDetails::setWorkStatusId);
					timecardDetailsList.add(timecardDetails);
				});
				timecard.setTimecardDetails(timecardDetailsList);
				expenseList = timecardDao.getTimecardDetailsByBatchId(timecardHeaderId, expenseOutputId);
				if (!expenseList.isEmpty()) {
					List<PayrollInputCrewTimecardDto.ReimbursementDto> reimbursements = new ArrayList<>();
					expenseList.stream().forEach(expense -> {
						PayrollInputCrewTimecardDto.ReimbursementDto reimbursement = new PayrollInputCrewTimecardDto.ReimbursementDto();
						String expenseQuantity = expense.get("expenseQuantity") == null ? null : expense.get("expenseQuantity").toString();
						String expenseRate = expense.get("expenseRate") == null ? null : expense.get("expenseRate").toString();
						String expenseTotal = expense.get("expenseTotal") == null ? null : expense.get("expenseTotal").toString();

						reimbursement.setTimecardExpenseId(expense.get("timecardExpenseId") == null ? null : Long.parseLong(expense.get("timecardExpenseId").toString()));
						reimbursement.setExpenseDate(expense.get("expenseDate") == null ? null : expense.get("expenseDate").toString());
						reimbursement.setExpenseItemId(expense.get("expenseItemId") == null ? null: expense.get("expenseItemId").toString());
						reimbursement.setExpenseName(expense.get("expenseName") == null ? null : expense.get("expenseName").toString());
						reimbursement.setExpenseDefId(expense.get("expenseDefId") == null ? null :Integer.parseInt(expense.get("expenseDefId").toString()));
						reimbursement.setExpenseQuantity(expenseQuantity == null? null : new BigDecimal(expenseQuantity));
						reimbursement.setExpenseRate(expenseRate == null ? null : new BigDecimal(expenseRate));
						reimbursement.setExpenseTotal(expenseTotal == null ? null : new BigDecimal(expenseTotal));
						reimbursement.setExpenseTK1(expense.get("expenseTK1") == null || String.valueOf(expense.get("expenseTK1")).isEmpty() ? null : expense.get("expenseTK1").toString());
						reimbursement.setProjectLocationId(expense.get("projectLocationId") == null ? null :Integer.parseInt(expense.get("projectLocationId").toString()));
						reimbursement.setProjectLocationName(expense.get("projectLocationName") == null ? null : expense.get("projectLocationName").toString());
						reimbursement.setDocumentId(expense.get("documentId") == null ? null : expense.get("documentId").toString());
						Object rental = expense.get("rentalDays");
						List<String> rentalDays = null;

						if (rental != null) {
							if (rental instanceof Clob) {
								Clob rentalClob = (Clob) rental;
								try{
									// Convert CLOB to List<String>
									rentalDays = convertClobToList(rentalClob);
								} catch (SQLException e) {
									commonDao.saveAPILog("getTimecardDetailsByBatchId", "Error in getTimecardDetailsByBatchId",ExceptionUtils.getStackTrace(e), null);
								}
							} else {
								// Convert rental to string
								rentalDays = new ArrayList<>();
								String rentalString = rental.toString();

								rentalString = rentalString.replace("[", "").replace("]", "").replace("\"", "");

								// Assuming the CLOB contains a comma-separated list of rental days
								String[] rentalDaysArray = rentalString.split(",");
								for (String day : rentalDaysArray) {
									rentalDays.add(day.trim());
								}
							}
						}

						reimbursement.setRentalDays(rentalDays);

						reimbursements.add(reimbursement);
					});
					timecard.setReimbursements(reimbursements);
				}
				timecards.add(timecard);
				result.put("batchId", batch);
				result.put("batchStatus", batchStatus);
				result.put("isCalcError", isCalcError);
				result.put("updatedOn", finalUpdatedOn);
				result.put("updatedBy", updatedBy);
				result.put("timecards", timecards);

				try {
					results.set(mapper.writeValueAsString(result));
				} catch (Exception e) {
					commonDao.saveAPILog("getTimecardDetailsByBatchId", "Error in getTimecardDetailsByBatchId",ExceptionUtils.getStackTrace(e), null);
				}
			});
		} catch (Exception e) {
			commonDao.saveAPILog("getTimecardDetailsByBatchId", "Error in getTimecardDetailsByBatchId",ExceptionUtils.getStackTrace(e), null);
		}
		return results.get() == null ? "" : results.get();
	}
	public List<String> convertClobToList(Clob clob) throws SQLException {
		List<String> list = new ArrayList<>();
		String clobString = clob.getSubString(1, (int) clob.length());
		clobString = clobString.replace("[", "").replace("]", "").replace("\"", "");

		// Assuming the CLOB contains a comma-separated list of rental days
		String[] stringArray = clobString.split(",");
		for (String string : stringArray) {
			list.add(string.trim());
		}
		return list;
	}

	@Override
	public void isFileUploaded(Long batchId) throws Exception {
		Integer isExists = timecardDao.isFileUploaded(batchId);
		if (("1".equals(CommonUtil.nullCheck(isExists + "")))) {
			throw new Exception("File is already uploaded for this batch");
		}
	}

	@Override
	public Integer getGrossOccupationId(Long timecardHeaderId)  {
		Integer occupationId=timecardDao.getGrossOccupationId(timecardHeaderId);
		return occupationId;
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public void updateTimeCardStatus(TimecardPaidGrossHeaderDto timecardHeaderDto, Integer queueStatus) throws Exception {
		 TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderDto.getTimecardHeaderId());
		 if (queueStatus == 6)  {
			 timecardHeader.setUpdateDatetime(new Date());
			 timecardHeader.setIsBatchDefault(0);
			 timecardHeader.setStatus(3);
		 } else if (queueStatus == 5) {
			timecardHeader.setCalcError(1);
			timecardHeader.setStatus(4);
		} else {
			timecardHeader.setStatus(queueStatus);
		}
		if (timecardHeaderDto.getUpdateUser() != null) {
			timecardHeader.setUpdateUser(timecardHeaderDto.getUpdateUser());
		}
		timecardHeader.setUpdateDatetime(new Date());
		if (timecardHeader.getPaidGross() == null) {
			timecardHeader.setPaidGross(new BigDecimal(0));
		}
		timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
		Optional.ofNullable(timecardHeaderDto)
				.map(TimecardPaidGrossHeaderDto::getTimecardHeaderId)
				.ifPresent(timecardHeaderId -> timecardEventProducerFPSProxy.sendEvent(new TimecardEventDto(timecardHeaderId), ActionType.UPDATE))
		;
		BatchEventDto batchEventDto = new BatchEventDto(timecardHeaderDto.getBatchId());
		batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateTimeCardStatusFirst(TimecardPaidGrossHeaderDto timecardHeaderDto, Integer queueStatus) throws Exception {
		TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderDto.getTimecardHeaderId());
		timecardHeader.setStatus(queueStatus);
		timecardHeader.setUpdateUser(timecardHeaderDto.getUpdateUser());
		timecardHeader.setUpdateDatetime(new Date());
		if (timecardHeader.getPaidGross() == null) {
			timecardHeader.setPaidGross(new BigDecimal(0));
		}
		timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
	}
	@Override
	public void updateTchOccupationId(Long timecardHeaderId, Integer occupationId) throws Exception {
		timecardDao.updateTchOccupationId(timecardHeaderId, occupationId);
	}

	@Override
	public List<Integer> getTimecardHeaderIdByBatchId(Long batchId)
	{
		return timecardDao.getTimecardHeaderIdByBatchId(batchId);
	}

	@Override
	public void insertFpsMessages(TimecardMessage timecardMessage) throws Exception{
		timecardMsgeDao.insertTimecardMessageData(timecardMessage);
	}

	@Override
	public List<String> getFpsTimecardWarningMessages(Integer timecardHeaderId){
		return timecardMsgeDao.getFpsTimecardWarningMessages(timecardHeaderId);
	}

	@Override
	public List<String> getFpsTimecardErrorMessages(Integer timecardHeaderId){
		return timecardMsgeDao.getFpsTimecardErrorMessages(timecardHeaderId);
	}

	@Override
	public InheritMpApprovedStatusDto getInheritMpApprovedStatus(Integer batchId) throws Exception {
		return timecardDao.getInheritMpApprovedStatus(batchId);
	}

	@Override
	public String getExternalReferenceIdByTimecardHeaderId(Long timecardHeaderId)
	{
		return timecardDao.getExternalReferenceIdByTimecardHeaderId(timecardHeaderId);
	}
}