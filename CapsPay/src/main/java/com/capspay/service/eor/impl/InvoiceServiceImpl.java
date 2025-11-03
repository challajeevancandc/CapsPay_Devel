package com.capspay.service.eor.impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceBalanceDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.*;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.ClientCoordinatorEmailDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.invoicegroup.InvoiceGroupService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.*;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.File;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.*;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.STR_COMMA_SPACE;


@Transactional
@Service(value = "invoiceService")
public class InvoiceServiceImpl implements InvoiceService {
private static final Logger logger = LoggerFactory.getLogger(InvoiceServiceImpl.class);
	
	@Autowired
	InvoiceDao invoiceDao; 
	
	@Autowired
	InvoiceBalanceDao invoiceBalanceDao;
	
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	BatchDao batchDao;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@Autowired
	InvoiceGroupService invoiceGroupService;

	@Override
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId,Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer showAutoMode, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, Integer isFMSRequest) throws Exception {
		logger.info("InvoiceServiceImpl -> getInvoiceList");
		try {
			List<PreInvoiceAuditDto> invoiceList = invoiceDao.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, showAutoMode, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, isFMSRequest);
			return invoiceList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	//UnFinalize button 
	public Integer unFinalizeInvoice(List<UnfinalizeInvoiceDto> unfinalizeInvoiceList, boolean isAdmin) throws Exception {
		logger.info("InvoiceServiceImpl -> unFinalizeInvoice");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Integer result = 0;
		String executiveInvoiceGrp = EMPTY_STRING;
		String nonExecutiveInvoiceGrp = EMPTY_STRING;
		String checkInvoiceGrpLocked = EMPTY_STRING;
		try {
			if (!isAdmin) {
				for (UnfinalizeInvoiceDto invoice : unfinalizeInvoiceList) {
					if (StringUtils.isBlank(checkInvoiceGrpLocked)) {
						checkInvoiceGrpLocked = EMPTY_STRING + invoice.getInvoiceGroupId();
					} else {
						checkInvoiceGrpLocked = checkInvoiceGrpLocked + STR_COMMA_SPACE + invoice.getInvoiceGroupId();
					}
				}
				 
				checkInvoiceGrpLocked = "(" + checkInvoiceGrpLocked + ")";
				int isLocked = invoiceDao.checkInvoiceGroupLocked(checkInvoiceGrpLocked);
				if (isLocked == 1) {
					return -3;
				}
			}
			for (UnfinalizeInvoiceDto invoice : unfinalizeInvoiceList) {
				Integer isSent = invoiceDao.checkSentToGLOrNot(invoice.getInvoiceGroupId());
				if (isSent == 1) {
					return -2;
				}
			}
			
			for (UnfinalizeInvoiceDto invoice : unfinalizeInvoiceList) {
				if (invoice.getIsExecutivePay() == 1) {
					if (StringUtils.isBlank(executiveInvoiceGrp)) {
						executiveInvoiceGrp = EMPTY_STRING + invoice.getInvoiceGroupId();
					} else {
						executiveInvoiceGrp = executiveInvoiceGrp + STR_COMMA_SPACE + invoice.getInvoiceGroupId();
					}
				} else {
					if (StringUtils.isBlank(nonExecutiveInvoiceGrp)) {
						nonExecutiveInvoiceGrp = EMPTY_STRING + invoice.getInvoiceGroupId();
					} else {
						nonExecutiveInvoiceGrp = nonExecutiveInvoiceGrp + STR_COMMA_SPACE + invoice.getInvoiceGroupId();
					}
				}
			}

			result = invoiceDao.unFinalizeInvoice(executiveInvoiceGrp, nonExecutiveInvoiceGrp, unfinalizeInvoiceList.get(0).getUserId());
			this.sendEventOnInvoiceGroupChange(executiveInvoiceGrp);
			this.sendEventOnInvoiceGroupChange(nonExecutiveInvoiceGrp);

			for (UnfinalizeInvoiceDto invoice : unfinalizeInvoiceList) {
				try {
					String fileName = StringEscapeUtils.escapeHtml4(invoice.getInvoiceGroupId() + "_Checks.pdf");

					File fxsPrintedCheck = new File(environment.getProperty("MOUNT_PATH") + "printedChecks/", fileName);
					File tempChecks = new File(environment.getProperty("FILESERVER_CHK_OUTPATH"), fileName);
					File tempJPrints = new File(environment.getProperty("FILESERVER_TMPPATH"), invoice.getInvoiceGroupId() + "_Checks.jprint");
					if (fxsPrintedCheck.exists()) {
						fxsPrintedCheck.delete();
						commonDao.saveAPILog(methodName, "Unfinalize", "Checks deleted from path : " + environment.getProperty("MOUNT_PATH") + "printedChecks/"+" for invoice group: "+invoice.getInvoiceGroupId(),invoice.getUserId()+"");
						//commonDao.saveScheduleJobLog(invoice.getInvoiceGroupId() + "", "PCHK", "Checks deleted from path : " + environment.getProperty("MOUNT_PATH") + "printedChecks/");
					}
					if (tempChecks.exists()) {
						tempChecks.delete();
						commonDao.saveAPILog(methodName, "Unfinalize", "Checks deleted from path : " + environment.getProperty("FILESERVER_CHK_OUTPATH") + "printedChecks/"+" for invoice group: "+invoice.getInvoiceGroupId(),invoice.getUserId()+"");
						//commonDao.saveScheduleJobLog(invoice.getInvoiceGroupId() + "", "PCHK", "Checks deleted from path : " + environment.getProperty("FILESERVER_CHK_OUTPATH"));
					}
					if (tempJPrints.exists()) {
						tempJPrints.delete();
						commonDao.saveAPILog(methodName, "Unfinalize", "Jprint flie deleted from path : \" + environment.getProperty(\"FILESERVER_TMPPATH\")"+" for invoice group: "+invoice.getInvoiceGroupId(),invoice.getUserId()+"");
						//commonDao.saveScheduleJobLog(invoice.getInvoiceGroupId() + "", "PCHK", "Jprint flie deleted from path : " + environment.getProperty("FILESERVER_TMPPATH"));
					}

				} catch (Exception ex) {
					commonDao.saveAPILog(methodName, "Unfinalize", "Error occured while deleting chekcs from paths : " + environment.getProperty("FILESERVER_CHK_OUTPATH") + " & " + environment.getProperty("MOUNT_PATH") + "printedChecks/" + " reason : " + ex.getMessage()+" for invoice group: "+invoice.getInvoiceGroupId(),invoice.getUserId()+"");
					//commonDao.saveScheduleJobLog(invoice.getInvoiceGroupId() + "", "PCHK", "Error occured while deleting chekcs from paths : " + environment.getProperty("FILESERVER_CHK_OUTPATH") + " & " + environment.getProperty("MOUNT_PATH") + "printedChecks/" + " reason : " + ex.getMessage());
				}
			}

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return result;
	}
	
	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) throws Exception {
		logger.info("InvoiceServiceImpl -> updateInvoiceGroupOnHold");
		Integer result = 0;
		try {
			result = invoiceDao.updateInvoiceGroupOnHold(invoiceGroups, isOnHold);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
        this.sendEventOnInvoiceGroupChange(invoiceGroups);
		return result;
	}
	
	@Override
	public Integer updateAchDebit(Long invoiceGroupId, int status) {
		logger.info("InvoiceServiceImpl -> updateAchDebit");
		try {
			return invoiceDao.updateAchDebit(invoiceGroupId, status);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public Integer achDebitApprove(Long invoiceGroupId, Integer updateUser) {
		logger.info("InvoiceServiceImpl -> achDebitApprove");
		try {
			return invoiceDao.achDebitApprove(invoiceGroupId, updateUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		
	}
	
	@Override
	public PostGtnDto remapFringes(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("InvoiceServiceImpl -> remapFringes");
		try {
			return invoiceDao.remapFringes(invoiceGroupId, updateUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkACHDebitToConfirmOrNot(String invoiceGroups) throws Exception {
		logger.info("InvoiceServiceImpl -> checkACHDebitToConfirmOrNot");
		String result = "";
		try {
			result = invoiceDao.checkACHDebitToConfirmOrNot(invoiceGroups);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return result;
	}
	
	public void updateInvoiceGroup(String invoiceGroupIds , Date date, Integer userId) throws Exception {
		invoiceDao.updateInvoiceGroup(invoiceGroupIds, date, userId);
	}
	@Override
	public List<String> getInvoiceGroupByInvoiceGroupID(String invoiceGroups) throws Exception {
		List<String> invoiceGroup = invoiceDao.getInvoiceGroupByInvoiceNumber(invoiceGroups);
		return invoiceGroup;
	}
	
	@Override
	public String getFileRefIdByInvoiceGroupID(Integer invoiceGroupId) throws Exception {
		String invoiceGroup = invoiceDao.getFileRefIdByInvoiceGroupID(invoiceGroupId);
		return invoiceGroup;
	}

	@Override
	public void updateFileRefIdByInvoiceGroupID(String selectedId) {
		invoiceDao.updateFileRefIdByInvoiceGroupID(selectedId);
	}
	@Override
	public String getFileRefIdByInvoiceGroupIds(String invoiceGroupIds) {
		return invoiceDao.getFileRefIdByInvoiceGroupIds(invoiceGroupIds);
	}

	public Integer sendFundRecMail(Long invoiceGroupId) {
		try {
			List<ClientCoordinatorEmailDto> list = invoiceDao.getClientCoOrdinatorEmailsByInvoiceGroupId(invoiceGroupId);
			String subject = EMPTY_STRING;
			StringBuilder message = new StringBuilder();
			String toAddresses = EMPTY_STRING;
			String ccAddresses = EMPTY_STRING;
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String environmentName = resource.getString("serverEnvironment");
			if (list != null && !list.isEmpty()) {
				for (ClientCoordinatorEmailDto coordinator : list) {
					if (environment.getProperty("SKIP_NONPROD_EMAIL") != null
							&& environment.getProperty("NON_PROD_EMAILS") != null
							&& environment.getProperty("SKIP_NONPROD_EMAIL").equalsIgnoreCase("Y")) {
						toAddresses = environment.getProperty("NON_PROD_EMAILS");
					} else if (coordinator.getClientCoOrdinaterEmail() != null
							&& !(coordinator.getClientCoOrdinaterEmail().isEmpty())) {
						toAddresses = coordinator.getClientCoOrdinaterEmail();
					}
					if(environmentName != null && (environmentName.equalsIgnoreCase("TEST") || 
							environmentName.equalsIgnoreCase("DEV")||
							environmentName.equalsIgnoreCase("STAGE")||
							environmentName.equalsIgnoreCase("UAT")||
							environmentName.equalsIgnoreCase("INT-UAT"))){
						subject = "Funds Received for invoice group " + invoiceGroupId + " through AR in "+environmentName;
					}
					else {
						subject = "Funds Received for invoice group " + invoiceGroupId + " through AR";
					}
					message.append("Hi,\n\nFunds Received for invoice group " ).append( invoiceGroupId ) .append(" through AR which was processed in" );
					if (coordinator.getProjCount() != null && coordinator.getProjCount() > 1) {
						message.append(" Projects: ").append(coordinator.getProjName());
					} else {
						message.append(" Project: ").append(coordinator.getProjName());
					}
					if (coordinator.getClientCount() != null && coordinator.getClientCount() > 1) {
						message.append(" under Clients: ").append(coordinator.getClientName()).append("\nBatch: #"+coordinator.getBatchId()).append("\nInvoice Total Amount: $"+coordinator.getInvoiceTotalAmount()).append("\n\nThanks\nCapsPay Team");
					} else {
						message.append(" under Client: ").append(coordinator.getClientName()).append("\nBatch: #"+coordinator.getBatchId()).append("\nInvoice Total Amount: $"+coordinator.getInvoiceTotalAmount()).append("\n\nThanks\nCapsPay Team");
					}
					emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
				}
			}
			return 1;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void updateInvoiceGroup(List<PreInvoiceAuditDto> invoiceGroups) throws Exception {
		
		boolean isAutoMode = invoiceGroups.get(0).getIsAutoMode().equalsIgnoreCase("Y") ? true : false;
		String invGroupIds = invoiceGroups.get(0).getInvoiceGroups();
		LocalDate date = LocalDate.now();
		
		invoiceDao.updateInvoiceGroup(invGroupIds, new SimpleDateFormat("yyyy-MM-dd").parse(invoiceGroups.get(0).getCheckPrintDate()),
				invoiceGroups.get(0).getApprovalStatus(), invoiceGroups.get(0).getUpdateUser(), isAutoMode);
	
	}
	@Override
	public String sendInvoiceToQueue(long invoiceGroupId, Integer eorId, Integer isFinalized,Integer updateUser) throws Exception {
		try {
			String queueStatus = environment.getProperty("QUEUE_ENABLED");
			
			/*
			 * DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
			 * Date date = new Date(); date = formatter.parse(formatter.format(date));
			 */
			LocalDate date = LocalDate.now();
			
			List<Long> invGroupIds = new ArrayList<Long>();
			if(isFinalized == 0) {
				List<PreInvoiceAuditDto> preInvoiceAuditDtoList = preInvoiceAuditDao.getPreInvoiceAuditList(eorId, invoiceGroupId, null, null, null, 0, null, null, null, null, null, 0, 1, null, null);
				for(PreInvoiceAuditDto preInvoiceAuditDto : preInvoiceAuditDtoList) {
				if (queueStatus != null && queueStatus.equals("true") && !preInvoiceAuditDtoList.isEmpty() && !StringUtils.isBlank(preInvoiceAuditDto.getApprovalStatus())
						&& preInvoiceAuditDto.getIsAutoMode().equalsIgnoreCase("Y") && (date.toString().equals(preInvoiceAuditDto.getCheckPrintDate())
								|| (StringUtils.isEmpty(preInvoiceAuditDto.getCheckPrintDate()) && preInvoiceAuditDto.getApprovalStatus().equals("Invoice Only")) )) {
						invGroupIds.add(preInvoiceAuditDto.getInvoiceGroupId());
						preInvoiceAuditDto.setUpdateUser(updateUser);
						preInvoiceAuditDto.setEorId(eorId);
						submitReportService.updateInvoiceStatusAsQueue(invGroupIds, false, updateUser, ProcessTypeEnum.INVOICE);
						invGroupIds.clear();
						gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAuditDto), ApplicationConstants.QUEUE_TYPE_INVOICE, Priority.NORMAL, preInvoiceAuditDto.getInvoiceGroupId()+"", "");
					}
				}
			} else {
				List<PreInvoiceAuditDto> invoiceAuditDtoList = invoiceDao.getInvoiceList(eorId, invoiceGroupId, null, null, null, null, null, null, null, 1, 0, null, null, null, 0, 1, null);
				for(PreInvoiceAuditDto invoiceAuditDto : invoiceAuditDtoList) {
				if(queueStatus != null && queueStatus.equals("true") && !invoiceAuditDtoList.isEmpty() && !StringUtils.isBlank(invoiceAuditDto.getApprovalStatus())
						&& (invoiceAuditDto.getApprovalStatus().equalsIgnoreCase("1") || invoiceAuditDto.getApprovalStatus().equalsIgnoreCase("2")) 
						&& invoiceAuditDto.getIsAutoMode().equalsIgnoreCase("Y") && (date.toString().equals(invoiceAuditDto.getCheckPrintDate()))) {
					invGroupIds.add(invoiceGroupId);
					submitReportService.updateInvoiceStatusAsQueue(invGroupIds, false, updateUser, ProcessTypeEnum.CHKPRINT);
					PrintJobDto printJobDto = new PrintJobDto();
					List<PrintJobDto> printJobLst = new ArrayList<PrintJobDto>();
					Integer bankId = preInvoiceAuditDao.getBankIdForOfficeLoc(invoiceAuditDto.getOfficeId(), eorId, invoiceGroupId);
					logger.info("Bank Id - "+bankId+" set before pushing it to print queue for invgrp Id "+invoiceGroupId);
					printJobDto.setInvoiceGroupId(invoiceGroupId);
					printJobDto.setClientId(invoiceAuditDto.getClientId());
					printJobDto.setEorId(eorId);
					printJobDto.setPayDate(invoiceAuditDto.getPayDate());
					printJobDto.setIsAutoMode(invoiceAuditDto.getIsAutoMode());
					printJobDto.setApprovalStatus(invoiceAuditDto.getApprovalStatus());
					printJobDto.setCheckPrintDate(invoiceAuditDto.getCheckPrintDate());
					printJobDto.setBankId(bankId);
					printJobDto.setUserId(updateUser);
					printJobLst.add(printJobDto);
					gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(printJobLst), ApplicationConstants.QUEUE_TYPE_CHKPRINT, Priority.VERYHIGH, printJobDto.getInvoiceGroupId()+"", "");
				   }
				}	
			}
			return "Success";
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkInvoiceGroupPreGtnErrorMessage(Long invoiceGroupId, Integer eorId) throws Exception {
		logger.info("InvoiceServiceImpl -> checkInvoiceGroupPreGtnErrorMessage");
		String result = "";
		try {
			result = invoiceDao.checkInvoiceGroupPreGtnErrorMessage(invoiceGroupId, eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return result;
	}
	@Override
	public void saveInvoiceMessage(Long invoiceGroupId, int updateUser, String messageType, String message) throws Exception {
		InvoiceMessage invoiceMessage = new InvoiceMessage();
		invoiceMessage.setSeverity("E");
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
		invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
		logger.info(invoiceMessage.getMessage());
		
	}
	@Override
	public void saveApproved(List<String> invoiceGroupIds,Integer updateUser)throws Exception  {
		
		InvoiceGroup invoiceGroup = new InvoiceGroup();
		for(String invGrpId : invoiceGroupIds) {
			if(invGrpId != null && !"".equals(invGrpId)) {              
			invoiceGroup= commonDao.getEntityById(InvoiceGroup.class, Integer.valueOf(invGrpId).longValue());	
			invoiceGroup.setIsApproved(1);
			invoiceGroup.setUpdateUser(updateUser);
			invoiceDao.saveApproved(invoiceGroup);
				}
		}
	}

	private void sendEventOnInvoiceGroupChange(String invoiceGroupIds) {
		try {
			String[] invoiceGroupsArray = invoiceGroupIds.split(",");
			Set<String> invoiceGroupSet = new HashSet<>(Arrays.asList(invoiceGroupsArray));
			for (String ig : invoiceGroupSet) {
				long invoiceGroupId = Long.parseLong(ig);
				invoiceGroupService.sendEventOnInvoiceGroupChange(invoiceGroupId);
			}
		} catch (Exception e) {
			logger.error("unable to send event for invoice groups: " + invoiceGroupIds, e);
		}
	}

	@Override
	public InvoiceUploadResponseDto uploadInvoiceDocument(InvoiceUploadRequestDto invoiceUploadRequestDto) throws Exception {
		try {
			InvoiceGroupDto invoiceGroupByBatchId = invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(invoiceUploadRequestDto.getBatchId());
			if (invoiceGroupByBatchId == null || invoiceGroupByBatchId.getInvoiceGroupId() == null) {
				logger.warn("No invoice group found for batchId: {}", invoiceUploadRequestDto.getBatchId());
				return new InvoiceUploadResponseDto(null);
			}

			List<PreInvoiceAuditDto> preInvoiceAuditList = this.getPreInvoiceAuditList(
					invoiceUploadRequestDto.getEorId(),
					invoiceGroupByBatchId.getInvoiceGroupId(),
					null, null, null, 0, null, null, null, null, null, 0, 1, "", "");

			if (CollectionUtils.isEmpty(preInvoiceAuditList)) {
				logger.warn("No pre-invoice audit data found for eorId: {} and invoiceGroupId: {}",
						preInvoiceAuditUploadRequestDto.getEorId(), invoiceGroupByBatchId.getInvoiceGroupId());
				return new InvoiceUploadResponseDto(null);
			}

			// Process only the first item directly instead of using stream
			PreInvoiceAuditDto auditItem = preInvoiceAuditList.get(0);
			auditItem.setType(UploadTypeEnum.INVOICE);

			StudioPlusFileUploadVO uploadVO = new StudioPlusFileUploadVO();
			uploadVO.setInvoiceGroupId(invoiceGroupByBatchId.getInvoiceGroupId().intValue());
			uploadVO.setBatches(String.valueOf(invoiceUploadRequestDto.getBatchId()));

			String fileReferenceId = null;

			Map<String, FMSDataVO> responseMap = preInvoicePacketService.processInvoicePacket(auditItem, null, null, uploadVO);

			if (responseMap != null && responseMap.containsKey("FMS-DATA")) {
				FMSDataVO fmsData = responseMap.get("FMS-DATA");
				if (fmsData != null) {
					fileReferenceId = fmsData.getFileRefId();
				}
			}

			return new InvoiceUploadResponseDto(fileReferenceId);

		} catch (Exception e) {
			logger.error("Error uploading pre-invoice audit document for batchId: {}, eorId: {}.",
					InvoiceUploadRequestDto.getBatchId(),
					InvoiceUploadRequestDto.getEorId(),
					e);
			throw e;
		}
	}

}