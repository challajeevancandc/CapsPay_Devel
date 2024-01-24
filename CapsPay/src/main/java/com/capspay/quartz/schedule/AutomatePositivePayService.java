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

	@Autowired
	CommonDao commonDao;
	
	public void processPositivePayDataAutomation() {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String step="PositivePay";
		try {
			String scheduleStatus = environment.getProperty("DD_POS_SCHEDULE_JOB");
			String email = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_EMAIL");
			String ccEmail = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_CC_EMAIL");
			List<EorDto> eorList = eorDao.getEorList();
			commonDao.saveAPILog(methodName, step,"Entry into processPositivePayDataAutomation  scheduleStatus : " ,null);
			
			for (EorDto eorDto : eorList) {
				if(scheduleStatus != null && scheduleStatus.equals("true")) {
					commonDao.saveAPILog(methodName, step,"Started process for automate POS " + new Date().toString(),eorDto.getUpdateUser().toString());
					List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(eorDto.getEorId(), ApplicationConstants.EMPTY_STRING);
					commonDao.saveAPILog(methodName, step,"Bank account list size  : " + bankAccountList.size(),eorDto.getUpdateUser().toString());
					if(bankAccountList != null && !bankAccountList.isEmpty()) {
						for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
							List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList =  positivePayAutomationService.getPositivePayAutomationDataList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, eorDto.getEorId());
							if(positivePayAutomationFileDtoList != null && !positivePayAutomationFileDtoList.isEmpty()) {
								List<PositivePayAutomationFileDto> updatedPositivePayAutomationFileDtoList  = new ArrayList<PositivePayAutomationFileDto>();
								for(PositivePayAutomationFileDto positivePayAutomationFileDto : positivePayAutomationFileDtoList) {
									positivePayAutomationFileDto.setBankName(bankAccountComboDto.getBankNumber());
									updatedPositivePayAutomationFileDtoList.add(positivePayAutomationFileDto);
								}
								commonDao.saveAPILog(methodName, step,"Data pay checks generation  found " + positivePayAutomationFileDtoList.size(),eorDto.getUpdateUser().toString());
								this.generatePositivePayFile(updatedPositivePayAutomationFileDtoList ,  bankAccountComboDto.getBankAccountId(), email, ccEmail);
								Thread.sleep(2000);
							} else {
								commonDao.saveAPILog(methodName, step,"Data paychecks generation not found " + positivePayAutomationFileDtoList.size(),eorDto.getUpdateUser().toString());
															}
						}
					} else {
						commonDao.saveAPILog(methodName, step,"No Checks found to generate to paychecks",eorDto.getUpdateUser().toString());
						}
				}
				
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, step,"Error occurred processPositivePayDataAutomation",null);
			commonDao.saveAPILog(methodName, step,"Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(),null);
			
		}

	}

	private void generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList,
			Integer bankAccountId, String email, String ccEmail) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String step="PositivePayFile";
		SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
		PositivePayAutomationFileDto positivePayAutomationFileDto = positivePayAutomationService.generatePositivePayFile(positivePayAutomationFileDtoList);
		if (positivePayAutomationFileDto != null) {
			//update ps_payment
			int status = directDepositAutomationService.updateChecksAsSentToBank(positivePayAutomationFileDto.getCheckNumbers());
			commonDao.saveAPILog(methodName, step,"status :"+ status,null);
			if(positivePayAutomationFileDto.getGeneratedFileName() != null && status > 0) {
				String message = "File " + positivePayAutomationFileDto.getGeneratedFileName() + " is generated successfully with " + positivePayAutomationFileDto.getCheckCount() + " no. of Checks and total amount of $" + positivePayAutomationFileDto.getTotalChecksAmount();
				Date date  = new Date();
				String subject = "Positive Pay Files Generated  ON - " + format.format(date); 
				emailService.sendEmail(email, ccEmail, subject, message);
			}
		}
	}


}
