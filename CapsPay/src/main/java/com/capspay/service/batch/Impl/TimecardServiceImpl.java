package com.capspay.service.batch.Impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.Filename_Empty;
import static com.capspay.utils.ApplicationConstants.PERCENT;
import static com.capspay.utils.ApplicationConstants.STR_COMMA;
import static com.capspay.utils.ApplicationConstants.Valid_Name_Pattern;
import static com.capspay.utils.ApplicationConstants.Validated_Filename_Empty;
import static com.capspay.utils.HtgConstants.HOMESTATE;

import java.io.File;
import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.text.ParseException;
import java.util.*;
import java.util.concurrent.atomic.AtomicReference;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dto.combo.*;
import com.capspay.dto.common.PayrollInputCrewTimecardDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.*;
import com.capspay.model.setup.Contract;
import com.capspay.service.setup.ContractUnionScheduleService;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang.StringUtils;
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

import com.capspay.controller.common.CommonController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.batch.LookupEmployeeData;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.client.IpcpResponseDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.Note;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileReferenceVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.Filter;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.JsonUtil;
import com.capspay.utils.ReviewFileUploadUtilEnum;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.export.ooxml.JRDocxExporter;
import net.sf.jasperreports.engine.util.JRLoader;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;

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
	PayrollInputDao payrollInputDao;

	@Autowired
	ContractUnionDao contractUnionDao;

	@Autowired
	HourTimecardController hourTimecardController;

	@Autowired
	ContractUnionScheduleService contractUnionScheduleService;

	@Autowired
	TimecardService timecardService;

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
					filterParams.append(" AND lastName LIKE '%" + filter.getValue() + "%'");
				} else if ("firstName".equals(filter.getProperty())) {
					filterParams.append(" AND firstName LIKE '%" + filter.getValue() + "%'");
				} else if ("ssn".equals(filter.getProperty())) {
					filterParams.append(" AND ssn LIKE '%" + filter.getValue() + "%'");
				} else if ("unions".equals(filter.getProperty())) {
					filterParams.append(" AND unions LIKE '%" + filter.getValue() + "%'");
				} else if ("occupationCode".equals(filter.getProperty())) {
					filterParams.append(" AND occupationCode LIKE '%" + filter.getValue() + "%'");
				} else if ("jobTitle".equals(filter.getProperty())) {
					filterParams.append(" AND jobTitle LIKE '%" + filter.getValue() + "%'");
				} else if ("timecardHeaderId".equals(filter.getProperty())) {
					filterParams.append(" AND timecardHeaderId LIKE '%" + filter.getValue() + "%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);
		}
		return filterParams;
	}

	@Override
	public TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardHeaderDetails");
		try {
			TimecardDto timecardDto = new TimecardDto();
			TimecardHeaderDetailsDto timecardHeaderDetailsDto = new TimecardHeaderDetailsDto();
			// To get Batch Status
			timecardHeaderDetailsDto = timecardDao.getTimecardStatus(batchId, isClientUser);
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
			}
			// To get Batch totals
			timecardHeaderDetailsDto = timecardDao.getBatchTotals(batchId);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setTimecardCount(timecardHeaderDetailsDto.getTimecardCount());
				timecardDto.setBatchTotalGross(timecardHeaderDetailsDto.getBatchTotalGross());
				timecardDto.setBatchTotalEstimatedGross(timecardHeaderDetailsDto.getBatchTotalEstimatedGross());
			}

			// to get Count of Flags and Errors
			timecardHeaderDetailsDto = timecardDao.getTimecardFlagsAndErrorCount(batchId);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setBatchFlaggedCount(timecardHeaderDetailsDto.getBatchFlaggedCount());
				timecardDto.setBatchErrorCount(timecardHeaderDetailsDto.getBatchErrorCount());
			}
			return timecardDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
	public TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden) throws Exception {
		logger.info("TimecardServiceImpl -> deleteTimecards");
		TimecardDto timecardDto = new TimecardDto();
		Integer isDeleted = 0;
		isDeleted = timecardDao.deleteTimecards(updateUser, timecardHeaderIds, isOverriden);
		if (isDeleted != null && isDeleted == 1) {
			timecardDto.setErrorMessage("deleted");
			try {
				Map<String,Object> input =new HashMap<String,Object>();
				input.put("timecardHeaderId",timecardHeaderIds);
				input.put("action","Delete");
				payrollInputDao.payrollModificationsNotifier(input);
			}catch(Exception patRollException) {
				logger.error("PayrollNotifications Exception in Class : "+patRollException.getStackTrace()[1].getClassName()+" and Method : "+patRollException.getStackTrace()[1].getMethodName()+" : "+patRollException.getMessage());
			}
		} else {
			timecardDto.setErrorMessage("Cannot be deleted");
		}
		return timecardDto;
	}

	@Override
	public List<OccupationcodeComboDto> getOccupationCodeList(Integer projectEmployeeId) throws Exception {
		logger.info("TimecardServiceImpl -> getOccupationCodeList");
		return timecardDao.getOccupationCodeList(projectEmployeeId);
	}

	@Override
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> saveOrUpdateProjectEmployeeDetails");
		try {
			timecardDao.updateTchOccupation(occupationId, updateUser, timecardHeaderId);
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
		logger.info("TimecardServiceImpl -> generateTcReport");
		try {
			ReportComboDto report = new ReportComboDto();
			report.setReportName((String) parameters.get("reportName"));
			report.setFileName(report.getReportName());
			report.setIsTcReport(1);
			report.setIsCrystal(0);
			report.setIsKodakReport(0);
			byte[] jsReport = buildJasperReportForEtc(report, parameters);
			logger.debug("Jasper report has generated");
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
			Integer clientEmployeeId, Integer newEorEmployeeId, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> matchEorEmployeeToTimecard");
		try {
			ProjectEmployeeDto oldProjectEmployeeDto = null;
			Integer newClientEmployeeId = null;
			Integer newProjectEmployeeId = null;
			ClientEmployeeDto newClientEmployeeDto = null;
			EorEmployeeDataDto newEorEmployeeDto = null;

			List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeDao.getProjectEmployeeOccupationList(projectEmployeeId);
			oldProjectEmployeeDto = projectEmployeeDao.getProjectEmployeeById(projectEmployeeId);
			
			newEorEmployeeDto = eorEmployeeDao.getEorEmployeeDataDetails(eorId, newEorEmployeeId).get(0);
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
				newClientEmployee.setSsn(newEorEmployeeDto.getSsn());
				newClientEmployee.setSutaState(newEorEmployeeDto.getW4FederalSuiState());
				newClientEmployee.setUpdateCount(0);
				newClientEmployee.setUpdateDatetime(new Date());
				newClientEmployee.setUpdateUser(updateUser);
				newClientEmployee.setClientEmployeeId(null);
				newClientEmployee.setSource(ApplicationConstants.MATCH);
				newClientEmployee = clientEmployeeDao.saveOrUpdateClientEmployee(newClientEmployee);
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
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return "Success";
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
		return timecardDao.getTargetBatchList(isClientUser,projectId, batchType, batchId);
	}

	@Override
	public void changeLocation(String timecardHeaderIds, Integer targetLocationId, Integer targetProjectLocationId, String targetWorkState, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> changeLocation");
		timecardDao.changeLocation(timecardHeaderIds, targetLocationId, targetProjectLocationId, targetWorkState, updateUser);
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
		logger.info("TimecardServiceImpl -> getErrorsListForBatch");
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
		}
		return errorList;
	}
	
	@Override
	public List<EorEmployeeCloneSSNListDto> ssnCloneTimecardSearch(Integer eorId, String sscn) throws Exception {
		logger.info("TimecardServiceImpl -> ssnCloneTimecardSearch");
		List<EorEmployeeCloneSSNListDto> eorEmployeeCloneSSNList = new ArrayList<EorEmployeeCloneSSNListDto>();
		List<EorEmployeeCloneSSNListDto> eorEmployeeSSNForCloneList = new ArrayList<EorEmployeeCloneSSNListDto>();
		eorEmployeeCloneSSNList = timecardDao.getSSNListForCloneTimecards(sscn, eorId);
		if (eorEmployeeCloneSSNList != null) {
			for (EorEmployeeCloneSSNListDto eorEmployeeSSN : eorEmployeeCloneSSNList) {
				List<EorEmployeeSearchDto> employeeSearchDto = eorEmployeeDao.getEorEmployeeSearchByParams(eorId, "SSN", eorEmployeeSSN.getSscn(), 0, 100, "lastName asc", 1, null);
				EorEmployeeCloneSSNListDto eorEmployeeSSNCloneDto = new EorEmployeeCloneSSNListDto();
				eorEmployeeSSNCloneDto.setSscn(eorEmployeeSSN.getSscn());
				eorEmployeeSSNCloneDto.setIsMatch(eorEmployeeSSN.getIsMatch());
				eorEmployeeSSNCloneDto.setEorEmployeeSearchDto(employeeSearchDto);
				eorEmployeeSSNForCloneList.add(eorEmployeeSSNCloneDto);
			}
		}
		return eorEmployeeSSNForCloneList;
	}

	@Override
	public String cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> cloneTimecards");
		return timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);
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
	public Integer uploadReviewTimecardFile(String newFileName, Long batchId, Integer createdBy,String exceptionMessage) throws Exception {
		logger.info("TimecardServiceImpl -> uploadReviewTimecardFile" + batchId);
		return timecardDao.uploadReviewTimecardFile(newFileName ,batchId ,createdBy
				, ReviewFileUploadUtilEnum.payrollInputType2.getStatus(), FileStatusEnum.Batch.getStatus()
				, FileStatusEnum.FileUploadInitiated.getStatus(), EMPTY_STRING);
		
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
	public String getBatchTypeByBatchId(Long batchId) throws Exception {
		return this.batchDao.getBatchTypeByBatchId(batchId) ;
	}
	
	@Override
	public String getBatchTypeByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "PensionOnly", "getBatchType",null);
	try {
		return this.batchDao.getBatchTypeByInvoiceGroupId(invoiceGroupId) ;
	}catch(Exception e) {
			commonDao.saveAPILog(methodName, "PensionOnly", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
		throw e;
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
	public String validateMoveTimecards(Long targetBatchId, Long sourceBatchId, List<Long> timecardHeaderIds) {
		Map<String, Integer> result = new HashMap<String, Integer>();
		StringBuilder message = new StringBuilder();
		StringBuilder timecards = new StringBuilder();
		for (int i = 0; i < timecardHeaderIds.size(); i++) {
			timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", " + timecardHeaderIds.get(i));
		}
		result = timecardDao.isBatchesValid(targetBatchId, sourceBatchId, timecards.toString());
		
		Integer isTargetBatchIdValid = result.get("targetBatch");
		Integer isSourceBatchIdValid = result.get("targetBatch");
		Integer sourceTcCount = result.get("tcCount");
		Integer isSameProject = result.get("isSameProject");

		if(CommonUtil.nullCheck(isSameProject)==0) {
			message.append("Source and target batch are in different projects");
		}
		if(CommonUtil.nullCheck(isTargetBatchIdValid)==0) {
			message.append(message.length()<=0 ? "":" | ").append("Target batch is not valid");
		}
		if(CommonUtil.nullCheck(isSourceBatchIdValid)==0) {
			message.append(message.length()<=0 ? "":" | ").append("Source batch is not valid");
		}
		if(timecardHeaderIds.size() != sourceTcCount) {
			message.append(message.length()<=0 ? "":" | ").append("No's of timecard is not matching");
		}
		 if(message.length()>0) {
			 return message.toString();
		 }else {
			 return null;
		 }
	}
	
	@Override
	public String getTimcardDetails(Long batchId, Long timecardHeaderId) throws Exception {
		Integer tcOutputId = 1;
		Integer expenseOutputId = 2;
		ObjectMapper mapper = new ObjectMapper();
		Map<String, Object> result = new HashMap<String, Object>();
		List<Map<String, Object>> tcDetails = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> expenseLists = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> expenseDetails = new ArrayList<Map<String, Object>>();
		tcDetails = timecardDao.getTimcardDetails(batchId, timecardHeaderId, tcOutputId);
		expenseLists = timecardDao.getTimcardDetails(batchId, timecardHeaderId, expenseOutputId);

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
			Object expenseDate = list.get(0).get("expenseDate");
			res.put("expenseDate", expenseDate);
			for (Map<String, Object> ls : list) {
				ls.remove("expenseDate");
			}
			res.put("expenseDetails", list);
			dateWiseExpenseResults.add(res);
		}
		System.out.println("dateWiseExpenseResults : " + dateWiseExpenseResults);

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
			Object tcHeaderId = list.get(0).get("timecardHeaderId");
			Object workStartDate = list.get(0).get("workStartDate");
			Object occCode = list.get(0).get("occCode");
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
			Object tcHeaderId = list.get(0).get("timecardHeaderId");
			res.put("timecardHeaderId", tcHeaderId);
			for(Map<String, Object> ls :list) {
				ls.remove("timecardHeaderId");
			}
			res.put("timecardDayDetails", list);
			res.put("reimbursementDetails", dateWiseExpenseResults);
			headerWiseResults.add(res);
		}
		
		result.put("timecardHeaderDetails", headerWiseResults);
		String outResult = mapper.writeValueAsString(result);
		return outResult;
	}

	@Override
	public String getTimecardDetailsByBatchId(Long batchId, Long timecardHeaderId) throws Exception {
		Integer tcOutputId = 1;
		Integer expenseOutputId = 2;
		ObjectMapper mapper = new ObjectMapper();
		Map<String, Object> result = new HashMap<String, Object>();
		AtomicReference<String> results = new AtomicReference<>();

		List<Map<String, Object>> tcDetails = new ArrayList<Map<String, Object>>();
		try {
			tcDetails = timecardDao.getTimecardDetailsByBatchId(batchId, timecardHeaderId, tcOutputId);
			List<Object> distTcHeaderIds = tcDetails.stream().map(o -> o.get("timecardHeaderId")).distinct().collect(Collectors.toList());
			List<PayrollInputCrewTimecardDto> timecards = new ArrayList<>();
			List<Map<String, Object>> finalTcDetails = tcDetails;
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

				String negotiationRate = headerWise.get(0).get("negotiationRate") == null ? "0" : headerWise.get(0).get("negotiationRate").toString();
				String guaranteedRate = headerWise.get(0).get("guaranteedRate") == null ? "0" : headerWise.get(0).get("guaranteedRate").toString();

				timecard.setTimecardHeaderId(Long.parseLong(headerWise.get(0).get("timecardHeaderId") == null ? "0" : headerWise.get(0).get("timecardHeaderId").toString()));
				timecard.setHeaderItemId(headerWise.get(0).get("headerItemId") == null ? "0" : headerWise.get(0).get("headerItemId").toString());
				timecard.setStartOfWeek(headerWise.get(0).get("startOfWeek") == null ? "0" : headerWise.get(0).get("startOfWeek").toString());
				timecard.setProjectId(Integer.parseInt(headerWise.get(0).get("projectId") == null ? "0" : headerWise.get(0).get("projectId").toString()));
				timecard.setNotes(headerWise.get(0).get("notes") == null ? "" : headerWise.get(0).get("notes").toString());
				timecard.setIsCfwtExempt(Integer.parseInt(headerWise.get(0).get("isCfwtExempt") == null ? "0" : Boolean.valueOf(headerWise.get(0).get("isCfwtExempt").toString()) == true ? "1" : "0"));
				timecard.setIsPayPremiumOt(headerWise.get(0).get("isPayPremiumOt") == null ? 0 : Boolean.valueOf(headerWise.get(0).get("isPayPremiumOt").toString()) == true ? 1 : 0);
				timecard.setProjectLocationId(Integer.parseInt(headerWise.get(0).get("projectLocationId") == null ? "0" : headerWise.get(0).get("projectLocationId").toString()));
				timecard.setRateUnit(headerWise.get(0).get("rateUnit") == null ? "" : headerWise.get(0).get("rateUnit").toString());
				timecard.setGuaranteeDays(Integer.parseInt(headerWise.get(0).get("guaranteeDays") == null ? "0" : headerWise.get(0).get("guaranteeDays").toString()));
				timecard.setHireLocationId(Integer.parseInt(headerWise.get(0).get("hireLocationId") == null ? "0" : headerWise.get(0).get("hireLocationId").toString()));

				employee.setEorEmployeeId(Integer.parseInt(headerWise.get(0).get("eorEmployeeId") == null ? "0" : headerWise.get(0).get("eorEmployeeId").toString()));
				timecard.setEmployee(employee);

				occupation.setOccCode(headerWise.get(0).get("occCode") == null ? "" : headerWise.get(0).get("occCode").toString());
				occupation.setOccDesc(headerWise.get(0).get("occDesc") == null ? "" : headerWise.get(0).get("occDesc").toString());
				timecard.setOccupation(occupation);

				union.setUnionId(headerWise.get(0).get("unionId") == null ? "0" : headerWise.get(0).get("unionId").toString());
				union.setUnionLocalId(Integer.parseInt(headerWise.get(0).get("unionLocalId") == null ? "0" : headerWise.get(0).get("unionLocalId").toString()));
				timecard.setUnion(union);

				dealMemo.setNegotiationRate(new BigDecimal(negotiationRate));
				dealMemo.setGuaranteeHours(new BigDecimal(guaranteedRate));
				timecard.setDealMemo(dealMemo);

				headerWise.stream().forEach(detail -> {
					PayrollInputCrewTimecardDto.TimecardDetailsDto timecardDetails = new PayrollInputCrewTimecardDto.TimecardDetailsDto();
					PayrollInputCrewTimecardDto.OccupationDto occDay = new PayrollInputCrewTimecardDto.OccupationDto();
					PayrollInputCrewTimecardDto.DealMemoDto dealDay = new PayrollInputCrewTimecardDto.DealMemoDto();

					String timeIn = detail.get("timeIn") == null ? "0" : detail.get("timeIn").toString();
					String timeOut = detail.get("timeOut") == null ? "0" : detail.get("timeOut").toString();
					String meal1TimeIn = detail.get("meal1TimeIn") == null ? "0" : detail.get("meal1TimeIn").toString();
					String meal1TimeOut = detail.get("meal1TimeOut") == null ? "0" : detail.get("meal1TimeOut").toString();
					String meal2TimeIn = detail.get("meal2TimeIn") == null ? "0" : detail.get("meal2TimeIn").toString();
					String meal2TimeOut = detail.get("meal2TimeOut") == null ? "0" : detail.get("meal2TimeOut").toString();
					String unPaidTravelHoursFrom = detail.get("unPaidTravelHoursFrom") == null ? "0" : detail.get("unPaidTravelHoursFrom").toString();
					String unPaidTravelHoursTo = detail.get("unPaidTravelHoursTo") == null ? "0" : detail.get("unPaidTravelHoursTo").toString();
					String guaranteeHours = detail.get("guaranteeHours") == null ? "0" : detail.get("guaranteeHours").toString();
					String negotiationRate1 = detail.get("negotiationRate") == null ? "0" : detail.get("negotiationRate").toString();

					timecardDetails.setTimecardDayId(Long.parseLong(detail.get("timecardDayId") == null ? "0" : detail.get("timecardDayId").toString()));
					timecardDetails.setTimecardHeaderId(Long.parseLong(detail.get("timecardHeaderId") == null ? "0" : detail.get("timecardHeaderId").toString()));
					timecardDetails.setGridDate(detail.get("gridDate") == null ? "" : detail.get("gridDate").toString());
					timecardDetails.setIsHalfDay(detail.get("isHalfDay") == null ? 0 : Boolean.valueOf(detail.get("isHalfDay").toString()) == true ? 1 : 0);
					timecardDetails.setTimeIn(new BigDecimal(timeIn));
					timecardDetails.setIsNdb(detail.get("isNdb") == null ? 0 : Boolean.valueOf(detail.get("isNdb").toString()) == true ? 1 : 0);
					timecardDetails.setMeal1TimeIn(new BigDecimal(meal1TimeIn));
					timecardDetails.setMeal1TimeOut(new BigDecimal(meal1TimeOut));
					timecardDetails.setMeal2TimeIn(new BigDecimal(meal2TimeIn));
					timecardDetails.setMeal2TimeOut(new BigDecimal(meal2TimeOut));
					timecardDetails.setTimeOut(new BigDecimal(timeOut));
					timecardDetails.setTk1Value(detail.get("tk1Value") == null ? "0" : detail.get("tk1Value").toString());
					timecardDetails.setTk2Value(detail.get("tk2Value") == null ? "0" : detail.get("tk2Value").toString());
					timecardDetails.setTk3Value(detail.get("tk3Value") == null ? "0" : detail.get("tk3Value").toString());
					timecardDetails.setTk4Value(detail.get("tk4Value") == null ? "0" : detail.get("tk4Value").toString());
					timecardDetails.setTk5Value(detail.get("tk5Value") == null ? "0" : detail.get("tk5Value").toString());
					timecardDetails.setTk6Value(detail.get("tk6Value") == null ? "0" : detail.get("tk6Value").toString());
					timecardDetails.setTk7Value(detail.get("tk7Value") == null ? "0" : detail.get("tk7Value").toString());
					timecardDetails.setTk8Value(detail.get("tk8Value") == null ? "0" : detail.get("tk8Value").toString());
					timecardDetails.setTk9Value(detail.get("tk9Value") == null ? "0" : detail.get("tk9Value").toString());
					timecardDetails.setTk10Value(detail.get("tk10Value") == null ? "0" : detail.get("tk10Value").toString());
					timecardDetails.setProjectLocationId(Integer.parseInt(detail.get("projectLocationId") == null ? "0" : detail.get("projectLocationId").toString()));
					timecardDetails.setWorkStatus(detail.get("workStatus") == null ? "" : detail.get("workStatus").toString());
					timecardDetails.setWorkZone(detail.get("workZone") == null ? "" : detail.get("workZone").toString());
					timecardDetails.setUnPaidTravelHoursFrom(new BigDecimal(unPaidTravelHoursFrom));
					timecardDetails.setUnPaidTravelHoursTo(new BigDecimal(unPaidTravelHoursTo));
					timecardDetails.setIsApplyGracePeriod1(detail.get("isApplyGracePeriod1") == null ? 0 : Boolean.valueOf(detail.get("isApplyGracePeriod1").toString()) == true ? 1 : 0);
					timecardDetails.setIsApplyWrapPeriod(detail.get("isApplyWrapPeriod") == null ? 0 : Boolean.valueOf(detail.get("isApplyWrapPeriod").toString()) == true ? 1 : 0);
					timecardDetails.setIsApplyGracePeriod2(detail.get("isApplyGracePeriod2") == null ? 0 : Boolean.valueOf(detail.get("isApplyGracePeriod2").toString()) == true ? 1 : 0);
					timecardDetails.setIsWalkingMeal1(detail.get("isWalkingMeal1") == null ? 0 : Boolean.valueOf(detail.get("isWalkingMeal1").toString()) == true ? 1 : 0);

					occDay.setOccDesc(detail.get("occDesc") == null ? "" : detail.get("occDesc").toString());
					occDay.setOccCode(detail.get("occCode") == null ? "" : detail.get("occCode").toString());
					timecardDetails.setOccupation(occDay);

					dealDay.setGuaranteeHours(new BigDecimal(guaranteeHours));
					dealDay.setNegotiationRate(new BigDecimal(negotiationRate));
					timecardDetails.setDealMemo(dealDay);

					timecardDetailsList.add(timecardDetails);
				});
				timecard.setTimecardDetails(timecardDetailsList);
				expenseList = timecardDao.getTimecardDetailsByBatchId(batchId, timecardHeaderId, expenseOutputId);
				if (!expenseList.isEmpty()) {
					List<PayrollInputCrewTimecardDto.ReimbursementDto> reimbursements = new ArrayList<>();
					expenseList.stream().forEach(expense -> {
						PayrollInputCrewTimecardDto.ReimbursementDto reimbursement = new PayrollInputCrewTimecardDto.ReimbursementDto();
						String expenseQuantity = expense.get("expenseQuantity") == null ? "0" : expense.get("expenseQuantity").toString();
						String expenseRate = expense.get("expenseRate") == null ? "0" : expense.get("expenseRate").toString();

						reimbursement.setTimecardExpenseId(Long.parseLong(expense.get("timecardExpenseId") == null ? "0" : expense.get("timecardExpenseId").toString()));
						reimbursement.setExpenseDate(expense.get("expenseDate") == null ? "" : expense.get("expenseDate").toString());
						reimbursement.setExpenseItemId(expense.get("expenseItemId") == null ? "0" : expense.get("expenseItemId").toString());
						reimbursement.setExpenseName(expense.get("expenseName") == null ? "" : expense.get("expenseName").toString());
						reimbursement.setExpenseDefId(Integer.parseInt(expense.get("expenseDefId") == null ? "0" : expense.get("expenseDefId").toString()));
						reimbursement.setExpenseQuantity(new BigDecimal(expenseQuantity));
						reimbursement.setExpenseRate(new BigDecimal(expenseRate));
						reimbursement.setExpenseTK1(expense.get("expenseTK1") == null ? "" : expense.get("expenseTK1").toString());
						reimbursements.add(reimbursement);
					});
					timecard.setReimbursements(reimbursements);
				}
				timecards.add(timecard);
				result.put("batchId", batchId);
				result.put("timecards", timecards);

				try {
					results.set(mapper.writeValueAsString(result));
				} catch (Exception e) {
					e.printStackTrace();
				}
			});
		} catch (Exception e) {
			e.printStackTrace();
		}
		return results.get() == null ? "" : results.get();
	}
	@Override
	public void isFileUploaded(Long batchId) throws Exception {
		Integer isExists = timecardDao.isFileUploaded(batchId);
		if(("1".equals(CommonUtil.nullCheck(isExists+"")))){
			throw new Exception("File is already uploaded for this batch");
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public void updateTimeCardPaidGrosses(List<TimecardHeaderDto> timecardHeaderDto) throws Exception {
		for (TimecardHeaderDto timecardHeaderDtoIter : timecardHeaderDto) {
			TimecardHeader timecardHeader =  commonDao.getEntityById(TimecardHeader.class, timecardHeaderDtoIter.getTimecardHeaderId());
			timecardHeader.setPaidGross(timecardHeaderDtoIter.getPaidGross());
			timecardDao.saveTimecardHeader(timecardHeader);
			saveOrUpdateBatchDefaults(timecardHeader.getBatchId(), timecardHeader.getTimecardHeaderId());
		}
	}

	@Override
	public void saveOrUpdateBatchDefaults(Long batchId, Long timecardHeaderId) throws Exception {
		TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderId);
		Contract contract = getEntityById(Contract.class, timecardHeader.getContractId());
		List<HourTimecardGrossDto> hourTimecardGrossList = new ArrayList<>();
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		List<BatchGrossDefaultHeaderDto> batchGrossDefaultHeaderList = batchDao.getBatchGrossDefaultList(batchId);
		List<ContractUnionComboDto> contractUnionComboListByContractId = contractUnionDao.getContractUnionComboListByContractId(timecardHeader.getContractId());
		for (ContractUnionComboDto contractUnionComboDto : contractUnionComboListByContractId) {
			if(contractUnionComboDto.getUnionLocalId().equals(timecardHeader.getUnionLocalId())) {
				contractUnionComboListByContractId.clear();
				contractUnionComboListByContractId.add(contractUnionComboDto);
				break;
			}

		}
		List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeDao.getProjectEmployeeOccupationList(timecardHeader.getProjectEmployeeId());
		List<TimecardDto> timcardList = timecardService.getTimecardsList(batchId, null, null, null, null, 0, null, null, 0, 200, "");
		TimecardDto timeCardObj = new TimecardDto();
		for ( TimecardDto timecardDto : timcardList) {
			if(timecardDto.getTimecardHeaderId().equals(timecardHeaderId)) {
				timeCardObj = timecardDto;
				break;
			}
		}

		BeanUtils.copyProperties(hourTimecardDto, timeCardObj);
		ProjectEmployee projectEmployee = getEntityById(ProjectEmployee.class, hourTimecardDto.getProjectEmployeeId());
		hourTimecardDto.setContractUnionScheduleId(projectEmployee.getContractUnionScheduleId());
		hourTimecardDto.setContractUnionId(projectEmployee.getContractUnionId());
		hourTimecardDto.setIsOverride(0);
		hourTimecardDto.setContractId(contract.getContractId());
		hourTimecardDto.setContractName(contract.getContractName());
		hourTimecardDto.setProjectId(projectEmployee.getProjectId());
		if (batchGrossDefaultHeaderList != null && !batchGrossDefaultHeaderList.isEmpty()) {
			for (BatchGrossDefaultHeaderDto batchGrossDefaultHeaderDto : batchGrossDefaultHeaderList) {
				HourTimecardGrossDto hourTimecardGrossDto = new HourTimecardGrossDto();
				hourTimecardGrossDto.setWorkStartDate(batchGrossDefaultHeaderDto.getBatchWorkStartDate());
				hourTimecardGrossDto.setWorkEndDate(batchGrossDefaultHeaderDto.getBatchWorkEndDate());
				hourTimecardGrossDto.setUnionId(contractUnionComboListByContractId.get(0).getUnionId());
				hourTimecardGrossDto.setUnionLocalId(timecardHeader.getUnionLocalId());
				hourTimecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
				hourTimecardGrossDto.setCalculateRate(timecardHeader.getPayRate());
				hourTimecardGrossDto.setClientProductionJobNumberId(null);
				hourTimecardGrossDto.setContractId(timecardHeader.getContractId());
				hourTimecardGrossDto.setContractName(contractUnionComboListByContractId.get(0).getDescription());
				// hourTimecardGrossDto.setContractType(contractUnionComboListByContractId.get(0).getContractType());
				hourTimecardGrossDto.setContractUnionId(contractUnionComboListByContractId.get(0).getContractUnionId());
				List<ContractUnionScheduleComboDto> contractUnionScheduleDtos = contractUnionScheduleService.getContractUnionScheduleComboListByUnionId(Integer.valueOf(contractUnionComboListByContractId.get(0).getUnionId()));
				ContractUnionScheduleComboDto contractUnionScheduleDto = new ContractUnionScheduleComboDto();
				if(contractUnionScheduleDtos != null && !contractUnionScheduleDtos.isEmpty()) {
					for (ContractUnionScheduleComboDto contractUnionScheduleDtoIter : contractUnionScheduleDtos) {
						if(contractUnionScheduleDtoIter.getContractUnionId().equals(contractUnionComboListByContractId.get(0).getContractUnionId())) {
							contractUnionScheduleDto = contractUnionScheduleDtoIter;
							break;
						}
					}
				}
				hourTimecardGrossDto.setContractUnionScheduleId(projectEmployee.getContractUnionScheduleId());
				hourTimecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationList.get(0).getContractUnionScheduleOccupationId());
				hourTimecardGrossDto.setDay(0);
				hourTimecardGrossDto.setDeleted(0);
				// hourTimecardGrossDto.setExpMask(timecardHeader.getExpMask());
				hourTimecardGrossDto.setExpMaskCorp("");
				hourTimecardGrossDto.setExpenseLocation("");
				hourTimecardGrossDto.setGeoCode("");
				hourTimecardGrossDto.setGuaranteeHours(BigDecimal.ZERO);
				hourTimecardGrossDto.setHourlyOTRate(timecardHeader.getHourlyOTRate());
				hourTimecardGrossDto.setHourlyPayRate(timecardHeader.getHourlyPayRate());
				hourTimecardGrossDto.setIsActualWork(0);
				hourTimecardGrossDto.setIsBillable(0);
				hourTimecardGrossDto.setIsCommissionable(1);
				hourTimecardGrossDto.setIsCompable(1);
				hourTimecardGrossDto.setIsCwftExempt(1);
				hourTimecardGrossDto.setIsExpense(1);
				hourTimecardGrossDto.setIsFeesable(1);
				// hourTimecardGrossDto.setisFringeable(1);
				hourTimecardGrossDto.setIsHideRate(0);
				hourTimecardGrossDto.setIsHoliday(0);
				hourTimecardGrossDto.setIsMealCon("");
				hourTimecardGrossDto.setIsMisc(0);
				hourTimecardGrossDto.setIsMultiple(0);
				hourTimecardGrossDto.setIsOverridePayAmount(0);
				hourTimecardGrossDto.setIsOverrideSickTimeHours(0);
				hourTimecardGrossDto.setIsProduction(0);
				hourTimecardGrossDto.setIsSession(0);
				hourTimecardGrossDto.setIsSickTimeAccrual(1);
				hourTimecardGrossDto.setIsSupplementalPay(0);
				hourTimecardGrossDto.setIsTaxable(1);
				hourTimecardGrossDto.setIsUsage(0);
				hourTimecardGrossDto.setIsVacation(0);
				hourTimecardGrossDto.setLocationCode("");
				hourTimecardGrossDto.setLocationId(timecardHeader.getLocationId());
				hourTimecardGrossDto.setMp1Units(1);
				hourTimecardGrossDto.setMp2Units(1);
				hourTimecardGrossDto.setMultiplier(BigDecimal.ZERO);
				hourTimecardGrossDto.setOccupationCode(projectEmployeeOccupationList.get(0).getOccupationCode());
				hourTimecardGrossDto.setOccupationDescription(projectEmployeeOccupationList.get(0).getDescription());
				hourTimecardGrossDto.setPayAmount(batchGrossDefaultHeaderDto.getAmount());
				hourTimecardGrossDto.setPayRate(timecardHeader.getPayRate());
				// hourTimecardGrossDto.setPayType(batchGrossDefaultHeaderDto.getPayType());
				hourTimecardGrossDto.setPayTypeCode("");
				hourTimecardGrossDto.setPayTypeCodeDescription("");
				hourTimecardGrossDto.setPayTypeDescription("");
				hourTimecardGrossDto.setPayTypeId(batchGrossDefaultHeaderDto.getPaymentTypeId());
				hourTimecardGrossDto.setPayUnits(batchGrossDefaultHeaderDto.getUnits());
				hourTimecardGrossDto.setPensionHours(BigDecimal.ZERO);
				hourTimecardGrossDto.setPensionGross(BigDecimal.ZERO);
				hourTimecardGrossDto.setPensionUnits(BigDecimal.ZERO);
				hourTimecardGrossDto.setProductionJobNumber(0);
				hourTimecardGrossDto.setProjectLocationId(timecardHeader.getProjectLocationId());
				hourTimecardGrossDto.setRevMask("");
				hourTimecardGrossDto.setRevMaskCorp("");
				hourTimecardGrossDto.setScale(BigDecimal.ZERO);
				hourTimecardGrossDto.setSickTimeHours(BigDecimal.TEN);
				hourTimecardGrossDto.setSortOrder(10);
				hourTimecardGrossDto.setStartOfWeek(batchGrossDefaultHeaderDto.getBatchWorkStartDate());
				hourTimecardGrossDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
				hourTimecardGrossDto.setTimecardDayId(0L);
				hourTimecardGrossDto.setTimecardGrossId(0L);
				hourTimecardGrossDto.setTk1Value("001");
				hourTimecardGrossDto.setTk2Value("0");
				hourTimecardGrossDto.setTk3Value("0");
				hourTimecardGrossDto.setTk4Value("0");
				hourTimecardGrossDto.setTk5Value("0");
				hourTimecardGrossDto.setTk6Value("0");
				hourTimecardGrossDto.setTk7Value("0");
				hourTimecardGrossDto.setTk8Value("0");
				hourTimecardGrossDto.setTk9Value("0");
				hourTimecardGrossDto.setTk10Value("0");
				// hourTimecardGrossDto.setWorkCountry("");
				hourTimecardGrossDto.setWorkEndDate(batchGrossDefaultHeaderDto.getBatchWorkEndDate());
				hourTimecardGrossDto.setWorkLocation("");
				hourTimecardGrossDto.setWorkCountry("");
				hourTimecardGrossDto.setWorkState("");
				hourTimecardGrossDto.setWorkStatus("");
				hourTimecardGrossDto.setUpdateCount(0);

				hourTimecardGrossList.add(hourTimecardGrossDto);
			}
		}
		hourTimecardDto.setHourTimecardGrossList(hourTimecardGrossList);
		hourTimecardController.saveOrUpdateHourTimecard(hourTimecardDto);
	}
}
