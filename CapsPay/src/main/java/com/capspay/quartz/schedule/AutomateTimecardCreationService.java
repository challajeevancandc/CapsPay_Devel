package com.capspay.quartz.schedule;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.utils.ApplicationConstants;

@Component("automateTimecardCreationService")
public class AutomateTimecardCreationService {
	
	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@Autowired
	Environment environment;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	EorDao eorDao;
	
	
	private static final Logger logger = LoggerFactory.getLogger(AutomateTimecardCreationService.class);
	
	public void createTimecards() {
		String queueStatus = environment.getProperty("QUEUE_ENABLED");
		int isCheckIntervalEnabled = 0;
		String scheduleStatus = environment.getProperty("AUTOMATION_TIMECARD_CREATION");
		String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());

		logger.debug("Entry into Automation timecad creation process  scheduleStatus : " + scheduleStatus);
		if(scheduleStatus != null && scheduleStatus.equals("true")) {
			String scheduleJob = ScheduleErrorLog.AUTO_TC_CREATION_SCHEDULE_JOB;
			isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			if (isCheckIntervalEnabled == 0) {
				logger.debug("Automation timecard creation Job Schedule is not enabled for the Interval : " + interval);
			}
		}
		
		if(isCheckIntervalEnabled==1) {
			logger.debug("Retrieving payroll Id's to be processed");
			List<AutomationInput> AutomationInputs = timecardDao.getUnprocessedPayrollIds();
			//AutomationInputs.stream().forEach(s -> //System.out.println(s.getPayrollInputId()));
			
			if(AutomationInputs.size()>0 && (queueStatus != null && queueStatus.equals("true"))) {
				for(AutomationInput input : AutomationInputs) {
					
					String attributes = input.getProject()+"_"+input.getPackageTrackingId();
					try {
						logger.debug("inserting into queue, payroll Id - "+input.getPayrollInputId());
						gtnProducer.sendToQueue(input.getPayrollInputId()+"", ApplicationConstants.QUEUE_TYPE_TIMECARD, Priority.VERYHIGH, attributes, "");
					} catch (Exception e) {
						logger.error("Error message : " + e.getStackTrace());
					}
				}
				
			}
			
		}
		
	}

}
