package com.capspay.controller.fms;

import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.eor.EorEmployeeDao;

import com.capspay.dto.batch.UpdateBatchDto;
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeCorporationStateDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.EorEmployeeDirectDepositDto;
import com.capspay.dto.eor.EorEmployeeMappingDataDto;
import com.capspay.dto.eor.EorEmployeeMinorTrustFundDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;
import com.capspay.dto.eor.FMSDirectDepositDto;
import com.capspay.dto.eor.FMSW4StateParamDto;
import com.capspay.dto.eor.PaperlessW2Dto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.PayrollInputDto;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.UploadFileDetailsDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;


@RestController
public class FmsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FmsController.class);

	@Autowired
    private EorEmployeeService eorEmployeeService;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	UploadAPIService uploadAPIService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	EorEmployeeDao eorEmployeeDao;
		
	@RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("FmsController -> saveEorEmployeeDraftData");
		try {
			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeDraftData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fmsController/updatePaperlessW2OptIn" ,method=RequestMethod.POST,headers="Accept=appliction/json")
	public @ResponseBody
	String updatePaperlessW2OptIn(@RequestBody  PaperlessW2Dto paperlessW2) throws Exception{
		logger.info("FmsController -> updatePaperlessW2OptIn");
		String status="";
		paperlessW2 = encodeClass(PaperlessW2Dto.class,paperlessW2);
		Integer ssnCount=0;
		if(!"".equals(CommonUtil.nullCheck(paperlessW2.getPID()))) {
		 ssnCount=this.eorEmployeeDao.isSSNValid(paperlessW2.getPID());
		}
		if("".equals(CommonUtil.nullCheck(paperlessW2.getPID())) ) {
			return ApplicationConstants.Empty_SSN;
		}
		
		if(ssnCount<1) 
		{
			return ApplicationConstants.Invalid_SSN;
		}
		if(paperlessW2.getW2PaperlessOptIn()>1 || paperlessW2.getW2PaperlessOptIn()<0)
		{
			return ApplicationConstants.Invalid_Input_For_W2Paperless;
		}
		if(paperlessW2.getUserId() == null ) {
			return ApplicationConstants.Empty_UserId;
		}
		try {
				if(status.isEmpty()) {
					this.eorEmployeeDao.updatePaperlessW2OptIn(paperlessW2);
					status=ApplicationConstants.UPDATE_MSG;
					}
				
				}catch(Exception e) {
					
					throw e;
				}

		return status;
	}
	
	
	
	
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDirectDeposit", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	String saveOrUpdateEorEmployeeDirectDeposit(@RequestBody FMSDirectDepositDto fmsDirectDepositDto) throws Exception {
		logger.info("FmsController -> saveOrUpdateEorEmployeeDirectDeposit");
		try {
			List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto=fmsDirectDepositDto.getDirectDeposits();
			for(EorEmployeeDirectDepositDto eorEmpdd:eorEmployeeDirectDepositDto) {
				if(!eorEmpdd.getBankAccount().matches("[0-9]+")) {
					throw new Exception(ApplicationConstants.Invalid_Bank_Account_Number);
				}
			}
			String errorMessage = "";
			String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
			if(CommonUtil.nullCheck(fmsDirectDepositDto.getIsDirectDepositActive()) == 0) {
				logger.info("Entering updateIsDirectDepositFlag");
				eorEmployeeDirectDepositDto.get(0).setIsDirectDeposit(0);				
				eorEmployeeDao.updateIsDirectDepositFlag(eorEmployeeDirectDepositDto.get(0));
				return errorMessage = ApplicationConstants.Inactivating_DD;
			}
			//errorMessage = this.eorEmployeeService.validateEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto);
				
			if(StringUtils.isEmpty(errorMessage)) {
				
				List<EorEmployeeDirectDepositDto> sortEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
				for (EorEmployeeDirectDepositDto ddSortDto : eorEmployeeDirectDepositDto) {
					if (ddSortDto.getDeleted() == 0) {
						sortEorEmployeeDirectDepositList.add(ddSortDto);
					}
					if(ddSortDto.getBankName() != null && ddSortDto.getBankName().length() > 50){
						throw new Exception(ApplicationConstants.DD_BANK_NAME_RANGE);
					}
				}
				
				//deleting all the DD records
				eorEmployeeService.deleteEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto.get(0));
				
				if (!sortEorEmployeeDirectDepositList.isEmpty()) {
					if (sortEorEmployeeDirectDepositList.size() > 3) {
						throw new Exception(ApplicationConstants.DD_ORDER_OF_PAYMENTS);
					}
					
					List<EorEmployeeDirectDepositDto> eorEmployeeDDDetails = eorEmployeeService.getEorEmployeeDDDetailsBySSN(eorEmployeeDirectDepositDto.get(0));
					
					if (!eorEmployeeDDDetails.isEmpty()) {
						Map<Integer, List<Integer>> eorEmployeePaymentMap = new HashMap<Integer, List<Integer>>();
						List<Integer> payId = null;
						for (EorEmployeeDirectDepositDto directDepositDto : eorEmployeeDDDetails) {
							if (eorEmployeePaymentMap.containsKey(directDepositDto.getEorEmployeeId())) {
								payId = eorEmployeePaymentMap.get(directDepositDto.getEorEmployeeId());
							} else {
								payId = new ArrayList<Integer>();
							}
							payId.add(directDepositDto.getEorEmployeePaymentId());
							eorEmployeePaymentMap.put(directDepositDto.getEorEmployeeId(), payId);
						}
						
						List<EorEmployeeDirectDepositDto> fmsEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
						
				        Iterator<Map.Entry<Integer, List<Integer>>> itr = eorEmployeePaymentMap.entrySet().iterator();
						while (itr.hasNext()) {
				            Map.Entry<Integer, List<Integer>> entry = itr.next();
							List<Integer> eorEmployeePaymentIds = entry.getValue();
							Integer totalPercent = 0;
							String splitBy = null;
							for (int i = 0; i < sortEorEmployeeDirectDepositList.size(); i++) {
								EorEmployeeDirectDepositDto eorEmployeeDirectDeposit = new EorEmployeeDirectDepositDto();
								BeanUtils.copyProperties(sortEorEmployeeDirectDepositList.get(i), eorEmployeeDirectDeposit);
								if (sortEorEmployeeDirectDepositList.size() == 1 && eorEmployeeDirectDeposit.getSplitBy().equals("P") && eorEmployeeDirectDeposit.getPercentAmount() == 0) {
									eorEmployeeDirectDeposit.setPercentAmount(100);
								}
								eorEmployeeDirectDeposit.setEorEmployeeId(entry.getKey());
								if (eorEmployeePaymentIds.size() == 3) {
									eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
								} else if (eorEmployeePaymentIds.size() == 2) {
									if (i >= 2) {
										eorEmployeeDirectDeposit.setEorEmployeePaymentId(null);
									} else {
										eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
									}
								} else if (eorEmployeePaymentIds.size() == 1) {
									if (i >= 1) {
										eorEmployeeDirectDeposit.setEorEmployeePaymentId(null);
									} else {
										eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
									}
								}
								if (eorEmployeeDirectDeposit.getSplitBy().equals("P")) {
									splitBy = eorEmployeeDirectDeposit.getSplitBy();
									totalPercent = totalPercent + eorEmployeeDirectDeposit.getPercentAmount();
								}
								eorEmployeeDirectDeposit.setIsFMSRequest(1);
								fmsEorEmployeeDirectDepositList.add(eorEmployeeDirectDeposit);
							}
							if (splitBy != null && splitBy.equals("P") && totalPercent != 100) {
								throw new Exception("Fail, Check your percentages. Please make sure the percentage amounts add up to 100%");
							}
						}
						eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(fmsEorEmployeeDirectDepositList);
						for(EorEmployeeDirectDepositDto fmsEorDirectDepositList:fmsEorEmployeeDirectDepositList)
						{
									if(fmsEorDirectDepositList.getIsDirectDeposit() == 1 
									&& CommonUtil.nullCheck(fmsDirectDepositDto.getIsDirectDepositActive()) !=0
									&& CommonUtil.nullCheck(fmsEorDirectDepositList.getDeleted())==0)
							{
								eorEmployeeDao.updateIsDirectDepositFlag(fmsEorDirectDepositList);
								
								break;
							}
						}
						
						errorMessage = "Direct Deposit information updated successfully";
					} else {
						throw new Exception("Fail, Employee with SSN "+ssn.replace(ssn.substring(0, 5), "XXX-XX-")+" not found");
					}
				} else {
					errorMessage = "Direct Deposit information updated successfully";
				}
			}
			return errorMessage;
		} catch (Exception e) {
			throw e;
		}
	}
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeDataDto saveOrUpdateEorEmployeeData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("FMSController -> saveOrUpdateEorEmployeeData");
		try {
			if(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSource()))){
				throw new Exception(ApplicationConstants.EmptySource);				
			}
			if( "CORP".equalsIgnoreCase(eorEmployeeDataDto.getEmployeeType())) {
				if(eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
					EorEmployeeCorporationDto eorEmployeeCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();
					eorEmployeeCorporationDto.setFedId(eorEmployeeCorporationDto.getFedId().trim());
					eorEmployeeService.validateEorEmployeeCorpData(eorEmployeeCorporationDto);
				}else{
						throw new Exception(ApplicationConstants.EmptyCorpDetails);    
				}
			}
				
			/*
			 * logger.info("Printing eorEmployeeDataDto obeject values"); ObjectMapper
			 * objectMapper = new ObjectMapper();
			 * objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			 * logger.info(objectMapper.writeValueAsString(eorEmployeeDataDto));
			 */
			
			if(StringUtils.isBlank(eorEmployeeDataDto.getSource())) {
				throw new Exception("Source can not be null");
			}
			if(eorEmployeeDataDto.getSource().equals("MYCNC")){
				eorEmployeeDataDto.setPermanentAddressIsLatest(1);
				eorEmployeeDataDto.setMailingAddressIsLatest(0);
				eorEmployeeDataDto.setW4FederalIsLatest(0);
				eorEmployeeDataDto.setCurrentW4FederalIsLatest(0);
				eorEmployeeDataDto.setIsCompletedI9Received(0);
				eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(0);
				eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
				eorEmployeeDataDto.setDeleted(0);
				eorEmployeeDataDto.setPayFrequency("W");
				eorEmployeeDataDto.setCitizenStatus("C");
				
				if(eorEmployeeDataDto.getIsLOIReceivedDate() != null) {
					Calendar cal = Calendar.getInstance();
					cal.setTime(DateUtil.parseDate(eorEmployeeDataDto.getIsLOIReceivedDate()));
					cal.add(Calendar.YEAR, 1);
					eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
				}
				LocalDateTime ldt = LocalDateTime.now();
				if(StringUtils.isBlank(eorEmployeeDataDto.getEorHireDate())) {
					eorEmployeeDataDto.setEorHireDate(DateTimeFormatter.ofPattern("yyyy-MM-dd", Locale.ENGLISH).format(ldt));
				}
				if(eorEmployeeDataDto.getIsEmployeeNewRegistration() == null || eorEmployeeDataDto.getIsW9VerificationSuccess() == null || eorEmployeeDataDto.getIsEmployeeExistInETC() == null ) {
					throw new Exception("isEmployeeNewRegistration, isW9VerificationSuccess and isEmployeeExistInETC flags can not be null");
				}
				if(StringUtils.isBlank(eorEmployeeDataDto.getSsn())) {
					throw new Exception("SSN can not be null");
				}
				List<Integer> eorIdList = new ArrayList<Integer>();
				if(eorEmployeeDataDto.getEorId() == null && eorEmployeeDataDto.getProjectId() != null && eorEmployeeDataDto.getProjectId() > 0) {
					Integer eorId = eorEmployeeService.getEorId(eorEmployeeDataDto.getProjectId());
					if(eorId != null) {
						eorEmployeeDataDto.setEorId(eorId);
						eorIdList.add(eorId);
					}else {
						throw new Exception("Project Id " +  eorEmployeeDataDto.getProjectId() + " does not exist in capspay, with out that eor id can not be retrieved ");
					}
				}

				if(eorEmployeeDataDto.getEorId() == null && !(StringUtils.isBlank(eorEmployeeDataDto.getSsn()))) {
					eorIdList = eorEmployeeService.getEorIdBySsn(eorEmployeeDataDto.getSsn());
				}
				List<EorEmployeeSearchDto> eorEmployeeSsnDetails = null;
				List<EorEmployeeSearchDto> eorEmployeeDataDetails = new ArrayList<EorEmployeeSearchDto>();
				Integer isW2RecordExist = 0;
				Integer createW2Draft = 0;
				Integer inactivateExistCorp = 0;
				if(eorIdList.isEmpty()) {
					eorEmployeeDataDto.setEorId(1);
					eorIdList.add(eorEmployeeDataDto.getEorId());
				}
				Integer prevEorId = null;
				EorEmployeeDataDto prevEorEmployeeData = eorEmployeeDataDto;
				for(Integer list: eorIdList) {
					if(prevEorId != null && eorEmployeeDataDto.getEorId() != list.intValue()) {
						eorEmployeeDataDto.setEorEmployeeId(null);
						BeanUtils.copyProperties(prevEorEmployeeData, eorEmployeeDataDto);
					}
					eorEmployeeDataDto.setEorId(list.intValue());
					eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorId(eorEmployeeDataDto.getEorId());
					if(eorEmployeeDataDto.getEorId() != null && eorEmployeeDataDto.getEorId() != 0) {
						eorEmployeeSsnDetails = eorEmployeeService.getEorEmployeeSearchByParams(eorEmployeeDataDto.getEorId(), "SSN", eorEmployeeDataDto.getSsn(), 1, 0, 100, "lastName", null, null);
					}
					Integer existingInactiveeorEmployeeId = null;
					for(EorEmployeeSearchDto eorEmployeeDto : eorEmployeeSsnDetails) {
						if(eorEmployeeDto != null && eorEmployeeDto.getSsn().equalsIgnoreCase(eorEmployeeDataDto.getSsn())) {
							eorEmployeeDataDetails.add(eorEmployeeDto);
							if(eorEmployeeDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("W2(D)")) {
								isW2RecordExist = 1;
								createW2Draft = 0;
								eorEmployeeDataDto.setW2EmployeeId(eorEmployeeDto.getEorEmployeeId());
								List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDto.getEorEmployeeId());
								EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
								eorEmployeeDataDto.setEorEmployeeMasterId(eorEmployeeData.getEorEmployeeMasterId());
								eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(0);
								eorEmployeeDataDto.setDeleted(0);
								eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
							} else if(eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(I)") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) {
								//grab state corp id for existing employee
								EorEmployeeCorporationDto eorCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();
								List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeService.getEorEmployeeCorporationById(eorEmployeeDto.getEorLoanOutCorpId());
								EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
								if(eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(I)")&& (corporationDtoList.get(0).getFedId().equalsIgnoreCase(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId()) && eorEmployeeDataDto.getIsW9VerificationSuccess() == 1)) {
									 existingInactiveeorEmployeeId = eorEmployeeDto.getEorEmployeeId();
								}								
								if ((eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) && ((!(corporationDtoList.get(0).getFedId().equalsIgnoreCase(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId())) && eorEmployeeDataDto.getIsW9VerificationSuccess() == 1) || eorEmployeeDataDto.getIsW9VerificationSuccess() == 0)) {
									inactivateExistCorp = 1;
								}								
 								if (eorEmployeeDataDto.getIsW9VerificationSuccess() == 0 && isW2RecordExist == 0 && (eorEmployeeDataDto.getIsEmployeeNewRegistration() == 1 || eorEmployeeDataDto.getIsEmployeeExistInETC() == 1 )) {
									createW2Draft = 1;
								}
								if(inactivateExistCorp == 1 && eorEmployeeDto.getEorLoanOutCorpId() != null) {
									// if existing corp has to be inactivated, call save or update here
									List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDto.getEorEmployeeId());
									EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
									eorEmployeeData.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
									eorEmployeeData.setLoiUserId(eorEmployeeDataDto.getUpdateUser().toString());						
									EorEmployeeDataDto inActiveEorEmployeeDataDto = new EorEmployeeDataDto();
//									eorEmployeeDataDto.setIsDirectDeposit(eorEmployeeData.getIsDirectDeposit());					
									BeanUtils.copyProperties(eorEmployeeData, inActiveEorEmployeeDataDto);
									inActiveEorEmployeeDataDto.setDeleted(0);
									inActiveEorEmployeeDataDto.setEmployeeStatus("I");
									inActiveEorEmployeeDataDto.setIsW9Received(eorEmployeeDataDto.getIsW9Received());
									this.eorEmployeeService.saveOrUpdateEorEmployeeData(inActiveEorEmployeeDataDto);
									if(corporationDto == null) {
										eorEmployeeDataDto.setEorEmployeeCorporationDto(eorCorporationDto);
										eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
										eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
										eorEmployeeDataDto.setEorEmployeeId(null);
									}else {
										eorEmployeeDataDto.setEorEmployeeCorporationDto(eorCorporationDto);
										verifyCorpStateDetails(eorEmployeeDataDto);
										eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
										eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
										eorEmployeeDataDto.setEorEmployeeId(null);
									}
									 
								}else if (inactivateExistCorp == 0 && (eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) && eorEmployeeDto.getEorLoanOutCorpId() != null){
									List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDto.getEorEmployeeId());
									EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
									eorEmployeeDataDto.setEorEmployeeId(eorEmployeeData.getEorEmployeeId());
									eorEmployeeDataDto.setEorEmployeeMasterId(eorEmployeeData.getEorEmployeeMasterId());
									eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmployeeData.getpEorEmployeeAddressId());
									eorEmployeeDataDto.setEorEmployeeCorporationDto(eorCorporationDto);
									eorEmployeeDataDto.setIsDirectDeposit(eorEmployeeData.getIsDirectDeposit());
									verifyCorpStateDetails(eorEmployeeDataDto);	
									eorEmployeeDataDto.setEorEmployeeCorporationId(corporationDtoList.get(0).getEorEmployeeCorporationId());
									eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationId(corporationDtoList.get(0).getEorEmployeeCorporationId());
									eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
									eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
									eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
									eorEmployeeDataDto.setLoiUserId(eorEmployeeDataDto.getUpdateUser().toString());
									eorEmployeeDataDto.setDeleted(0);
								}

							}
						}
						inactivateExistCorp = 0;
					}

					//save corp employee
					if(eorEmployeeDataDto.getIsW9VerificationSuccess() == 1) {
						SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd");
						eorEmployeeDataDto.setLastW9VerifiedDate(format.format(new Date()));
						//eorEmployeeDataDto.setIsW9Received(1);
						if(eorEmployeeDataDto.getIsLOIReceived() == null) {
							eorEmployeeDataDto.setIsLOIReceived(1);
							eorEmployeeDataDto.setIsLOIReceivedDate(format.format(new Date()));
							Calendar cal = Calendar.getInstance();
							cal.setTime(DateUtil.parseDate(eorEmployeeDataDto.getIsLOIReceivedDate()));
							cal.add(Calendar.YEAR, 1);
							eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
							if (eorEmployeeDataDto.getLoiUserId()==null) {
							eorEmployeeDataDto.setLoiUserId(eorEmployeeDataDto.getUpdateUser().toString());
							}							
							eorEmployeeDataDto.setLoiUpdateDatetime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()).toString());
						}
						verifyCorpStateDetails(eorEmployeeDataDto);	
						if(existingInactiveeorEmployeeId != null) {
							eorEmployeeDataDto.setEorEmployeeId(existingInactiveeorEmployeeId);
							List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId());
							EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
							eorEmployeeDataDto.setIsDirectDeposit(eorEmployeeData.getIsDirectDeposit());
							eorEmployeeDataDto.setEorEmployeeMasterId(eorEmployeeData.getEorEmployeeMasterId());
							eorEmployeeDataDto.setEorEmployeeCorporationId(eorEmployeeData.getEorEmployeeCorporationId());
							eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmployeeData.getpEorEmployeeAddressId());
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationId(eorEmployeeData.getEorEmployeeCorporationId());
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
							eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
						}
						eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);
						eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
					}
					if(createW2Draft == 1 ||((eorEmployeeDataDetails== null || eorEmployeeDataDetails.isEmpty()) && (eorEmployeeDataDto.getIsEmployeeNewRegistration() == 1 || eorEmployeeDataDto.getIsEmployeeExistInETC() == 1)
							&& eorEmployeeDataDto.getIsW9VerificationSuccess() == 0)) {
						//save draft employee
						eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
						eorEmployeeDataDto.setEmployeeType("W2");
						eorEmployeeDataDto.setEmployeeTypeId(1);
						eorEmployeeDataDto.setEmployeeStatus("D");
						eorEmployeeDataDto.setCitizenStatus("");
						if (StringUtils.isBlank(eorEmployeeDataDto.getSsn())) {
							throw new Exception("SSN cannot be empty");
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getFirstName()) || StringUtils.isBlank(eorEmployeeDataDto.getLastName())) {
							throw new Exception("Last Name and First name cannot be empty");
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
							throw new Exception("DOB cannot be empty");
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getGender())) {
							throw new Exception("Gender cannot be empty");
						}
						if (eorEmployeeDataDto.getAlternateEmployeeID() == null) {
							eorEmployeeDataDto.setAlternateEmployeeID("");
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
							eorEmployeeDataDto.setNraExpiryDate(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getTermDate())) {
							eorEmployeeDataDto.setTermDate(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getEthnicity())) {
							eorEmployeeDataDto.setEthnicity(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getEmployeeStatus())) {
							eorEmployeeDataDto.setEmployeeStatus(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getCheckMemo())) {
							eorEmployeeDataDto.setCheckMemo(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getWarningMessage())) {
							eorEmployeeDataDto.setWarningMessage(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getMiddleInitial())) {
							eorEmployeeDataDto.setMiddleInitial(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getHomeDepartment())) {
							eorEmployeeDataDto.setHomeDepartment(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getHomeDivision())) {
							eorEmployeeDataDto.setHomeDivision(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getHomeVenue())) {
							eorEmployeeDataDto.setHomeVenue(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getEmail())) {
							eorEmployeeDataDto.setEmail(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getPhone1())) {
							eorEmployeeDataDto.setPhone1(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getPhone2())) {
							eorEmployeeDataDto.setPhone2(null);
						}
						if (StringUtils.isBlank(eorEmployeeDataDto.getAlternateEmployeeID())) {
							eorEmployeeDataDto.setAlternateEmployeeID(null);
						}
						if (eorEmployeeDataDto.getEorHireDate() == null || StringUtils.isBlank(eorEmployeeDataDto.getEorHireDate())) {
							eorEmployeeDataDto.setEorHireDate("1900-01-01");
						}
						eorEmployeeDataDto.setIsCompletedI9Received(0);
						eorEmployeeDataDto.setDeleted(0);
						eorEmployeeDataDto.setEmployeeDeleted(0);
						eorEmployeeDataDto.setIsSsnVerified(0);
						eorEmployeeDataDto.setEorEmployeeId(null);
						eorEmployeeDataDto.setEorEmployeeCorporationDto(null);
						eorEmployeeDataDto.setEorEmployeeCorporationId(null);
						eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
						eorEmployeeDataDto.setW2EmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					}
					prevEorId = eorEmployeeDataDto.getEorId();
				}
				if(StringUtils.isBlank(eorEmployeeDataDto.getMessage())) {
					eorEmployeeDataDto.setMessage("Success");
				}
				return eorEmployeeDataDto;
			} else {
				if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorId())==0){
					throw new Exception(ApplicationConstants.Empty_EorId);
				}else if(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())==0)
				{
					throw new Exception(ApplicationConstants.Empty_EmployeeTypeID);
				}
				List<EorEmployeeMappingDataDto> eorEmpMappingDto = new ArrayList<EorEmployeeMappingDataDto>();
				eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn() ,eorEmployeeDataDto.getEorId(),eorEmployeeDataDto.getEmployeeTypeId());
				if(eorEmpMappingDto !=null && eorEmpMappingDto.size()!=0) {
				for(EorEmployeeMappingDataDto eorEmpMappingDto1 : eorEmpMappingDto) {
					if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId())==0 
						&&(CommonUtil.nullCheck(eorEmpMappingDto1.getEorId()).equals( CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()))) 
						&& (CommonUtil.nullCheck(eorEmpMappingDto1.getSsn()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSsn())))){
						eorEmployeeDataDto.setEorEmployeeMasterId(eorEmpMappingDto1.getEorEmployeeMasterId());
					}

					/*eor employe id mapping*/
					if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId())==0
							&&(CommonUtil.nullCheck(eorEmpMappingDto1.getEorEmployeeMasterId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId())))
							&&(CommonUtil.nullCheck(eorEmpMappingDto1.getEmployeeTypeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId()))))
					{		
						eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto1.getEorEmployeeId());
					}

					if(CommonUtil.nullCheck(eorEmpMappingDto1.getEorEmployeeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()))) {
						if(CommonUtil.nullCheck(eorEmployeeDataDto.getpEorEmployeeAddressId())==0) {
							eorEmployeeDataDto.setpEorEmployeeAddressId(CommonUtil.nullCheck(eorEmpMappingDto1.getpEorEmployeeAddressId()));
						}
						if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingEorEmployeeAddressId())==0) {
							eorEmployeeDataDto.setMailingEorEmployeeAddressId(CommonUtil.nullCheck(eorEmpMappingDto1.getMailingEorEmployeeAddressId()));
						}

						//for fedid
						if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId())==0) {
							eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((CommonUtil.nullCheck(eorEmpMappingDto1.getEorEmployeeW4FederalId())));
						}
						//for emegency contact
						if(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto()!=null) {
							if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getEorEmployeeEmergencyContactId())==0) {
								eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().setEorEmployeeEmergencyContactId(eorEmpMappingDto1.getEorEmployeeEmergencyContactId());
							}
						}
					}
				}
			}else
			{
			throw new Exception(ApplicationConstants.EOR_EMPLOYEE_NOTFOUND);	
			}
			}
			
			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);

			if(eorEmployeeDataDto.getEorEmployeeCorporationDto()!= null && eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId() != null && (eorEmployeeDataDto.getEorEmployeeCorporationId() == null || eorEmployeeDataDto.getEorEmployeeCorporationId() == 0 )) {
				EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
				if(corporationDto != null && corporationDto.getMessage() != null) {
					throw new Exception(corporationDto.getMessage());
				}
				else if(corporationDto != null){
					eorEmployeeDataDto.setEorEmployeeCorporationDto(corporationDto);
				}
			}
			if(eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
				eorEmployeeService.deleteEorEmployeeData(eorEmployeeDataDto.getEorEmployeeId(),eorEmployeeDataDto.getUpdateCount(),eorEmployeeDataDto.getUpdateUser());
			}
			if(eorEmployeeDataDto.getUpdateCount() == null) {
				eorEmployeeDataDto.setUpdateCount(0);
			}
			eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	private EorEmployeeCorporationDto verifyCorpStateDetails(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
		if(corporationDto != null && corporationDto.getMessage()!= null) {
			throw new Exception(corporationDto.getMessage());
		}else if(corporationDto != null && StringUtils.isBlank(corporationDto.getMessage())) {
			List<EorEmployeeCorporationStateDto> corporationStateDetails = new ArrayList<EorEmployeeCorporationStateDto>();
			List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateDtoList = corporationDto.getEorEmployeeCorporationStateDtoList();
			for (EorEmployeeCorporationStateDto corporationStateDto : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
				for (EorEmployeeCorporationStateDto existCorpStateDto : eorEmployeeCorporationStateDtoList) {
					if(corporationStateDto.getState().equalsIgnoreCase(existCorpStateDto.getState())) {
						corporationStateDto.setEorEmployeeCorporationStateId(existCorpStateDto.getEorEmployeeCorporationStateId());
						corporationStateDto.setStateRegistrationId(existCorpStateDto.getStateRegistrationId());
						corporationStateDto.setUpdateCount(existCorpStateDto.getUpdateCount());
					}
				}
				corporationStateDetails.add(corporationStateDto);
			}
			eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationStateDtoList(corporationStateDetails);
		}
		return eorEmployeeDataDto.getEorEmployeeCorporationDto();
	}

	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeW4State", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<EorEmployeeW4StateParamDto> saveOrUpdateEorEmployeeW4State(@RequestBody List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception {
		logger.info("FMSController -> saveOrUpdateEorEmployeeW4State");
		try {
			eorEmployeeW4StateList = encodeClassList(new TypeReference<List<EorEmployeeW4StateParamDto>>() {}, eorEmployeeW4StateList);
			eorEmployeeW4StateList = this.eorEmployeeService.saveOrUpdateEorEmployeeW4State(eorEmployeeW4StateList);
	        if (eorEmployeeW4StateList != null && !eorEmployeeW4StateList.isEmpty()) {
				boolean currentW4 = false;
				int eorEmployeeId = 0;
				String state = ApplicationConstants.EMPTY_STRING;
				for (EorEmployeeW4StateParamDto stateW4Dto : eorEmployeeW4StateList) {
					if ((stateW4Dto.getInternalParamName() != null && stateW4Dto.getInternalParamName().equals("2020_W4"))) {
						if ((stateW4Dto.getParamValue() != null && stateW4Dto.getParamValue().equals("true"))) {
							currentW4 = true;
						}
						state = stateW4Dto.getState();
						eorEmployeeId = stateW4Dto.getEorEmployeeId();
						break;
					}
				}
				if (eorEmployeeId > 0 && !state.isEmpty()) {
					this.eorEmployeeService.deleteEorEmployeeCurrentStateW4InternalParams(eorEmployeeId, state, currentW4);
				}
			}
	       	return eorEmployeeW4StateList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	String saveOrUpdateEorEmployeeDeduction(@RequestBody EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception {
		logger.info("FMSController -> saveOrUpdateEorEmployeeDeduction");
		try {
			String errorMessage = null;
			this.eorEmployeeService.validateEorEmployeeDeductions(eorEmployeeDeductionDto); 
			eorEmployeeDeductionDto = encodeClass(EorEmployeeDeductionDto.class, eorEmployeeDeductionDto);
			if(eorEmployeeDeductionDto.getEorEmployeeDeductionId() == null || eorEmployeeDeductionDto.getEorEmployeeDeductionId() < 1) {
				eorEmployeeService.deleteEorEmployeeDeductionDataByEorEmployeeId(eorEmployeeDeductionDto.getEorEmployeeId(),eorEmployeeDeductionDto.getUpdateUser());
			}
			eorEmployeeDeductionDto = this.eorEmployeeService.saveOrUpdateEorEmployeeDeduction(eorEmployeeDeductionDto);
			errorMessage =  "Deduction Information Updated Successfully!";
			return errorMessage;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDD", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String saveOrUpdateEorEmployeeDD(@RequestBody List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
		logger.info("FmsController -> saveOrUpdateEorEmployeeDD");
		try {
			String errorMessage = "";
			eorEmployeeDirectDepositDto = encodeClassList(new TypeReference<List<EorEmployeeDirectDepositDto>>(){}, eorEmployeeDirectDepositDto);
			errorMessage = this.eorEmployeeService.validateEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto);
			if(StringUtils.isEmpty(errorMessage)) {
				if(eorEmployeeDirectDepositDto.get(0).getEorEmployeePaymentId() == null || eorEmployeeDirectDepositDto.get(0).getEorEmployeePaymentId() < 1) {
					eorEmployeeService.deleteEorEmployeeDirectDepositDataByEorEmployeeId(eorEmployeeDirectDepositDto.get(0).getEorEmployeeId(),eorEmployeeDirectDepositDto.get(0).getUpdateUser());
				}
				eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDepositDto);
				errorMessage = "Direct Deposit information updated successfully";
			}
			return errorMessage;
		} catch (Exception e) {
			throw e;
		}
	}
	 @RequestMapping(value = "/fmsController/getEorEmployeeSearchByParams", method = RequestMethod.GET)
	    public @ResponseBody
		ResponseList<List<EorEmployeeSearchDto>> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, Integer clientId) throws Exception {
			logger.info("FMS Controller -> getEorEmployeeSearchByParams");
			Integer totalRecords = 0;
			try {
				searchType = escapeHtml(searchType);
				searchBy = escapeHtml(searchBy);
				searchBy = escapeSQL(searchBy);
				sortDirection = escapeHtml(sortDirection);
				sortColumn = escapeHtml(sortColumn);
				List<EorEmployeeSearchDto> employeeSearchList = new ArrayList<EorEmployeeSearchDto>();
				EorEmployeeSearchDto eorEmployeeSearchDto = new EorEmployeeSearchDto();
				employeeSearchList = eorEmployeeService.getEorEmployeeSearchByParams(eorId, searchType, searchBy, page, startIndex, pageSize, sortColumn, sortDirection, clientId);
				eorEmployeeSearchDto = employeeSearchList.get(employeeSearchList.size() - 1);
				employeeSearchList.remove(employeeSearchList.size() - 1);
				totalRecords = eorEmployeeSearchDto.getTotalCount();
				ResponseList<List<EorEmployeeSearchDto>> responseEorEmployeeList = new ResponseList<List<EorEmployeeSearchDto>>(employeeSearchList, totalRecords, null);
				return responseEorEmployeeList;
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				return new ResponseList<List<EorEmployeeSearchDto>>(null, 0, null);
			}
		}
	 
	 @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeMinorTrustFund", method = RequestMethod.POST, headers = "Accept=application/json")
		public @ResponseBody
		EorEmployeeMinorTrustFundDto saveOrUpdateEorEmployeeMinorTrustFund(@RequestBody EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto)
				throws Exception {
		 logger.info("FMS Controller -> saveOrUpdateEorEmployeeMinorTrustFund");
			try {
				eorEmployeeMinorTrustFundDto = encodeClass(EorEmployeeMinorTrustFundDto.class, eorEmployeeMinorTrustFundDto);
				eorEmployeeService.validateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
				if(eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId() == null || eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId() < 1) {
					eorEmployeeService.deleteEorEmployeeMTFDataByEorEmployeeId(eorEmployeeMinorTrustFundDto.getEorEmployeeId(),eorEmployeeMinorTrustFundDto.getUpdateUser());
				}
				eorEmployeeMinorTrustFundDto = this.eorEmployeeService.saveOrUpdateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
				return eorEmployeeMinorTrustFundDto;
			} catch (Exception e) {
				throw e;
			}
		}
	 
	 @RequestMapping(value = "/fmsController/getW4StateParamsList", method = RequestMethod.GET)
	    @ResponseBody
		public List<FMSW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId, Integer userId) throws Exception {
			logger.info("FMS Controller -> getW4StateParamsList");
			try {
				state = escapeHtml(state);
				effectiveDate = escapeHtml(effectiveDate);
				List<FMSW4StateParamDto> stateW4ParamList = eorEmployeeService.getFmsW4StateParamsList(state, effectiveDate, eorEmployeeId, userId);
				return stateW4ParamList;
			} catch (Exception e) {
				throw e;
			}
		}
	 
	 
	 @RequestMapping(value = "/fmsController/processAutomationTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
	 @ResponseBody
	 public Integer processAutomationPayload(@RequestBody AutomationInput inputJson) {
				
		 logger.debug("Porcess start for TC creation");
		 logger.info("fmsController -> processIpcpPayload");
		 AutomationInput input = null;
		 ObjectMapper mapper = new ObjectMapper();
		 Long payrollInputId = 0L;
		 
		 try {
			 	input = encodeClass(AutomationInput.class, inputJson);
				System.out.println(inputJson.getPayrollInputStr());
				System.out.println(inputJson.getPayrollInputStr().length());
				//mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				PayrollInputDto payrollInput = mapper.readValue(input.getPayrollInputStr(), PayrollInputDto.class);
				
				switch (inputJson.getPayrollInputType()) {
				 	case 1:
				 		//Create Timecard
						payrollInputId = automationTimecardService.saveAutomationPayload(input, 0);
						
				 		break;
				
				 	case 2:
				 		//Review Timecard
				 		payrollInputId = automationTimecardService.updateReviewedPayload(input);
				 		
						break;
				default:
					break;
				}
		 }
		 catch (Exception e) {
			if(input.getPayrollInputType()==1) {
				automationTimecardService.createDefaultBatch(input, payrollInputId);
			}
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}finally {
			return payrollInputId>0 ? 1 : 0;
		}
	 }
	 
	 @RequestMapping(value = "/fmsController/updateAutomationTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
	 @ResponseBody
	 public Integer updateAutomationTimecards(@RequestBody AutomationInput inputJson) {
		 logger.debug("fmsController -> updateAutomationTimecards");
		 AutomationInput input = null;
		 ObjectMapper mapper = new ObjectMapper();
		 Long payrollInputId = 0L;
		 
		 try {
			input = encodeClass(AutomationInput.class, inputJson);
			logger.debug(inputJson.getPayrollInputStr());
			logger.debug(inputJson.getPayrollInputStr().length()+"");
			payrollInputId = automationTimecardService.updateReviewedPayload(input);
			
		 } catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		 } finally { 
			 return payrollInputId>0 ? 1 : 0; 
		 }		 
	 }
	 
	 @RequestMapping(value = "/fmsController/uploadFileScanStatus", method = RequestMethod.POST, headers = "Accept=application/json")
		public @ResponseBody
		String uploadFileScanStatus(@RequestBody UploadFileDetailsDto uploadFileDetailsDto) throws Exception {
			logger.info("InvoiceController -> uploadFileScanStatus");
			uploadAPIService.updateUploadFileScanStaus(uploadFileDetailsDto);
			return "Success";
		}


	 @RequestMapping(value="/fmsController/updateBatchStatus",method = RequestMethod.POST, headers = "Accept=application/json")
				 public @ResponseBody
				 String updateBatchStatus(@RequestBody UpdateBatchDto updateBatchDto ) throws Exception
		 {			
		 		logger.info("fmsController->updateBatchStatus" + updateBatchDto.getBatchId());
					
		 			 Long batchId=updateBatchDto.getBatchId();
					 String batchStatus=updateBatchDto.getBatchStatus();
					 String userId=updateBatchDto.getUserId();
					 String rtnStatus=ApplicationConstants.EMPTY_STRING;
					 
			 
			 if(batchId !=null && (batchStatus !=null && !batchStatus.isEmpty())  && (userId !=null && !userId.isEmpty())) 
			 {	
				 Boolean isExisting=false;
				 BatchStatus[] ingStatus=BatchStatus.values();
				 for(BatchStatus ibs:ingStatus)
				 {
					 if( ibs.getStatus().equalsIgnoreCase(batchStatus)) isExisting=true;	 
					 
				 }
				 Integer batchCount=timecardService.validateBatch(batchId);
				
				 batchCount = CommonUtil.nullCheck(batchCount);
				 
				 if(batchCount==0) 
				 {
					 return ApplicationConstants.BatchING_Not_Exist;
				 }
				 if(isExisting)
				 {	
					 try 
					 {
						timecardService.updateBatchStatus(batchId,Integer.valueOf(userId), batchStatus);
						automationTimecardService.updatedReviewLogForBatchFiles(batchId, FileStatusEnum.In_Progress.getStatus()
								, Integer.parseInt(userId.trim()));
						
					 }
					 catch(Exception e) 
					 {	
						 logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
							throw e;
					 }
					 			rtnStatus = ApplicationConstants.BatchING_Success_Status;
			}
				 else 
								 return ApplicationConstants.BatchING_Status_Error;
					
			 }
			 	else 
				   				return ApplicationConstants.BatchING_Params_NULL;
			 
			 					return rtnStatus;
		 }
	 
	 /*@Autowired
	 private SqlSessionTemplate sessionTemplate;
	 
	 @RequestMapping(value = "/fmsController/testApis", method = RequestMethod.POST, headers = "Accept=application/json")
		@ResponseBody
		public void uploadBatchFilesToStudioPlus() throws Exception {
		 
		 try {
			 //List<BatchFileUploadDto> uploadBatchLst = sessionTemplate.selectList("batchSqlMap.getFileUploadBatchDetails");
			 ObjectMapper objectMapper = CommonUtil.mapper;
			 String obj=sessionTemplate.selectOne("batchSqlMap.getJsonforBatchTimecarsds", 1324935L);
			 //String obj="{\"capspayTimecards\":[{\"capspayTimecardHeader\":{\"timecardHeaderId\":8689484,\"tcDocumentPageNumbers\":\"\",\"payrollCompany\":8289,\"employee\":{\"code\":\"333333333\",\"name\":\"CHASE, SPENCER\",\"taxId\":\"0\",\"loanOut\":\"\",\"gender\":1,\"email\":\"\"},\"weekEndingDate\":\"2022-08-27\",\"productionCompany\":\"TEST COMMERCIALS\",\"project\":\"TEST\",\"union\":\"DGA\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"schedule\":\"default\",\"payRate\":1500.0,\"contractType\":\"COMMERCIAL\",\"contract\":{\"code\":2777,\"name\":\"DGA - AICP - AD1\"},\"dealMemo\":{\"rate\":1500.0,\"guaranteedHours\":12.0,\"guaranteedDays\":0,\"guaranteedGross\":\"\",\"frequency\":\"D\"},\"comment\":[],\"expectedTotal\":0.0,\"account\":\"\",\"fringeAccount\":\"\",\"location\":\"California - Los Angeles County\",\"onProd\":\"\",\"offProd\":\"\",\"workZone\":{\"studio\":\"\",\"driveTo\":\"\",\"busTo\":\"\",\"distant\":\"\"},\"reimbursement\":{\"timecardExpensePerNonTaxId\":0,\"acctPerdiemNonTax\":0,\"payRatePerdiemNonTax\":0.0,\"timecardExpensePerTaxId\":0,\"acctPerdiemTax\":0,\"payRatePerdiemTax\":0.0,\"timecardExpenseMileageNonTaxId\":0,\"acctMileageNonTax\":0,\"payRateMileageNonTax\":0.0,\"timecardExpenseMileageTaxId\":0,\"acctMileageTax\":0,\"payRateMileageTax\":0.0,\"timecardExpenseKitRentalId\":0,\"acctKitRental\":0,\"payRateKitRental\":0.0,\"timecardExpenseHazardId\":0,\"acctHazard\":0,\"payRateHazard\":0.0,\"timecardExpenseCarAllowanceId\":0,\"acctCarAllowance\":0,\"payRateCarAllowance\":0.0,\"timecardExpenseMultiCamId\":0,\"acctMultiCam\":0,\"payRateMultiCam\":0.0,\"timecardExpensePerdiemAdvId\":0,\"acctPerdiemAdv\":0,\"payRatePerdiemAdv\":0.0,\"timecardExpenseMileageAdvId\":0,\"acctMileageAdv\":0,\"payRateMileageAdv\":0.0,\"timecardExpenseMealAllowanceId\":0,\"acctMealAllowance\":0,\"payRateMealAllowance\":0.0,\"timecardExpenseSalAdvId\":0,\"acctSalAdv\":0,\"payRateSalAdv\":0.0,\"timecardExpenseLodNonTaxId\":0,\"acctLodgingNonTax\":0,\"payRateLodgingNonTax\":0.0,\"timecardExpenseLodTaxId\":0,\"acctLodgingTax\":0,\"payRateLodgingTax\":0.0,\"timecardExpenseOtherId\":\"0\",\"acctOther\":\"\",\"payRateOther\":\"0\",\"covidStipend\":{\"year\":\"\",\"covidStipend\":\"0\",\"covidTestDate\":\"\",\"aicp\":\"\",\"timecardExpenseCovidStipendId\":\"\"}},\"vacationDetails\":{\"paidVacation\":\"\",\"paidHoliday\":\"\",\"otherFringeDetails\":\"\",\"productionFee\":\"\",\"accruedFringes\":\"\"}}},{\"capspayTimecardHeader\":{\"timecardHeaderId\":8689485,\"tcDocumentPageNumbers\":\"\",\"payrollCompany\":8289,\"employee\":{\"code\":\"808041981\",\"name\":\"TEST, JEANNIE\",\"taxId\":\"0\",\"loanOut\":\"\",\"gender\":0,\"email\":\"Jeannie@etc.com\"},\"weekEndingDate\":\"2022-08-27\",\"productionCompany\":\"TEST COMMERCIALS\",\"project\":\"TEST\",\"union\":\"399\",\"occupation\":{\"code\":\"TONC\",\"name\":\"5-TON DRIVER CLASS C\"},\"schedule\":\"default\",\"payRate\":1000.0,\"contractType\":\"COMMERCIAL\",\"contract\":{\"code\":426,\"name\":\"399 AICP TEAMSTERS\"},\"dealMemo\":{\"rate\":1000.0,\"guaranteedHours\":8.0,\"guaranteedDays\":0,\"guaranteedGross\":\"\",\"frequency\":\"H\"},\"comment\":[],\"expectedTotal\":0.0,\"account\":\"\",\"fringeAccount\":\"\",\"location\":\"California - Los Angeles County\",\"onProd\":\"\",\"offProd\":\"\",\"workZone\":{\"studio\":\"\",\"driveTo\":\"\",\"busTo\":\"\",\"distant\":\"\"},\"reimbursement\":{\"timecardExpensePerNonTaxId\":0,\"acctPerdiemNonTax\":0,\"payRatePerdiemNonTax\":0.0,\"timecardExpensePerTaxId\":0,\"acctPerdiemTax\":0,\"payRatePerdiemTax\":0.0,\"timecardExpenseMileageNonTaxId\":0,\"acctMileageNonTax\":0,\"payRateMileageNonTax\":0.0,\"timecardExpenseMileageTaxId\":0,\"acctMileageTax\":0,\"payRateMileageTax\":0.0,\"timecardExpenseKitRentalId\":0,\"acctKitRental\":0,\"payRateKitRental\":0.0,\"timecardExpenseHazardId\":0,\"acctHazard\":0,\"payRateHazard\":0.0,\"timecardExpenseCarAllowanceId\":0,\"acctCarAllowance\":0,\"payRateCarAllowance\":0.0,\"timecardExpenseMultiCamId\":0,\"acctMultiCam\":0,\"payRateMultiCam\":0.0,\"timecardExpensePerdiemAdvId\":0,\"acctPerdiemAdv\":0,\"payRatePerdiemAdv\":0.0,\"timecardExpenseMileageAdvId\":0,\"acctMileageAdv\":0,\"payRateMileageAdv\":0.0,\"timecardExpenseMealAllowanceId\":0,\"acctMealAllowance\":0,\"payRateMealAllowance\":0.0,\"timecardExpenseSalAdvId\":0,\"acctSalAdv\":0,\"payRateSalAdv\":0.0,\"timecardExpenseLodNonTaxId\":0,\"acctLodgingNonTax\":0,\"payRateLodgingNonTax\":0.0,\"timecardExpenseLodTaxId\":0,\"acctLodgingTax\":0,\"payRateLodgingTax\":0.0,\"timecardExpenseOtherId\":\"0\",\"acctOther\":\"\",\"payRateOther\":\"0\",\"covidStipend\":{\"year\":\"\",\"covidStipend\":\"0\",\"covidTestDate\":\"\",\"aicp\":\"\",\"timecardExpenseCovidStipendId\":\"\"}},\"vacationDetails\":{\"paidVacation\":\"\",\"paidHoliday\":\"\",\"otherFringeDetails\":\"\",\"productionFee\":\"\",\"accruedFringes\":\"\"}}},{\"capspayTimecardHeader\":{\"timecardHeaderId\":8689486,\"tcDocumentPageNumbers\":\"\",\"payrollCompany\":8289,\"employee\":{\"code\":\"254789635\",\"name\":\"TEST, UPLOA\",\"taxId\":\"0\",\"loanOut\":\"\",\"gender\":0,\"email\":\"\"},\"weekEndingDate\":\"2022-08-27\",\"productionCompany\":\"TEST COMMERCIALS\",\"project\":\"TEST\",\"union\":\"NON\",\"occupation\":{\"code\":\"ACT\",\"name\":\"ACTOR\"},\"schedule\":\"DEFAULT\",\"payRate\":2300.0,\"contractType\":\"COMMERCIAL\",\"contract\":{\"code\":3103,\"name\":\"AICP - NON1 - NO GUAR HRS\"},\"dealMemo\":{\"rate\":2300.0,\"guaranteedHours\":8.0,\"guaranteedDays\":0,\"guaranteedGross\":\"\",\"frequency\":\"D\"},\"comment\":[],\"expectedTotal\":0.0,\"account\":\"\",\"fringeAccount\":\"\",\"location\":\"California - Los Angeles County\",\"onProd\":\"\",\"offProd\":\"\",\"workZone\":{\"studio\":\"\",\"driveTo\":\"\",\"busTo\":\"\",\"distant\":\"\"},\"reimbursement\":{\"timecardExpensePerNonTaxId\":0,\"acctPerdiemNonTax\":0,\"payRatePerdiemNonTax\":0.0,\"timecardExpensePerTaxId\":0,\"acctPerdiemTax\":0,\"payRatePerdiemTax\":0.0,\"timecardExpenseMileageNonTaxId\":0,\"acctMileageNonTax\":0,\"payRateMileageNonTax\":0.0,\"timecardExpenseMileageTaxId\":0,\"acctMileageTax\":0,\"payRateMileageTax\":0.0,\"timecardExpenseKitRentalId\":0,\"acctKitRental\":0,\"payRateKitRental\":0.0,\"timecardExpenseHazardId\":0,\"acctHazard\":0,\"payRateHazard\":0.0,\"timecardExpenseCarAllowanceId\":0,\"acctCarAllowance\":0,\"payRateCarAllowance\":0.0,\"timecardExpenseMultiCamId\":0,\"acctMultiCam\":0,\"payRateMultiCam\":0.0,\"timecardExpensePerdiemAdvId\":0,\"acctPerdiemAdv\":0,\"payRatePerdiemAdv\":0.0,\"timecardExpenseMileageAdvId\":0,\"acctMileageAdv\":0,\"payRateMileageAdv\":0.0,\"timecardExpenseMealAllowanceId\":0,\"acctMealAllowance\":0,\"payRateMealAllowance\":0.0,\"timecardExpenseSalAdvId\":0,\"acctSalAdv\":0,\"payRateSalAdv\":0.0,\"timecardExpenseLodNonTaxId\":0,\"acctLodgingNonTax\":0,\"payRateLodgingNonTax\":0.0,\"timecardExpenseLodTaxId\":0,\"acctLodgingTax\":0,\"payRateLodgingTax\":0.0,\"timecardExpenseOtherId\":\"0\",\"acctOther\":\"\",\"payRateOther\":\"0\",\"covidStipend\":{\"year\":\"\",\"covidStipend\":\"0\",\"covidTestDate\":\"\",\"aicp\":\"\",\"timecardExpenseCovidStipendId\":\"\"}},\"vacationDetails\":{\"paidVacation\":\"\",\"paidHoliday\":\"\",\"otherFringeDetails\":\"\",\"productionFee\":\"\",\"accruedFringes\":\"\"}},\"capspayTimecardDetails\":[{\"timecardDayId\":22270372,\"timecardGrossId\":102727958,\"earnedDate\":\"2022-08-22\",\"weekDay\":\"Monday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":857.14,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270372,\"timecardGrossId\":102727959,\"earnedDate\":\"2022-08-22\",\"weekDay\":\"Monday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":642.86,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270372,\"timecardGrossId\":102727968,\"earnedDate\":\"2022-08-22\",\"weekDay\":\"Monday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":60.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270372,\"timecardGrossId\":102727969,\"earnedDate\":\"2022-08-22\",\"weekDay\":\"Monday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":49.38,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270373,\"timecardGrossId\":102727960,\"earnedDate\":\"2022-08-23\",\"weekDay\":\"Tuesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":857.14,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270373,\"timecardGrossId\":102727961,\"earnedDate\":\"2022-08-23\",\"weekDay\":\"Tuesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":642.86,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270373,\"timecardGrossId\":102727970,\"earnedDate\":\"2022-08-23\",\"weekDay\":\"Tuesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":60.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270373,\"timecardGrossId\":102727971,\"earnedDate\":\"2022-08-23\",\"weekDay\":\"Tuesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":49.38,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270374,\"timecardGrossId\":102727962,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":857.14,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270374,\"timecardGrossId\":102727963,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":642.86,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270374,\"timecardGrossId\":102727972,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":60.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270374,\"timecardGrossId\":102727973,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":49.38,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270375,\"timecardGrossId\":102727964,\"earnedDate\":\"2022-08-25\",\"weekDay\":\"Thursday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":857.14,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270375,\"timecardGrossId\":102727965,\"earnedDate\":\"2022-08-25\",\"weekDay\":\"Thursday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":642.86,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270375,\"timecardGrossId\":102727974,\"earnedDate\":\"2022-08-25\",\"weekDay\":\"Thursday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":60.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270375,\"timecardGrossId\":102727975,\"earnedDate\":\"2022-08-25\",\"weekDay\":\"Thursday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":49.38,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270376,\"timecardGrossId\":102727966,\"earnedDate\":\"2022-08-26\",\"weekDay\":\"Friday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":857.14,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270376,\"timecardGrossId\":102727967,\"earnedDate\":\"2022-08-26\",\"weekDay\":\"Friday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":642.86,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270376,\"timecardGrossId\":102727976,\"earnedDate\":\"2022-08-26\",\"weekDay\":\"Friday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":60.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270376,\"timecardGrossId\":102727977,\"earnedDate\":\"2022-08-26\",\"weekDay\":\"Friday\",\"occupation\":{\"code\":\"AD1\",\"name\":\"1ST ASST DIRECTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":9.3,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.3,\"rate\":0.0,\"accountCode\":\"841\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":49.38,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270377,\"timecardGrossId\":102727978,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"TONC\",\"name\":\"5-TON DRIVER CLASS C\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":8.0,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.0,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":8000.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270377,\"timecardGrossId\":102727979,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"TONC\",\"name\":\"5-TON DRIVER CLASS C\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":8.0,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.0,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270377,\"timecardGrossId\":102727980,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"TONC\",\"name\":\"5-TON DRIVER CLASS C\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":8.0,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.0,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":0.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":132.5,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}},{\"timecardDayId\":22270378,\"timecardGrossId\":102727981,\"earnedDate\":\"2022-08-24\",\"weekDay\":\"Wednesday\",\"occupation\":{\"code\":\"ACT\",\"name\":\"ACTOR\"},\"travel\":\"\",\"locationType\":\"\",\"dayType\":\"\",\"callTime\":10.0,\"meal1Out\":0.0,\"meal1In\":0.0,\"meal2Out\":0.0,\"meal2In\":0.0,\"wrapTime\":18.0,\"rate\":0.0,\"accountCode\":\"001\",\"location\":\"\",\"set\":\"\",\"workState\":\"CA\",\"workCity\":\"\",\"ndb\":0,\"grossByPayType\":{\"gp_st\":2300.0,\"gp_1_5G\":0.0,\"gp_1_5X\":0.0,\"gp_2X\":0.0,\"gp_2_5X\":0.0,\"gp_3X\":0.0,\"gp_4X\":0.0,\"gp_5X\":0.0,\"gp_6X\":0.0,\"gp_mps\":0.0,\"gp_turnAround\":0.0,\"gp_travel\":0.0,\"gp_other\":0.0},\"summerizedTotal\":{\"account\":\"\",\"rate\":\"\",\"type\":\"\",\"hours\":\"\",\"total\":\"\"}}],\"isReworkRequired\":\"false\",\"batchId\":1324922,\"projectId\":33936,\"clientId\":8289}],\"capspayTrackingId\":\"1324922\",\"fileKeys\":[\"76e7d377-d3bd-450b-b5ab-7a19dcb2e1d6\",\"214272db-3b49-4a08-92af-4054ab1b6a0b\"]}";
			 //objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			 AutomationPayrollInputDto jsonObj	=objectMapper.readValue(obj, AutomationPayrollInputDto.class);
			 AuthResponse auth = timecardService.authenticate();
			 SendTcDetailsResponse response=automationTimecardService.sendBatchTimecardsToIpcp(auth, obj);
			 System.out.println(response);
		 }catch (Exception e) {
			System.err.println(e.getMessage());			
		 }
	
	}*/
	


}