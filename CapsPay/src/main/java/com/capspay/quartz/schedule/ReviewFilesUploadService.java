package com.capspay.quartz.schedule;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.common.CustomMultipartFile;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.AutomationPayrollInputDto;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.PayrollInput;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.upload.ipcp.vo.SendTcDetailsResponse;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileStatusEnum;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.*;
import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;

import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.FileItemFactory;
import org.apache.commons.fileupload.disk.DiskFileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.springframework.util.StreamUtils;
import org.springframework.web.multipart.MultipartFile;



import java.io.File;

import java.text.SimpleDateFormat;
import java.util.*;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

@Component("reviewFilesUploadService")
public class ReviewFilesUploadService {

	private static final Logger logger = LoggerFactory.getLogger(ReviewFilesUploadService.class);

	@Autowired
	AutomationTimecardService automationTimecardService;

	@Autowired
	BatchDao batchDao;

	@Autowired
	EmailService emailService;

	@Autowired
	Environment environment;

	@Autowired
	EorDao eorDao;

	@Autowired
	PayrollInputDao payrollInputDao;

	@Autowired
	TimecardService timecardService;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	CommonDao commonDao;
	
	String step = "BatchRF";
	
	Integer uploadCount = 0;
	
	Integer failCount = 0;
	 @Autowired
	private BatchService batchService;

	@Autowired
	private HttpServletRequest request;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	void sendErrorEmail(String subject, String message) {
		final String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
		final String ccAddresses = EMPTY_STRING;
		final ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		final String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in " + serverEnvironment;
		}
		subject = subject + environmentName;
		emailService.sendEmail(toAddresses, ccAddresses, subject, message);
	}

	public void uploadFiles() {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		final String queueStatus = environment.getProperty("QUEUE_ENABLED");
		int isFileUploadIntervalEnabled = 0;
		final String scheduleStatus = environment.getProperty("REVIEW_FILES_UPLOAD");
		final String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
		final Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());
		
		commonDao.saveAPILog(methodName, step,"Entry into Review file upload process  scheduleStatus : " + scheduleStatus, updateUser.toString());
		if (scheduleStatus != null && scheduleStatus.equals("true")) {
			final String scheduleJob = ScheduleErrorLog.REVIEW_FILES_UPLOAD_JOB;
			isFileUploadIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval, scheduleJob);
			if (isFileUploadIntervalEnabled == 0) {
				commonDao.saveAPILog(methodName, step,"Review file upload Job Schedule is not enabled for the Interval : " + interval, updateUser.toString());
			}
		}
		if (isFileUploadIntervalEnabled == 1) {
			commonDao.saveAPILog(methodName, step,"Review file upload Job Schedule is enabled for the Interval : " + interval, updateUser.toString());
			String subject = "";
			final List<BatchFileUploadDto> uploadBatchLst = batchDao.getFileUploadBatchDetails();
			final StringBuilder msg = new StringBuilder();
			AutomationPayrollInputDto jsonObj = null;
			SendTcDetailsResponse ipcpResponse = null;
			AuthResponse auth = null;
			Integer counter = 0;
			String obj = "";
			// dummy json-
			// "{\"capspayTimecards\":[{\"capspayTimecardHeader\":{\"timecardHeaderId\":0,\"tcDocumentPageNumbers\":\"string\",\"payrollCompany\":\"string\",\"employee\":{\"code\":\"string\",\"name\":\"string\",\"taxId\":0,\"loanOut\":\"string\",\"gender\":1,\"email\":\"string\"},\"weekStartDate\":\"2022-08-05\",\"productionCompany\":\"string\",\"project\":\"string\",\"union\":\"string\",\"occupation\":{\"code\":\"string\",\"name\":\"string\"},\"schedule\":\"string\",\"payRate\":0,\"contractType\":\"string\",\"contract\":{\"code\":\"string\",\"name\":\"string\"},\"dealMemo\":{\"rate\":0,\"guaranteedHours\":0,\"guaranteedDays\":0,\"guaranteedGross\":0,\"frequency\":\"string\"},\"comment\":[\"string\"],\"expectedTotal\":0,\"account\":\"string\",\"fringeAcount\":\"string\",\"location\":\"string\",\"onProd\":\"string\",\"offProd\":\"string\",\"workzone\":{\"studio\":\"string\",\"driveTo\":\"string\",\"busTo\":\"string\",\"distant\":\"string\"},\"reimbursement\":{\"timecardExpensePerNonTaxId\":0,\"acctPerdiemNonTax\":\"string\",\"payRatePerdiemNonTax\":0,\"timecardExpensePerTaxId\":0,\"acctPerdiemTax\":\"string\",\"payRatePerdiemTax\":0,\"timecardExpenseMileageNonTaxId\":0,\"acctMileageNonTax\":\"string\",\"payRateMileageNonTax\":0,\"timecardExpenseMileageTaxId\":0,\"acctMileageTax\":\"string\",\"payRateMileageTax\":0,\"timecardExpenseKitRentalId\":0,\"acctKitRental\":\"string\",\"payRateKitRental\":0,\"timecardExpenseHazardId\":0,\"acctHazard\":\"string\",\"payRateHazard\":0,\"timecardExpenseCarAllowanceId\":0,\"acctCarAllowance\":\"string\",\"payRateCarAllowance\":0,\"timecardExpenseMultiCamId\":0,\"acctMultiCam\":\"string\",\"payRateMultiCam\":0,\"timecardExpensePerdiemAdvId\":0,\"acctPerdiemAdv\":\"string\",\"payRatePerdiemAdv\":0,\"timecardExpenseMileageAdvId\":0,\"acctMileageAdv\":\"string\",\"payRateMileageAdv\":0,\"timecardExpenseMealAllowanceId\":0,\"acctMealAllowance\":\"string\",\"payRateMealAllowance\":0,\"timecardExpenseSalAdvId\":0,\"acctSalAdv\":\"string\",\"payRateSalAdv\":0,\"timecardExpenseLodNonTaxId\":0,\"acctLodgingNonTax\":\"string\",\"payRateLodgingNonTax\":0,\"timecardExpenseLodTaxId\":0,\"acctLodgingTax\":\"string\",\"payRateLodgingTax\":0,\"timecardExpenseOtherId\":0,\"acctOther\":\"string\",\"payRateOther\":0,\"covidStipend\":{\"year\":\"string\",\"covidStipend\":0,\"covidTestDate\":\"string\",\"aicp\":\"string\",\"timecardExpenseCovidStipendId\":0}},\"vacationDetails\":{\"paidVacation\":0,\"paidHoliday\":0,\"otherFringesDetails\":0,\"productionFee\":0,\"accruedFringes\":0}},\"capspayTimecardDetails\":[{\"timecardDayId\":0,\"timecardGrossId\":0,\"earnedDate\":\"string\",\"weekDay\":\"string\",\"occupation\":{\"code\":\"string\",\"name\":\"string\"},\"travel\":\"string\",\"locationType\":\"string\",\"dayType\":\"string\",\"callTime\":0,\"meal1Out\":0,\"meal1In\":0,\"meal2Out\":0,\"meal2In\":0,\"wrapTime\":0,\"rate\":0,\"accountCode\":\"string\",\"location\":\"string\",\"set\":\"string\",\"workState\":\"string\",\"workCity\":\"string\",\"ndb\":\"string\",\"grossByPayType\":{\"st\":0,\"1_5G\":0,\"1_5X\":0,\"2X\":0,\"2_5X\":0,\"3X\":0,\"4X\":0,\"5X\":0,\"6X\":0,\"mPs\":0,\"turnAround\":\"string\",\"travel\":\"string\",\"other\":\"string\"},\"summerizedTotal\":{\"account\":\"string\",\"rate\":0,\"type\":\"string\",\"hours\":0,\"total\":0}}],\"isReworkRequired\":true,\"batchId\":0,\"projectId\":0,\"clientId\":0}],\"capspayTrackingId\":\"3fa85f64-5717-4562-b3fc-2c963f66afa6\",\"fileKeys\":[\"3fa85f64-5717-4562-b3fc-2c963f66afa6\"]}";
			final ObjectMapper objectMapper = CommonUtil.mapper;
			Long payrollInputId;
			Map<Long, Integer> batchMap=new HashMap<Long, Integer>();
			Map<Long, Integer> fmsBatchMap=new HashMap<Long, Integer>();
			List<Integer> batchLst=null;//uploadBatchLst.stream().distinct().collect(Collectors.toList());
		 	int retryCount=3;
		 	commonDao.saveAPILog(methodName, step,uploadBatchLst.size()+" Batch(es) "+uploadBatchLst.stream().map(data->data.getBatchId()+"").collect(Collectors.joining(","))+" File started to upload to Studio+", updateUser.toString());
			for (final BatchFileUploadDto batchFileUploadDto : uploadBatchLst) {
				try {
					if(!batchMap.keySet().contains(batchFileUploadDto.getBatchId())) {
						batchFileUploadDto.setUpdateUser(updateUser);
						automationTimecardService.uploadBatchFilesToStudioPlus(batchFileUploadDto);
						long batchId=batchFileUploadDto.getBatchId();
						batchLst=batchDao.getFileInputIds(batchId);
						if(batchLst!=null && batchLst.size()>0) {
							commonDao.saveAPILog(methodName, step, "Batch List Size " + batchLst.size(), updateUser + "");
						}
						for(int fileInputId : batchLst) {
							commonDao.saveAPILog(methodName, step,"File uploaded to Studio+ for Batch "+batchId, updateUser+"");
							batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.UploadedToStudioPlus.getStatus(),
									String.valueOf(batchId), FileStatusEnum.Batch.getStatus(), updateUser);
							uploadCount += 1;
						}
						batchMap.put(batchFileUploadDto.getBatchId(), 1);
						commonDao.saveAPILog(methodName, step,"Number of files uploaded for this batch:"+"|"+batchFileUploadDto.getBatchId()+"|"+uploadCount, updateUser.toString());
					}

				}catch (final Exception e) {
					long batchId=batchFileUploadDto.getBatchId();
					batchLst=batchDao.getStudioFileInputIds(batchId);
					if(batchLst!=null && batchLst.size()>0)	{
						commonDao.saveAPILog(methodName, step, "batch list for " + batchId + "size - " + batchLst.size() + "|" + batchLst.get(0), updateUser + "");
						for ( int fileInputId : batchLst ) {
							commonDao.saveAPILog(methodName, step, "File uploaded failed to Studio+ for Batch " + batchId + "Reason -" + e.getMessage(), updateUser + "");
							batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.Errored.getStatus(), String.valueOf(batchId),FileStatusEnum.Batch.getStatus(), updateUser);
							failCount += 1;
						}
					}
					//timecardDao.reOpenCancelledBatch(batchFileUploadDto.getBatchId(), updateUser);
					batchDao.updateBatchStatus(batchFileUploadDto.getBatchId(), BatchStatus.ErrorING.getStatus(),updateUser);
					subject = "File upload failed for batch - " + batchFileUploadDto.getBatchId();
					msg.append("Hi,\n\nReview files upload to Studio+ failed for below mentioned reasons.").append("\n");
					msg.append(e.getMessage());
					msg.append("\n\nThanks\nCapsPay Team");
					sendErrorEmail(subject, msg.toString());
					msg.setLength(0);
					batchMap.put(batchFileUploadDto.getBatchId(), 0);
				}
				commonDao.saveAPILog(methodName, step,uploadCount+" Batch "+batchFileUploadDto.getBatchId()+ " File Uploaded to Studio+ and "+failCount+" Batch File Failed to Upload out of total "+uploadBatchLst.size()+" Batch(es)", updateUser.toString());
			}
			commonDao.saveAPILog(methodName, step,uploadCount+" Batch(es) Timecard started to Send to IPCP", updateUser.toString());
			uploadCount=0;
			failCount=0;
			for(Map.Entry<Long, Integer> entry : batchMap.entrySet() ) {
				Long batchId=entry.getKey();
				try {
					if(batchMap.get(batchId)==1) {
						Batch batch = new Batch();
						batch = commonDao.getEntityById(Batch.class, batchId);
						if (batch.getPayrollSourceId() == 1) {
							obj = payrollInputDao.getJsonforBatchTimecarsds(batchId);
						}
						// objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
						 if(obj.contains("[{}]") && obj.indexOf("[{}]")==21) {
							 obj=obj.replace("[{}]", "[]");
						 }
						if (obj != "") {
							jsonObj = objectMapper.readValue(obj, AutomationPayrollInputDto.class);
						}
						// Saving Json in PayrollInput Table
						commonDao.saveAPILog(methodName, step,"Saving Json while sending timecards to IPCP for Batch "+batchId, updateUser.toString());
						PayrollInput payrollInput = new PayrollInput();
						payrollInput.setPayrollInputSent(CommonUtil.convertObjectToStr(jsonObj));
						payrollInput.setIsErrored(0);
						payrollInput.setIsProcessed(0);
						payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
						// Updating PayrollInputId in Batch Table
						commonDao.saveAPILog(methodName, step,"Updating payrollInputId | "+payrollInput.getPayrollInputId()+ " | for Batch "+batchId, updateUser.toString());

						batch.setPayrollInputId(payrollInput.getPayrollInputId());
						batch.setUpdateCount(batch.getUpdateCount() + 1);
						batch.setUpdateDatetime(new Date());
						batch.setUpdateUser(updateUser);
						batch = batchDao.saveOrUpdateBatch(batch);
						BatchEventDto batchEventDto = new BatchEventDto(batchId);
						batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);

						auth = counter % 10 == 0 ? null : auth;
						commonDao.saveAPILog(methodName, step,"send batch timecards to IPCP started "+batchId, updateUser.toString());
						ipcpResponse = automationTimecardService.sendBatchTimecardsToIpcp(auth, obj, retryCount, batchId, updateUser, payrollInput.getPayrollInputId());
						if (ipcpResponse != null && ipcpResponse.getResult() != null && !ipcpResponse.getResult().isEmpty() && ipcpResponse.getIsSuccess()) {
							commonDao.saveAPILog(methodName, step,"response after batch timecards To IPCP completed "+batchId+"|"+ipcpResponse.getResult(), updateUser.toString());
							final AutomationInput input = new AutomationInput();
							input.setPackageTrackingId(ipcpResponse.getResult());
							input.setPayrollInputStr(CommonUtil.convertObjectToStr(jsonObj));
							input.setSource(2);
							input.setIpcpUser(updateUser);
							payrollInputId = automationTimecardService.saveAutomationPayload(input, 0, payrollInput.getPayrollInputId());
							commonDao.saveAPILog(methodName, step,"Automation Payload Saved for this batch | "+batchId+" | and payrollInputId"+payrollInputId, updateUser.toString());

							batch.setBatchStatus(BatchStatus.SubmittedING.getStatus());
							batch.setUpdateUser(updateUser);
							batch.setUpdateCount(batch.getUpdateCount() + 1);
							batch.setUpdateDatetime(new Date());
							batch = batchDao.saveOrUpdateBatch(batch);
							batchEventDto = new BatchEventDto(batchId);
							batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
							commonDao.saveAPILog(methodName, step,"Batch status updated to SubmittedING: "+batchId, updateUser.toString());

							batchLst=batchDao.getFileInputIds(batchId);
							for(int fileInputId : batchLst) {
								commonDao.saveAPILog(methodName, step,"Timecard uploaded to IPCP for Batch "+batchId, updateUser+"");
								batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.Submitted_to_IPCP.getStatus(), String.valueOf(batchId),FileStatusEnum.Batch.getStatus(), updateUser);
								uploadCount += 1;
							}
						}else {
							batchDao.updateBatchStatus(batchId, BatchStatus.ErrorING.getStatus(), updateUser);
							batchLst=batchDao.getFileInputIds(batchId);
							for(int fileInputId : batchLst) {
								commonDao.saveAPILog(methodName, step,"Timecard upload Failed to IPCP for Batch "+batchId+" Reason - "+ipcpResponse.getError(), updateUser+"");
								batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.Errored.getStatus(), String.valueOf(batchId),FileStatusEnum.Batch.getStatus(), updateUser);
							}
							timecardDao.reOpenCancelledBatch(batchId, updateUser);
						}
						counter += 1;
					}
				}catch (final Exception e) {
					batchLst=batchDao.getFileInputIds(batchId);
					for(int fileInputId : batchLst) {
						commonDao.saveAPILog(methodName, step,"File uploaded failed to IPCP for Batch "+batchId + "Reason -"+e.getMessage(), updateUser+"");
						batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.Errored.getStatus(), String.valueOf(batchId),FileStatusEnum.Batch.getStatus(), updateUser);
					}
					timecardDao.reOpenCancelledBatch(batchId, updateUser);
					batchDao.updateBatchStatus(batchId, BatchStatus.ErrorING.getStatus(), updateUser);

					subject = "File upload failed for batch - " + batchId;
					msg.append("Hi,\n\nReview files upload to IPCP failed for below mentioned reasons.").append("\n");
					msg.append(e.getMessage());
					msg.append("\n\nThanks\nCapsPay Team");
					sendErrorEmail(subject, msg.toString());
					msg.setLength(0);
				}
				batchEventProducerFPSProxy.sendEvent(new BatchEventDto(batchId), ActionType.UPDATE);
			}
			try {
				//code to upload files to FMS
				for (BatchFileUploadDto batchFileUploadDto : uploadBatchLst) {
					commonDao.saveAPILog(methodName, step, "Files for Batch " + batchFileUploadDto.getBatchId() + "|" + batchFileUploadDto.getFileName(), updateUser + "");
					FileInput fileInput = new FileInput();
					fileInput.setFileInputId(null);
					fileInput.setBatchId(batchFileUploadDto.getBatchId());
					fileInput.setIsReviewed(0);
					fileInput.setFileType("Payroll_Backup");
					fileInput.setCreatedBy(updateUser);
					fileInput.setCreatedOn(new Date());
					fileInput.setUpdatedBy(null);
					fileInput.setUpdatedOn(null);
					fileInput.setIsDeleted(0);
					fileInput.setFileInputReceived(null);
					fileInput.setIsFileUploadInProgress(1);
					fileInput.setIsReceivedEmptyInput(0);
					fileInput.setUploadFileName(batchFileUploadDto.getFileName());
					fileInput.setFileReferenceId(null);
					fileInput.setFileInputReceived("0");
					//save File Input Data
					commonDao.saveAPILog(methodName, step, "File Input Data for Batch " + fileInput.getBatchId() + "|" + fileInput.getUploadFileName(), updateUser + "");
					commonDao.saveFileInputData(fileInput);
				}
				for (BatchFileUploadDto batchFileUploadDto : uploadBatchLst) {
					//Retrieve File Input Data
					if (!fmsBatchMap.keySet().contains(batchFileUploadDto.getBatchId())) {
						List<FileInput> fileInputList = batchDao.getFileInputData(batchFileUploadDto.getBatchId());
						for (FileInput data : fileInputList) {
							String file = data.getUploadFileName();
							commonDao.saveAPILog(methodName, step, "File Input Data " + batchFileUploadDto.getBatchId() + "|" + file+" file Name:"+batchFileUploadDto.getFileName()+" file length:"+batchFileUploadDto.getFileName().length(), updateUser + "");
							File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), file + ".pdf");
							MultipartFile multipartFile1=convertUsingFileUpload(resultFile,request);
							logger.info("File Name : " + multipartFile1.getOriginalFilename()+ " | File Size : " + multipartFile1.getSize() + " | File Type : " + multipartFile1.getContentType() + " | File : " + multipartFile1);
							commonDao.saveAPILog(methodName, step, "File Name : " + multipartFile1.getOriginalFilename()+ " | File Size : " + multipartFile1.getSize() + " | File Type : " + multipartFile1.getContentType() + " | File : " + multipartFile1, updateUser + "");
							BatchFileUploadDto batchFileUploadDto1 = new BatchFileUploadDto();
							batchFileUploadDto1.setFile(multipartFile1);
							batchFileUploadDto1.setFileName((batchFileUploadDto.getFileName().length()>=17?batchFileUploadDto.getFileName().substring(0,batchFileUploadDto.getFileName().length()-17):batchFileUploadDto.getFileName())+".pdf");
							batchFileUploadDto1.setCreatedBy(updateUser);
							batchFileUploadDto1.setBatchId(data.getBatchId());
							batchFileUploadDto1.setFMSUpload(true);
							batchFileUploadDto1.setProjectId(batchFileUploadDto.getProjectId());
							batchFileUploadDto1.setClientId(batchFileUploadDto.getClientId());
							batchFileUploadDto1.setClientName(batchFileUploadDto.getClientName());
							batchFileUploadDto1.setProjectName(batchFileUploadDto.getProjectName());
							commonDao.saveAPILog(methodName, step, "Entered into uploadFilesToFMSTemplate" + batchFileUploadDto1.getBatchId() + "|" + batchFileUploadDto1.getFile() + " | " + batchFileUploadDto1.getFileName() + " | " + batchFileUploadDto1.getCreatedBy(), updateUser + "");
							//upload to FMS
							batchService.uploadToFMSPayrollBackupTemplate(batchFileUploadDto1);
							fmsBatchMap.put(batchFileUploadDto.getBatchId(), 1);
						}
					}
				}
			} catch (final Exception e) {
				logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				commonDao.saveAPILog("uploadFilesToFMSTemplate", step, "File uploaded failed to FMS for Batch " + uploadBatchLst.stream().map(BatchFileUploadDto::getBatchId).distinct().collect(Collectors.toList()) + "Reason -" + ExceptionUtils.getStackTrace(e), updateUser + "");
			}

		}
	}

	public static MultipartFile convertUsingFileUpload(File file, HttpServletRequest servletContext) throws Exception {
		CustomMultipartFile multipartFile = new CustomMultipartFile(file);
		return multipartFile;
	}
}
