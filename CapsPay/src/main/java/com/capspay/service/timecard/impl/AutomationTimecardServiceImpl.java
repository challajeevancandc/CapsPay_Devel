package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;

import org.apache.commons.beanutils.BeanUtils;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.AutomationProjectEmployeeDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.PayrollInputDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.setup.Contract;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service(value = "automationTimecardService")
public class AutomationTimecardServiceImpl implements AutomationTimecardService{
	private static final Logger logger = LoggerFactory.getLogger(AutomationTimecardServiceImpl.class);
	
	@Autowired
	PayrollInputDao payrollInputDao;
	
	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	private HtgCalculationDao htgCalculationDao;
	
	@Autowired
	HourTimecardService hourTimecardService;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	Environment environment;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	HourTimecardDao hourTimecardDao;
	
	@Autowired
	BatchDao batchDao;
	
	@Autowired
	BatchService batchService;
	
	@Autowired
	TimecardService timecardService;
	
	public AutomationTimecardServiceImpl() {}
	
	public AutomationTimecardServiceImpl(Environment environment) {
		super();
		this.environment = environment;
	}


	@Override
	public Long saveAutomationPayload(AutomationInput input, Integer isErrored) throws Exception {
		logger.info("AutomationTimercardService -> saveIpcpPayload");
		ObjectMapper mapper = new ObjectMapper();
		PayrollInput payrollIp = null;
		PayrollInputDto payrollInput = null;
		try {
			payrollIp = new PayrollInput();
			if(isErrored==0) {
				mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				payrollInput = mapper.readValue(input.getPayrollInputStr(), PayrollInputDto.class);
			}
			payrollIp.setPayrollInput(isErrored==0 ? mapper.writeValueAsString(payrollInput) : input.getPayrollInputStr());
			payrollIp.setPackageTrackingId(input.getPackageTrackingId());
			payrollIp.setPayrollInputSource("STUDIOPLUS");
			payrollIp.setCreatedUser(Integer.parseInt(environment.getProperty("IPCP_USER")));
			payrollIp.setIsErrored(isErrored);
			payrollIp.setIsProcessed(0);
			payrollIp = payrollInputDao.saveOrUpdatePayrollInput(payrollIp);
		
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		
		return payrollIp.getPayrollInputId();
	}
	
	
	@Override
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception {
		logger.info("AutomationTimercardService -> createDefaultBatch");
		String packageTrackingId = input.getPackageTrackingId();
		String project = input.getProject();
		Date date = Calendar.getInstance().getTime();  
		DateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");  
		String strDate = dateFormat.format(date).toString();
		String url = "";
		String subject = "";
		StringBuilder msg = new StringBuilder();

		try {
			
			if(payrollInputId==0) {
				payrollInputId = saveAutomationPayload(input, 1);
			}
			
			if(payrollInputId>0) {
				logger.info("Creating batch for Json on - "+payrollInputId);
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
				batchDto.setPayrollInputId(payrollInputId);
				batchDto.setLiveChecksOnly(0);
				batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
				batchDto.setErrorMessage("");
				batchDto.setBatchDescription("Batch Created by Automation process with default values.");
				batchDto=batchService.saveOrUpdateBatch(batchDto);
				
				if(batchDto.getBatchId()!=null) {
					url = timecardService.getPreSignedURLByFileID(packageTrackingId);	
	        		subject = "Batch Id:"+batchDto.getBatchId()+" - Payroll file failed to create timecards in Capspay application";
	        		msg.append("Hi,\n\nPayroll file failed to create timecards in capspay application for the file mentioned within the below link. " ).append("\n\n" );
	        		msg.append(url);
	        		msg.append("\n\nThanks\nCapsPay Team");
	        		sendEmail(subject, msg.toString());
				}
			
			} 
		}catch (Exception e) {
				e.printStackTrace();
				throw e;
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
	
	@Override
	public void sendToQueue(AutomationInput input, String id) {
		
		String attributes = input.getProject()+"_"+input.getPackageTrackingId();
		try {
			gtnProducer.sendToQueue(id+"", ApplicationConstants.QUEUE_TYPE_TIMECARD, Priority.VERYHIGH, attributes);
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
	
	
}
