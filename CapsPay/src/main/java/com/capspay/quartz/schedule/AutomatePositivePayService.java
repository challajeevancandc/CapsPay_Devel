package com.capspay.quartz.schedule;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;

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
	
    public void processPositivePayDataAutomation() {
    	try {
    		List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(1, ApplicationConstants.EMPTY_STRING);
    		logger.info("Bank account list size  : " + bankAccountList.size());
    		if(bankAccountList != null && !bankAccountList.isEmpty()) {
    			for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
    				List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList =  positivePayAutomationService.getPositivePayAutomationDataList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, 1);
    				if(positivePayAutomationFileDtoList != null && !positivePayAutomationFileDtoList.isEmpty()) {
    					logger.info("Data pay checks generation  found " + positivePayAutomationFileDtoList.size());
    					this.generatePositivePayFile(positivePayAutomationFileDtoList ,  bankAccountComboDto.getBankAccountId());
    				} else {
    					logger.info("Data paychecks generation not found " + positivePayAutomationFileDtoList.size());
    				}
    				
    			}
    		} else {
    			logger.info("No Checks found to generate to paychecks");
    		}
		} catch (Exception e) {
			e.printStackTrace();
		}
    
    }
    
	private void generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList,
			Integer bankAccountId) throws Exception {
		SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
		PositivePayAutomationFileDto positivePayAutomationFileDto = positivePayAutomationService.generatePositivePayFile(positivePayAutomationFileDtoList);
		if (positivePayAutomationFileDto != null) {
			//update ps_payment
			directDepositAutomationService.updateChecksAsSentToBank(positivePayAutomationFileDto.getCheckNumbers());
			if(positivePayAutomationFileDto.getGeneratedFileName() != null) {
				String message = "File " + positivePayAutomationFileDto.getGeneratedFileName() + " is generated successfully with " + positivePayAutomationFileDto.getCheckCount() + " no. of Checks and total amount of $" + positivePayAutomationFileDto.getTotalChecksAmount();
				Date date  = new Date();
				String subject = "Positive Pay Files Generated  ON - " + format.format(date); 
				emailService.sendEmail(ApplicationConstants.AUTOMATION_EMAIL, null, subject, message);
			}
			
		}
	}
	
	
}
