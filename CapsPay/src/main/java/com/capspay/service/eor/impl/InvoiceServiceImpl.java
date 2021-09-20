package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.STR_COMMA_SPACE;

import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.InvoiceBalanceDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.ClientCoordinatorEmailDto;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;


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
	
	
	@Override
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId,Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, Integer isFMSRequest) throws Exception {
		logger.info("InvoiceServiceImpl -> getInvoiceList");
		try {
			List<PreInvoiceAuditDto> invoiceList = invoiceDao.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, isFMSRequest);
			return invoiceList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	//UnFinalize button 
	public Integer unFinalizeInvoice(List<UnfinalizeInvoiceDto> unfinalizeInvoiceList, boolean isAdmin) throws Exception {
		logger.info("InvoiceServiceImpl -> unFinalizeInvoice");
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
		} catch (Exception e) {
			e.printStackTrace();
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
			e.printStackTrace();
		}
		return result;
	}
	
	@Override
	public Integer updateAchDebit(Long invoiceGroupId, int status) {
		logger.info("InvoiceServiceImpl -> updateAchDebit");
		try {
			return invoiceDao.updateAchDebit(invoiceGroupId, status);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public Integer achDebitApprove(Long invoiceGroupId, Integer updateUser) {
		logger.info("InvoiceServiceImpl -> achDebitApprove");
		try {
			return invoiceDao.achDebitApprove(invoiceGroupId, updateUser);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		
	}
	
	@Override
	public PostGtnDto remapFringes(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("InvoiceServiceImpl -> remapFringes");
		try {
			return invoiceDao.remapFringes(invoiceGroupId, updateUser);
		} catch (Exception e) {
			e.printStackTrace();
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
			e.printStackTrace();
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
							environmentName.equalsIgnoreCase("UAT"))){
						subject = "Funds Received for invoice group " + invoiceGroupId + " through AR in "+environmentName;
					}
					else {
						subject = "Funds Received for invoice group " + invoiceGroupId + " through AR";
					}
					message.append("Funds Received for invoice group " ).append( invoiceGroupId ) .append(" through AR which was processed in " );
					if (coordinator.getProjCount() != null && coordinator.getProjCount() > 1) {
						message.append(" Projects: ").append(coordinator.getProjName());
					} else {
						message.append(" Project: ").append(coordinator.getProjName());
					}
					if (coordinator.getClientCount() != null && coordinator.getClientCount() > 1) {
						message.append(" under Clients: ").append(coordinator.getClientName());
					} else {
						message.append(" under Client: ").append(coordinator.getClientName());
					}
					emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
					try {
						List<PreInvoiceAuditDto> preInvoiceAuditDtoList = preInvoiceAuditDao.getPreInvoiceAuditList(coordinator.getEorId(), invoiceGroupId, null, null, null, null, null, null, null, null, 0, 1, null, null);
						String queueStatus = environment.getProperty("QUEUE_ENABLED");
						if (queueStatus != null && queueStatus.equals("true") && !StringUtils.isBlank(preInvoiceAuditDtoList.get(0).getApprovalStatus())
								&& (preInvoiceAuditDtoList.get(0).getApprovalStatus().equalsIgnoreCase("1") || preInvoiceAuditDtoList.get(0).getApprovalStatus().equalsIgnoreCase("2")) 
								&& preInvoiceAuditDtoList.get(0).getIsAutoMode().equalsIgnoreCase("Y") ) {
							if(preInvoiceAuditDtoList.get(0).getIsFinalized() == 0 ) {
								gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAuditDtoList), ApplicationConstants.QUEUE_TYPE_INVOICE, Priority.NORMAL, preInvoiceAuditDtoList.get(0).getInvoiceGroupId()+"");
							} else if(preInvoiceAuditDtoList.get(0).getIsFinalized() == 1) {
								PrintJobDto printJobDto = new PrintJobDto();
								List<PrintJobDto> printJobLst = new ArrayList<PrintJobDto>();
								Integer bankId = preInvoiceAuditDao.getBankIdForOfficeLoc(preInvoiceAuditDtoList.get(0).getOfficeId());
								printJobDto.setInvoiceGroupId(invoiceGroupId);
								printJobDto.setClientId(preInvoiceAuditDtoList.get(0).getClientId());
								printJobDto.setEorId(preInvoiceAuditDtoList.get(0).getEorId());
								printJobDto.setPayDate(preInvoiceAuditDtoList.get(0).getPayDate());
								printJobDto.setIsAutoMode(preInvoiceAuditDtoList.get(0).getIsAutoMode());
								printJobDto.setApprovalStatus(preInvoiceAuditDtoList.get(0).getApprovalStatus());
								printJobDto.setCheckPrintDate(preInvoiceAuditDtoList.get(0).getCheckPrintDate());
								printJobDto.setBankId(bankId);
								printJobLst.add(printJobDto);
								gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(printJobLst), ApplicationConstants.QUEUE_TYPE_CHKPRINT, Priority.VERYHIGH, invoiceGroupId+"");
							}
						} 
					} catch (Exception e) {
						e.printStackTrace();
					}
				}
			}
			return 1;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	@Override
	public void updateFileRefIdByInvoiceGroupID(String selectedId) {
		invoiceDao.updateFileRefIdByInvoiceGroupID(selectedId);
		
	}
	@Override
	public String getFileRefIdByInvoiceGroupIds(String invoiceGroupIds) {
		return invoiceDao.getFileRefIdByInvoiceGroupIds(invoiceGroupIds);
	}
	
	public void updateInvoiceGroup(List<PreInvoiceAuditDto> invoiceGroups) throws Exception {
		
		boolean isAutoMode = invoiceGroups.get(0).getIsAutoMode().equalsIgnoreCase("Y") ? true : false;
		String invGroupIds = invoiceGroups.get(0).getInvoiceGroups();
		LocalDate date = LocalDate.now();
		
		invoiceDao.updateInvoiceGroup(invoiceGroups.get(0).getInvoiceGroups(), 
				new SimpleDateFormat("yyyy-mm-dd").parse(invoiceGroups.get(0).getCheckPrintDate()),
				invoiceGroups.get(0).getApprovalStatus(), invoiceGroups.get(0).getUpdateUser(), isAutoMode);
	
	}
}