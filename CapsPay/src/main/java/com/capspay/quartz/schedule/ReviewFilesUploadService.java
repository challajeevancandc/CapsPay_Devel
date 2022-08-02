package com.capspay.quartz.schedule;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.EorDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.timecard.AutomationTimecardService;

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
	
	private static final Logger logger = LoggerFactory.getLogger(ReviewFilesUploadService.class);
	
	public void uploadFiles() {
		String queueStatus = environment.getProperty("QUEUE_ENABLED");
		int isCheckIntervalEnabled = 1;
		String scheduleStatus = environment.getProperty("REVIEW_FILES_UPLOAD");
		String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());

		logger.debug("Entry into Review file upload process  scheduleStatus : " + scheduleStatus);
		if(scheduleStatus != null && scheduleStatus.equals("true")) {
			String scheduleJob = ScheduleErrorLog.REVIEW_FILES_UPLOAD_JOB;
			//isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			if (isCheckIntervalEnabled == 0) {
				logger.debug("Review file upload Job Schedule is not enabled for the Interval : " + interval);
			}
		}
		
		if(isCheckIntervalEnabled==1) {
			try {
				List<BatchFileUploadDto> uploadBatchLst = batchDao.getFileUploadBatchDetails();
				for (BatchFileUploadDto batchFileUploadDto : uploadBatchLst) {
					automationTimecardService.uploadBatchFilesToStudioPlus(batchFileUploadDto);
					System.out.println("inside trigger service");
				}
			}catch (Exception e) {
				// TODO: handle exception
			}
		}	
	}

}
