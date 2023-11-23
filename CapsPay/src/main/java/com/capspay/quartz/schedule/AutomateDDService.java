package com.capspay.quartz.schedule;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.Map.Entry;
import java.util.ResourceBundle;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.springframework.web.bind.annotation.RequestBody;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dao.eor.DirectDepositAutomationDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;

@Component("automateDDService")
public class AutomateDDService {
	private static final Logger logger = LoggerFactory.getLogger(AutomateDDService.class);

	@Autowired
	BankAccountDao bankAccountDao;

	@Autowired
	DirectDepositAutomationDao directDepositAutomationDao;

	@Autowired
	DirectDepositAutomationService directDepositAutomationService;

	@Autowired
	EorDao eorDao;

	@Autowired
	EmailService emailService;

	@Autowired
	Environment environment;
	
	@Autowired
	CommonDao commonDao;
	
	public void processDirectDepositGeneration() {
		String param = "";
		String jobType = "Direct Deposit";
		try {
			
			String scheduleStatus = environment.getProperty("DD_POS_SCHEDULE_JOB");
			String email = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_EMAIL");
			String ccEmail = environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_CC_EMAIL");
			commonDao.saveScheduleJobLog(param, jobType, "Entry into process DirectDepositGeneration scheduleStatus " + scheduleStatus + new Date().toString());
			if(scheduleStatus != null && scheduleStatus.equals("true")) {
				commonDao.saveScheduleJobLog(param, jobType, "Started process for automate DD " + new Date().toString());
				List<EorDto> eorList = eorDao.getEorList();
				for (EorDto eorDto : eorList) {
					//Reading Bank Account List For Combo
					param = eorDto.getEorId()+"";
					List<BankAccountComboDto> bankAccountList = bankAccountDao.getBankAccountComboList(eorDto.getEorId(), ApplicationConstants.EMPTY_STRING);
					commonDao.saveScheduleJobLog(param, jobType, "Bank account list size  : " + bankAccountList.size());
					if(bankAccountList != null && !bankAccountList.isEmpty()) {
						for (BankAccountComboDto bankAccountComboDto : bankAccountList) {
							List<DirectDepositAutomationDto> updatedDirectDepositAutomationList = new ArrayList<DirectDepositAutomationDto>();
							List<DirectDepositAutomationDto> directDepositAutomationList =  directDepositAutomationService.getDirectDepositAutomationList(bankAccountComboDto.getBankAccountId(), 0, null, null, 5000, null, eorDto.getEorId());
							
							for (DirectDepositAutomationDto DirectDepositAutomationDto : directDepositAutomationList) {
								if(DirectDepositAutomationDto.getDdEffectiveDate() != null) {
									DirectDepositAutomationDto.setEmployerBankRouteNumber(bankAccountComboDto.getBankRouteNumber());
									updatedDirectDepositAutomationList.add(DirectDepositAutomationDto);
								}
							}
							if(updatedDirectDepositAutomationList != null && !updatedDirectDepositAutomationList.isEmpty()) {
								commonDao.saveScheduleJobLog(param, jobType, "Data dd generation  found " + directDepositAutomationList.size());
								this.generateDDFile(updatedDirectDepositAutomationList ,  bankAccountComboDto.getBankAccountId(), email, ccEmail, bankAccountComboDto.getBankNumber());
							} else {
								commonDao.saveScheduleJobLog(param, jobType,"Data dd generation not found " + directDepositAutomationList.size());

							}
						}
					} else {
						commonDao.saveScheduleJobLog(param, jobType,"No Checks found to generate to DD");

					}
				}
				
			} else {
				commonDao.saveScheduleJobLog(param, jobType,"No schedule");
			}
			
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(param, jobType,"Error occurred processDirectDepositGeneration "+ "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());

			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}

	}

	public DirectDepositAutomationDto generateDDFile(List<DirectDepositAutomationDto> directDepositData, Integer bankId, String email, String ccEmail, String bankName) throws Exception {
		directDepositData =  this.prepareDirectDepositData(directDepositData, bankId, bankName);
		DirectDepositAutomationDto directDepositAutomationDto = new DirectDepositAutomationDto();
		Map<String, List<DirectDepositAutomationDto>> splitMapByEffectiveDate = new HashMap<>();
		int batchNumber = 0;
		batchNumber = directDepositAutomationService.getLatestBatchNumber();
		commonDao.saveScheduleJobLog(batchNumber+"", "Direct Deposit", "entry into generateDDFile");
		bankId = directDepositData.get(0).getBankId();
		directDepositData.get(0).setBatchNumber(batchNumber);
		List<DirectDepositAutomationDto> updatedSplitList = null;

		for (DirectDepositAutomationDto ddDto : directDepositData) {
			if (splitMapByEffectiveDate.containsKey(ddDto.getDdEffectiveDate())) {
				updatedSplitList = splitMapByEffectiveDate.get(ddDto.getDdEffectiveDate());
			} else {
				updatedSplitList = new ArrayList<>();
			}
			updatedSplitList.add(ddDto);
			splitMapByEffectiveDate.put(ddDto.getDdEffectiveDate(), updatedSplitList);

		}
		commonDao.saveScheduleJobLog(batchNumber+"", "Direct Deposit",("".equals(updatedSplitList.size()+"") ? "null" : updatedSplitList.size()+"" ));
		SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
		int status = 0;

		for (Entry<String, List<DirectDepositAutomationDto>> entry : splitMapByEffectiveDate.entrySet()) {
			directDepositAutomationDto = directDepositAutomationService.generateDDFile(entry.getValue());
			try {
				if(directDepositAutomationDto.getSize() != 0 && directDepositAutomationDto.getSize() != null ) {
				Thread.sleep(2000);
				if (directDepositAutomationDto != null) {
					// update aa_bank
					directDepositAutomationService.updateBatchNumberForBank(batchNumber, bankId);
					// update ps_payment
					 status = directDepositAutomationService.updateChecksAsSentToBank(directDepositAutomationDto.getCheckNumbers());
				}
				}else {
					throw new Exception("File has no data");
				}
				}
			catch(Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				if(e.equals("File has no data")) {              
					String tempEmail = environment.getProperty("CAPSPAY_DEV_EMAIL");
	                String tempCcEmail = "";
	                Date date = new Date();
	                ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
	                String serverEnvironment = resource.getString("serverEnvironment");
	                String enivironment = "";
	                if(!"PROD".equals(serverEnvironment)) {
	                	enivironment = serverEnvironment;
	                }
	                String subject = "Errored : Direct Deposit files generated with no data "+ enivironment +" "+format.format(date) ;
	                String message = "File "+ directDepositAutomationDto.getGeneratedFileName()+" has no data in it " ;
	                emailService.sendEmail(tempEmail, tempCcEmail,subject, message);
	                }
				else {
					String tempEmail = environment.getProperty("CAPSPAY_DEV_EMAIL");
	                String tempCcEmail = "";
	                Date date = new Date();
	                ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
	                String serverEnvironment = resource.getString("serverEnvironment");
	                String enivironment = "";
	                if(!"PROD".equals(serverEnvironment)) {
	                	enivironment = serverEnvironment;
	                }
	                String subject = "Errored : Direct Deposit file got errored "+ enivironment +" "+format.format(date) ;
	                String message = "File "+( "".equals(CommonUtil.nullCheck(directDepositAutomationDto.getGeneratedFileName())) ?  "not generated. " : directDepositAutomationDto.getGeneratedFileName() ) +" Generation failed due to  "+e.getMessage() ;
	                emailService.sendEmail(tempEmail, tempCcEmail,subject, message);
				}	
			} 
			logger.debug("status :" + status);
			if(directDepositAutomationDto.getGeneratedFileName() != null && status > 0) {
				 ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
	                String serverEnvironment = resource.getString("serverEnvironment");
	                String enivironment = "";
	                if(!"PROD".equals(serverEnvironment)) {
	                	enivironment = serverEnvironment;
	                }
				String message = "File " + directDepositAutomationDto.getGeneratedFileName() + " is generated successfully with " + directDepositAutomationDto.getCheckCount() + " no. of Checks and total amount of $" + directDepositAutomationDto.getTotalChecksAmount();
				Date date  = new Date();

				String subject = "Direct Deposit Files Generated ON - " + enivironment +" "+ format.format(date); 
				emailService.sendEmail(email, ccEmail, subject, message);
			}
		}
		return directDepositAutomationDto;
	}
	private List<DirectDepositAutomationDto> prepareDirectDepositData(
			List<DirectDepositAutomationDto> directDepositData , int bankId, String bankName) throws Exception {
		List<DirectDepositAutomationDto> directDepositDataList = new ArrayList<DirectDepositAutomationDto>();
		Eor eor = eorDao.getEorById(directDepositData.get(0).getEorId());
		for (DirectDepositAutomationDto directDepositAutomationDto : directDepositData) {
			directDepositAutomationDto.setBankId(bankId);
			directDepositAutomationDto.setCorpName(eor.getCorpName());
			directDepositAutomationDto.setBankName(bankName);
			directDepositDataList.add(directDepositAutomationDto);
		}
		return directDepositDataList;
	}
}
