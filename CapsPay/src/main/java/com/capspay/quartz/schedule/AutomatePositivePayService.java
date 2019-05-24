package com.capspay.quartz.schedule;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.utils.ApplicationConstants;

@Component("automatePositivePayService")
public class AutomatePositivePayService {
     
	@Autowired
	PositivePayAutomationService positivePayAutomationService;
	
	@Autowired
	DirectDepositAutomationService directDepositAutomationService;
	
	@Autowired
	BankAccountDao bankAccountDao;
    public void processPositivePayDataAutomation() {
    	try {
    		List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(1, ApplicationConstants.EMPTY_STRING);
    		System.out.println("Bank account list size  : " + bankAccountList.size());
    		if(bankAccountList != null && !bankAccountList.isEmpty()) {
    			// call directDepositAutomationController/generateDDFile
    			for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
    				//getDirectDepositAutomationList?_dc=1558441890536&bankId=8&eorId=1&page=1&startIndex=0&pageSize=5000
    				List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList =  positivePayAutomationService.getPositivePayAutomationDataList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, 1);
    				//List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationDao.getDirectDepositAutomationList(bankAccountComboDto.getBankAccountId(), 1, null, null, 5000, "", 1);
    				if(positivePayAutomationFileDtoList != null && !positivePayAutomationFileDtoList.isEmpty()) {
    					System.out.println("Data dd generation  found " + positivePayAutomationFileDtoList.size());
    					this.generatePositivePayFile(positivePayAutomationFileDtoList ,  bankAccountComboDto.getBankAccountId());
    				} else {
    					System.out.println("Data dd generation not found " + positivePayAutomationFileDtoList.size());
    				}
    			}
    		} else {
    			System.out.println("No Checks found to generate to DD");
    		}
		} catch (Exception e) {
			// TODO: handle exception
		}
    
    }
    
	private void generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayAutomationFileDtoList,
			Integer bankAccountId) throws Exception {
		PositivePayAutomationFileDto positivePayAutomationFileDto = positivePayAutomationService.generatePositivePayFile(positivePayAutomationFileDtoList);
		if (positivePayAutomationFileDto != null) {
			//update ps_payment
			directDepositAutomationService.updateChecksAsSentToBank(positivePayAutomationFileDto.getCheckNumbers());
		}
	}
}
