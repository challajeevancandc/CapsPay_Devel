package com.capspay.quartz.schedule;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;
import java.util.ResourceBundle;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.EorDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileStatusEnum;

@Component("reviewFilesUploadService")
public class ReviewFilesUploadService {
	
	@Autowired
	Environment environment;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	BatchDao batchDao;
	
	@Autowired
	EmailService emailService;
	
	private static final Logger logger = LoggerFactory.getLogger(ReviewFilesUploadService.class);
	
	public void uploadFiles() {
		String queueStatus = environment.getProperty("QUEUE_ENABLED");
		int isFileUploadIntervalEnabled = 0;
		String scheduleStatus = environment.getProperty("REVIEW_FILES_UPLOAD");
		String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
		Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());

		logger.debug("Entry into Review file upload process  scheduleStatus : " + scheduleStatus);
		if(scheduleStatus != null && scheduleStatus.equals("true")) {
			String scheduleJob = ScheduleErrorLog.REVIEW_FILES_UPLOAD_JOB;
			isFileUploadIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			if (isFileUploadIntervalEnabled == 0) {
				logger.debug("Review file upload Job Schedule is not enabled for the Interval : " + interval);
			}
		}
		
		if(isFileUploadIntervalEnabled==1) {
			String subject="";
			List<BatchFileUploadDto> uploadBatchLst = batchDao.getFileUploadBatchDetails();
			StringBuilder msg = new StringBuilder();
			String response="";
			
			for (BatchFileUploadDto batchFileUploadDto : uploadBatchLst) {
				try {
					automationTimecardService.uploadBatchFilesToStudioPlus(batchFileUploadDto);
					batchDao.saveFileReviewLog(batchFileUploadDto.getFileInputId(), FileStatusEnum.UploadedToStudioPlus.toString(), 
							batchFileUploadDto.getBatchId(), FileStatusEnum.Batch.toString(), updateUser);
					response=" "; //ipcp call
					if(response.length()>0) {
						AutomationInput input = new AutomationInput();
						input.setPackageTrackingId("sample-tracking");
						input.setPayrollInputStr("Json as string");
						input.setIpcpUser(updateUser);
						automationTimecardService.saveAutomationPayload(input, 0);
						batchDao.updateBatchStatus(batchFileUploadDto.getBatchId(), BatchStatus.SubmittedING.toString(), updateUser);
						batchDao.saveFileReviewLog(batchFileUploadDto.getFileInputId(), FileStatusEnum.Submitted_to_IPCP.toString(), 
								batchFileUploadDto.getBatchId(), FileStatusEnum.Batch.toString(), updateUser);
						
					}else {
						batchDao.updateBatchStatus(batchFileUploadDto.getBatchId(), BatchStatus.ErrorING.toString(), updateUser);
						batchDao.saveFileReviewLog(batchFileUploadDto.getFileInputId(), FileStatusEnum.Errored.toString(), 
								batchFileUploadDto.getBatchId(), FileStatusEnum.Batch.toString(), updateUser);
					}
				}catch (Exception e) {
					subject = "File upload filed for batch - "+batchFileUploadDto.getBatchId();
		        	msg.append("Hi,\n\nReview files failed to upload on Studio+ for reason mentioned below.").append("\n" );
		        	msg.append(e.getMessage());
		        	msg.append("\n\nThanks\nCapsPay Team");
		        	sendErrorEmail(subject, msg.toString());
				}	
			}			
		}		
	}
	
	
	void sendErrorEmail(String subject, String message) {
		String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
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
