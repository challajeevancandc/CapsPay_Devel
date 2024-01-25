package com.capspay.quartz.schedule;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.EorDto;
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.model.common.ScheduleJobLog;
import com.capspay.model.eor.Eor;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import org.springframework.core.env.Environment;

@Component("automatePositivePayService")
public class AutomatePositivePayService {
	private static final Logger logger = LoggerFactory.getLogger(AutomatePositivePayService.class);

	@Autowired
	PositivePayAutomationService positivePayAutomationService;

	@Autowired
	DirectDepositAutomationService directDepositAutomationService;

	@Autowired
	BankAccountDao bankAccountDao;

	@Autowired
	EmailService emailService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	CommonDao commonDao;
	

	public void processPositivePayDataAutomation() {

		String jobType  = "posPay";
		String scheduleStatus =  environment.getProperty("DD_POS_SCHEDULE_JOB");
		String email = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_EMAIL");
		String ccEmail = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_CC_EMAIL");
		List<EorDto> eorList = null;
		String params="";
		try {
			eorList = eorDao.getEorList();
			commonDao.saveScheduleJobLog(params, jobType, "Entry into processPositivePayDataAutomation scheduleStatus : " + scheduleStatus);
				for (EorDto eorDto : eorList) {
				if(scheduleStatus != null && scheduleStatus.equals("true")) {
					String message  = "Started process for automate Positive Pay "; // + new Date().toString();
					params =eorDto.getEorId()+"";
					commonDao.saveScheduleJobLog(params, jobType, message);
					List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(eorDto.getEorId(), ApplicationConstants.EMPTY_STRING);
					 message = "Bank account list size  : "+ bankAccountList.size();
					commonDao.saveScheduleJobLog(params, jobType, message);
					if(bankAccountList != null && !bankAccountList.isEmpty()) {
						for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
							List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList =  positivePayAutomationService.getPositivePayAutomationDataList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, eorDto.getEorId());
							if(positivePayAutomationFileDtoList != null && !positivePayAutomationFileDtoList.isEmpty()) {
							// todp capture list size 
						
								List<PositivePayAutomationFileDto> updatedPositivePayAutomationFileDtoList  = new ArrayList<PositivePayAutomationFileDto>();
								for(PositivePayAutomationFileDto positivePayAutomationFileDto : positivePayAutomationFileDtoList) {
									// null check for banknumber
									positivePayAutomationFileDto.setBankName(bankAccountComboDto.getBankNumber());
									updatedPositivePayAutomationFileDtoList.add(positivePayAutomationFileDto);
								}
								String messge = "Data pay checks generation  found " + positivePayAutomationFileDtoList.size();
								commonDao.saveScheduleJobLog(params, jobType, message);
								this.generatePositivePayFile(updatedPositivePayAutomationFileDtoList ,  bankAccountComboDto.getBankAccountId(), email, ccEmail);
								Thread.sleep(2000);
							
								commonDao.saveScheduleJobLog(params, jobType, "Data paychecks generation not found " + positivePayAutomationFileDtoList.size());
							}
						}
					} else {
						commonDao.saveScheduleJobLog(params, jobType, "No Checks found to generate to paychecks");
						
					}
				}
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(params, jobType,"Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() );
		//	posPayErrorLog.setKeyValue(eorLogDto.getEorId()+"");
		//	posPayErrorLog.setErrorMessage("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		//	submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
			
		}

	}

	private void generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList,
			Integer bankAccountId, String email, String ccEmail) throws Exception {
		SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
		PositivePayAutomationFileDto positivePayAutomationFileDto = new PositivePayAutomationFileDto();
		try {
			positivePayAutomationFileDto = positivePayAutomationService.generatePositivePayFile(positivePayAutomationFileDtoList);
			if( positivePayAutomationFileDto != null && positivePayAutomationFileDto.getSize() != null   ) {
				if (positivePayAutomationFileDto.getSize() != 0 ) {
					//update ps_payment
					int status = directDepositAutomationService.updateChecksAsSentToBank(positivePayAutomationFileDto.getCheckNumbers());
					logger.info("status :" + status);
					if(positivePayAutomationFileDto.getGeneratedFileName() != null && status > 0) {
						String message = "File " + positivePayAutomationFileDto.getGeneratedFileName() + " is generated successfully with " + positivePayAutomationFileDto.getCheckCount() + " no. of Checks and total amount of $" + positivePayAutomationFileDto.getTotalChecksAmount();
						Date date  = new Date();
						String enivironment = "";
						ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
						String serverEnvironment = resource.getString("serverEnvironment");
						if(!"PROD".equals(serverEnvironment)) {
							enivironment = serverEnvironment;
						}
						String subject = "Positive Pay Files Generated  " + enivironment + " "+format.format(date);
						emailService.sendEmail(email, ccEmail, subject, message);
					}
				}else {
					throw new Exception("File has no data");
				}
			}else{
				throw new Exception("Empty data returned");
			}
		}
		catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			//SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			if(e != null && !"File has no data".equals(e.getMessage()) && !"Empty data returned".equals(e.getMessage()) ) {
				String tempEmail = environment.getProperty("CAPSPAY_DEV_EMAIL");
				String tempCcEmail = "";
				String subject = "";
				String message = "";
				Date date = new Date();
				ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
				String serverEnvironment = resource.getString("serverEnvironment");
				String enivironment = "";
				if(!"PROD".equals(serverEnvironment)) {
					enivironment = serverEnvironment;
				}
				subject = "Errored : Positive Pay File got errored " + enivironment + " " + format.format(date);
				message = "File " + ("".equals(CommonUtil.nullCheck(positivePayAutomationFileDto.getGeneratedFileName())) ? " not generated. " : positivePayAutomationFileDto.getGeneratedFileName()) + " Generation failed due to  " + (e != null && e.getMessage() != null ? e.getMessage() : "null");
				emailService.sendEmail(tempEmail, tempCcEmail, subject, message);
			}else{
				commonDao.saveScheduleJobLog((bankAccountId != null ? bankAccountId.toString() : ""), "posPay",(e!= null && e.getMessage() != null ? e.getMessage() : "null"));
			}
		}
	}
       
}
