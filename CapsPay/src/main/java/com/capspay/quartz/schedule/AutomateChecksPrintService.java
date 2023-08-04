package com.capspay.quartz.schedule;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;
import java.util.stream.Collectors;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.ProcessTypeEnum;

@Component("automateChecksPrintService")
public class AutomateChecksPrintService {
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	Environment environment;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	EmailService emailService;

	
	private static final Logger logger = LoggerFactory.getLogger(AutomateChecksPrintService.class);
	
	public void processAutoChecksPrint(Long invoiceGroupId) {		
		try {
			String queueStatus = environment.getProperty("QUEUE_ENABLED");
			int isCheckIntervalEnabled = 0;
			String scheduleStatus = environment.getProperty("AUTO_CHECKS_PRINT");
			Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			logger.debug("Entry into Auto Checks Print process  scheduleStatus : " + scheduleStatus);
			if(scheduleStatus != null && scheduleStatus.equals("true")) {
				String scheduleJob = ScheduleErrorLog.AUTO_CHECKS_PRINT_SCHEDULE_JOB;
				isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
				if (isCheckIntervalEnabled == 0) {
					logger.debug("Auto Checks Print Job Schedule is not enabled for the Interval : " + interval);
				}
			}

			if(isCheckIntervalEnabled == 1 || invoiceGroupId != null) {
				logger.debug("Retrieving Auto Check list schecduled for the run");
				List<PreInvoiceAuditDto> autoChecksLsit = preInvoiceAuditDao.getAutoChecksList(invoiceGroupId);
				List<Long> finalizeGrpIds = new ArrayList<Long>();
				List<Long> chkPrintGrpIds = new ArrayList<Long>();
				String chkPrintInvGrpIds = "";
				List<PrintJobDto> printJobLst = new ArrayList<PrintJobDto>();
				Integer approveStatus, autoMode;

				logger.debug("Retrieving Finalize list");
				List<PreInvoiceAuditDto> finalizeList = autoChecksLsit.stream().filter(e -> e.getIsFinalized()==0)
						.collect(Collectors.toList());

				logger.debug("Retrieving Checkprint list");
				List<PreInvoiceAuditDto> checkPrintList = autoChecksLsit.stream().filter(e -> e.getIsFinalized()==1)
						.collect(Collectors.toList()); 

				for(PreInvoiceAuditDto obj : autoChecksLsit) {
					
					obj.setUpdateUser(updateUser);

					if ((obj.getIsFinalized()==0) && (!StringUtils.isEmpty(obj.getCreditTerms()) 
							&& ((!(((obj.getCreditTerms().equalsIgnoreCase("COD CK") || obj.getCreditTerms().equalsIgnoreCase("COD EFT"))  
									&& obj.getIsAchDebitApproved() == 0) 
									||(obj.getCreditTerms().equalsIgnoreCase("COD ACH") && obj.getIsAchDebit()==0))
									&& obj.getApprovalStatus().equals("1") || obj.getApprovalStatus().equals("2"))
									|| obj.getApprovalStatus().equals("3")
							))) {
						finalizeGrpIds.add(obj.getInvoiceGroupId());
					}else {
						chkPrintGrpIds.add(obj.getInvoiceGroupId());
						chkPrintInvGrpIds += obj.getInvoiceGroupId()+",";
					}
				}

				
				if(finalizeList.size()>0) {
					
					if (queueStatus != null && queueStatus.equals("true")) {
						logger.debug("Inserting Finalize-list into Finalize queue");
						submitReportService.updateInvoiceStatusAsRunning(finalizeGrpIds, false, updateUser, ProcessTypeEnum.INVOICE);

						for(PreInvoiceAuditDto preInvoiceAuditDto : finalizeList) {
							
							if(StringUtils.isNotEmpty(preInvoiceAuditDto.getCreditTerms()) 
									&& ((!(((preInvoiceAuditDto.getCreditTerms().equalsIgnoreCase("COD CK") || preInvoiceAuditDto.getCreditTerms().equalsIgnoreCase("COD EFT"))  
											&& preInvoiceAuditDto.getIsAchDebitApproved() == 0) 
											||(preInvoiceAuditDto.getCreditTerms().equalsIgnoreCase("COD ACH") && preInvoiceAuditDto.getIsAchDebit()==0)) 
											&& (preInvoiceAuditDto.getApprovalStatus().equals("1") || preInvoiceAuditDto.getApprovalStatus().equals("2")))
											|| preInvoiceAuditDto.getApprovalStatus().equals("3")
									)) {
								
								boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAuditDto), ApplicationConstants.QUEUE_TYPE_INVOICE, Priority.NORMAL, preInvoiceAuditDto.getInvoiceGroupId()+"");
								if (!status) {
									preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getEorId(), 
											updateUser, preInvoiceAuditDto.getPayDate(), preInvoiceAuditDto);
								}	
							}
							
							
						}

					}
				}


				
				if(checkPrintList.size()>0) {
					if (queueStatus != null && queueStatus.equals("true")) {
						logger.debug("Inserting Checkprint-list into Checksprint queue");
						boolean status = false;

						for(PreInvoiceAuditDto preInvoiceAuditDto : checkPrintList) {
							approveStatus = Integer.parseInt(preInvoiceAuditDto.getApprovalStatus());
							autoMode = preInvoiceAuditDto.getIsAutoMode().equalsIgnoreCase("Y") ? 1 : 0;

							if(approveStatus != null && (approveStatus==1|| approveStatus==2) && autoMode==1) {
								PrintJobDto printJobDto = new PrintJobDto();
								printJobDto.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
								printJobDto.setClientId(preInvoiceAuditDto.getClientId());
								printJobDto.setEorId(preInvoiceAuditDto.getEorId());
								printJobDto.setPayDate(preInvoiceAuditDto.getPayDate());
								printJobDto.setIsAutoMode(preInvoiceAuditDto.getIsAutoMode());
								printJobDto.setApprovalStatus(preInvoiceAuditDto.getApprovalStatus());
								printJobDto.setCheckPrintDate(preInvoiceAuditDto.getCheckPrintDate());
								printJobDto.setBankId(preInvoiceAuditDto.getBankId());
								logger.info("Bank Id - "+preInvoiceAuditDto.getBankId()+"set at scheduler->automateChecksPrintService before "
										+ "pushing to queue for invgrp Id-"+preInvoiceAuditDto.getInvoiceGroupId());
								printJobDto.setUserId(updateUser);

								printJobLst.add(printJobDto);
							}
						}

						status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(printJobLst), ApplicationConstants.QUEUE_TYPE_CHKPRINT, Priority.VERYHIGH, chkPrintInvGrpIds);

						if(!status) {
							//failed to put into queue impl.
						}
					}
				}
			}
		} catch (Exception e) {
			if (e.getMessage() != null && !e.getMessage().isEmpty()) {
				ScheduleErrorLog autoChecksPrintErrorLog = new ScheduleErrorLog();
				autoChecksPrintErrorLog.setKeyValue("Auto Checks Print");
				autoChecksPrintErrorLog.setErrorMessage(e.getMessage());
				autoChecksPrintErrorLog.setDeleted(0);
				autoChecksPrintErrorLog.setUpdateDatetime(new Date());
				submitReportService.saveErrorLogData(autoChecksPrintErrorLog, ScheduleErrorLog.AUTO_CHECKS_PRINT_SCHEDULE_JOB);
			}
			logger.error("Error occurred in Auto Checks Print process");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			String toAddresses = EMPTY_STRING;
			toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment;
			}
			String subject = "Errored: Auto Checks Print - " + environmentName + "" + format.format(date);
			emailService.sendEmail(toAddresses, null, subject,
					"Schedule job failed due to Error : " + e.getLocalizedMessage());

		}
	}

}
