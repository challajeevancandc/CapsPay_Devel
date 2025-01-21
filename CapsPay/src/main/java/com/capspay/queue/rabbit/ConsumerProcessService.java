package com.capspay.queue.rabbit;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.PENSION_BATCH;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.io.File;
import java.util.*;

import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.stream.Collectors;

import javax.jms.Message;
import javax.jms.TextMessage;

import com.capspay.controller.reports.SubmitReportController;
import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.eor.InvoiceGroupDataDto;
import com.capspay.dto.eor.SubmitReportDataDto;
import com.capspay.dto.gtn.FileAttachmentDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamSubmitReport;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.utils.*;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.service.timecard.HourTimecardService;
import com.fasterxml.jackson.core.JsonProcessingException;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.PreInvoiceBatchDataVO;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.model.gtn.InvoiceGroupTotals;
import com.capspay.quartz.schedule.AutomateChecksPrintService;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.capspay.utils.DateUtil;

@Service
public class ConsumerProcessService {

	private static final Logger logger = LoggerFactory.getLogger(ConsumerProcessService.class);

	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;

	@Autowired
	GtnService gtnService;

	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	GtnCheckPrintService gtnCheckPrintService;

	@Autowired
	private GtnCheckPrintService checkPrintService;
	
	@Autowired
	InvoiceService invoiceService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	UserDao userDao;
	
	@Autowired
	GtnCalculationService gtnCalculationService;

	@Autowired
	ExecutorService customExecuterServicePaidGross;

	@Autowired
	ExecutorService customExecuterServiceSubmitReport;

	/***
	 * Custom thread pool for parallel message process
	 */
	@Autowired
	ExecutorService customExecuterServiceGtn;
	
	@Autowired
	ExecutorService customExecuterServiceReport;
	
	@Autowired
	ExecutorService customExecuterServiceCHK;
	
	@Autowired
	ExecutorService customExecuterServiceInvoice;
	
	@Autowired
	ExecutorService customExecuterServiceTimecard;

	@Autowired
	ExecutorService customExecuterServiceExternalRequest;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	
	@Autowired
	Environment environment;
	
	@Autowired
	PayrollInputDao payrollInputDao;
	
	@Autowired
	BatchService batchService;
	
	@Autowired
	CrewTimecardService crewTimecardService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	BatchDao batchDao;
	
	@Autowired
	ClientService clientService;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	private ProjectService projectService;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	CrewTimecardDao crewTimecardDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	AutomateChecksPrintService automateChecksPrintService;
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;

	@Autowired
	HourTimecardService hourTimecardService;

	@Autowired
	HourTimecardController hourTimecardController;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	InvoiceDao invoiceDao;

	@Autowired
	SubmitReportController submitReportController;

	@Autowired
	EorEmployeeService eorEmployeeService;

	@Autowired
	ClientCoordinatorDao clientCoordinatorDao;

	public void processConsumer(String type, String messageStr, Message message, String invoiceGroupId, int retryCount)throws Exception  {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		ObjectMapper mapper = new ObjectMapper();
		Long invGroupId=0L;
		Long payrollInputId = 0L;
		String updatedUser =null;
		Long timecardHeaderId = 0L;
		Integer userId = CommonUtil.nullCheck(environment.getProperty("IPCP_USER")).equals("") ? 0 : Integer.parseInt(environment.getProperty("IPCP_USER"));
		if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
			PreInvoiceBatchDataVO preInvoiceData = mapper.readValue(messageStr, PreInvoiceBatchDataVO.class);
			invGroupId = preInvoiceData.getResult().getInvoiceGroupId();	
			updatedUser = preInvoiceData.getUpdatedUser()+"";
		}
		else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE) || type.equals(ApplicationConstants.QUEUE_TYPE_RPT) ||
				 type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
			PreInvoiceAuditDto invoiceGroupData = mapper.readValue(messageStr, PreInvoiceAuditDto.class);
			invGroupId = invoiceGroupData.getInvoiceGroupId();	
			updatedUser = CommonUtil.nullCheck(invoiceGroupData.getUpdateUser())!=0 ? invoiceGroupData.getUpdateUser()+"" : invoiceGroupData.getUserId();
		}else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
			List<PrintJobDto> printJobList = mapper.readValue(messageStr, new TypeReference<List<PrintJobDto>>() {}) ;
			invGroupId = printJobList.get(0).getInvoiceGroupId();
			updatedUser = printJobList.get(0).getUserId()+"";
		}else if(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD)) {
			payrollInputId = Long.parseLong(messageStr.trim());
		} else if(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)) {
			TimecardHeaderDto timecardHeaderDto = mapper.readValue(messageStr, TimecardHeaderDto.class);
			timecardHeaderId = timecardHeaderDto.getTimecardHeaderId();
			updatedUser = timecardHeaderDto.getUpdateUser()+"";
		} else if (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)) {
			ExternalRequestDto externalRequestDto = mapper.readValue(messageStr, ExternalRequestDto.class);
			payrollInputId = externalRequestDto.getPayrollInputId() != null ? externalRequestDto.getPayrollInputId() : 0L;
			updatedUser = externalRequestDto.getUpdateUser()+"";
		}
		try {
			ThreadPoolExecutor threadPoolExecutor = this.getThreadPoolExecutor(type);				
			int activeCount = threadPoolExecutor.getActiveCount();
			int poolSize = threadPoolExecutor.getCorePoolSize();
			commonDao.saveAPILog(methodName, methodName, "Message Id in the processConsumer for  "+(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD)
					? payrollInputId.toString()
					: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)
					? timecardHeaderId
					: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)
					? payrollInputId.toString()
					: invGroupId) +" with activeCount: "+activeCount+" and poolSize: "+poolSize+" is: "+ message.getJMSMessageID(), (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? userId+"" : updatedUser+""));
			if(activeCount < poolSize) {
				threadPoolExecutor.execute(new Runnable() {
					@Override
					public void run() {
						try {							
							processConsumerByType(type, messageStr,message);
						} catch (Exception e) {
							logger.error("Exception occurred in processConsumerByType: ", e);
							commonDao.saveAPILog(methodName, "Exception", "Exception occurred in processConsumerByType: "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
						}

					}
				});
			} else {
				if(retryCount == 20) {
					commonDao.saveAPILog(methodName, methodName, "Thread pool is busy with pending requests, Retry count max limit is reached with: "+retryCount, (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? userId+"" : updatedUser+""));
					throw new Exception("Thread pool is busy with pending requests, Retry count max limit is reached ");					
				}
				// Wait for 1 minute if thread pool is busy
				logger.info("TPool is busy waiting for 1 min" + retryCount);
				commonDao.saveAPILog(methodName, methodName, "TPool is busy waiting for 1 min "+retryCount, (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? userId+"" : updatedUser+""));
				Thread.sleep(10000);
				retryCount = retryCount + 1;
				this.processConsumer(type, messageStr, message, invoiceGroupId, retryCount);
			}
		} catch(Exception e) {
			if(invoiceGroupId != null) {
				Map<String,String> map = this.prepareInvoiceMessage(invoiceGroupId, type);
				logger.info("Message Id before acknowledging in processconsumer exception" + message.getJMSMessageID());
				commonDao.saveAPILog(methodName, "Exception", "Message Id before acknowledging in processconsumer exception "+message.getJMSMessageID(),(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? userId+"" : updatedUser+""));
				message.acknowledge();
				invoiceMessageDao.saveInvoiceMessage(map);
				gtnCalculationService.updateInvoiceGroupStatus(Long.parseLong(invoiceGroupId), GtnConstants.ERRORED);
			}
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName, "Exception", "Exception occurred in processConsumerByType: "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? userId+"" : updatedUser+""));
			throw e;
		}
	}
	
	private Map<String,String> prepareInvoiceMessage(String invoiceGroupId, String type) {
		logger.info("ConsumerProcessService -> prepareInvoiceMessage");
		String message = "Invoice reached maximum retry count in queue. Please rerun again in sometime.";
		Map<String,String> map = new HashMap<String, String>();
		map.put("invoiceGroupId",invoiceGroupId);
		map.put("message",message);
		map.put("severity","E");
		map.put("messageType",type);
		return map;
	}

	private ThreadPoolExecutor getThreadPoolExecutor(String type) {
		logger.info("ConsumerProcessService -> getThreadPoolExecutor");
		ThreadPoolExecutor threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceGtn;
		if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceInvoice;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceReport;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceCHK;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceGtn;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceGtn;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_TIMECARD)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceTimecard;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServicePaidGross;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceSubmitReport;
		} else if (type.equals(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)) {
			threadPoolExecutor = (ThreadPoolExecutor)this.customExecuterServiceExternalRequest;
		}
		return threadPoolExecutor;
	}

	public void processConsumerByType(String type, String messageData, Message message)throws Exception {
		ObjectMapper mapper = new ObjectMapper();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Long invoiceGroupId = null;
		String invoiceGroupIdsSubmitRpt = "";
		InvoiceGroupDto invGrpDto = new InvoiceGroupDto();
		Long batchId = null;
		Long payrollInputId = 0L;
		Long timecardHeaderId = 0L;
		String updatedUser =null;
		Integer user = CommonUtil.nullCheck(environment.getProperty("IPCP_USER")).equals("") ? 0 : Integer.parseInt(environment.getProperty("IPCP_USER"));
		if(type == null) {
			throw new Exception("Queue Type is Empty/Null");
		} 
		if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
			PreInvoiceBatchDataVO preInvoiceBatchData = mapper.readValue(messageData, PreInvoiceBatchDataVO.class);
			invoiceGroupId = preInvoiceBatchData.getResult().getInvoiceGroupId();	
			updatedUser = preInvoiceBatchData.getUpdatedUser()+"";
		}
		else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE) || type.equals(ApplicationConstants.QUEUE_TYPE_RPT) ||
				 type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
			PreInvoiceAuditDto invoiceGroupDtoData = mapper.readValue(messageData, PreInvoiceAuditDto.class);
			invoiceGroupId = invoiceGroupDtoData.getInvoiceGroupId();	
			updatedUser = CommonUtil.nullCheck(invoiceGroupDtoData.getUpdateUser())!=0 ? invoiceGroupDtoData.getUpdateUser()+"" : invoiceGroupDtoData.getUserId();
		}else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
			List<PrintJobDto> printJobsList = mapper.readValue(messageData, new TypeReference<List<PrintJobDto>>() {}) ;
			invoiceGroupId = printJobsList.get(0).getInvoiceGroupId();
			updatedUser = printJobsList.get(0).getUserId()+"";
		}
		if(type.equals(ApplicationConstants.QUEUE_TYPE_TIMECARD)) {
			payrollInputId = Long.parseLong(messageData.trim());
		}
		//commonDao.saveAPILog(methodName, type, "Message Id in the consumer Process for id: "+(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? payrollInputId.toString() : invoiceGroupId)+" is: "+ message.getJMSMessageID(), (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD) ? user+"" : updatedUser+""));
		if(invoiceGroupId!=null) {
			invGrpDto = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
			commonDao.saveAPILog(methodName, type, "Invoice Group Id "+invGrpDto.getInvoiceGroupId()+ " with status "+invGrpDto.getStatus() , invGrpDto.getUpdatedBy()+"");
		}
		
		try {
			if((invGrpDto!=null && invGrpDto.getStatus()!=null && invGrpDto.getStatus().equalsIgnoreCase(GtnConstants.QUEUE))
					|| type.equals(ApplicationConstants.QUEUE_TYPE_TIMECARD)
					|| type.equals(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)
					|| type.equals(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)
					|| type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)) {
			if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
				PreInvoiceBatchDataVO preInvoiceBatchDataVO = mapper.readValue(messageData, PreInvoiceBatchDataVO.class);
				invoiceGroupId = preInvoiceBatchDataVO.getResult().getInvoiceGroupId();				
				commonDao.saveAPILog(methodName, "GTN", "Invoice Group Id in the GTN Process"+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
				gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
				//logger.debug("Completed Update Invoice Process Status :" + invoiceGroupId);
				commonDao.saveAPILog(methodName, "GTN", "Completed Update Invoice Process Status"+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
				int isPensionAdjustment = preInvoiceBatchDataVO.getIsPensionAdjustment();
				//logger.debug("Invoice group with pension adjustment flag :" + isPensionAdjustment);
				commonDao.saveAPILog(methodName, "GTN", "Invoice group with pension adjustment flag"+isPensionAdjustment , preInvoiceBatchDataVO.getUpdatedUser().toString());
				preInvoiceAuditService.runAfterGtnProcessFromConsumer(preInvoiceBatchDataVO.getBatchInfo(), preInvoiceBatchDataVO.getResult(), preInvoiceBatchDataVO.getUpdatedUser());
				this.runInvoice(preInvoiceBatchDataVO.getBatchInfo().getBatchId(), preInvoiceBatchDataVO.getResult(), isPensionAdjustment);
				preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, preInvoiceBatchDataVO.getResult().getUpdateUser());	
				List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
				List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();		 
				invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(preInvoiceBatchDataVO.getResult().getInvoiceGroupId(),preInvoiceBatchDataVO.getResult().getUpdateUser());					
				if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
					 results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
					 if(results!=null && !results.isEmpty()) {
						 commonDao.saveAPILog(methodName, "GTN", "Invoice Total results saved successfully "+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
					 }
				 }else {
					 commonDao.saveAPILog(methodName, "GTN", "Invoice Total results are empty "+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
				 }			
				gtnCalculationDao.getInvoiceTotalCompare(preInvoiceBatchDataVO.getResult().getInvoiceGroupId(),preInvoiceBatchDataVO.getResult().getUpdateUser());
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {
				PreInvoiceAuditDto preInvoiceAuditDto = mapper.readValue(messageData, PreInvoiceAuditDto.class);
				invoiceGroupId = preInvoiceAuditDto.getInvoiceGroupId();
				gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_INVOICE));
				//logger.debug("Invoice Group Id in the Invoice Process " + invoiceGroupId);
				commonDao.saveAPILog(methodName, "INVOICE", "Invoice Group Id in the Invoice Process "+invoiceGroupId,  preInvoiceAuditDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
				preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getEorId(), preInvoiceAuditDto.getUpdateUser(), preInvoiceAuditDto.getPayDate(), preInvoiceAuditDto);
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
				PreInvoiceAuditDto preInvoice = mapper.readValue(messageData, PreInvoiceAuditDto.class) ;
				invoiceGroupId = preInvoice.getInvoiceGroupId();
				//logger.debug("Invoice Group Id in the Report Process " + invoiceGroupId);
				commonDao.saveAPILog(methodName, "RPT", "Invoice Group Id in the Report Process " + invoiceGroupId,  preInvoice.getUserId());
				//new dao call
				Integer isfinalized = gtnCalculationDao.checkFinalizeStatus(invoiceGroupId);				
				if(preInvoice.getProcessState() == 1) {
					gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
				} else {
					gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RPT));
				}
				submitReportService.updateBatchInvoiceOffice(preInvoice.getInvoiceGroupId());
				submitReportService.generateReports(preInvoice, preInvoice.isAutomated());
				if(CommonUtil.nullCheck(isfinalized)==0) {
				preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, Integer.parseInt(preInvoice.getUserId()));
				List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
				List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();		 
				invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(preInvoice.getInvoiceGroupId(),Integer.parseInt(preInvoice.getUserId()));
				if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
					results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
					 if(results!=null && !results.isEmpty()) {
						 commonDao.saveAPILog(methodName, "RPT", "Invoice Total results saved successfully "+invoiceGroupId ,preInvoice.getUserId());
					 }
				 }else {
					 commonDao.saveAPILog(methodName, "RPT", "Invoice Total results are empty "+preInvoice.getInvoiceGroupId() , preInvoice.getUserId());
				 }
				gtnCalculationDao.getInvoiceTotalCompare(preInvoice.getInvoiceGroupId(),Integer.parseInt(preInvoice.getUserId()));
				}
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
				List<PrintJobDto> printJobs = mapper.readValue(messageData, new TypeReference<List<PrintJobDto>>() {}) ;
				invoiceGroupId = printJobs.get(0).getInvoiceGroupId();
				//logger.debug("Invoice Group Id in the Checkprint Process " + invoiceGroupId);
				commonDao.saveAPILog(methodName, "CHKPRINT", "Invoice Group Id in the Checkprint Process " + invoiceGroupId,  null);
				this.printChecks(printJobs);

				Map<String, Object> input = new HashMap<String, Object>();
				input.put("invoiceGroupId", invoiceGroupId);
				input.put("action", "Update");
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});

			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
				PreInvoiceAuditDto invoiceGroupDto = mapper.readValue(messageData, PreInvoiceAuditDto.class);
				invoiceGroupId = invoiceGroupDto.getInvoiceGroupId();				
				commonDao.saveAPILog(methodName, "RERUNGTN", "Invoice Group Id in the Rerun Process " + invoiceGroupId,  invoiceGroupDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
			//	gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RERUNGTN));
				preInvoiceAuditService.performRerunGtnProcessFromQueue(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate(), invoiceGroupDto.getBatchList(), invoiceGroupDto.getInvoiceList());
				preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, invoiceGroupDto.getUpdateUser());
				List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
				List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();		 
				invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser());
				if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
					 results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
					 if(results!=null && !results.isEmpty()) {
						 commonDao.saveAPILog(methodName, "RERUN", "Invoice Total results saved successfully "+invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
					 }
				 }else {
					 commonDao.saveAPILog(methodName, "RERUN", "Invoice Total results are empty "+invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
				 }
				gtnCalculationDao.getInvoiceTotalCompare(invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser());
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_TIMECARD)) {
				if(StringUtils.isNotEmpty(messageData)) {
					/*
					String inputData = messageData.substring(18, messageData.indexOf(",\"payrollInputSource")-1);
					Boolean isErrored=false;
					JSONObject result = new JSONObject("{"+inputData);
					Pattern p = Pattern.compile("\"");
					Matcher m = p.matcher(inputData);
					inputData=m.replaceAll("\\\\\"");
					messageData=messageData.substring(0, 18)+inputData+messageData.substring(messageData.indexOf(",\"payrollInputSource")-1);
					JSONObject jMestln(messageData);
					jMessageData.put("packageTrackingId", result.getJSONObject("PackageHeader").get("PackageTrackingId")+"");

					PayrollInput payrollInput = mapper.readValue(jMessageData.toString(), PayrollInput.class);
					payrollInput.setIsErrored(0);
					payrollInput.setCreatedUser(Integer.parseInt(environment.getProperty("IPCP_USER")));
					logger.debug("Inserting Json into Payroll_input table");
					payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput);*/
					//logger.debug("Porcess startsageData = new JSONObject(messageData);
					//System.out.prin for TC creation");
					commonDao.saveAPILog(methodName, "TIMECARD", "Porcess start for TC creation", null);
					Long payrolInputId = Long.parseLong(messageData.trim());
					Integer userId = CommonUtil.nullCheck(environment.getProperty("IPCP_USER")).equals("") ? 0 : Integer.parseInt(environment.getProperty("IPCP_USER"));
					try {
						if(payrolInputId!=null && payrolInputId>0) {
							commonDao.saveAPILog(methodName, "TIMECARD", "Creating batch for Json on"+payrolInputId ,null);
							//logger.debug("Creating batch for Json on - "+payrolInputId);
							batchId = batchService.automateSaveOrUpdateBatch(payrolInputId, userId);
							if(batchId!=null) {
								commonDao.saveAPILog(methodName, "TIMECARD", "Creating timecard for batch -"+batchId ,null);
								//logger.debug("Creating timecard for batch - "+batchId);
								crewTimecardService.automateSaveOrUpdateTimecard(payrolInputId, batchId, userId);
								AutomationInput inputObj = new AutomationInput();
								JSONObject json = new JSONObject(((TextMessage) message).getText());
								JSONObject queueAttributes = json.getJSONObject("MessageAttributes");
								inputObj.setProject(queueAttributes.getJSONObject("project").getString("Value"));
								Integer projectId = Integer.parseInt(inputObj.getProject().split("\\|")[2]);
								Integer clientId = Integer.parseInt(inputObj.getProject().split("\\|")[1]);
								List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(clientId);
								for(StudioPlusClientCoordinatorDto coordinator : coordinatorList) {
									List<ProjectDto> projectDto = projectService.getProjectList(clientId, projectId, 0, 1, 0, null, "ASC", null);
									String toAddress = coordinator.getEmail();
									String ccAddresses = EMPTY_STRING;
									StringBuilder msg = new StringBuilder();
									ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
									String serverEnvironment = resource.getString("serverEnvironment");
									String environmentName = "";
									if(!"PROD".equals(serverEnvironment)) {
									   environmentName = " in "+serverEnvironment; 
									 }
									String subject = "Auto Ingestion - Batch # " + batchId + environmentName;
									msg.append("Hi,\n\nAuto Ingestion Batch Created ");						
									msg.append("\n\nClient: ").append(projectDto.get(0).getClientName());
									msg.append("\nProject: ").append(projectDto.get(0).getProjectName());
									msg.append("\nBatch Number: ").append(batchId);
									msg.append("\n\nThanks\nCapsPay Team");
									emailService.sendEmail(toAddress, ccAddresses, subject, msg.toString());
								    }
							}
						}
						//logger.debug("Process end for TC creation");	
						commonDao.saveAPILog(methodName, "TIMECARD", "Process end for TC creation" ,null);
					}catch (Exception e) {
						if(batchId==null) {
							AutomationInput inputObj = new AutomationInput();
							JSONObject json = new JSONObject(((TextMessage) message).getText());
							JSONObject queueAttributes = json.getJSONObject("MessageAttributes");
							inputObj.setProject(queueAttributes.getJSONObject("project").getString("Value"));
							inputObj.setPackageTrackingId(queueAttributes.getJSONObject("package_tracking_id").getString("Value"));
							automationTimecardService.createDefaultBatch(inputObj, payrolInputId);
							commonDao.saveAPILog(methodName, "TIMECARD", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
						}else {
							crewTimecardDao.updatePayrollInputErrored(payrolInputId, 1);
						}
						throw e;
					}
					
				}else {
					throw new Exception("Invoice is already in Queue");
				}
				
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)) {
				HourTimecardDto hourTimecardDto = new HourTimecardDto();
				TimecardPaidGrossHeaderDto timecardHeaderDto = mapper.readValue(messageData, TimecardPaidGrossHeaderDto.class);
				timecardHeaderId = timecardHeaderDto.getTimecardHeaderId();
				updatedUser = timecardHeaderDto.getUpdateUser()+"";
				hourTimecardDto = hourTimecardService.getUpdatedTimecardGross(timecardHeaderDto);
				hourTimecardDto.setIsPaidGrossFlow(1);
				if(CommonUtil.nullCheck(hourTimecardDto.getCalcError()) == 0 && hourTimecardDto.getHourTimecardGrossList() != null && !hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
					hourTimecardDto = hourTimecardController.saveOrUpdateHourTimecard(hourTimecardDto);
					TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
					timecardPaidGrossHeaderDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
					timecardPaidGrossHeaderDto.setUpdateUser(hourTimecardDto.getUpdateUser());
					timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("PROCESSED"));
				} else {
					TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
					timecardPaidGrossHeaderDto.setTimecardHeaderId(timecardHeaderId);
					timecardPaidGrossHeaderDto.setUpdateUser(Integer.parseInt(updatedUser));
					timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
				}
			}  else if(type.equals(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)) {
				SubmitReportDataDto submitReportDataDto = mapper.readValue(messageData, SubmitReportDataDto.class);
				invoiceGroupIdsSubmitRpt = submitReportDataDto.getInvoiceGroupIds();
				List<InvoiceGroupDataDto> wiredDeductionInvGroudps = invoiceDao.getInvoicegroupForWiredDeductions(submitReportDataDto.getInvoiceGroupIds());
				commonDao.saveAPILog(methodName, "SubmitReportQueue", "Process Started for Submit report ", submitReportDataDto.getUpdatedBy().toString());
				if (wiredDeductionInvGroudps != null && !wiredDeductionInvGroudps.isEmpty()) {
					for (InvoiceGroupDataDto objIter : wiredDeductionInvGroudps) {
						ReportParamSubmitReport reportParams = new ReportParamSubmitReport();
						reportParams.setPOffice(null);
						reportParams.setPClient_from(null);
						reportParams.setPProject_from(null);
						reportParams.setPInvoiceGroup_from(null);
						reportParams.setPInvoiceGroup_to(null);
						reportParams.setPInvoice_from(objIter.getInvoiceNumber());
						reportParams.setPInvoice_to(objIter.getInvoiceNumber());
						reportParams.setPCPJob_from(null);
						reportParams.setPBatch_from(null);
						reportParams.setPBatch_to(null);
						reportParams.setPWorkState_from(null);
						reportParams.setPResState(null);
						reportParams.setPInvoiceDate_from(null);
						reportParams.setPInvoiceDate_to(null);
						reportParams.setPWorkDate_from(null);
						reportParams.setPWorkDate_to(null);
						reportParams.setPAggregateBy("Invoice");
						reportParams.setPPrintParams("true");
						reportParams.setPRptFmt("PDF");
						String reportName = "TJ_WIRETRANSACTION";
						List<ReportParamsDto> ReportParamsDtos = submitReportController.getSubmitReportParams(reportName);
						int reportId = 0;

						if (ReportParamsDtos != null && !ReportParamsDtos.isEmpty()) {
							reportId = ReportParamsDtos.get(0).getReportId();
						}
						reportParams.setReportId(reportId);
						reportParams.setIsCrystal(0);
						reportParams.setPdfOnly(0);
						reportParams.setUserViewable(1);
						reportParams.setPUserId(submitReportDataDto.getUpdatedBy());
						reportParams.setPeor(objIter.getEorId());
						reportParams.setReportSubmitType("UserSubmitted");
						ObjectMapper objectMapper = new ObjectMapper();
						try {
							commonDao.saveAPILog(methodName, "SubmitReportQueue", "Submit report found Wire transactions for Invoice Number " + objIter.getInvoiceNumber(), submitReportDataDto.getUpdatedBy().toString());
							String jsonString = objectMapper.writeValueAsString(reportParams);
							Map<String, String> reportDetaisl = submitReportController.submitReport(jsonString);
							boolean hasErrorKey = reportDetaisl.keySet().stream().anyMatch(key -> key.toLowerCase().contains("error"));
							if (hasErrorKey) {
								commonDao.saveAPILog(methodName, "SubmitReportQueue", "Submit report has issue with the error " + reportDetaisl.get("ERROR"), submitReportDataDto.getUpdatedBy().toString());
							} else {
								commonDao.saveAPILog(methodName, "SubmitReportQueue", "Submit report found Wire transactions for Invoice Number " + objIter.getInvoiceNumber(), submitReportDataDto.getUpdatedBy().toString());
								String fileName = reportDetaisl.get("fileName");
								FileAttachmentDto fileAttachDto = new FileAttachmentDto();
								fileAttachDto.setFileName(fileName + ".pdf");
								fileAttachDto.setFile(new File(environment.getProperty("FILESERVER_OUTPATH") + File.separator + fileName + ".pdf"));
								List<FileAttachmentDto> fileAttachList = new ArrayList<FileAttachmentDto>();
								fileAttachList.add(fileAttachDto);
								String toAddresses = EMPTY_STRING;
								if (submitReportDataDto.getSource().equalsIgnoreCase("releaseHold")) {
									toAddresses = environment.getProperty("WIRE_TRANSACTION_SUBMIT_REPORT_EMAIL");
								}
								String ccAddresses = EMPTY_STRING;
								StringBuilder msg = new StringBuilder();
								ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
								String serverEnvironment = resource.getString("serverEnvironment");
								String environmentName = "";
								if (!"PROD".equals(serverEnvironment)) {
									environmentName = " in " + serverEnvironment;
								}
								String subject = "Wire Transaction Report for Invoice Number: " + objIter.getInvoiceNumber() + " - " + environmentName;
								msg.append("Please find the attached PDF document for Invoice Number: " + objIter.getInvoiceNumber()).append("\n");
								msg.append("\nThanks\nCapsPay Team");
								commonDao.saveAPILog(methodName, "SubmitReportQueue", "Sending mail with submit report for Wire transactions with Invoice Number " + objIter.getInvoiceNumber(), submitReportDataDto.getUpdatedBy().toString());
								emailService.sendEmailWithAttachments(toAddresses, null, subject, msg.toString(), fileAttachList);
								commonDao.saveAPILog(methodName, "SubmitReportQueue", "Mail sent with submit report for Wire transactions with Invoice Number " + objIter.getInvoiceNumber(), submitReportDataDto.getUpdatedBy().toString());
							}

						} catch (JsonProcessingException e) {

							commonDao.saveAPILog(methodName, "SubmitReportQueue", "Exception for invoice Number " + objIter.getInvoiceNumber() + " due to : " + e.getMessage(), submitReportDataDto.getUpdatedBy().toString());

							e.printStackTrace();
						}
					}
				} else {
					commonDao.saveAPILog(methodName, "SubmitReportQueue", "No Transactions reports Available for this Invoice GroupIds " + submitReportDataDto.getInvoiceGroupIds(), submitReportDataDto.getUpdatedBy().toString());
				}
			} else if (type.equals(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)) {
				// Read payrollInputId enity from messageData, payroll_input_type and necessary method calls
				ExternalRequestDto externalRequestDto = mapper.readValue(messageData, ExternalRequestDto.class);
				payrollInputId = externalRequestDto.getPayrollInputId() != null ? externalRequestDto.getPayrollInputId() : 0L;
				String packageTrackingId = externalRequestDto.getPackageTrackingId();
				String batchStatus = externalRequestDto.getBatchStatus();
				batchId = externalRequestDto.getBatchId();
				Integer userId = CommonUtil.nullCheck(externalRequestDto.getUpdateUser());
				Integer clientId = 0;
				PayrollInput payrollInputData = new PayrollInput();
				String errorMessage = EMPTY_STRING;
				if (payrollInputId != null && payrollInputId > 0) {
					payrollInputData = commonDao.getEntityById(PayrollInput.class, payrollInputId);
					if (payrollInputData != null) {
						try {
							eorEmployeeService.autoCreateOrUpdateEmployee(batchId, packageTrackingId);
							if (batchId != null && batchId > 0) {
								commonDao.saveAPILog(methodName, "EXTERNAL_REQUEST", "Updating batch status for batchId " + batchId + " with status " + batchStatus, userId.toString());
								String status = batchStatus.equalsIgnoreCase("Completed-ING") ? FileStatusEnum.Completed.getStatus() : FileStatusEnum.In_Progress.getStatus();
								timecardService.updateBatchStatus(batchId, userId, externalRequestDto.getBatchStatus());
								automationTimecardService.updatedReviewLogForBatchFiles(batchId, status, userId);
								if (status.equalsIgnoreCase(FileStatusEnum.Completed.getStatus())) {
									Map<String, Object> clientIdDetails = projectDao.getProjectDetailsByBatchId(batchId);
									if (clientIdDetails != null && clientIdDetails.size() > 0) {
										clientId = (Integer) clientIdDetails.get("clientId");
									}
									batchService.updatingIsReviewedAndIsProcessedFlags(batchId, userId);
									// Updating Is_Master_Filed and Is_Checked_Keyed to 1 for Completed-ING Batches(In Worklist Screen)
									batchService.updatingIsMasterFiledAndIsCheckKeyedFlags(batchId, userId);
									// Sending email to coordinator
									if (clientId != null && clientId > 0) {
										List<ClientCoordinatorDto> coordinatorList = clientCoordinatorDao.getClientCoordinatorListForClient(clientId);
										if (coordinatorList != null && !coordinatorList.isEmpty()) {
											StringBuilder msg = new StringBuilder();
											for ( ClientCoordinatorDto coordinator : coordinatorList ) {
												String subject = "File review completed for batch - " + batchId;
												msg.append("Hi ").append(coordinator.getClientCoordinatorName()).append(",\n\nReview of timecards for batch ").append(batchId).append(" is completed.");
												msg.append(" Please perform the needful updates.").append("\n");
												msg.append("\n\nThanks,\nCapsPay Team");
												automationTimecardService.sendEmail(coordinator.getEmail(), subject, msg.toString());
												msg.setLength(0);
											}
										}
									}
								}
							}
						} catch (Exception e) {
							errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e);
							commonDao.saveAPILog(methodName, "EXTERNAL_REQUEST", errorMessage, userId.toString());
							payrollInputData.setException(errorMessage);
							payrollInputData.setIsErrored(1);
							payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, userId);
							throw e;
						}
					} else {
						errorMessage = "No Payroll_Input Information found for this Id " + payrollInputId;
						commonDao.saveAPILog(methodName, "EXTERNAL_REQUEST", errorMessage, userId.toString());
						throw new Exception(errorMessage);
					}
				} else {
					errorMessage = "Payroll Input Id is null or empty";
					commonDao.saveAPILog(methodName, "EXTERNAL_REQUEST", errorMessage, userId.toString());
					throw new Exception(errorMessage);
				}
			}
			if(message != null) {
				message.acknowledge();
				commonDao.saveAPILog(methodName, "messageAcknowledge", "Message Id before acknowledging in processconsumer by type for "+type+" queuefor id: "+(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD)
						? "payrollInptId:"+payrollInputId
						: (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)
						? "timecardHeaderId:"+timecardHeaderId
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)
						? "Invoice group Ids:" + invoiceGroupIdsSubmitRpt
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)
						? "payrollInputId : "+payrollInputId
						:  "invoiceGroupId:"+invoiceGroupId ))+" "+ message.getJMSMessageID(),null);
				//logger.debug("Message Id before acknowledging in processconsumer by type" + message.getJMSMessageID());
			}
			}
			else {
				if(invGrpDto!=null && invGrpDto.getInvoiceGroupId()!=null && invGrpDto.getStatus()!=null) {
					throw new Exception("Invoice "+invGrpDto.getInvoiceGroupId()+" is in "+invGrpDto.getStatus());	
				}				
			}
		} catch (Exception e) {
			if(message != null) {
				message.acknowledge();
				commonDao.saveAPILog(methodName, "EXCEPTION", "Exception in "+type+" queue process for id "+ (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD)
						? "payrollInptId:" + payrollInputId
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)
						? "timecardHeaderId:" + timecardHeaderId
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)
						? "Invoice group Ids:" + invoiceGroupIdsSubmitRpt
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)
						? "payrollInputId : "+payrollInputId
						: "invoiceGroupId:" + invoiceGroupId) +" due to : "+e.getMessage() + e.getClass().getName(), null);
				//logger.debug("Message Id before acknowledging in processconsumer by type exception" + message.getJMSMessageID());
				commonDao.saveAPILog(methodName, "EXCEPTION", "Message Id before acknowledging in processconsumer by type in "+type+" queue process for id: "+(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD)
						? "payrollInptId:" + payrollInputId
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)
						? "timecardHeaderId:" + timecardHeaderId
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)
						? "Invoice group Ids:" + invoiceGroupIdsSubmitRpt
						: type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)
						? "payrollInputId : "+payrollInputId
						: "invoiceGroupId:" + invoiceGroupId)+" is "+ message.getJMSMessageID() ,null);
			}
			if(e.getMessage() != null && !e.getMessage().isEmpty() && type.equalsIgnoreCase("TIMECARD")) {
				String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
				String ccAddresses = EMPTY_STRING;
				StringBuilder msg = new StringBuilder();
				ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
				String serverEnvironment = resource.getString("serverEnvironment");
				String environmentName = "";
				if (!"PROD".equals(serverEnvironment)) {
					environmentName = " in "+serverEnvironment;
				}
				String subject = "Batch " + batchId + " Errored "+environmentName;
				msg.append("Hi,\n\nBatch " ).append( batchId ) .append(" is Errored in ").append( type ).append(" Process" ).append("\n" );
				msg.append(e.getMessage()).append(" \n");
				msg.append("\n\nThanks\nCapsPay Team");
				emailService.sendEmail(toAddresses, ccAddresses, subject, msg.toString());
			} else if(e.getMessage() != null && !e.getMessage().isEmpty()&& !(type.equalsIgnoreCase("TIMECARD")) && !(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)) && !(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST))) {
					String toAddresses = environment.getProperty("BANK_LOCK_EMAIL");
					if(e.getMessage().contains("has been locked") && e.getMessage().contains("while generating the next check sequence") && environment.getProperty("BANK_LOCK_EMAIL") != null && !environment.getProperty("BANK_LOCK_EMAIL").isEmpty()) {
						toAddresses = environment.getProperty("BANK_LOCK_EMAIL")  ;					        
					}
					String ccAddresses = EMPTY_STRING;
					StringBuilder msg = new StringBuilder();
					ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
					String serverEnvironment = resource.getString("serverEnvironment");
					String environmentName = "";
					if (!"PROD".equals(serverEnvironment)) {
						environmentName = " in "+serverEnvironment;
					}
					String subject = "Invoice Group Id " + invoiceGroupId != null ? invoiceGroupId.toString() : type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)
							? "Invoice group Ids:" + invoiceGroupIdsSubmitRpt : ""  + " Errored "+environmentName;
			        if (e.getMessage().contains("has been locked") && e.getMessage().contains("while generating the next check sequence")) {
						subject = "Invoice Group Id " + invoiceGroupId + " Errored (Bank Locked) "  + environmentName;
					}
					msg.append("Hi,\n\nInvoice Group Id " ).append( invoiceGroupId ) .append(" is Errored in ").append( type ).append(" Process" ).append("\n" );
					msg.append(e.getMessage()).append(" \n");
					msg.append("\n\nThanks\nCapsPay Team");
					emailService.sendEmail(toAddresses, ccAddresses, subject, msg.toString());
				}
			if(invoiceGroupId != null) {
				gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.ERRORED);
			} else {
				//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				 commonDao.saveAPILog(methodName, type, "Exception in Class for id: "+(type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_TIMECARD)
						 ? "payrollInptId:"+payrollInputId
						 : (type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)
						 ? "timecardHeaderId:"+timecardHeaderId
						 : type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)
						 ? "Invoice group Ids:" + invoiceGroupIdsSubmitRpt
						 : type.equalsIgnoreCase(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)
						 ? "payrollInputId : "+payrollInputId
						 : "invoiceGroupId:"+invoiceGroupId ))+" is "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
			}
		}
	}

	private void runInvoice(Long batchId, PreInvoiceAuditDto preInvoice, int isPensionAdjustment) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "Running",preInvoice.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
			Integer updateUser = preInvoice.getUpdateUser();
			if(isPensionAdjustment == 1) {
				preInvoice.setUserId(updateUser.toString());
				preInvoice.setInvoiceGroupStatus(RUNNING);
				preInvoice.setStatus(RUNNING);
				
				//Process Pension Adjustment Payments and Taxes
				gtnService.processPensionAdjustments(preInvoice.getInvoiceGroupId(), preInvoice.getPayDate(), updateUser);
				
				//update Invoice group Status as finalized
				gtnService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), updateUser, preInvoice.getPayDate(), preInvoice.getStatus(), 1);
				
				// generate reports 
				preInvoice = submitReportService.generateReports(preInvoice, false);
				preInvoice.setStatus(PROCESSED);
				if (preInvoice.getStatus().equals(PROCESSED)) {
					gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(preInvoice.getInvoiceGroupId());
					commonDao.saveAPILog(methodName, "GTN", "PROCESSED",preInvoice.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
				}
				preInvoice.setIsFinalized(1);
			}
		} catch (Exception e) {
			gtnCalculationService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), GtnConstants.ERRORED);
			 commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), preInvoice.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
			 throw e;
		}
	}

	

	public void printChecks(List<PrintJobDto> printJobs) throws Exception {
		//logger.debug("Entered into checks prting into method " + printJobs.get(0).getInvoiceGroupId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "QueueCheck", "Entered into checks prting into method "+ printJobs.get(0).getInvoiceGroupId(),null);
		List<Long> invoiceGroupIds = new ArrayList<Long>();
		StringBuilder duplicateCheckNumberErrorMessage = new StringBuilder();
		String batchType = timecardService.getBatchTypeByInvoiceGroupId(printJobs.get(0).getInvoiceGroupId());
		if(batchType.equalsIgnoreCase(PENSION_BATCH)) {
			commonDao.saveAPILog(methodName, "QueueCheck", "printing check for pension only batch for invoice group "+ printJobs.get(0).getInvoiceGroupId(),null);
			gtnCalculationService.updateInvoiceGroupStatus(printJobs.get(0).getInvoiceGroupId(), GtnConstants.PROCESSED);
			if (printJobs.get(0).getIsAutoMode().equalsIgnoreCase("Y")) {
				gtnCalculationService.setIsReadyToPrint(printJobs.get(0).getInvoiceGroupId(), printJobs.get(0).getBankId());
			} else {
				gtnCalculationService.setChecksPrinted(printJobs.get(0).getInvoiceGroupId());

				InvoiceGroup invoiceGroupData =null;
				invoiceGroupData = commonDao.getEntityById(InvoiceGroup.class, printJobs.get(0).getInvoiceGroupId());
				if(invoiceGroupData != null){
					invoiceGroupData.setPayDate(DateUtil.getCurrentDate());
					invoiceGroupData.setUpdateUser(printJobs.get(0).getUserId());
					invoiceGroupData.setUpdatedOn(new Date());
					preInvoiceAuditService.saveOrUpdateInvoiceGroup(invoiceGroupData);
					commonDao.saveAPILog(methodName, "Save Paydate", "PayDate updated Completed",null);
				}
			}
			return;
		}
		String errorMessage = checkPrintService.getLockNotificationEmail(printJobs.get(0).getBankId());
		if(errorMessage!=null) {
			commonDao.saveAPILog(methodName, "QueueCheck", "Error for invoice group "+ printJobs.get(0).getInvoiceGroupId()+" - "+errorMessage,null);
			invoiceService.saveInvoiceMessage(printJobs.get(0).getInvoiceGroupId(), printJobs.get(0).getUserId(), "GTN-CHECK", errorMessage);
			throw new Exception(errorMessage);
		}

		for (PrintJobDto printJobDto : printJobs) {
			gtnCalculationService.updateInvoiceGroupStatus(printJobDto.getInvoiceGroupId(), GtnConstants.RUNNING);
			//logger.debug("Updated Running Status for " + printJobDto.getInvoiceGroupId());
			commonDao.saveAPILog(methodName, "QueueCheck", "Updated Running Status for "+printJobDto.getInvoiceGroupId(),null);
			printJobDto.setPrintType(PrintType.CHECK);
			invoiceGroupIds.add(printJobDto.getInvoiceGroupId());
		}
		commonDao.saveAPILog(methodName, "QueueCheck", "Updateing check print date for invoice groups "+StringUtils.join(invoiceGroupIds, ','),null);
		checkPrintService.updateChecksPrintedDate(invoiceGroupIds);
		printJobs = checkPrintService.printChecks(printJobs);
		//logger.debug("Re-generating Reports after checks printed");
		commonDao.saveAPILog(methodName, "QueueCheck", "Re-generating Reports after checks printed ",null);

		int count = 0;
		int copies = 0;
		String msg= "";
		for (PrintJobDto job : printJobs) {
			try {
				if(!job.getIsAutoMode().equalsIgnoreCase("Y")) {

					//gtnCalculationService.updateInvoiceProcesStatus(job.getInvoiceGroupId(), ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_CHKPRINT));
					if(job.getErrorMessage() == null) {
						msg += "Check Print has been submitted for " + job.getCountOfChecks()
								+ " Check(s): " + job.getFirstCheckNumber() + " through "
								+ job.getLastCheckNumber() + " for Invoice Group #"
								+ job.getInvoiceGroupId() + " \n";
						count = job.getCountOfChecks();
						copies = job.getCopies();
					}
				}
				if (job.getIsReprintChecks() != 1 && StringUtils.isBlank(job.getErrorMessage())) {
					PreInvoiceAuditDto invoiceData = new PreInvoiceAuditDto();
					invoiceData.setInvoiceGroupId(job.getInvoiceGroupId());
					invoiceData.setInvoiceGroupStatus(GtnConstants.PROCESSED);
					invoiceData.setReportGroupId((int) job.getReportGroupId());
					invoiceData.setProjectId(job.getProjectId());
					invoiceData.setIsCheckReissue(job.getCheckReissue());
					invoiceData.setUserId(job.getUserId() + EMPTY_STRING);
					invoiceData.setEorId((int) job.getEorId());
					try {
						submitReportService.updateBatchInvoiceOffice(invoiceData.getInvoiceGroupId());
						InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(invoiceData.getInvoiceGroupId());
						if(invoiceGroup.getStatus() != null && !invoiceGroup.getStatus().isEmpty() && (InvoiceGroupStatusEnum.Running.name().equals(invoiceGroup.getStatus()))) {
							gtnCalculationService.updateInvoiceGroupStatus(invoiceData.getInvoiceGroupId(), GtnConstants.PROCESSED);
						}
						submitReportService.generateReports(invoiceData, false);
						//submitReportService.updateDDEffectiveDateInInvoiceGroup(job.getInvoiceGroupId());
					} catch (Exception e) {
						commonDao.saveAPILog(methodName, "QueueCheck", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
						//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
				}
				else {
					if (job.getErrorMessage() != null && job.getErrorMessage().contains(GtnConstants.DUPLICATE)) {
						if (duplicateCheckNumberErrorMessage.length() > 0) {
							duplicateCheckNumberErrorMessage.append(job.getErrorMessage()).append(" , ");
						} else {
							duplicateCheckNumberErrorMessage.append(job.getErrorMessage());
						}
					}
				}
				commonDao.saveAPILog(methodName, "QueueCheck", "Entering Into ptintAutochecks for invoice group "+job.getInvoiceGroupId(),job.getUserId()+"");
				automateChecksPrintService.processAutoChecksPrint(job.getInvoiceGroupId());
			} catch (Exception e) {
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				commonDao.saveAPILog(methodName, "Errored", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			}
		}
		if(duplicateCheckNumberErrorMessage.length() > 0) {
			throw new Exception(duplicateCheckNumberErrorMessage.toString());
		}
	}
}
