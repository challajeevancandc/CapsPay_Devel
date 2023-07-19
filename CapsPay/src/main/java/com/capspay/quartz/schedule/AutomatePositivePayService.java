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

import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.EorDto;
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.model.eor.Eor;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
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
	
	
	public void processPositivePayDataAutomation() {
		String scheduleStatus = environment.getProperty("DD_POS_SCHEDULE_JOB");
		String email = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_EMAIL");
		String ccEmail = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_CC_EMAIL");
		ScheduleErrorLog posPayErrorLog = new ScheduleErrorLog();
		posPayErrorLog.setDeleted(0);
		posPayErrorLog.setUpdateDatetime(new Date());
		List<EorDto> eorList = null;
		EorDto eorLogDto = null;
		try {
			eorList = eorDao.getEorList();
			posPayErrorLog.setKeyValue(eorList.size()+"");
			posPayErrorLog.setErrorMessage("Entry into processPositivePayDataAutomation scheduleStatus : " + scheduleStatus);
			submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
			for (EorDto eorDto : eorList) {
				eorLogDto = eorDto;
				if(scheduleStatus != null && scheduleStatus.equals("true")) {
					posPayErrorLog.setKeyValue(eorLogDto.getEorId()+"");
					posPayErrorLog.setErrorMessage("Started process for automate POS " + new Date().toString());
					submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
					List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(eorDto.getEorId(), ApplicationConstants.EMPTY_STRING);
					posPayErrorLog.setKeyValue(eorLogDto.getEorId()+"");
					posPayErrorLog.setErrorMessage("Bank account list size  : " + bankAccountList.size());
					submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
					if(bankAccountList != null && !bankAccountList.isEmpty()) {
						for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
							List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList =  positivePayAutomationService.getPositivePayAutomationDataList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, eorDto.getEorId());
							if(positivePayAutomationFileDtoList != null && !positivePayAutomationFileDtoList.isEmpty()) {
								List<PositivePayAutomationFileDto> updatedPositivePayAutomationFileDtoList  = new ArrayList<PositivePayAutomationFileDto>();
								for(PositivePayAutomationFileDto positivePayAutomationFileDto : positivePayAutomationFileDtoList) {
									positivePayAutomationFileDto.setBankName(bankAccountComboDto.getBankNumber());
									updatedPositivePayAutomationFileDtoList.add(positivePayAutomationFileDto);
								}
								posPayErrorLog.setKeyValue(eorDto.getEorId()+"");
								posPayErrorLog.setErrorMessage("Data pay checks generation  found " + positivePayAutomationFileDtoList.size());
								submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
								this.generatePositivePayFile(updatedPositivePayAutomationFileDtoList ,  bankAccountComboDto.getBankAccountId(), email, ccEmail);
								Thread.sleep(2000);
							} else {
								posPayErrorLog.setKeyValue(eorDto.getEorId()+"");
								posPayErrorLog.setErrorMessage("Data paychecks generation not found " + positivePayAutomationFileDtoList.size());
								submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
								
							}
						}
					} else {
						posPayErrorLog.setKeyValue(eorDto.getEorId()+"");
						posPayErrorLog.setErrorMessage("No Checks found to generate to paychecks");
						submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
					}
				}
			}
		} catch (Exception e) {
			posPayErrorLog.setKeyValue(eorLogDto.getEorId()+"");
			posPayErrorLog.setErrorMessage("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			submitReportService.saveErrorLogData(posPayErrorLog, ScheduleErrorLog.AUTO_POSITIVE_PAY_JOB);
		}

	}

	private void generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList,
			Integer bankAccountId, String email, String ccEmail) throws Exception {
		SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
		PositivePayAutomationFileDto positivePayAutomationFileDto = positivePayAutomationService.generatePositivePayFile(positivePayAutomationFileDtoList);
		if (positivePayAutomationFileDto != null) {
			//update ps_payment
			int status = directDepositAutomationService.updateChecksAsSentToBank(positivePayAutomationFileDto.getCheckNumbers());
			logger.debug("status :" + status);
			if(positivePayAutomationFileDto.getGeneratedFileName() != null && status > 0) {
				String message = "File " + positivePayAutomationFileDto.getGeneratedFileName() + " is generated successfully with " + positivePayAutomationFileDto.getCheckCount() + " no. of Checks and total amount of $" + positivePayAutomationFileDto.getTotalChecksAmount();
				Date date  = new Date();
				String subject = "Positive Pay Files Generated  ON - " + format.format(date); 
				emailService.sendEmail(email, ccEmail, subject, message);
			}
		}
	}


}
