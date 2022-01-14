package com.capspay.queue.rabbit;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import javax.jms.Message;
import javax.jms.TextMessage;

import org.apache.commons.lang.StringUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.PreInvoiceBatchDataVO;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.utils.ApplicationConstants;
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
	

	public void processConsumer(String type, String messageStr, Message message, String invoiceGroupId, int retryCount)throws Exception  {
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
				logger.info("TPool is busy waiting for 1 min" + retryCount);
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
			e.printStackTrace();
			throw e;
		}
	}
	
	private Map<String,String> prepareInvoiceMessage(String invoiceGroupId, String type) {
		String message = "Invoice reached maximum retry count in queue. Please rerun again in sometime.";
		Map<String,String> map = new HashMap<String, String>();
		map.put("invoiceGroupId",invoiceGroupId);
		map.put("message",message);
		map.put("severity","E");
		map.put("messageType",type);
		return map;
	}

	private ThreadPoolExecutor getThreadPoolExecutor(String type) {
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
		ObjectMapper mapper = new ObjectMapper();
		Long invoiceGroupId = null;
		Long batchId = null;
		logger.info("Message Id in the consumer Process " + message.getJMSMessageID());
		if(type == null) {
			return;
		} 
		try {
			if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
				PreInvoiceBatchDataVO preInvoiceBatchDataVO = mapper.readValue(messageData, PreInvoiceBatchDataVO.class);
				invoiceGroupId = preInvoiceBatchDataVO.getResult().getInvoiceGroupId();
				logger.info("Invoice Group Id in the GTN Process " + invoiceGroupId);
				gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
				int isPensionAdjustment = preInvoiceBatchDataVO.getIsPensionAdjustment();
				preInvoiceAuditService.runAfterGtnProcessFromConsumer(preInvoiceBatchDataVO.getBatchInfo(), preInvoiceBatchDataVO.getResult(), preInvoiceBatchDataVO.getUpdatedUser());
				this.runInvoice(preInvoiceBatchDataVO.getBatchInfo().getBatchId(), preInvoiceBatchDataVO.getResult(), isPensionAdjustment);
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {
				PreInvoiceAuditDto preInvoiceAuditDto = mapper.readValue(messageData, PreInvoiceAuditDto.class);
				invoiceGroupId = preInvoiceAuditDto.getInvoiceGroupId();
				logger.info("Invoice Group Id in the Invoice Process " + invoiceGroupId);
				//gtnService.updateInvoiceGroupStatus(invoiceGroupId, preInvoiceAuditDto.getUpdateUser(), preInvoiceAuditDto.getPayDate(), RUNNING, 1);
				gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_INVOICE));
				preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getEorId(), preInvoiceAuditDto.getUpdateUser(), preInvoiceAuditDto.getPayDate(), preInvoiceAuditDto);
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
				PreInvoiceAuditDto preInvoice = mapper.readValue(messageData, PreInvoiceAuditDto.class) ;
				invoiceGroupId = preInvoice.getInvoiceGroupId();
				logger.info("Invoice Group Id in the Report Process " + invoiceGroupId);
				if(preInvoice.getProcessState() == 1) {
					gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
				} else {
					gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RPT));
				}
				submitReportService.updateBatchInvoiceOffice(preInvoice.getInvoiceGroupId());
				submitReportService.generateReports(preInvoice, preInvoice.isAutomated());
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
				List<PrintJobDto> printJobs = mapper.readValue(messageData, new TypeReference<List<PrintJobDto>>() {}) ;
				invoiceGroupId = printJobs.get(0).getInvoiceGroupId();
				logger.info("Invoice Group Id in the Checkprint Process " + invoiceGroupId);
				this.printChecks(printJobs);
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
				PreInvoiceAuditDto invoiceGroupDto = mapper.readValue(messageData, PreInvoiceAuditDto.class);
				invoiceGroupId = invoiceGroupDto.getInvoiceGroupId();
				logger.info("Invoice Group Id in the Rerun Process " + invoiceGroupId);
			//	gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RERUNGTN));
				preInvoiceAuditService.performRerunGtnProcessFromQueue(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate(), invoiceGroupDto.getBatchList(), invoiceGroupDto.getInvoiceList());
			} else if(type.equals(ApplicationConstants.QUEUE_TYPE_TIMECARD)) {
				if(StringUtils.isNotEmpty(messageData)) {
					logger.info("Porcess start for TC creation");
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
					logger.info("Insterting Json into Payroll_input table");
					payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput);
					if(payrollInput.getPayrollInputId()!= null) {
						logger.info("Creating batch for Json on -"+payrollInput.getPayrollInputId());
						batchId = batchService.automateSaveOrUpdateBatch(payrollInput.getPayrollInputId(), payrollInput.getCreatedUser());
						if(batchId!=null) {
							logger.info("Creating timecard for batch - "+batchId);
							crewTimecardService.automateSaveOrUpdateTimecard(payrollInput.getPayrollInputId(), batchId, payrollInput.getCreatedUser());
						}
					}
					logger.info("Process end for TC creation");
					
				}else {
					Boolean isErrored=true;
					String queueInputMsg = ((TextMessage) message).getText();
					String erroredInput = null;
					PayrollInput payrollInput = new PayrollInput();
					String subject = "";
	        		StringBuilder msg = new StringBuilder();
	        		String url = "";
	        		
					erroredInput = queueInputMsg.substring(queueInputMsg.indexOf("\"Message\":")+11, queueInputMsg.indexOf("\"MessageAttributes\":")-3);
					queueInputMsg = queueInputMsg.substring(0, queueInputMsg.indexOf("\"Message\":"))+"\"Message\":"+null+","+queueInputMsg.substring(queueInputMsg.indexOf("\"MessageAttributes\":")-1);
					 
					JSONObject json = new JSONObject(queueInputMsg);
					String inputMsg = json.getString("Message");
	        		JSONObject queueAttributes = json.getJSONObject("MessageAttributes");
	        		String packageTrackingId = queueAttributes.getJSONObject("package_tracking_id").getString("Value");
	        		String project = queueAttributes.getJSONObject("project").getString("Value");
	        		Date date = Calendar.getInstance().getTime();  
	        		DateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");  
	        		String strDate = dateFormat.format(date).toString();
	        				
	        		payrollInput.setPayrollInput(erroredInput);
	        		payrollInput.setPackageTrackingId(packageTrackingId);
	        		payrollInput.setPayrollInputSource("STUDIOPLUS");
	        		payrollInput.setCreatedUser(Integer.parseInt(environment.getProperty("IPCP_USER")));
	        		payrollInput.setIsErrored(1);
	        		payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput);
	        		
	        		if(payrollInput.getPayrollInputId()!= null) {
						logger.info("Creating batch for Json on - "+payrollInput.getPayrollInputId());
						//batchId = batchService.automateSaveOrUpdateBatch(payrollInput.getPayrollInputId());
						BatchDto batchDto = batchDao.getProjectLocationForBatch(Integer.parseInt(project.split("\\|")[2]));
						batchDto.setProjectId(Integer.parseInt(project.split("\\|")[2]));
						batchDto.setWorkStartDate(strDate.substring(0,11));
						batchDto.setArrivalDate(strDate.substring(0, 11));
						batchDto.setArrivalTime(strDate.substring(11));
						batchDto.setOfficeId(1);
						batchDto.setBatchType("CREW");
						batchDto.setIsAllowWalkingMeals(0);
						batchDto.setIsInternalUse(1);
						batchDto.setPayrollSourceId(10);
						batchDto.setPayrollInputId(payrollInput.getPayrollInputId());
						batchDto.setLiveChecksOnly(0);
						batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
						batchDto.setErrorMessage("");
						batchDto.setBatchDescription("Batch Created by Automation process with default values.");
						
						batchDto=batchService.saveOrUpdateBatch(batchDto);
						batchId=batchDto.getBatchId();
						
						if(batchDto.getBatchId()!=null) {
							url = timecardService.getPreSignedURLByFileID(packageTrackingId);	
			        		subject = "Batch Id:"+batchDto.getBatchId()+" - Payroll file failed to create timecards in Capspay application";
			        		msg.append("Hi,\n\nPayroll file failed to create timecards in capspay application for the file mentioned within the below link. " ).append("\n\n" );
			        		msg.append(url);
			        		msg.append("\n\nThanks\nCapsPay Team");
			        		sendEmail(subject, msg.toString());
						}
	        		}
				}
				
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
					String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
					String ccAddresses = EMPTY_STRING;
					StringBuilder msg = new StringBuilder();
					ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
					String serverEnvironment = resource.getString("serverEnvironment");
					String environmentName = "";
					if (!"PROD".equals(serverEnvironment)) {
						environmentName = " in "+serverEnvironment;
					}
					String subject = "Invoice Group Id " + invoiceGroupId + " Errored "+environmentName;
					msg.append("Hi,\n\nInvoice Group Id " ).append( invoiceGroupId ) .append(" is Errored in ").append( type ).append(" Process" ).append("\n" );
					msg.append(e.getMessage()).append(" \n");
					msg.append("\n\nThanks\nCapsPay Team");
					emailService.sendEmail(toAddresses, ccAddresses, subject, msg.toString());
				}
			if(invoiceGroupId != null) {
				gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.ERRORED);
			} else {
				e.printStackTrace();
			}
		}
		
		
	}

	private void runInvoice(Long batchId, PreInvoiceAuditDto preInvoice, int isPensionAdjustment) throws Exception {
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

	
	private void printChecks(List<PrintJobDto> printJobs) throws Exception {

		List<Long> invoiceGroupIds = new ArrayList<Long>();
		StringBuilder duplicateCheckNumberErrorMessage = new StringBuilder();
        
		for (PrintJobDto printJobDto : printJobs) {
			gtnCalculationService.updateInvoiceGroupStatus(printJobDto.getInvoiceGroupId(), GtnConstants.RUNNING);
			printJobDto.setPrintType(PrintType.CHECK);
			invoiceGroupIds.add(printJobDto.getInvoiceGroupId());
		}
		checkPrintService.updateChecksPrintedDate(invoiceGroupIds);
		printJobs = checkPrintService.printChecks(printJobs);
		logger.info("Re-generating Reports after checks printed");
		int count = 0;
		int copies = 0;
		String msg= "";
		for (PrintJobDto job : printJobs) {
			try {
				if(!job.getIsAutoMode().equalsIgnoreCase("Y")) {
					
					gtnCalculationService.updateInvoiceProcesStatus(job.getInvoiceGroupId(), ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_CHKPRINT));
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
						e.printStackTrace();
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
			} catch (Exception e) {
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
			}
		}

		if(duplicateCheckNumberErrorMessage.length() > 0) {
			throw new Exception(duplicateCheckNumberErrorMessage.toString());
		}
	}
	
	public void sendEmail(String subject, String message) {
		String toAddresses = environment.getProperty("AUTOMATION_INGESTION_EMAIL");
		String ccAddresses = EMPTY_STRING;
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in "+serverEnvironment;
		}
		subject = subject+environmentName;
		emailService.sendEmail(toAddresses, ccAddresses, subject, message);
	}


}
