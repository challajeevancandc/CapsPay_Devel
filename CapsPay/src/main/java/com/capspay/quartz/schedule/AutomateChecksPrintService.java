package com.capspay.quartz.schedule;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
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

	
	private static final Logger logger = LoggerFactory.getLogger(AutomateChecksPrintService.class);
	
	public void processAutoChecksPrint() throws Exception {
		
		System.out.println("****************** Inside AutoChecks Scheduler ******************");
		
		
		List<PreInvoiceAuditDto> autoChecksLsit = preInvoiceAuditDao.getAutoChecksList();
		List<Long> finalizeGrpIds = new ArrayList<Long>();
		List<Long> chkPrintGrpIds = new ArrayList<Long>();
		String chkPrintInvGrpIds = "";
		String queueStatus = environment.getProperty("QUEUE_ENABLED");
		Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());
		List<PrintJobDto> printJobLst = new ArrayList<PrintJobDto>();
		Integer approveStatus, autoMode;
		
		List<PreInvoiceAuditDto> finalizeList = autoChecksLsit.stream().filter(e -> e.getIsFinalized()==0)
													.collect(Collectors.toList());
		
		List<PreInvoiceAuditDto> checkPrintList = autoChecksLsit.stream().filter(e -> e.getIsFinalized()==1)
													.collect(Collectors.toList()); 
		
		for(PreInvoiceAuditDto obj : autoChecksLsit) {
			if(obj.getIsFinalized()==0) {
				finalizeGrpIds.add(obj.getInvoiceGroupId());
			}else {
				chkPrintGrpIds.add(obj.getInvoiceGroupId());
				chkPrintInvGrpIds += obj.getInvoiceGroupId()+",";
			}
		}
		
		//Inserting into Finalize queue
		if(finalizeList.size()>0) {
			
			if (queueStatus != null && queueStatus.equals("true")) {
				
				submitReportService.updateInvoiceStatusAsRunning(finalizeGrpIds, false, updateUser, ProcessTypeEnum.INVOICE);
				
				for(PreInvoiceAuditDto preInvoiceAuditDto : finalizeList) {
					boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAuditDto), ApplicationConstants.QUEUE_TYPE_INVOICE, Priority.NORMAL, preInvoiceAuditDto.getInvoiceGroupId()+"");
					if (!status) {
						preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getEorId(), 
								updateUser, preInvoiceAuditDto.getPayDate(), preInvoiceAuditDto);
					}
				}
				
			} else {
				for(PreInvoiceAuditDto preInvoiceAuditDto : autoChecksLsit) {		
					preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(),
							preInvoiceAuditDto.getEorId(), updateUser, preInvoiceAuditDto.getPayDate(), preInvoiceAuditDto);
				}
			}
		}
			
		
		//Inserting into checks Print queue
		if(checkPrintList.size()>0) {
			if (queueStatus != null && queueStatus.equals("true")) {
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

}
