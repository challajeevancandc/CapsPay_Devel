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
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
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

	public void processPositivePayDataAutomation() {
		
		try {
			String scheduleStatus = environment.getProperty("DD_POS_SCHEDULE_JOB");
			String email = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_EMAIL");
			String ccEmail = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_CC_EMAIL");
			List<EorDto> eorList = eorDao.getEorList();
			logger.info("Entry into processPositivePayDataAutomation  scheduleStatus : " + scheduleStatus);
			for (EorDto eorDto : eorList) {
				if(scheduleStatus != null && scheduleStatus.equals("true")) {
					logger.debug("Started process for automate POS " + new Date().toString());
					List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(eorDto.getEorId(), ApplicationConstants.EMPTY_STRING);
					logger.debug("Bank account list size  : " + bankAccountList.size());
					if(bankAccountList != null && !bankAccountList.isEmpty()) {
						for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
							List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList =  positivePayAutomationService.getPositivePayAutomationDataList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, eorDto.getEorId());
							if(positivePayAutomationFileDtoList != null && !positivePayAutomationFileDtoList.isEmpty()) {
								List<PositivePayAutomationFileDto> updatedPositivePayAutomationFileDtoList  = new ArrayList<PositivePayAutomationFileDto>();
								for(PositivePayAutomationFileDto positivePayAutomationFileDto : positivePayAutomationFileDtoList) {
									positivePayAutomationFileDto.setBankName(bankAccountComboDto.getBankNumber());
									updatedPositivePayAutomationFileDtoList.add(positivePayAutomationFileDto);
								}
								logger.debug("Data pay checks generation  found " + positivePayAutomationFileDtoList.size());
								this.generatePositivePayFile(updatedPositivePayAutomationFileDtoList ,  bankAccountComboDto.getBankAccountId(), email, ccEmail);
								Thread.sleep(2000);
							} else {
								logger.debug("Data paychecks generation not found " + positivePayAutomationFileDtoList.size());
							}
						}
					} else {
						logger.debug("No Checks found to generate to paychecks");
					}
				}
				
			}
		} catch (Exception e) {
			logger.error("Error occurred processPositivePayDataAutomation");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
