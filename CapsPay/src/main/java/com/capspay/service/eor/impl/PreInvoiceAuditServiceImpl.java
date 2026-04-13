package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.ERROR;
import static com.capspay.utils.GtnConstants.ERRORED;
import static com.capspay.utils.GtnConstants.INVOICED;
import static com.capspay.utils.GtnConstants.PENSION_BATCH;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.io.File;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.Set;
import java.util.stream.Collectors;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.batch.PreInvoiceAuditUploadRequestDto;
import com.capspay.dto.batch.PreInvoiceAuditUploadResponseDto;
import com.capspay.dto.eor.InvoiceGroupStatusDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;
import com.capspay.service.eor.PreInvoicePacketService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.invoicegroup.InvoiceGroupService;
import com.capspay.service.symmetry.PayCalcService;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.service.timecard.FringeService;
import com.capspay.utils.UploadTypeEnum;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.eor.VoidAdjustmentDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.PreInvoiceBatchDataVO;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.gtn.InvoiceGroupTotals;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnGarnishmentService;
import com.capspay.service.gtn.GtnPaymentService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;

import com.capspay.utils.GtnConstants;
import com.capspay.utils.ProcessTypeEnum;


@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
@Service(value = "preInvoiceAuditService")
public class PreInvoiceAuditServiceImpl extends ConcurrencyControllServiceUtility implements PreInvoiceAuditService {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditServiceImpl.class);

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Autowired
	GtnService gtnService;
	
	@Autowired
	GtnPaymentService paymentService;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	GtnGarnishmentService garnishmentService;
	
	@Autowired
	VoidAdjustmentDao voidAdjustmentDao;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	

	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	

	@Autowired
	Environment environment;
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	PayCalcService payCalcService;
	


	@Autowired
	FringeService fringeService;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@Autowired
	BatchDao batchDao;

	@Autowired
	InvoiceGroupService invoiceGroupService;

    @Autowired
    PreInvoicePacketService preInvoicePacketService;

	@Autowired
	GtnCheckPrintService gtnCheckPrintService;

	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer showAutoMode, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		List<PreInvoiceAuditDto> preInvoiceList = preInvoiceAuditDao.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, showAutoMode, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, batchType, status);
		return preInvoiceList;
	}

	@Override
	public Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		try {
			return this.preInvoiceAuditDao.updateDueDateOfInvoiceGroup(payDate, updateUser, invoiceGroupId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public PreInvoiceAuditDto unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode, String process, boolean isAdmin) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> unconsolidateInvoiceGroup " + invoiceGroupId);
		commonDao.saveAPILog("unconsolidateInvoiceGroup","Unconsolidate batch" ,"Unconsolidaiton initiated, InvoiceGroudId "+invoiceGroupId, updateUser.toString());
		PreInvoiceAuditDto preInvoiceAuditDto = new PreInvoiceAuditDto();
		try {
			int isFinalized;
			int isLocked = 0;
			if (!isAdmin) {
				isLocked = this.preInvoiceAuditDao.checkInvoiceGroupLocked(invoiceGroupId);
			}
			InvoiceGroupDto invoiceGroupDto = invoiceDao.getInvoiceGroupById(invoiceGroupId);
			if(invoiceGroupDto!=null) {
				if (invoiceGroupDto.getStatus() != null && RUNNING.equalsIgnoreCase(invoiceGroupDto.getStatus())) {
					commonDao.saveAPILog("unconsolidateInvoiceGroup", "Unconsolidate batch", " status is Running and unable to unconsolidate." + invoiceGroupId, updateUser.toString());
					throw new Exception("Invoice " + invoiceGroupId + " status is Running and unable to unconsolidate.");
				}
			}
			if (isLocked == 0) {
				List<Long> batchesBeforeUnconsolidateProcess = batchDao.getBatchIdsByInvoiceGroupId(invoiceGroupId);
				isFinalized = this.preInvoiceAuditDao.unConsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
				if (isFinalized >= 1) {
					CollectionUtils.emptyIfNull(batchesBeforeUnconsolidateProcess)
							.forEach(batchId -> batchEventProducerFPSProxy
									.sendEvent(new BatchEventDto(batchId), ActionType.UPDATE)
							);
					commonDao.saveAPILog("unconsolidateInvoiceGroup", "Unconsolidate batch", "Unconsolidation succuesssful, InvoiceGroudId " + invoiceGroupId, updateUser.toString());
				} else {
					commonDao.saveAPILog("unconsolidateInvoiceGroup", "Unconsolidate batch", "Couldn't unconsoloidate batch, InvoiceGroudId " + invoiceGroupId, updateUser.toString());
				}
				preInvoiceAuditDto.setIsFinalized(isFinalized);
			} else {
				preInvoiceAuditDto.setErrorMessage("Invoice Group " + invoiceGroupId + " is locked. Cannot be Unconsolidated.");
			}
			preInvoiceAuditDto.setInvoiceGroupId(invoiceGroupId);
			preInvoiceAuditDto.setInvoiceRpName(null);
			preInvoiceAuditDto.setClientBatchEntryRpName(null);
			preInvoiceAuditDto.setBatchEntryRpName(null);
			submitReportService.updateInvoiceReportName(preInvoiceAuditDto);
			return preInvoiceAuditDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getMessagesOrWarnings");
		try {
			return this.preInvoiceAuditDao.getMessagesOrWarnings(invoiceGroupId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public void updateInvoiceGroup(String invoiceGroupIds , Date checkPrintDate, String approvalStatus, Integer userId, Boolean isAutoMode) throws Exception {
		preInvoiceAuditDao.updateInvoiceGroup(invoiceGroupIds, checkPrintDate,approvalStatus, userId, isAutoMode);
	}
	@Override
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getInvoiceNotes");
		try {
			return this.preInvoiceAuditDao.getInvoiceNotes(invoiceGroupId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performGtnProcess(Long batchId, Integer updateUser, int isPensionAdjustment) throws Exception {
		int isFinalized = 0;
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnService.getBatchInfo(batchId);
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		if (batchInfo.getBatchStatus().equalsIgnoreCase("Approved")) {
			batchInfo = gtnService.createInvoiceGroup(batchId, updateUser, DateUtil.getCurrentDate());
			Long invoiceGroupId = batchInfo.getInvoiceGroupId();
			
			final String payDate = DateUtil.getCurrentDate();		
			
			result.setInvoiceGroupId(invoiceGroupId);
			result.setClientId(batchInfo.getClientId());
			result.setEorId(batchInfo.getEorId());
			result.setPayDate(payDate);
			result.setBatchId(batchId);
			
			if (isPensionAdjustment != 1) {
				if ("Reissue-Checks".equalsIgnoreCase(batchInfo.getBatchType())) {
					String status = gtnService.reIssueChecks(invoiceGroupId, payDate, updateUser);
					if (PROCESSED.equalsIgnoreCase(status)) {
						if (!paymentService.processReissuePayments(invoiceGroupId, updateUser, 0)) {
							status = ERRORED;
						}
					}
					result.setStatus(status);
					isFinalized = 1;
				} else {
					gtnService.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
					gtnService.createPaySheetsW4StateByInvoiceGroup(invoiceGroupId, updateUser, payDate);
					if ("Adjustment".equalsIgnoreCase(batchInfo.getBatchType())) {
						try {
							gtnService.createNegativesForAdjustments(invoiceGroupId, updateUser);
							
							if (!batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
//								gtnService.processInvoiceGroupAdjustments(invoiceGroupId, updateUser);
							}
						} catch (Exception e) {
							logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
							result.setStatus(ERRORED);
							gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), isFinalized);
							return result;
						}
					}
					
					if (StringUtils.isBlank(batchInfo.getAdjustmentType()) || !batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
						//*********************************GTN RUNS HERE***********************************************
						result.setStatus(runGtn(batchInfo.getClientId(), invoiceGroupId, batchInfo.getEorId(), updateUser, payDate, 0));
					} else {
						if (batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
							// Create offsetting deduction and recoup
							gtnService.processVoidAdjustments(invoiceGroupId, updateUser, batchInfo.getVoidType(), batchInfo.getIsNetReturned());
						}
						result.setStatus(PROCESSED);
					}
				}
				
				if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
					runReports(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, payDate, isFinalized);
				}
				
				if(batchInfo.getAdjustmentType() != null && batchInfo.getAdjustmentType().equalsIgnoreCase("REISSUE_CHECK_PRIOR")) {
					String previousInvoceDate = gtnService.getPreviousInvoicePayDate(batchId);
					String str[] = previousInvoceDate.split("-");
			        String year = str[0];
					final String reissuePayDate = year+"-12-31";	
					gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, reissuePayDate, result.getStatus(), isFinalized);
					result.setPayDate(reissuePayDate);
					gtnService.updateInvoiceGroupPayDate(batchInfo.getInvoiceGroupId(), reissuePayDate, updateUser);
				}
				else {
					gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), isFinalized);
				}
				
				if (result.getStatus().equals(PROCESSED))
				gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(batchInfo.getInvoiceGroupId());
		
			}
		} else if (batchInfo.getBatchStatus().equalsIgnoreCase(INVOICED)) {
			result.setInvoiceGroupId(batchInfo.getInvoiceGroupId());
			if (batchInfo.getProcessStatus().equalsIgnoreCase(RUNNING)) {
				result.setStatus(RUNNING);
			} else {
				result.setStatus(INVOICED);
			}
		} else {
			result.setStatus("Open");
		}
		return result;
	}
	
	@Override
	public PreInvoiceAuditDto performGtnProcessToQueue(Long batchId, Integer updateUser, int isPensionAdjustment) throws Exception {
		
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnService.getBatchInfo(batchId);
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		if (batchInfo.getBatchStatus().equalsIgnoreCase("Approved")) {
			batchInfo = gtnService.createInvoiceGroup(batchId, updateUser, DateUtil.getCurrentDate());
			Long invoiceGroupId = batchInfo.getInvoiceGroupId();
			//Delete invoiceGroupDetails Total
			gtnCalculationDao.deleteInvoiceGroupDetails(invoiceGroupId, updateUser);

			
			final String payDate = DateUtil.getCurrentDate();		
			
			result.setInvoiceGroupId(invoiceGroupId);
			result.setClientId(batchInfo.getClientId());
			result.setEorId(batchInfo.getEorId());
			result.setPayDate(payDate);
			result.setBatchId(batchId);
			
			if (isPensionAdjustment != 1) {
				PreInvoiceBatchDataVO preInvoiceBatchDataVO = new PreInvoiceBatchDataVO();
				preInvoiceBatchDataVO.setBatchInfo(batchInfo);
				preInvoiceBatchDataVO.setResult(result);
				preInvoiceBatchDataVO.setIsPensionAdjustment(isPensionAdjustment);
				preInvoiceBatchDataVO.setUpdatedUser(updateUser);
				String queueStatus = environment.getProperty("QUEUE_ENABLED");
				if (queueStatus != null && queueStatus.equals("true")) {// dulpicate check
					gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.QUEUE);		//sp
					gtnCalculationService.saveInvoiceLog(invoiceGroupId, updateUser,  ProcessTypeEnum.GTN.name()); //sp
					boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceBatchDataVO), ApplicationConstants.QUEUE_TYPE_GTN, Priority.NORMAL, String.valueOf(preInvoiceBatchDataVO.getBatchInfo().getInvoiceGroupId()), "");
					if (!status) {
						this.runAfterGtnProcessFromConsumer(batchInfo, result, updateUser);
					} else {
						result.setStatus(RUNNING);
						result.setInvoiceGroupStatus(RUNNING);
					}
				} else {
					this.runAfterGtnProcessFromConsumer(batchInfo, result, updateUser);
				}
			}
		} else if (batchInfo.getBatchStatus().equalsIgnoreCase(INVOICED)) {
			result.setInvoiceGroupId(batchInfo.getInvoiceGroupId());
			if (batchInfo.getProcessStatus().equalsIgnoreCase(RUNNING)) {
				result.setStatus(RUNNING);
			} else {
				result.setStatus(INVOICED);
			}
		} else {
			result.setStatus("Open");
		}
		return result;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRED, timeout = 2400)
	public void runAfterGtnProcessFromConsumer(GtnBatchInfoDto batchInfo,
			PreInvoiceAuditDto result, Integer updateUser)throws Exception {
	
		//logger.info("GTN process from consumer has started with invoice group ID :" + result.getInvoiceGroupId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "preInvoiceAuditService", "GTN process from consumer has started with invoice group ID"+ result.getInvoiceGroupId() ,updateUser.toString());
	try {
		int isFinalized = 0;
		String payDate = result.getPayDate();
		Long invoiceGroupId = result.getInvoiceGroupId();
		Long batchId = batchInfo.getBatchId();
		gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, RUNNING, 0);
		//logger.debug("Invoice Group Status :" + invoiceGroupId);
		commonDao.saveAPILog(methodName, "preInvoiceAuditService", "Invoice Group Status :"+invoiceGroupId ,updateUser.toString());

		if ("Reissue-Checks".equalsIgnoreCase(batchInfo.getBatchType())) {
			String status = gtnService.reIssueChecks(invoiceGroupId, payDate, updateUser);
			if (PROCESSED.equalsIgnoreCase(status)) {
				if (!paymentService.processReissuePayments(invoiceGroupId, updateUser, 0)) {
					status = ERRORED;
				}
			}
			result.setStatus(status);
			isFinalized = 1;
		} else {
			gtnService.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
			gtnService.createPaySheetsW4StateByInvoiceGroup(invoiceGroupId, updateUser, payDate);
			if ("Adjustment".equalsIgnoreCase(batchInfo.getBatchType())) {
				try {
					gtnService.createNegativesForAdjustments(invoiceGroupId, updateUser);	//sp
					
					if (!batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) { //irrelavant
//						gtnService.processInvoiceGroupAdjustments(invoiceGroupId, updateUser);
					}
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					commonDao.saveAPILog(methodName, "GTN", "Exception in Class :"+e.getMessage(), updateUser.toString());
					result.setStatus(ERRORED);
					gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), isFinalized);
				}
			}
		
			if (StringUtils.isBlank(batchInfo.getAdjustmentType()) || !batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
					
				//*********************************GTN RUNS HERE***********************************************
				result.setStatus(runGtn(batchInfo.getClientId(), invoiceGroupId, batchInfo.getEorId(), updateUser, payDate, 0));		//main job
				}else {
				if (batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
					// Create offsetting deduction and recoup
					gtnService.processVoidAdjustments(invoiceGroupId, updateUser, batchInfo.getVoidType(), batchInfo.getIsNetReturned()); //sp
				}
				result.setStatus(PROCESSED);
			}
		}
		if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
			runReports(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, payDate, isFinalized);
		}
		
		if(batchInfo.getAdjustmentType() != null && batchInfo.getAdjustmentType().equalsIgnoreCase("REISSUE_CHECK_PRIOR")) {
			String previousInvoceDate = gtnService.getPreviousInvoicePayDate(batchId);
			String str[] = previousInvoceDate.split("-");
	        String year = str[0];
	        String currentYear = String.valueOf(DateUtil.getYear(DateUtil.getCurrentDate()));
	        final String reissuePayDate;
	        if(!(year != null && year.equals(currentYear))) {
	        	 reissuePayDate = year+"-12-31";
	        }else {
	        	reissuePayDate = DateUtil.getCurrentDate();
	        }		
			gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, reissuePayDate, result.getStatus(), isFinalized);
			result.setPayDate(reissuePayDate);
			gtnService.updateInvoiceGroupPayDate(batchInfo.getInvoiceGroupId(), reissuePayDate, updateUser);
		}
		else {
			gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), isFinalized);
		}
		
		if (result.getStatus().equals(PROCESSED))
			gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(batchInfo.getInvoiceGroupId());
	

	}catch(Exception e) {
		commonDao.saveAPILog(methodName, "GTN", "Exception Message"+ExceptionUtils.getStackTrace(e) ,updateUser.toString());
		throw e;
		
	}
		
}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
		List<Long> batchIdList = new ArrayList<Long>();
		
		if (StringUtils.isBlank(invoiceDate)) {
			invoiceDate = DateUtil.getCurrentDate();
		}
		
		if (DateUtil.parseDate(invoiceDate).before(DateUtil.getFullDate())) {
			invoiceDate = DateUtil.getCurrentDate();
		}
		
		boolean liveChecksStatus = invoiceDao.checkBatchesWithLiveChecksEnable(batchIds);
		
		if(liveChecksStatus) {
			throw new Exception(ApplicationConstants.CONSOLIDATE_LIVE_CHECKS_VALIDATION);
		}
		
		String[] batchArray = batchIds.split(",");
		for (String strBatchId : batchArray) {
			batchIdList.add(Long.parseLong(strBatchId));
		}
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnService.createInvoiceGroupForConsolidatedBatches(batchIdList, invoiceDate, isOneInvoicePerBatch, updateUser);
		
		gtnService.createPaySheetsByInvoiceGroup(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate);
		gtnService.createPaySheetsW4StateByInvoiceGroup(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate);
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		result.setInvoiceGroupId(batchInfo.getInvoiceGroupId());
		result.setClientId(batchInfo.getClientId());
		result.setEorId(batchInfo.getEorId());
		result.setPayDate(invoiceDate);
		
		if ("Adjustment".equalsIgnoreCase(batchInfo.getBatchType())) {
			try {
				gtnService.createNegativesForAdjustments(batchInfo.getInvoiceGroupId(), updateUser);
				
				if (!batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
//					gtnService.processInvoiceGroupAdjustments(batchInfo.getInvoiceGroupId(), updateUser);
				}
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				result.setStatus(ERRORED);
				gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate, result.getStatus(), 0);
				return result;
			}
		}
		
		//*********************************GTN RUNS HERE***********************************************
		result.setStatus(runGtn(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, invoiceDate, 0));
		
		if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
			runReports(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, invoiceDate, 0);
		}
		
		gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate, result.getStatus(), 0);
		
		if(result.getStatus().equals(PROCESSED)) {
			gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(batchInfo.getInvoiceGroupId());
		}
		preInvoiceAuditDao.netCalcErrorValidation(batchInfo.getInvoiceGroupId(), updateUser);
		List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
		List<InvoiceGroupTotals> invoiceTotalsresult = new ArrayList<InvoiceGroupTotals>();		 
		invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(batchInfo.getInvoiceGroupId(),updateUser);			 
		if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
			invoiceTotalsresult = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
		 }			
		gtnCalculationDao.getInvoiceTotalCompare(batchInfo.getInvoiceGroupId(),updateUser);
		return result;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performRerunGtnProcess(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, String batchList, String invoiceList) throws Exception {
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		if (DateUtil.parseDate(payDate).before(DateUtil.getFullDate())) {
			payDate = DateUtil.getCurrentDate();
		}
		
		String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);
		result.setBatchList(batchList);
		result.setInvoiceList(invoiceList);
		
		PreInvoiceAuditDto auditDto = preInvoiceAuditDao.checkFinalizedOrNot(invoiceGroupId);
		if (auditDto == null) {
			result.setStatus("Unconsolidate");
		} else if (auditDto.getIsFinalized() == 1) {
			result.setStatus("Finalized");
		} else {
			gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, RUNNING, 0);
			
			if (StringUtils.isBlank(adjustmentType) || !adjustmentType.equalsIgnoreCase("CUSTOMER_VOID")) {
				
				//*********************************GTN RUNS HERE***********************************************
				result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, 0));
			} else {
				result.setStatus(PROCESSED);
			}
			
			if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
				runReports(clientId, invoiceGroupId, eorId, updateUser, payDate, 0);
			}
			
			gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, result.getStatus(), 0);
			if (result.getStatus().equals(PROCESSED)) {
				gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(invoiceGroupId);
			}
		}
		return result;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performRerunGtnProcessFromQueue(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, String batchList, String invoiceList) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "performRerunGtnProcessFromQueue",  updateUser.toString());
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		if (DateUtil.parseDate(payDate).before(DateUtil.getFullDate())) {
			payDate = DateUtil.getCurrentDate();
		}
		String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
	
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);
		result.setBatchList(batchList);
		result.setInvoiceList(invoiceList);
		try {
		PreInvoiceAuditDto auditDto = preInvoiceAuditDao.checkFinalizedOrNot(invoiceGroupId);
		if (auditDto == null) {
			result.setStatus("Unconsolidate");
		} else if (auditDto.getIsFinalized() == 1) {
			result.setStatus("Finalized");
		} else {
			gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, RUNNING, 0);
			
			if (StringUtils.isBlank(adjustmentType) || !adjustmentType.equalsIgnoreCase("CUSTOMER_VOID")) {
				
				//*********************************GTN RUNS HERE***********************************************
				result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, 0));
			} else {
				result.setStatus(PROCESSED);
			}
			
			if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
				runReports(clientId, invoiceGroupId, eorId, updateUser, payDate, 0);
			}
			
			gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, result.getStatus(), 0);
			if (result.getStatus().equals(PROCESSED)) {
				gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(invoiceGroupId);
			}
		}
		
	}catch(Exception e) {
		commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), updateUser.toString());
		throw e;
	}
		return result;
}
	
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto finalizeInvoiceGroup(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate) throws Exception {

		String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);
		if (adjustmentType == null) {
			adjustmentType = "";
		}
		if (StringUtils.isBlank(payDate) || DateUtil.parseDate(payDate).before(DateUtil.getFullDate())) {
			payDate = DateUtil.getCurrentDate();
		}

		PreInvoiceAuditDto result = new PreInvoiceAuditDto();				
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);

		PreInvoiceAuditDto auditDto = preInvoiceAuditDao.checkFinalizedOrNot(invoiceGroupId);
		if (auditDto == null) {
			result.setStatus("Unconsolidate");
		} else if (auditDto.getIsFinalized() == 1) {
			result.setStatus("Finalized");
		} else {
			if (auditDto.getStatus().equalsIgnoreCase(RUNNING)) {
				result.setStatus(RUNNING);
			} else {
				String queueStatus = environment.getProperty("QUEUE_ENABLED");
				if (queueStatus != null && queueStatus.equals("false")) {
					gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, RUNNING, 1);
				}
				PreInvoiceAuditDto queueDto = new PreInvoiceAuditDto();
				queueDto.setClientId(clientId);
				queueDto.setUpdateUser(updateUser);
				queueDto.setInvoiceGroupId(invoiceGroupId);
				queueDto.setEorId(eorId);
				queueDto.setPayDate(payDate);
				if (queueStatus != null && queueStatus.equals("true")) {
					gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, "QUEUE", 1);
					gtnCalculationService.saveInvoiceLog(invoiceGroupId, updateUser,  ProcessTypeEnum.INVOICE.name());
					boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(queueDto), ApplicationConstants.QUEUE_TYPE_INVOICE, Priority.NORMAL, String.valueOf(queueDto.getInvoiceGroupId()), "");
					if (!status) {
						this.runInvoiceFromQueue(clientId, invoiceGroupId, eorId, updateUser, payDate, queueDto);
					}
				} else {
					//Running invoice process directly skipping Queue flow
					this.runInvoiceFromQueue(clientId, invoiceGroupId, eorId, updateUser, payDate, queueDto);
				}
			}
		}
		return result;
	}
	
	@Override
	public void runInvoiceFromQueue(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, PreInvoiceAuditDto preInvoiceAuditDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "INVOICE", "runInvoiceFromQueue", updateUser.toString());
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);
		String approveStatus = preInvoiceAuditDto.getApprovalStatus() == null ? "0" : preInvoiceAuditDto.getApprovalStatus();
		String autoMode = preInvoiceAuditDto.getIsAutoMode() == null ? "N" : preInvoiceAuditDto.getIsAutoMode();
		int isFinalized  = 1;
		String batchType = timecardService.getBatchTypeByInvoiceGroupId(invoiceGroupId);
		
		if(preInvoiceAuditDto.getInvoiceRpName() != null) {
			File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), preInvoiceAuditDto.getInvoiceRpName());
			if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {
				resultFile.delete();
			}
		}else {
			String reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(preInvoiceAuditDto.getInvoiceGroupId(), ApplicationConstants.INVOICE);
			File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportNameFromDB+".pdf");
			if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {
				resultFile.delete();
			}
		}
		
		
		gtnService.updateInvoiceGroupStatus(invoiceGroupId, preInvoiceAuditDto.getUpdateUser(), preInvoiceAuditDto.getPayDate(), "RUNNING", 1);
		if (StringUtils.isBlank(adjustmentType) || !adjustmentType.equalsIgnoreCase("CUSTOMER_VOID")) {
			try {
				if(batchType.equalsIgnoreCase(PENSION_BATCH)){
					result.setStatus(PROCESSED);
					PreInvoiceAuditDto invGrpDetails = gtnService.getInvoiceGroupDetails(invoiceGroupId);
					gtnService.updateTimecardsWithPaySheetId(invoiceGroupId, updateUser, invGrpDetails);        //sp

		            // Delete Fees, EOR/Billing Taxes, Workers Comp, Billable Deductions
		            gtnService.deleteFeesTaxesByInvg(invoiceGroupId, updateUser, invGrpDetails);            //sp

		            // delete GTN deductions
		            gtnService.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser); 
					if (!gtnService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
						result.setStatus(ERRORED);
					}
					// RUN PRORATION BILLING / SPLIT GTN BILLING
					
					PostGtnDto postGtnDto = new PostGtnDto();
					postGtnDto.setInvoiceGroupId(invoiceGroupId);
					postGtnDto.setUpdateUser(updateUser);
					postGtnDto.setProcedureReturnCode(0);
					postGtnDto.setErrorMessage(EMPTY_STRING);
					postGtnDto = gtnService.runProrateBillingProcess(postGtnDto, invGrpDetails);

					 if (postGtnDto.getProcedureReturnCode() < 0 ) {
						 result.setStatus(ERRORED);
					 }

					 Integer returnValue = 0;
						returnValue = gtnService.updateInvoiceTotalByInvoiceGroup(invoiceGroupId, updateUser, invGrpDetails);
						if(returnValue == 1) {
							gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "Updated InvoiceTotal", invGrpDetails);					
						}else {
							postGtnDto.setErrorMessage("Error while updating invoice total");
							throw new Exception(postGtnDto.getErrorMessage());	
						}

						// Update Year end date
						preInvoiceAuditDao.updateYearEndDate(invoiceGroupId);
				}else {
					//*********************************GTN RUNS HERE***********************************************
					result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, isFinalized));
				}
			//logger.info("Finalize: Run gtn completed with status "+ result.getStatus() +" for invoice group id "+ invoiceGroupId);
				commonDao.saveAPILog(methodName, "INVOICE", "Finalize: Run gtn completed with status "+ result.getStatus() +" for invoice group id "+ invoiceGroupId, null);
				if(autoMode != null && autoMode.equalsIgnoreCase("Y") && result.getStatus() != null && result.getStatus().equalsIgnoreCase(ERRORED)) {
					String subject = EMPTY_STRING;
					String toAddresses = EMPTY_STRING;
					String ccAddresses = EMPTY_STRING;
					StringBuilder message = new StringBuilder();
					ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
					String serverEnvironment = resource.getString("serverEnvironment");
					String environmentName = "";
					if (!"PROD".equals(serverEnvironment)) {
						environmentName = " in "+serverEnvironment;
						toAddresses = environment.getProperty("NON_PROD_EMAILS");
					}
					else {
						toAddresses = environment.getProperty("AUTO_CHECKS_PRINT_EMAIL");
					}
					subject = "Invoice Group Id " + invoiceGroupId + " Errored "+environmentName;
					message.append("Hi,\n\nInvoice Group Id " ).append( invoiceGroupId ) .append(" is Errored in Finalize Process" );
					message.append("\n\nThanks\nCapsPay Team");
					toAddresses=toAddresses.trim();
					if(!toAddresses.isEmpty()) {
						emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
					}
				}
			} catch (Exception e) {
				if(autoMode != null && autoMode.equalsIgnoreCase("Y") && e.getMessage() != null && !e.getMessage().isEmpty()) {
					String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
					String ccAddresses = EMPTY_STRING;
					StringBuilder message = new StringBuilder();
					ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
					String serverEnvironment = resource.getString("serverEnvironment");
					String environmentName = "";
					if (!"PROD".equals(serverEnvironment)) {
						environmentName = " in "+serverEnvironment;
					}
					String subject = "Invoice Group Id" + invoiceGroupId + " Errored "+environmentName;
					message.append("Hi,\n\nInvoice Group Id " ).append( invoiceGroupId ) .append(" is Errored in Finalize Process \n" );
					message.append(e.getMessage()).append(" \n");
					message.append("\n\nThanks\nCapsPay Team");
					emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
				}
			}
		} else {
			// undelete recoup Deductions
			if (adjustmentType.equalsIgnoreCase("CUSTOMER_VOID")) {
				//logger.debug("Finalize: Starting Recoup Deduction creation for invoice group id "+ invoiceGroupId);
				commonDao.saveAPILog(methodName, "INVOICE", "Finalize: Starting Recoup Deduction creation for invoice group id "+ invoiceGroupId, updateUser.toString());
				preInvoiceAuditDao.createRecoupDeduction(invoiceGroupId, updateUser);
			}
			result.setStatus(PROCESSED);
		}
		
		if ((StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) && (autoMode == null || autoMode.equalsIgnoreCase("N") || approveStatus.equalsIgnoreCase("3"))) {
			//logger.debug("Finalize: Run reports started for invoice group id "+ invoiceGroupId);
			commonDao.saveAPILog(methodName, "INVOICE", "Finalize: Run reports started for invoice group id "+ invoiceGroupId, updateUser.toString());
			runReports(clientId, invoiceGroupId, eorId, updateUser, payDate, 1);
		}

        // Checking Net Calc Error
        boolean checkNetCalc = gtnService.checkForNetCalError(invoiceGroupId, Long.valueOf(eorId), updateUser);
        if (checkNetCalc) {
            result.setStatus(ERRORED);
        }
		if(!result.getStatus().equalsIgnoreCase(ERRORED)) {
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, PROCESSED);
		}else {
			//logger.debug("Finalize: invoice group id "+ invoiceGroupId+" after run reports");
			commonDao.saveAPILog(methodName, "INVOICE", "Finalize: invoice group id "+ invoiceGroupId+" after run reports", updateUser.toString());
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, ERRORED);
			invoiceGroupService.sendEventOnInvoiceGroupChange(invoiceGroupId);
		}
		
		if(StringUtils.isNotEmpty(result.getStatus()) && result.getStatus().equalsIgnoreCase(PROCESSED) 
				//&& result.getIsFinalized()==1 
				&& !StringUtils.isBlank(approveStatus) 
				&& (approveStatus.equalsIgnoreCase("1") || approveStatus.equalsIgnoreCase("2"))
				&& autoMode.equalsIgnoreCase("Y")
				&& !batchType.equalsIgnoreCase(PENSION_BATCH)){
			
		
				PrintJobDto printJobDto = new PrintJobDto();
				List<PrintJobDto> printJobLst = new ArrayList<PrintJobDto>();
				Integer bankId = preInvoiceAuditDao.getBankIdForOfficeLoc(preInvoiceAuditDto.getOfficeId(), eorId, preInvoiceAuditDto.getInvoiceGroupId());
				commonDao.saveAPILog(methodName, "INVOICE", "Bank Id - "+bankId+" set at before Pushing to queue, for Invgrp Id "+invoiceGroupId, updateUser.toString());
				//logger.info("Bank Id - "+bankId+" set at before Pushing to queue, for Invgrp Id "+invoiceGroupId);
				printJobDto.setInvoiceGroupId(invoiceGroupId);
				printJobDto.setClientId(clientId);
				printJobDto.setEorId(eorId);
				printJobDto.setPayDate(payDate);
				printJobDto.setIsAutoMode(preInvoiceAuditDto.getIsAutoMode());
				printJobDto.setApprovalStatus(preInvoiceAuditDto.getApprovalStatus());
				printJobDto.setCheckPrintDate(preInvoiceAuditDto.getCheckPrintDate());
				printJobDto.setBankId(bankId);
				printJobDto.setUserId(updateUser);
				printJobLst.add(printJobDto);
				gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.QUEUE);
				gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(printJobLst), ApplicationConstants.QUEUE_TYPE_CHKPRINT, Priority.VERYHIGH, invoiceGroupId+"", "");
			}	
	}
	
	public void runReports(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, int isFinalized) throws Exception {
		// Customer void 
		PreInvoiceAuditDto preInvoiceAudit = new PreInvoiceAuditDto();
		preInvoiceAudit.setInvoiceGroupId(invoiceGroupId);
		preInvoiceAudit.setClientId(clientId);
		preInvoiceAudit.setUserId(updateUser.toString());
		preInvoiceAudit.setEorId(eorId);
		preInvoiceAudit.setInvoiceGroupStatus(PROCESSED);
		preInvoiceAudit.setStatus(PROCESSED);
		preInvoiceAudit.setIsGtnContinuation(1);
		InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
		/*
		 * if(invoiceGroup.getStatus() != null && !invoiceGroup.getStatus().isEmpty() &&
		 * (InvoiceGroupStatusEnum.Running.name().equals(invoiceGroup.getStatus()))) {
		 * gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId,
		 * GtnConstants.PROCESSED); }
		 */
		
		submitReportService.generateReports(preInvoiceAudit, false);		
	}
	
	private String runGtn(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, int isFinalized) throws Exception  {
		try {
			
			PreInvoiceAuditDto invGrpDetails = gtnService.getInvoiceGroupDetails(invoiceGroupId);

			logger.info("Starting GTN process for invoice group " + invoiceGroupId);
			// Update timecards By InvoiceGroupId
			gtnService.updateTimecardsWithPaySheetId(invoiceGroupId, updateUser, invGrpDetails);		//sp
			
			logger.info("pre-gtn stored procedure is started for invoice group " + invoiceGroupId);
			int returnCode = gtnService.runPreGtnByInvoiceGroupId(invoiceGroupId, updateUser, isFinalized, invGrpDetails); //sp
			
			if (returnCode < 0 ) {
				throw new Exception("PRE GTN Error");
			}
			// Delete Fees, EOR/Billing Taxes, Workers Comp, Billable Deductions
			gtnService.deleteFeesTaxesByInvg(invoiceGroupId, updateUser, invGrpDetails);			//sp
			
			// delete GTN deductions
			gtnService.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);		//sp
			
			String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);				// sql query
			//insert Positive taxes for CUSTOM_CREDIT_DEBIT based on flags
			if (StringUtils.isNotBlank(adjustmentType) && adjustmentType.equalsIgnoreCase("CUSTOM_CREDIT_DEBIT")) {
				gtnService.createPositivesForCustomCreditDebitAdjustments(invoiceGroupId, updateUser);	//sp
			}
			
			// Calculate new deductions
			Map<Integer, List<GtnDeductionDto>> deductionList = new HashMap<Integer, List<GtnDeductionDto>>();
			deductionList = gtnService.calculateGtnDeductions(invoiceGroupId, updateUser, payDate, invGrpDetails);  
			if (deductionList.get(-1) != null) {
				return ERRORED;
			}
			
			if (!deductionList.isEmpty()) {
				Set<Long> fringe401KSet = deductionList.values().stream().flatMap(e->e.stream()).filter(e->e.getDeductionClass().contains("401K")).map(e->e.getTimecardHeaderId()).collect(Collectors.toSet());
				for ( Long timecardHeaderId : fringe401KSet) {
					Integer fringeResult = fringeService.calculateFringes(timecardHeaderId, updateUser, true, true);
					gtnService.updateTimecardHeaderTotals(timecardHeaderId);
					/*BigDecimal totalGross = gtnCalculationDao.getTotalGross(timecardHeaderId);
					if(CommonUtil.nullCheck(totalGross).compareTo(BigDecimal.ZERO)>0) {
						TimecardHeader tch = commonDao.getEntityById(TimecardHeader.class, timecardHeaderId);
						tch.setTotalGross(totalGross);
						tch.setUpdateUser(updateUser);
						tch.setUpdateDatetime(new Date());
						gtnCalculationDao.saveTimeCardGross(tch);
					}*/
				}
			}
			
			Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData = gtnService.getMtdLocalTaxLimitList();
			// Calculate EOR Taxes
			if (!gtnService.calculatedEorTaxes(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser, invGrpDetails)) { // only preTax deductions
			return ERRORED;
			}

		   // Calculate Canada Taxes
			if (!payCalcService.calculateCanadaTaxes(invoiceGroupId, updateUser)){
				return ERRORED;
			}

			// Calculate Billing Taxes
			if (!gtnService.calculatedBillingTaxes(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser, invGrpDetails)) {
				return ERRORED;
			}
			
			// Calculate Workers comp
			if (!gtnService.calculatedWorkersComp(eorId, invoiceGroupId, payDate, updateUser, invGrpDetails)) {
				return ERRORED;
			}
			
			// Calculate Fees // Add Conditions - isRecalcBilling/billingOK/
			if (!gtnService.processFeeOnTaxes(invoiceGroupId, clientId, eorId, payDate, updateUser, invGrpDetails)) {
				return ERRORED;	
			}

			// Calculate workers comp
			if (!gtnService.processFeesOnWComp(invoiceGroupId, clientId, eorId, payDate, updateUser, invGrpDetails)) {
				return ERRORED;	
			}

			// Calculate fees on gross amount
			if (!gtnService.processFeeOnGross(invoiceGroupId, clientId, eorId, payDate, updateUser, invGrpDetails)) {
				return ERRORED;	
			}

			// Calculate fees on fringe amount
			if (!gtnService.processFeeOnFringes(invoiceGroupId, clientId, eorId, payDate, updateUser, invGrpDetails)) {
				return ERRORED;
			}
			
			// Calculate batch level fees
			if (!gtnService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
				return ERRORED;
			}
			
			
			// Update Tax Id for PS_EOR_TAX AND TC_TIMECARD_BILLING_TAX
			gtnService.updateTaxIdsByInvoiceGroup(invoiceGroupId, updateUser, invGrpDetails);

			// Update US Fed and State tax for Canada
			payCalcService.reduceUSTaxBasedOnCanada(invoiceGroupId, updateUser);

			// Delete old employee payments if any
			gtnService.deleteEmployeeCheckPayments(invoiceGroupId);

			//Tax Relief Process - CARES Act
			gtnService.taxReliefInsert(invoiceGroupId, updateUser);
			
			// process employee payment
			if (!paymentService.processEmployeePayments(invoiceGroupId, updateUser, isFinalized, invGrpDetails)) {
				return ERRORED;
			}
			
			PostGtnDto postGtnDto = new PostGtnDto();
			postGtnDto.setInvoiceGroupId(invoiceGroupId);
			postGtnDto.setUpdateUser(updateUser);
			postGtnDto.setProcedureReturnCode(0);
			postGtnDto.setErrorMessage(EMPTY_STRING);
			
			// Process Minor Trust Funds
			gtnService.saveOrUpdateMinorTrustFunds(invoiceGroupId, payDate, updateUser, invGrpDetails);
			
			// Process Garnishment 
			if (!garnishmentService.processEmployeeGarnishments(invoiceGroupId, payDate, updateUser)) {
				return ERRORED;
			}
			List<ReportGroupAutomationDetailDto> checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
			List<ReportGroupAutomationDetailDto> automatedReports = gtnCalculationService.getReportGroupDetailsByInvGrp(invoiceGroupId);
			checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
			for (ReportGroupAutomationDetailDto report : automatedReports) {
				if (report.getIsCheck() == 1) {
					checkReports.add(report);
				}
			}
			if (!checkReports.isEmpty()) {
				Long reportId = checkReports.get(0).getReportId();
				//commonDao.saveAPILog("runGtn()","runGtn", "Report Id is null updatingReportIdAndReportGroupId : "+ reportId,null);
				if (reportId != null) {
					gtnCheckPrintService.updatePaySheetPayPeriodsAndReportIds(invoiceGroupId, checkReports.get(0).getReportId(), null);
				}
			}

			if (!gtnService.calculateWestHollywoodSickTime(postGtnDto.getInvoiceGroupId(), (int) postGtnDto.getUpdateUser(), invGrpDetails)) {
				return ERRORED;
			}

			if (!gtnService.calculateSFSickTime(postGtnDto.getInvoiceGroupId(), (int) postGtnDto.getUpdateUser(), invGrpDetails)) {
				return ERRORED;
			}

			if (!gtnService.calculateChicagoSickTime(postGtnDto.getInvoiceGroupId(), (int) postGtnDto.getUpdateUser(), invGrpDetails)) {
				return ERRORED;
			}
			if (!gtnService.calculateRegularSickTime(postGtnDto.getInvoiceGroupId(), (int) postGtnDto.getUpdateUser(), invGrpDetails)) {
				return ERRORED;
			}
			if (!gtnService.calculateGeneralRegularSickTime(postGtnDto.getInvoiceGroupId(), (int) postGtnDto.getUpdateUser(), invGrpDetails)) {
				return ERRORED;
			}
			if (!gtnService.calculateGeneralPoolSickTime(postGtnDto.getInvoiceGroupId(), (int) postGtnDto.getUpdateUser(), invGrpDetails)) {
				return ERRORED;
			}

			// Vacation Accrual Calculation
			gtnService.vacationAccrualCalculation(postGtnDto, invGrpDetails);

			// RUN PRORATION BILLING / SPLIT GTN BILLING
			postGtnDto = gtnService.runProrateBillingProcess(postGtnDto, invGrpDetails);
			
			if (postGtnDto.getProcedureReturnCode() < 0 ) {
				throw new Exception("Proration billing Error: " + postGtnDto.getErrorMessage());
			}
			
			//Calling Handling Fee SP getHandlingFeeByTimecard
			gtnService.calculateHandlingFeeByTimecard(invoiceGroupId);
			
			// Run  POST GTN validation
			postGtnDto = new PostGtnDto();
			postGtnDto.setInvoiceGroupId(invoiceGroupId);
			postGtnDto.setIsFinalized(isFinalized);
			postGtnDto.setUpdateUser(updateUser);
			postGtnDto.setProcedureReturnCode(0);
			postGtnDto.setErrorMessage(EMPTY_STRING);
			postGtnDto.setIsCheckPrinting(0);
           
			postGtnDto = gtnService.runPostGtnByInvoiceGroupId(postGtnDto, invGrpDetails);
			 Integer returnValue = 0;
				returnValue = gtnService.updateInvoiceTotalByInvoiceGroup(invoiceGroupId, updateUser, invGrpDetails);
				if(returnValue == 1) {
					gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "Updated InvoiceTotal", invGrpDetails);					
				}else {
					postGtnDto.setErrorMessage("Error while updating invoice total");
					throw new Exception(postGtnDto.getErrorMessage());	
				}
			if (postGtnDto.getProcedureReturnCode() < 0 ) {
				throw new Exception("POST GTN Error: " + postGtnDto.getErrorMessage());
			}
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "Completed GTN Process", invGrpDetails);		
			
			return PROCESSED;
		} catch (Exception e) {
			String methodName = new Throwable().getStackTrace()[0].getMethodName();
			commonDao.saveAPILog("runGtn()","Exception", "Exception Occured due to : "+ ExceptionUtils.getStackTrace(e),null);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			
		}
		return ERRORED;
	}
	
	private void saveInvoiceMessage(Long invoiceGroupId, Integer updateUser, String messageType, String message) {
		InvoiceMessage invoiceMessage = new InvoiceMessage();
		invoiceMessage.setSeverity(ERROR);
		invoiceMessage.setMessageType(messageType);
		invoiceMessage.setDeleted(0);
		invoiceMessage.setMessage(message);
		invoiceMessage.setCreatedUser(updateUser);
		invoiceMessage.setInvoiceGroupId(invoiceGroupId);
		if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
			invoiceMessage.setInvoiceGroupId(null);
		}
		if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
			invoiceMessage.setInvoiceSheetId(null);
		}
		invoiceMessage.setCreatedDatetime(new Date());
		this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
		logger.info(invoiceMessage.getMessage());
	}
	
	@Override
	public void updateTimecardGrossDefaults(Long batchId) {
		logger.info("PreInvoiceAuditServiceImpl -> updateTimecardGrossDefaults");
		this.preInvoiceAuditDao.updateTimecardGrossDefaults(batchId);
	}
	
	public void setPreInvoiceAuditDao(PreInvoiceAuditDao preInvoiceAuditDao) {
		this.preInvoiceAuditDao = preInvoiceAuditDao;
	}

	@Override
	public int getPositiveTimecardsByBatch(Long batchId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPositiveTimecardsByBatch");
		List<TimecardHeaderDto> positiveTimecards = new ArrayList<TimecardHeaderDto>();
		positiveTimecards = voidAdjustmentDao.getPositiveTimecardsByBatch(batchId);
		if (positiveTimecards == null || positiveTimecards.isEmpty()) {
			return 0;
		} else {
			return 1;
		}
	}

	@Override
	public void updateInvoiceGroupAutoSave(List<PreInvoiceAuditDto> invoiceGroups) throws Exception {
		
		boolean isAutoMode = invoiceGroups.get(0).getIsAutoMode().equalsIgnoreCase("Y") ? true : false;
		Date checkPrintDate = invoiceGroups.get(0).getCheckPrintDate()==null ? null 
				: new SimpleDateFormat("yyyy-MM-dd").parse(invoiceGroups.get(0).getCheckPrintDate());
 		
		preInvoiceAuditDao.updateInvoiceGroup(invoiceGroups.get(0).getInvoiceGroups(), checkPrintDate,
				invoiceGroups.get(0).getApprovalStatus(), invoiceGroups.get(0).getUpdateUser(), isAutoMode);		
	}
	
	@Override
	public PreInvoiceAuditDto ProcressPensionBatch(Long batchId, Integer updateUser) throws Exception {
		
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnService.getBatchInfo(batchId);
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		if (batchInfo.getBatchStatus().equalsIgnoreCase("Approved")) {
			batchInfo = gtnService.createInvoiceGroup(batchId, updateUser, DateUtil.getCurrentDate());
			Long invoiceGroupId = batchInfo.getInvoiceGroupId();
			
			final String payDate = DateUtil.getCurrentDate();		
			
			result.setInvoiceGroupId(invoiceGroupId);
			result.setClientId(batchInfo.getClientId());
			result.setEorId(batchInfo.getEorId());
			result.setPayDate(payDate);
			result.setBatchId(batchId);
			
			gtnService.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
			gtnService.createPaySheetsW4StateByInvoiceGroup(invoiceGroupId, updateUser, payDate);
			
		} else if (batchInfo.getBatchStatus().equalsIgnoreCase(INVOICED)) {
			result.setInvoiceGroupId(batchInfo.getInvoiceGroupId());
			if (batchInfo.getProcessStatus().equalsIgnoreCase(RUNNING)) {
				result.setStatus(RUNNING);
			} else {
				result.setStatus(INVOICED);
			}
		} else {
			result.setStatus("Open");
		}
		return result;
	}
	
	
	/*
	 * @Override public PreInvoiceAuditDto checkNetCalcError(PreInvoiceAuditDto
	 * preInvoiceAuditDto) { NetCalcDetailsDto calcDetailsDto =
	 * preInvoiceAuditDao.getNetCalcDetails(preInvoiceAuditDto.getInvoiceGroupId(),
	 * preInvoiceAuditDto.getUpdateUser());
	 * if(calcDetailsDto.getNetCheck().compareTo(BigDecimal.ZERO)!=0 &&
	 * calcDetailsDto.getNetPsCalc().compareTo(BigDecimal.ZERO)!=0) {
	 * if(preInvoiceAuditDto.getIsNetCalcError()==0) {
	 * preInvoiceAuditDao.updateNetCalcError(preInvoiceAuditDto.getInvoiceGroupId(),
	 * 1); preInvoiceAuditDto.setIsNetCalcError(1); } }else {
	 * if(preInvoiceAuditDto.getIsNetCalcError()==1) {
	 * preInvoiceAuditDao.updateNetCalcError(preInvoiceAuditDto.getInvoiceGroupId(),
	 * 0); preInvoiceAuditDto.setIsNetCalcError(0); } }
	 * 
	 * return preInvoiceAuditDto; }
	 */
	
	public List<InvoiceGroupTotals> saveInvoiceGroupTotals(List<InvoiceGroupTotals> invoiceGroupTotalsList)throws Exception{
		
		invoiceGroupTotalsList = preInvoiceAuditDao.saveInvoiceGroupTotals(invoiceGroupTotalsList);
		
		return invoiceGroupTotalsList;
	}

	@Override
	public InvoiceGroup saveOrUpdateInvoiceGroup(InvoiceGroup invoiceGroup) throws Exception{
		commonDao.saveAPILog("saveOrUpdateInvoiceGroup","Saving Invoice Group" ,"Save Invoice Group "+invoiceGroup.getInvoiceGroupId(), "");
		return preInvoiceAuditDao.saveOrUpdateInvoiceGroup(invoiceGroup);
	}

	@Override
	public List<InvoiceGroupStatusDto> checkForFinalizeAndApprovalStatus(List<PreInvoiceAuditDto> invoiceGroupList) {
		List<InvoiceGroupStatusDto> invoiceGroupStatusList = new ArrayList<InvoiceGroupStatusDto>();
		try {
			List<String> invoiceGroupValues = invoiceGroupList.stream()
					.map(obj -> String.valueOf(obj.getInvoiceGroupId()))
					.collect(Collectors.toList());
			String invoiceGroups = String.join(",", invoiceGroupValues);
			commonDao.saveAPILog("checkForFinalizeAndApprovalStatus", "CheckStatus", "Check statuses of InvoiceGroupIds " + invoiceGroups, "");
			invoiceGroupStatusList = preInvoiceAuditDao.checkForFinalizeAndApprovalStatus(invoiceGroups);

		} catch (Exception e) {
			commonDao.saveAPILog("checkForFinalizeAndApprovalStatus", "Exception", "Exception Occured due to : "+ ExceptionUtils.getStackTrace(e), "");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+ExceptionUtils.getMessage(e));
		}
		return invoiceGroupStatusList;
	}

	@Override
	public List<InvoiceGroupStatusDto> checkForPrintCheckStatus(String invoiceGroupIds) throws Exception {
		List<InvoiceGroupStatusDto> invoiceGroupStatusList = new ArrayList<InvoiceGroupStatusDto>();
		try {
			commonDao.saveAPILog("checkForPrintCheckStatus", "CheckStatus", "Check statuses of InvoiceGroupIds " + invoiceGroupIds, "");
			invoiceGroupStatusList = preInvoiceAuditDao.checkForFinalizeAndApprovalStatus(invoiceGroupIds);
		} catch (Exception e) {
			commonDao.saveAPILog("checkForFinalizeAndApprovalStatus", "Exception", "Exception Occured due to : "+ ExceptionUtils.getStackTrace(e), "");
		}
		return invoiceGroupStatusList;
	}

    @Override
    public PreInvoiceAuditUploadResponseDto uploadPreInvoiceAuditDocument(PreInvoiceAuditUploadRequestDto preInvoiceAuditUploadRequestDto) throws Exception {
        try {
            InvoiceGroupDto invoiceGroupByBatchId = invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(preInvoiceAuditUploadRequestDto.getBatchId());
            if (invoiceGroupByBatchId == null || invoiceGroupByBatchId.getInvoiceGroupId() == null) {
                logger.warn("No invoice group found for batchId: {}", preInvoiceAuditUploadRequestDto.getBatchId());
                return new PreInvoiceAuditUploadResponseDto(null);
            }

            List<PreInvoiceAuditDto> preInvoiceAuditList = this.getPreInvoiceAuditList(
                    preInvoiceAuditUploadRequestDto.getEorId(),
                    invoiceGroupByBatchId.getInvoiceGroupId(),
                    null, null, null, 0, null, null, null, null, null, 0, 1, "", "");

            if (CollectionUtils.isEmpty(preInvoiceAuditList)) {
                logger.warn("No pre-invoice audit data found for eorId: {} and invoiceGroupId: {}",
                        preInvoiceAuditUploadRequestDto.getEorId(), invoiceGroupByBatchId.getInvoiceGroupId());
                return new PreInvoiceAuditUploadResponseDto(null);
            }

            // Process only the first item directly instead of using stream
            PreInvoiceAuditDto auditItem = preInvoiceAuditList.get(0);
            auditItem.setType(UploadTypeEnum.PREINVOICE);

            StudioPlusFileUploadVO uploadVO = new StudioPlusFileUploadVO();
            uploadVO.setInvoiceGroupId(invoiceGroupByBatchId.getInvoiceGroupId().intValue());
            uploadVO.setBatches(String.valueOf(preInvoiceAuditUploadRequestDto.getBatchId()));

            String fileReferenceId = null;

            Map<String, FMSDataVO> responseMap = preInvoicePacketService.processInvoicePacket(auditItem, null, null, uploadVO);

            if (responseMap != null && responseMap.containsKey("FMS-DATA")) {
                FMSDataVO fmsData = responseMap.get("FMS-DATA");
                if (fmsData != null) {
                    fileReferenceId = fmsData.getFileRefId();
                }
            }

            return new PreInvoiceAuditUploadResponseDto(fileReferenceId);

        } catch (Exception e) {
            logger.error("Error uploading pre-invoice audit document for batchId: {}, eorId: {}.",
                    preInvoiceAuditUploadRequestDto.getBatchId(),
                    preInvoiceAuditUploadRequestDto.getEorId(),
                    e);
            throw e;
        }
    }
}
