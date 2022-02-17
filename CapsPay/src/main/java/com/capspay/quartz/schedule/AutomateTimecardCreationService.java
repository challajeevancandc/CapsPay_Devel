package com.capspay.quartz.schedule;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Component;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dto.timecard.AutomationInput;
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
	TimecardDao timecardDao;
	
	private static final Logger logger = LoggerFactory.getLogger(AutomateTimecardCreationService.class);
	
	public void createTimecards() {
		System.out.println("Inside tc scheduler");
		List<AutomationInput> AutomationInputs = timecardDao.getUnprocessedPayrollIds();
		
		//AutomationInputs.stream().forEach(s -> System.out.println(s.getPayrollInputId()));
		
		if(AutomationInputs.size()>0) {
			for(AutomationInput input : AutomationInputs) {
				
				String attributes = input.getProject()+"_"+input.getPackageTrackingId();
				try {
					gtnProducer.sendToQueue(input.getPayrollInputId()+"", ApplicationConstants.QUEUE_TYPE_TIMECARD, Priority.VERYHIGH, attributes);
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
			
		}
	}

}
