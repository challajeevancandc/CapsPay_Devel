package com.capspay.queue.rabbit;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.PENSION_BATCH;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.ThreadPoolExecutor;

import javax.jms.Message;
import javax.jms.TextMessage;

import org.apache.commons.lang.StringUtils;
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
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.PrintType;
import com.capspay.utils.ProcessTypeEnum;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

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



	public void processConsumer(String type, String messageStr, Message message, String invoiceGroupId, int retryCount)throws Exception  {
		logger.info("ConsumerProcessService -> processConsumer");
		try {
			ThreadPoolExecutor threadPoolExecutor = this.getThreadPoolExecutor(type);
			int activeCount = threadPoolExecutor.getActiveCount();
			int poolSize = threadPoolExecutor.getCorePoolSize();
			if(activeCount < poolSize) {
				threadPoolExecutor.execute(new Runnable() {
					@Override
					public void run() {
						try {
							processConsumerByType(type, messageStr,message);
						} catch (Exception e) {
							logger.error("process failed", e);
						}

					}
				});
			} else {
				if(retryCount == 20) {
					throw new Exception("Thread pool is busy with pending requests, Retry count max limit is reached ");
				}
				// Wait for 1 minute if thread pool is busy
		//		logger.info("TPool is busy waiting for 1 min" + retryCount);
				Thread.sleep(10000);
				retryCount = retryCount + 1;
				this.processConsumer(type, messageStr, message, invoiceGroupId, retryCount);
			}
		} catch(Exception e) {
			if(invoiceGroupId != null) {
				Map<String,String> map = this.prepareInvoiceMessage(invoiceGroupId, type);
				message.acknowledge();
				invoiceMessageDao.saveInvoiceMessage(map);
				gtnCalculationService.updateInvoiceGroupStatus(Long.parseLong(invoiceGroupId), GtnConstants.ERRORED);
			}
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
		}  
		return threadPoolExecutor;
	}

	public void processConsumerByType(String type, String messageData, Message message)throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		ObjectMapper mapper = new ObjectMapper();
		Long invoiceGroupId = null;
		Long batchId = null;
//		logger.info("Message Id in the consumer Process " + message.getJMSMessageID());
		if(type == null) {
			return;
		} 
		try {
			if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
				PreInvoiceBatchDataVO preInvoiceBatchDataVO = mapper.readValue(messageData, PreInvoiceBatchDataVO.class);
				invoiceGroupId = preInvoiceBatchDataVO.getResult().getInvoiceGroupId();
				//Delete invoiceGroupDetails Total
				//gtnCalculationDao.deleteInvoiceGroupDetails(invoiceGroupId);

				//logger.debug("Invoice Group Id in the GTN Process " + invoiceGroupId);
				commonDao.saveAPILog(methodName, "GTN", "Invoice Group Id in the GTN Process"+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
				gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
	//			logger.info("Completed Update Invoice Process Status :" + invoiceGroupId);
				int isPensionAdjustment = preInvoiceBatchDataVO.getIsPensionAdjustment();
	//			logger.info("Invoice group with pension adjustment flag :" + isPensionAdjustment);
				preInvoiceAuditService.runAfterGtnProcessFromConsumer(preInvoiceBatchDataVO.getBatchInfo(), preInvoiceBatchDataVO.getResult(), preInvoiceBatchDataVO.getUpdatedUser());
				this.runInvoice(preInvoiceBatchDataVO.getBatchInfo().getBatchId(), preInvoiceBatchDataVO.getResult(), isPensionAdjustment);
				preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, preInvoiceBatchDataVO.getResult().getUpdateUser());
	//			gtnCalculationDao.getInvoiceTotalCompare(preInvoiceBatchDataVO.getResult().getInvoiceGroupId(),preInvoiceBatchDataVO.getResult().getUpdateUser());
				List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
				List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();		 
				invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(preInvoiceBatchDataVO.getResult().getInvoiceGroupId(),preInvoiceBatchDataVO.getResult().getUpdateUser());			 
				if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
					 results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
					 if(results!=null && !results.isEmpty()) {
						 commonDao.saveAPILog(methodName, "GTN", "Have InvoiceTotals Mismatch, updated Invoicetotals table"+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
					 }
				 }else {
					 commonDao.saveAPILog(methodName, "GTN", "No InvoiceTotals Mismatch"+invoiceGroupId , preInvoiceBatchDataVO.getUpdatedUser().toString());
				 }			
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {
				PreInvoiceAuditDto preInvoiceAuditDto = mapper.readValue(messageData, PreInvoiceAuditDto.class);
				invoiceGroupId = preInvoiceAuditDto.getInvoiceGroupId();
				gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_INVOICE));
	//			logger.info("Invoice Group Id in the Invoice Process " + invoiceGroupId);				
				preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getEorId(), preInvoiceAuditDto.getUpdateUser(), preInvoiceAuditDto.getPayDate(), preInvoiceAuditDto);
				//preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, preInvoiceAuditDto.getUpdateUser());
				//gtnCalculationDao.getInvoiceTotalCompare(preInvoiceAuditDto.getInvoiceGroupId(),preInvoiceAuditDto.getUpdateUser());
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
				PreInvoiceAuditDto preInvoice = mapper.readValue(messageData, PreInvoiceAuditDto.class) ;
				invoiceGroupId = preInvoice.getInvoiceGroupId();
				//logger.debug("Invoice Group Id in the Report Process " + invoiceGroupId);
				commonDao.saveAPILog(methodName, "RPT", "Invoice Group Id in the Report Process " + invoiceGroupId,  preInvoice.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
				//new dao call
				Integer isfinalized = gtnCalculationDao.checkFinalizeStatus(invoiceGroupId);
				/*
				 * if(CommonUtil.nullCheck(isfinalized)==0) { //Delete invoiceGroupDetails Total
				 * gtnCalculationDao.deleteInvoiceGroupDetails(invoiceGroupId); }
				 */
				if(preInvoice.getProcessState() == 1) {
					gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
				} else {
					gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RPT));
				}
				submitReportService.updateBatchInvoiceOffice(preInvoice.getInvoiceGroupId());
				submitReportService.generateReports(preInvoice, preInvoice.isAutomated());
				if(CommonUtil.nullCheck(isfinalized)==0) {
				preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, preInvoice.getUpdateUser());
	//			gtnCalculationDao.getInvoiceTotalCompare(preInvoice.getInvoiceGroupId(),preInvoice.getUpdateUser());
				List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
				List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();		 
				invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(preInvoice.getInvoiceGroupId(),preInvoice.getUpdateUser());			 
				if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
					results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
					 if(results!=null && !results.isEmpty()) {
						 commonDao.saveAPILog(methodName, "RPT", "Have InvoiceTotals Mismatch, updated Invoicetotals table"+invoiceGroupId ,preInvoice.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
					 }
				 }else {
					 commonDao.saveAPILog(methodName, "RPT", "No InvoiceTotals Mismatch"+preInvoice.getInvoiceGroupId() , preInvoice.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
				 }
				}
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
				List<PrintJobDto> printJobs = mapper.readValue(messageData, new TypeReference<List<PrintJobDto>>() {}) ;
				invoiceGroupId = printJobs.get(0).getInvoiceGroupId();
				this.printChecks(printJobs);
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
				PreInvoiceAuditDto invoiceGroupDto = mapper.readValue(messageData, PreInvoiceAuditDto.class);
				invoiceGroupId = invoiceGroupDto.getInvoiceGroupId();

				//Delete invoiceGroupDetails Total
				//gtnCalculationDao.deleteInvoiceGroupDetails(invoiceGroupId);
				//logger.debug("Invoice Group Id in the Rerun Process " + invoiceGroupId);
				commonDao.saveAPILog(methodName, "RERUNGTN", "Invoice Group Id in the Rerun Process " + invoiceGroupId,  invoiceGroupDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
			//	gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RERUNGTN));
				preInvoiceAuditService.performRerunGtnProcessFromQueue(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate(), invoiceGroupDto.getBatchList(), invoiceGroupDto.getInvoiceList());
				preInvoiceAuditDao.netCalcErrorValidation(invoiceGroupId, invoiceGroupDto.getUpdateUser());
	//			gtnCalculationDao.getInvoiceTotalCompare(invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser());
				List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
				List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();		 
				invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser());			 
				if(invoiceGroupTotals!=null && !invoiceGroupTotals.isEmpty()) {
					 results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
					 if(results!=null && !results.isEmpty()) {
						 commonDao.saveAPILog(methodName, "RERUN", "Have InvoiceTotals Mismatch, updated Invoicetotals table"+invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
					 }
				 }else {
					 commonDao.saveAPILog(methodName, "RERUN", "No InvoiceTotals Mismatch"+invoiceGroupDto.getInvoiceGroupId(),invoiceGroupDto.getUpdateUser()+ApplicationConstants.EMPTY_STRING);
				 }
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
					JSONObject jMessageData = new JSONObject(messageData);
					//System.out.println(messageData);
					jMessageData.put("packageTrackingId", result.getJSONObject("PackageHeader").get("PackageTrackingId")+"");
				
					PayrollInput payrollInput = mapper.readValue(jMessageData.toString(), PayrollInput.class);
					payrollInput.setIsErrored(0);
					payrollInput.setCreatedUser(Integer.parseInt(environment.getProperty("IPCP_USER")));
					logger.info("Inserting Json into Payroll_input table");
					payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput);*/

					
					commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Porcess start for TC creation",null);
					Long payrolInputId = Long.parseLong(messageData.trim());
					Integer userId = Integer.parseInt(environment.getProperty("IPCP_USER"));
					commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Porcess start for TC creation" +payrolInputId ,userId.toString());					
					try {
						if(payrolInputId!=null && payrolInputId>0) {
							commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Creating batch for Json on - "+payrolInputId ,userId.toString());
							batchId = batchService.automateSaveOrUpdateBatch(payrolInputId, userId);
							commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Batch Created :" +batchId+ " for Json on - "+payrolInputId ,userId.toString());
							if(batchId!=null) {
								commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Creating timecard for batch - "+batchId ,userId.toString());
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

						commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Process end for TC creation :" +batchId ,userId.toString());						
					}catch (Exception e) {
						commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Entered into catch block :" +payrolInputId ,userId.toString());
						if(batchId==null) {
							AutomationInput inputObj = new AutomationInput();
							JSONObject json = new JSONObject(((TextMessage) message).getText());
							JSONObject queueAttributes = json.getJSONObject("MessageAttributes");
							inputObj.setProject(queueAttributes.getJSONObject("project").getString("Value"));
							inputObj.setPackageTrackingId(queueAttributes.getJSONObject("package_tracking_id").getString("Value"));
							automationTimecardService.createDefaultBatch(inputObj, payrolInputId);
						}else {
							commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "Entering into updatePayrollInputErrored :" +payrolInputId ,userId.toString());
							crewTimecardDao.updatePayrollInputErrored(payrolInputId, 1);
						}
						throw e;
					}					
				}else {}
				
			} 
			if(message != null) {
				message.acknowledge();
			}
		} catch (Exception e) {
			if(message != null) {
				message.acknowledge();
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
			}else if(e.getMessage() != null && !e.getMessage().isEmpty()&& !(type.equalsIgnoreCase("TIMECARD"))) {
					String toAddresses = environment.getProperty("BANK_LOCK_EMAIL");
					if(e.getMessage().contains("has been locked") && e.getMessage().contains("while generating the next check sequence") && environment.getProperty("BANK_LOCK_EMAIL") != null && environment.getProperty("BANK_LOCK_EMAIL") != "") {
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
					String subject = "Invoice Group Id " + invoiceGroupId + " Errored "+environmentName;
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
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		}
		
		
	}

	private void runInvoice(Long batchId, PreInvoiceAuditDto preInvoice, int isPensionAdjustment) throws Exception {
		logger.info("ConsumerProcessService -> runInvoice");
		try {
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
				preInvoice = submitReportService.generateReports(preInvoice, true);
				preInvoice.setStatus(PROCESSED);
				if (preInvoice.getStatus().equals(PROCESSED)) {
					gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(preInvoice.getInvoiceGroupId());
				}
				preInvoice.setIsFinalized(1);
			}
		} catch (Exception e) {
			gtnCalculationService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), GtnConstants.ERRORED);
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
			gtnCalculationService.setChecksPrinted(printJobs.get(0).getInvoiceGroupId());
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
						submitReportService.generateReports(invoiceData, true);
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
			}
		}

		if(duplicateCheckNumberErrorMessage.length() > 0) {
			throw new Exception(duplicateCheckNumberErrorMessage.toString());
		}
	}	 
}
