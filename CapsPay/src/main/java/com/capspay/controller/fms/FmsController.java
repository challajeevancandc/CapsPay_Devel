package com.capspay.controller.fms;

import java.math.BigDecimal;
import java.text.DateFormat;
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
import java.util.regex.Pattern;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.batch.UpdateBatchDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.EmployeeFormDataDto;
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
import com.capspay.dto.eor.I9FormDto;
import com.capspay.dto.eor.PackageTrackingDetailsDto;
import com.capspay.dto.eor.PaperlessW2Dto;
import com.capspay.dto.eor.W4FormDto;
import com.capspay.dto.eor.W9FormDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.PayrollInputDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.UploadFileDetailsDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.common.NoteService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.google.gson.Gson;


@RestController
public class FmsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FmsController.class);

	@Autowired
    private EorEmployeeService eorEmployeeService;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	private BatchService batchService;
	
	@Autowired
	private ProjectService projectService;

	@Autowired
	UploadAPIService uploadAPIService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	EorEmployeeDao eorEmployeeDao;
	
	@Autowired
	private NoteService noteService;
	
	@Autowired
	private ClientService clientService;
	
	@Autowired
	PayrollInputDao payrollInputDao;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	NoteDao noteDao;
	
	@Autowired
	SymmetryAddressVerificationService addressVerificationService;
		
	@RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("FmsController -> saveEorEmployeeDraftData");
		try {
			eorEmployeeDataDto.setFirstName(eorEmployeeDataDto.getFirstName().toUpperCase());
			eorEmployeeDataDto.setLastName(eorEmployeeDataDto.getLastName().toUpperCase());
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
			ObjectMapper mapper = new ObjectMapper();		    
			logger.info("FMS DD Payload   FMS DD Payload  FMS DD Payload \n"+mapper.writeValueAsString(fmsDirectDepositDto));
			List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto=fmsDirectDepositDto.getDirectDeposits();
			for(EorEmployeeDirectDepositDto eorEmpdd:eorEmployeeDirectDepositDto) {
				if(!eorEmpdd.getBankAccount().matches("[0-9]+")) {
					throw new Exception(ApplicationConstants.Invalid_Bank_Account_Number);
				}
			}
			//capture payload into payrollInput
			 PayrollInput payrollInput = new PayrollInput();
			 payrollInput.setPayrollInput(mapper.writeValueAsString(fmsDirectDepositDto));	
			 payrollInput.setPayrollInputSource(fmsDirectDepositDto.getDirectDeposits().get(0).getUserId());
			 payrollInput.setPayrollInputType("DD");
			 payrollInput.setIsErrored(0);
			 payrollInput.setIsProcessed(0);
			 payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
			String errorMessage = "";
			String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
			if(CommonUtil.nullCheck(fmsDirectDepositDto.getIsDirectDepositActive()) == 0) {
				logger.info("Entering updateIsDirectDepositFlag");
				eorEmployeeDirectDepositDto.get(0).setIsDirectDeposit(0);
				eorEmployeeDirectDepositDto.get(0).setUpdateUser(fmsDirectDepositDto.getDirectDeposits().get(0).getUpdateUser());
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
			eorEmployeeDataDto.setFirstName(eorEmployeeDataDto.getFirstName().toUpperCase());
			eorEmployeeDataDto.setLastName(eorEmployeeDataDto.getLastName().toUpperCase());
			eorEmployeeDataDto.setIsFMSRequest(1);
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
			}			/*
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
										verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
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
									verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);	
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
						//eorEmployeeDataDto.setLastW9VerifiedDate(format.format(new Date()));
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
						verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);	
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
				if(eorEmployeeDataDto.getEorId() == null && eorEmployeeDataDto.getProjectId() != null && eorEmployeeDataDto.getProjectId() > 0) {
					Integer eorId = eorEmployeeService.getEorId(eorEmployeeDataDto.getProjectId());
					if(eorId != null) {
						eorEmployeeDataDto.setEorId(eorId);
					}else {
						throw new Exception("Project Id " +  eorEmployeeDataDto.getProjectId() + " does not exist in capspay, with out that eor id can not be retrieved ");
					}
				}
				if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorId())==0){
					throw new Exception(ApplicationConstants.Empty_EorId);
				}else if(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())==0)
				{
					throw new Exception(ApplicationConstants.Empty_EmployeeTypeID);
				}
				Integer ssnCount=0;
				ssnCount=this.eorEmployeeDao.isSSNValid(eorEmployeeDataDto.getSsn());
				//check whether new/existing EOR
				if(CommonUtil.nullCheck(ssnCount)!=0) {
				EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
				eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn() ,eorEmployeeDataDto.getEorId(),eorEmployeeDataDto.getEmployeeTypeId());
				if(eorEmpMappingDto !=null  ) {
					
						if((CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId())!=0 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId())!=0)
							&& (!(CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId()))))){
							throw new Exception(ApplicationConstants.EOR_MASTERID_NOTMATCHING);
						}
						if((CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId())!=0 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId())!=0)
								&& (!(CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()))))){
								throw new Exception(ApplicationConstants.EOR_EMPLOYEEID_NOTMATCHING);
							}
					if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId())==0 
						//&&(CommonUtil.nullCheck(eorEmpMappingDto.getEorId()).equals( CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()))) 
						&& (CommonUtil.nullCheck(eorEmpMappingDto.getSsn()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSsn())))){
						eorEmployeeDataDto.setEorEmployeeMasterId(eorEmpMappingDto.getEorEmployeeMasterId());
					}

					/*eor employe id mapping*/
					if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId())==0
							&&(CommonUtil.nullCheck(eorEmpMappingDto.getEorId()).equals( CommonUtil.nullCheck(eorEmployeeDataDto.getEorId())))
							&&(CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId())))
							&&(CommonUtil.nullCheck(eorEmpMappingDto.getEmployeeTypeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId()))))
					{		
						eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
					}
					  /* isActive & isDeleted */
                    if(eorEmployeeDataDto.getEorEmployeeCorporationDto()!=null) {
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getDeleted()));
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive() == null ? 1 : eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive());    
                        verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
                       
					    }
                    	/*addressId mapping*/
						if(CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()))) {
						if(CommonUtil.nullCheck(eorEmployeeDataDto.getpEorEmployeeAddressId())==0) {
							eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmpMappingDto.getpEorEmployeeAddressId());
						}
						if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingEorEmployeeAddressId())==0) {
							eorEmployeeDataDto.setMailingEorEmployeeAddressId(eorEmpMappingDto.getMailingEorEmployeeAddressId());
						}

						//for fedid
						if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId())==0) {
							eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((eorEmpMappingDto.getEorEmployeeW4FederalId()));
						}
						//for emegency contact
						if(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto()!=null) {
							if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getEorEmployeeEmergencyContactId())==0) {
								eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().setEorEmployeeEmergencyContactId(eorEmpMappingDto.getEorEmployeeEmergencyContactId());
							}
						}
				}
			}
				
				}else {
					/*for new employee*/
					if(eorEmployeeDataDto.getEorEmployeeCorporationDto()!=null) {
					eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getDeleted()));
					eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive() == null ? 1 : eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive());	
					 verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
					}
					}
			
			}
			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);

			if(eorEmployeeDataDto.getEorEmployeeCorporationDto()!= null && eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId() != null && (eorEmployeeDataDto.getEorEmployeeCorporationId() == null || eorEmployeeDataDto.getEorEmployeeCorporationId() == 0 )) {
				EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
				if(corporationDto != null && corporationDto.getMessage() != null) {
					throw new Exception(corporationDto.getMessage());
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
	
	private EorEmployeeCorporationDto verifyAndUpdateCorpStateDetails(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {

		EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
		List<EorEmployeeCorporationStateDto> corporationStateDetails = new ArrayList<EorEmployeeCorporationStateDto>();
		Map<String,EorEmployeeCorporationStateDto> eorEmpCorpFinalList=new HashMap<String,EorEmployeeCorporationStateDto>();
		if(corporationDto != null && corporationDto.getMessage()!= null) {
			throw new Exception(corporationDto.getMessage());
		}else if(corporationDto != null && StringUtils.isBlank(corporationDto.getMessage())) {
			List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateDtoList = corporationDto.getEorEmployeeCorporationStateDtoList();
			for(EorEmployeeCorporationStateDto EorEmpCorpdtls:eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
				int stateCount=0;
				for(EorEmployeeCorporationStateDto EorEmpCorpDuplicatedtls:eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
					if(EorEmpCorpdtls.getState().equalsIgnoreCase(EorEmpCorpDuplicatedtls.getState())) {
						stateCount++;
					}
				}
				if(stateCount>1) {						
					throw new Exception(EorEmpCorpdtls.getState()+ " : "+ApplicationConstants.CORPSTATEID_DUPLICATE);
				}
			}
			for(EorEmployeeCorporationStateDto EorEmpData:eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
				for(EorEmployeeCorporationStateDto EorEmpCorp:eorEmployeeCorporationStateDtoList) {
					if(EorEmpData.getState().equals(EorEmpCorp.getState())) {
						EorEmpData.setEorEmployeeCorporationStateId(EorEmpCorp.getEorEmployeeCorporationStateId());
						EorEmpData.setDeleted(EorEmpData.getDeleted());
						EorEmpData.setEorEmployeeCorporationId(EorEmpData.getEorEmployeeCorporationId());
						EorEmpData.setState(EorEmpCorp.getState());
						EorEmpData.setStateRegistrationId(EorEmpData.getStateRegistrationId());
						EorEmpData.setStatus(EorEmpData.getStatus());
						EorEmpData.setUpdateCount(EorEmpCorp.getUpdateCount());
						EorEmpData.setUpdateUser(EorEmpData.getUpdateUser());
						EorEmpData.setUpdateDatetime(EorEmpData.getUpdateDatetime());
					}
					
				}
			}
            for (EorEmployeeCorporationStateDto existCorpStateDto : eorEmployeeCorporationStateDtoList) {
                eorEmpCorpFinalList.put(existCorpStateDto.getState(), existCorpStateDto);    
            }
            for (EorEmployeeCorporationStateDto corporationStateDto : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                eorEmpCorpFinalList.put(corporationStateDto.getState(), corporationStateDto);
            }
            for (Map.Entry<String, EorEmployeeCorporationStateDto> entry : eorEmpCorpFinalList.entrySet()) {
                corporationStateDetails.add(entry.getValue());
            }
		}
		else {
			/*new state list details*/
			for(EorEmployeeCorporationStateDto EorEmpCorpdtls:eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
				int stateCount=0;
				for(EorEmployeeCorporationStateDto EorEmpCorpDuplicatedtls:eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
					if(EorEmpCorpdtls.getState().equalsIgnoreCase(EorEmpCorpDuplicatedtls.getState())) {
						stateCount++;
					}
				}
				if(stateCount>1) {						
					throw new Exception(EorEmpCorpdtls.getState()+ " : "+ApplicationConstants.CORPSTATEID_DUPLICATE);
				}
			}
			for (EorEmployeeCorporationStateDto corporationStateDto : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                eorEmpCorpFinalList.put(corporationStateDto.getState(), corporationStateDto);
            }
            for (Map.Entry<String, EorEmployeeCorporationStateDto> entry : eorEmpCorpFinalList.entrySet()) {
                corporationStateDetails.add(entry.getValue());
            }
		}
		eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationStateDtoList(corporationStateDetails);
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
			eorEmployeeDeductionDto.setIsFMSRequest(1);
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

				for(EorEmployeeDirectDepositDto ddFlagDto:eorEmployeeDirectDepositDto) {
					if(ddFlagDto.getIsDirectDeposit()==1){
						eorEmployeeDao.updateIsDirectDepositFlag(ddFlagDto);
						break;
						}
					}
				eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDepositDto);
				errorMessage = "Direct Deposit information updated successfully";
			}
			return errorMessage;
		} catch (Exception e) {
			throw e;
		}
	}
	 @RequestMapping(value = "/fmsController/getEorEmployeeSearchByParams", method = RequestMethod.GET, headers = "Accept=application/json")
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
				eorEmployeeMinorTrustFundDto.setIsFMSRequest(1);
				eorEmployeeMinorTrustFundDto = this.eorEmployeeService.saveOrUpdateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
				return eorEmployeeMinorTrustFundDto;
			} catch (Exception e) {
				throw e;
			}
		}
	 
	 @RequestMapping(value = "/fmsController/getW4StateParamsList", method = RequestMethod.GET, headers = "Accept=application/json")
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
	 

	 @RequestMapping(value = "/fmsController/saveOrUpdateProject", method = RequestMethod.POST, headers = "Accept=application/json")
		public @ResponseBody
		ProjectDto saveOrUpdateProject(@RequestBody ProjectDto projectDto) throws Exception {
			logger.info("fmsController -> saveOrUpdateProject");
			try {
				projectDto = encodeClass(ProjectDto.class, projectDto);
				if(projectDto.getIsLatestContractType()== 1 && !projectDto.getIsAdmin()) {
					Integer isSentToGL = projectService.isSentToGLProject(projectDto.getProjectId(),projectDto.getPrevContractTypeId());
					if(isSentToGL != null && isSentToGL == 1) {
						projectDto.setMessage("Cannot change project type and save Project - Batches are processed and sent to GL");
						projectDto.setUpdateCount(-1);
						return projectDto;
					}
				}
				Integer isNewProject = 0;
				if(projectDto.getProjectId() == null) {
					isNewProject = 1;
				}
				Integer isClientActive = batchService.getClientActiveStatus(projectDto.getProjectId(),projectDto.getClientId());
				if(isClientActive == null || isClientActive == 0) {
					projectDto.setMessage("Client is Inactive.");
					return projectDto;
				}
				projectDto = projectService.saveOrUpdateProject(projectDto);
				
				return projectDto;
			} catch (Exception e) {
				throw e;
			}
		}
	 	 
	 
	 @RequestMapping(value = "/fmsController/saveOrUpdateNote", method = RequestMethod.POST, headers = "Accept=application/json")
	 public @ResponseBody
	    NoteDto saveOrUpdateNote(@RequestBody NoteDto noteDto) throws Exception {
			if(CommonUtil.nullCheck(noteDto.getUpdateUser()) != 0){
			  String eorData=ApplicationConstants.EMPTY_STRING;
			  NoteDto eorDataObj = noteDto;
			  ObjectMapper mapper = new ObjectMapper();
			  eorData=mapper.writeValueAsString(eorDataObj);
			  Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.NOTE_TAB);
			  if(isValidUser == 0){
				 throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
			  }		  	
			}
			logger.info("fmsController -> saveOrUpdateNote");
			noteDto = encodeClass(NoteDto.class, noteDto);
			noteDto = noteService.saveOrUpdateNote(noteDto);
			return noteDto;
	    }
	 

	 /*
	 @Autowired
	 private SqlSessionTemplate sessionTemplate;
	 @Autowired
	 BatchDao batchDao;
	 @RequestMapping(value = "/fmsController/testApis", method = RequestMethod.POST, headers = "Accept=application/json")
		@ResponseBody
		public void uploadBatchFilesToStudioPlus() throws Exception {
		 	
		}*/
	 @RequestMapping(value = "/fmsController/getEorIdByClientId", method = RequestMethod.GET, headers = "Accept=application/json")
	 public @ResponseBody 
	 Integer getEorIdByClientId (@RequestParam Integer clientId) throws Exception{
		 logger.info("fmsController -> getEorIdByClientId");
		 try {
			 
		 Integer eorId= clientService.getEorIdByClientId(clientId);
		 return eorId;
		}catch(Exception e) {
			throw e;
		}
	 }
	
		/* #15359 - get EOR employee details API */
	 @RequestMapping(value = "/fmsController/getFindEmployeeDetailsByParams", method = RequestMethod.GET, headers = "Accept=application/json" )
	 public @ResponseBody
		 List<EorEmployeeDataDto> getFindEmployeeDetailsByParams(@RequestParam Integer eorId,  @RequestParam String ssn, @RequestParam Integer employeeTypeId) throws Exception {
			logger.info("FMS Controller -> getFindEmployeeDetailsByParams");
			ssn=ssn.trim();
			ssn = escapeHtml(ssn);
			ssn = unescapeHtml(ssn);
			int eorEmployeeId=0;
			List<EorEmployeeDataDto> eorEmployeeDataDtos =null;
			EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();		
			if(ssn != null && !ssn.isEmpty()) {
				eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssn,eorId,employeeTypeId);
				if(eorEmpMappingDto != null ){
					eorEmployeeId = eorEmpMappingDto.getEorEmployeeId();
					eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId);
				}else {
					throw new Exception(ApplicationConstants.Invalid_SSN);
				}
			}else {
					throw new Exception(ApplicationConstants.Empty_SSN);
				}
			return  eorEmployeeDataDtos;
		}
	 
	 @SuppressWarnings("finally")
	@RequestMapping(value = "/fmsController/createEmployeeDataByForm", method = RequestMethod.POST, headers = "Accept=application/json")
	 public @ResponseBody
	 EorEmployeeMappingDataDto createEmployeeDataByForm(@RequestBody EmployeeFormDataDto employeeFormDataDto) throws Exception {
		 logger.info("fmsController -> createEmployeeDataByForm");
		 
		 I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		 W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		 W9FormDto w9FormData = employeeFormDataDto.getW9FormDto();
		 PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
		 EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		 EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
		 PayrollInput payrollInput = new PayrollInput();
		 String source = "", ssnCheck = "", employeeType = "", exceptionMessage = "";
		 Integer user = 0, eorId = 0, employeeTypeId = 0;
		 if(i9FormData != null || w4FormData!=null) {
			 source= i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
			 ssnCheck= i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
			 employeeType = i9FormData != null ? i9FormData.getEmployeeType() : w4FormData.getEmployeeType();
			 eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
			 user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
			 employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
			 if(i9FormData != null) {
				 exceptionMessage = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getExceptionMessage())) ? "" : i9FormData.getExceptionMessage(); 
			 }else {
				 exceptionMessage = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getExceptionMessage())) ? "" : w4FormData.getExceptionMessage();
			 }
			 
		 }else if(w9FormData != null){
			 source= w9FormData.getSource();
			 ssnCheck= w9FormData.getSsn();
			 employeeType = w9FormData.getEmployeeType();
			 eorId = w9FormData.getEorId();
			 user = w9FormData.getUpdateUser();
			 employeeTypeId = w9FormData.getEmployeeTypeId();
			 exceptionMessage = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w9FormData.getExceptionMessage())) ? "" : w9FormData.getExceptionMessage();
		 }	 		 
		 
		 String packageTrackingId = trackingDetailsData != null ? trackingDetailsData.getPackageTrackingId() : ApplicationConstants.EMPTY_STRING;	
		 String childPackageTrackingId = trackingDetailsData != null ? trackingDetailsData.getChildPackageTrackingId() : ApplicationConstants.EMPTY_STRING;
		 
	 	 // convert your data to json
		 Gson gson = new Gson();
		 String employeeFormDataList = gson.toJson(employeeFormDataDto);		 
		 payrollInput.setPayrollInput(employeeFormDataList);								
		 payrollInput.setPackageTrackingId(packageTrackingId);
		 payrollInput.setChildPackageTrackingId(childPackageTrackingId);
		 payrollInput.setPayrollInputSource(source);
		 payrollInput.setPayrollInputType("CREATE_EMPLOYEE");
		 payrollInput.setIsErrored(0);
		 payrollInput.setIsProcessed(0);
		// Saving to Payroll_Input Table
		 payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
		 
		 String errMsg = "";
		 if(!ApplicationConstants.EMPTY_STRING.equals(exceptionMessage)) {
			 throw new Exception(exceptionMessage);
		 }
		 if(StringUtils.isBlank(ssnCheck)) {
			 errMsg+= "'SSN' is a required field";		
		 }else {
			if ((ssnCheck.length()!=9 || !Pattern.matches("\\d{9}", ssnCheck))
					|| ssnCheck.equals("123-45-6789")  || ssnCheck.equals("123456789")) {
				errMsg += errMsg.length()>0 ? " | Invalid 'SSN'" : "Invalid 'SSN'" ;
			}else if (ssnCheck.substring(0, 3).equals("000") || ssnCheck.substring(0, 3).equals("666")) {
				errMsg += errMsg.length()>0 ? " | 'SSN' should not contain 000/666 at 1-3 position" : "'SSN' should not contain 000/666 at 1-3 position" ;
			}else if (ssnCheck.substring(3, 5).equals("00")) {
				errMsg += errMsg.length()>0 ? " | 'SSN' should not contain 00 at 4-5 position" : "'SSN' should not contain 00 at 4-5 position" ;
			}else if (ssnCheck.substring(5, 9).equals("0000")){
				errMsg += errMsg.length()>0 ? " | 'SSN' should not contain 0000 at 6-9 position" : "'SSN' should not contain 0000 at 6-9 position" ;
			}
		 }
		 if(StringUtils.isBlank(employeeType)) {
			 errMsg += errMsg.length()>0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field" ;		  
		 }
		 if(CommonUtil.nullCheck(employeeTypeId)==0){
			 errMsg += errMsg.length()>0 ? " | 'employeeTypeId' is a required field" : "'employeeTypeId' is a required field" ;
		 }if(CommonUtil.nullCheck(user) == 0) {
			 errMsg += errMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
		 }
		 if(!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
			 throw new Exception(errMsg);
		 }
		 Integer ssnCount=0;
		 ssnCount=this.eorEmployeeDao.isSSNValid(ssnCheck);
		//check whether new/existing EOR
		 				
		 eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssnCheck, eorId, employeeTypeId);
		if(CommonUtil.nullCheck(ssnCount) == 1 && eorEmpMappingDto !=null) {
			//combination check (ssn && eorId) || (ssn emptypeId) || (ssn && eorId && empTypeId)
			throw new Exception("Employee Already Exists");
		}else {
			try {
			if(i9FormData!=null) {			

			try {
				eorEmployeeDataDto = createEmployeei9DataMapping(employeeFormDataDto);
				if (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")) {
					AddressVerificationData avd = new AddressVerificationData();
					avd.setOriginalAddress1(eorEmployeeDataDto.getpAddressLine1());
					avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
					avd.setOriginalCity(eorEmployeeDataDto.getpCity());
					avd.setOriginalState(eorEmployeeDataDto.getpState());
					avd.setOriginalZip(eorEmployeeDataDto.getpZip());					
					avd.setOriginalAddress(eorEmployeeDataDto.getpAddressLine1()
							+ ApplicationConstants.STR_COMMA_SPACE + ApplicationConstants.EMPTY_STRING
							+ ApplicationConstants.STR_COMMA_SPACE + eorEmployeeDataDto.getpCity()
							+ ApplicationConstants.STR_COMMA_SPACE + eorEmployeeDataDto.getpState()
							+ ApplicationConstants.STR_COMMA_SPACE + eorEmployeeDataDto.getpZip()); 
					avd = addressVerificationService.geoCodeAddress(avd);
				if (!avd.isGeoCoded()) {
					eorEmployeeDataDto.setEmployeeStatus("D");
					eorEmployeeDataDto.setIsCompletedI9Received(0);					
			    }
			}
			    eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
			}catch(Exception e) {
				String addMsg = eorEmployeeDataDto.getMessage();
				if(eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")){
					eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
				}else if(eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
				}
				eorEmployeeDataDto.setMessage(addMsg + " | Not able to geocode address. Please verify");	
				eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
			}
			//i9 save completed
			}
			if(w4FormData!=null) {
			try {
				eorEmployeeDataDto = createEmployeeW4DataMapping(employeeFormDataDto);
			    eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
			}catch(Exception e) {
				String addMsg = eorEmployeeDataDto.getMessage();
				 if(eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
				}
				eorEmployeeDataDto.setMessage(addMsg + " | Not able to geocode address. Please verify");	
				eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
			}
			//w4 save completed
			}
			}
			catch(Exception e){
			logger.info(e.getMessage());	
			}finally {
				eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
				eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
				return eorEmpMappingDto;
			}
		}		
	 }
	 
	 public EorEmployeeDataDto createEmployeei9DataMapping(EmployeeFormDataDto employeeFormDataDto) throws Exception {
		 logger.info("fmsController -> createEmployeei9DataMapping");
		 
		 I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		 //W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		 W9FormDto w9FormData = employeeFormDataDto.getW9FormDto();
		 EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();	 
		 DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
			// Get the date today using Calendar object.
		 Date today = Calendar.getInstance().getTime();
		 String effectiveDate = df.format(today);
		 
			
		 if( i9FormData != null && !"CORP".equalsIgnoreCase(i9FormData.getEmployeeType()) ) {
		 	eorEmployeeDataDto.setIsFMSRequest(1);
			eorEmployeeDataDto.setBirthDate(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
			eorEmployeeDataDto.setCitizenStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
			eorEmployeeDataDto.setDeleted(i9FormData.getDeleted());
			eorEmployeeDataDto.setEmail(i9FormData.getEmail());
			eorEmployeeDataDto.setEmployeeStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getEmployeeStatus())) ? "" : i9FormData.getEmployeeStatus());
			eorEmployeeDataDto.setEmployeeType(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getEmployeeType())) ? "" : i9FormData.getEmployeeType() );
			eorEmployeeDataDto.setEmployeeTypeId(i9FormData.getEmployeeTypeId());
			eorEmployeeDataDto.setEorHireDate(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
			eorEmployeeDataDto.setEorId(i9FormData.getEorId());
			eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
			eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
			eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
			eorEmployeeDataDto.setGender(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getGender())) ? "N" : i9FormData.getGender());
			eorEmployeeDataDto.setIsCompletedI9Received(CommonUtil.nullCheck(i9FormData.getIsCompletedI9Received())==0 ? 0 : i9FormData.getIsCompletedI9Received());
			eorEmployeeDataDto.setNraExpiryDate(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getNraExpiryDate())) ? "" : i9FormData.getNraExpiryDate());
			eorEmployeeDataDto.setpAddressLine1(i9FormData.getAddressLine1());
			eorEmployeeDataDto.setpAddressLine2(i9FormData.getAddressLine2());
			eorEmployeeDataDto.setpAddressType("P");
			eorEmployeeDataDto.setPayFrequency(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getPayFrequency())) ? "W" : i9FormData.getPayFrequency());
			eorEmployeeDataDto.setpCity(i9FormData.getCity());
			eorEmployeeDataDto.setpCountry(i9FormData.getCountry());
			eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
			eorEmployeeDataDto.setPhone1(i9FormData.getPhone1());
			eorEmployeeDataDto.setPhone2(i9FormData.getPhone2());
			eorEmployeeDataDto.setpZip(i9FormData.getZip());
			eorEmployeeDataDto.setpState(i9FormData.getState());
			eorEmployeeDataDto.setSource(i9FormData.getSource());
			eorEmployeeDataDto.setSsn(i9FormData.getSsn());
			eorEmployeeDataDto.setUpdateUser(i9FormData.getUpdateUser());
			eorEmployeeDataDto.setPermanentAddressIsLatest(1);
			eorEmployeeDataDto.setDeleted(0);
			
			//default fed w4 setup
			eorEmployeeDataDto.setCurrentW4FederalFilingStatus("5");
			eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(BigDecimal.ZERO);
			eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(0);
			eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(BigDecimal.ZERO);
			eorEmployeeDataDto.setCurrentW4FederalOtherIncome(BigDecimal.ZERO);
			eorEmployeeDataDto.setCurrentW4FederalDeductions(BigDecimal.ZERO);
			eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(0);
			eorEmployeeDataDto.setCurrentW4FederalExemptExpiry("");
			eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
			eorEmployeeDataDto.setCurrentW4FederalEffectiveDate("");
			
			String errMsg = "";
			if(i9FormData != null) {
				errMsg = eorEmployeeService.i9EmployeeValidation(eorEmployeeDataDto);
			}
			if(w9FormData !=null) {
				errMsg = eorEmployeeService.w9EmployeeValidation(eorEmployeeDataDto);
			}				
			 if(eorEmployeeDataDto.getIsCompletedI9Received() == 0 && w9FormData == null) {
				 eorEmployeeDataDto.setEmployeeStatus("D");
			 }
			 
			 if(!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
				 eorEmployeeDataDto.setEmployeeStatus("D");
				 eorEmployeeDataDto.setIsCompletedI9Received(0);
				 eorEmployeeDataDto.setMessage(errMsg);
			 }
			 if(i9FormData != null || w9FormData!= null) {
				 if((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) && eorEmployeeDataDto.getIsCompletedI9Received() == 1) {
					 eorEmployeeDataDto.setEmployeeStatus("A");
				 }else if(eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
					 eorEmployeeDataDto.setEmployeeStatus("D");
					 eorEmployeeDataDto.setIsCompletedI9Received(0);
				 }
			 }			
		 }
		 return eorEmployeeDataDto;
	 }

	 public EorEmployeeDataDto createEmployeeW4DataMapping(EmployeeFormDataDto employeeFormDataDto) throws Exception {
		 logger.info("fmsController -> createEmployeeW4DataMapping");
		 //I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		 W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		 //W9FormDto w9FormData = employeeFormDataDto.getW9FormDto();
		 EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();	 
		 DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
			// Get the date today using Calendar object.
		 Date today = Calendar.getInstance().getTime();
		 String effectiveDate = df.format(today);

		 List<EorEmployeeDataDto> eorEmployeeDataDtos = this.getFindEmployeeDetailsByParams(w4FormData.getEorId(),  w4FormData.getSsn(), w4FormData.getEmployeeTypeId());

		 if(eorEmployeeDataDtos.isEmpty()) {
			 throw new Exception("EOR Employee with the combination eorId and eorEmployeeId doesn't exist");
		 }
		 EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
		 
		 if(eorEmployeeData!=null) {
		 BeanUtils.copyProperties(eorEmployeeData,eorEmployeeDataDto);
			if(eorEmployeeData.getEmployeeTypeId().equals(3)) {
				eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
			}else {
				eorEmployeeDataDto.setCurrentW4FederalFilingStatus(w4FormData.getFilingStatus());
			}
		 }else {
		eorEmployeeDataDto.setCurrentW4FederalFilingStatus(w4FormData.getFilingStatus());
		 }
		eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(w4FormData.getExtraWithholding());
		eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
		eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
		eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
		eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO :w4FormData.getDeductions());
		eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(w4FormData.getIsFwtExempt());
		eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(w4FormData.getExemptExpiry());
		eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
		eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
		
			if(!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip()))) {
	
				if(((!(eorEmployeeData.getpAddressLine1().equalsIgnoreCase(w4FormData.getAddressLine1()) && 
						eorEmployeeData.getpCity().equalsIgnoreCase(w4FormData.getCity()) && 
						eorEmployeeData.getpState().equalsIgnoreCase(w4FormData.getState())&& 
						eorEmployeeData.getpCountry().equalsIgnoreCase(w4FormData.getCountry()) && 
						eorEmployeeData.getpZip().equalsIgnoreCase(w4FormData.getZip()))) && eorEmployeeData!=null) || eorEmployeeData == null)  {
					eorEmployeeDataDto.setMailingAddressLine1(w4FormData.getAddressLine1());
					eorEmployeeDataDto.setMailingAddressLine2(w4FormData.getAddressLine2());
					eorEmployeeDataDto.setMailingAddressType("M");
					eorEmployeeDataDto.setMailingEffectiveDate(effectiveDate);
					eorEmployeeDataDto.setMailingCity(w4FormData.getCity());
					eorEmployeeDataDto.setMailingState(w4FormData.getState());
					eorEmployeeDataDto.setMailingCountry(w4FormData.getCountry());
					eorEmployeeDataDto.setMailingZip(w4FormData.getZip());
					eorEmployeeDataDto.setMailingIsMailingActive(1);
					eorEmployeeDataDto.setMailingAddressIsLatest(1);
			}				
		}								
			
		 
		 if( eorEmployeeData == null) {
			eorEmployeeDataDto.setSsn(w4FormData.getSsn());
			eorEmployeeDataDto.setEorId(w4FormData.getEorId());
			eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase());
			eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getMiddleInitial())) ? "" : w4FormData.getMiddleInitial().toUpperCase());
			eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase());
			eorEmployeeDataDto.setEmployeeType(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getEmployeeType())) ? "" : w4FormData.getEmployeeType() );
			eorEmployeeDataDto.setEmployeeTypeId(w4FormData.getEmployeeTypeId());
			eorEmployeeDataDto.setEmployeeStatus("D");
			eorEmployeeDataDto.setSource(w4FormData.getSource());
			eorEmployeeDataDto.setUpdateUser(w4FormData.getUpdateUser());
			eorEmployeeDataDto.setDeleted(0);
			eorEmployeeDataDto.setIsCompletedI9Received(0);
			eorEmployeeDataDto.setpAddressLine1(ApplicationConstants.EMPTY_STRING);
			eorEmployeeDataDto.setpAddressLine2(ApplicationConstants.EMPTY_STRING);
			eorEmployeeDataDto.setpCity(ApplicationConstants.EMPTY_STRING);
			eorEmployeeDataDto.setpCountry(ApplicationConstants.EMPTY_STRING);
			eorEmployeeDataDto.setpZip(ApplicationConstants.EMPTY_STRING);
			eorEmployeeDataDto.setpState(ApplicationConstants.EMPTY_STRING);
			eorEmployeeDataDto.setPayFrequency("W");
			/*
			 * eorEmployeeDataDto.setCurrentW4FederalFilingStatus(w4FormData.getFilingStatus
			 * ()); if(w4FormData.getEmployeeTypeId().equals(3)) {
			 * eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4"); }
			 * eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(w4FormData.
			 * getExtraWithholding());
			 * eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(
			 * w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
			 * eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(
			 * w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO :
			 * w4FormData.getDependentAmounts());
			 * eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(
			 * w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO :
			 * w4FormData.getOtherIncome());
			 * eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(
			 * w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO
			 * :w4FormData.getDeductions());
			 * eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(w4FormData.getIsFwtExempt()
			 * );
			 * eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(w4FormData.getExemptExpiry
			 * ()); eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
			 * eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
			 
			
			if(!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip()))) {
				eorEmployeeDataDto.setMailingAddressLine1(w4FormData.getAddressLine1());
				eorEmployeeDataDto.setMailingAddressLine2(w4FormData.getAddressLine2());
				eorEmployeeDataDto.setMailingAddressType("M");
				eorEmployeeDataDto.setMailingEffectiveDate(effectiveDate);
				eorEmployeeDataDto.setMailingCity(w4FormData.getCity());
				eorEmployeeDataDto.setMailingState(w4FormData.getState());
				eorEmployeeDataDto.setMailingCountry(w4FormData.getCountry());
				eorEmployeeDataDto.setMailingZip(w4FormData.getZip());
				eorEmployeeDataDto.setMailingIsMailingActive(1);
				eorEmployeeDataDto.setMailingAddressIsLatest(1);
			}	
			*/										
		 }	
		String errMsg="";

			errMsg = eorEmployeeService.w4EmployeeValidation(eorEmployeeDataDto);

		
		 if(!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
			 eorEmployeeDataDto.setEmployeeStatus("D");
			 eorEmployeeDataDto.setIsCompletedI9Received(0);
			 eorEmployeeDataDto.setMessage(errMsg);
		 }
		return eorEmployeeDataDto;
	}
	 
	 @SuppressWarnings("finally")
	@RequestMapping(value = "/fmsController/updateEmployeeDataByForm", method = RequestMethod.POST, headers = "Accept=application/json")
	 public @ResponseBody
	 EorEmployeeMappingDataDto updateEmployeeDataByForm(@RequestBody EmployeeFormDataDto employeeFormDataDto) throws Exception {
		 logger.info("fmsController -> updateEmployeeDataByForm");
		 EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		 
	 	 I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
	 	 W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
	 	 W9FormDto w9FormData = employeeFormDataDto.getW9FormDto();
	 	 PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
	 	 EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
	 	 PayrollInput payrollInput = new PayrollInput();	 	 
	 	 NoteDto noteDto = new NoteDto();
	 	 
	 	 String source = "", ssn = "";
		 Integer user = 0, eorId = 0, employeeTypeId = 0, eorEmployeeId =0;
		 if(i9FormData != null || w4FormData!=null) {
			 source= i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
			 ssn= i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
			 eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
			 user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
			 employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();	
			 eorEmployeeId = i9FormData != null ? i9FormData.getEorEmployeeId() : w4FormData.getEorEmployeeId();
		 }else if(w9FormData != null){
			 source= w9FormData.getSource();
			 ssn= w9FormData.getSsn();
			 eorId = w9FormData.getEorId();
			 user = w9FormData.getUpdateUser();
			 employeeTypeId = w9FormData.getEmployeeTypeId();
			 eorEmployeeId = w9FormData.getEorEmployeeId();
		 }
		 eorEmployeeDataDto.setUpdateUser(user);
		 String packageTrackingId = trackingDetailsData != null ? trackingDetailsData.getPackageTrackingId() : ApplicationConstants.EMPTY_STRING;	
		 String capspayTrackingId = trackingDetailsData != null ? trackingDetailsData.getCapspayTrackingId() : ApplicationConstants.EMPTY_STRING;
		 String childPackageTrackingId = trackingDetailsData != null ? trackingDetailsData.getChildPackageTrackingId() : ApplicationConstants.EMPTY_STRING;
		 Gson gson = new Gson();
	 	 // convert your data to json
		 String employeeFormDataList = gson.toJson(employeeFormDataDto);		 
		 payrollInput.setPayrollInput(employeeFormDataList);								
		 payrollInput.setPackageTrackingId(packageTrackingId);
		 payrollInput.setChildPackageTrackingId(childPackageTrackingId);
		 payrollInput.setPayrollInputSource(source);
		 payrollInput.setPayrollInputType("UPDATE_EMPLOYEE");
		 payrollInput.setIsErrored(0);
		 payrollInput.setIsProcessed(0);
		 // Saving to Payroll_Input Table
		 payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
		 		 
		 List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId);
		 if(eorEmployeeDataDtos.isEmpty()) {
			 throw new Exception("EOR Employee with the combination eorId and eorEmployeeId doesn't exist");
		 }
		 EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
		 if(eorEmployeeData.getEmployeeStatus().equalsIgnoreCase("A") && i9FormData.getEmployeeStatus().equalsIgnoreCase("D")) {
			 throw new Exception("Employee with 'Active' status cannot be updated with 'Draft'");
		 }
		 eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssn, eorId, employeeTypeId);
		 if(eorEmpMappingDto !=null && CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId())==0  ) {
			 throw new Exception(ApplicationConstants.EOR_MASTERID_NOTMATCHING);			
		 }
		 DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		 Date today = Calendar.getInstance().getTime();
		 String effectiveDate = df.format(today);
		 // when eorEmpMappingDto is not null
	 	 if(eorEmpMappingDto!= null ) {	 		
	 		 // when I9 is not null
	 		 if(i9FormData != null) {
	 			eorEmployeeDataDto.setIsFMSRequest(1);
				eorEmployeeDataDto.setBirthDate(i9FormData.getBirthDate());
				eorEmployeeDataDto.setCitizenStatus(i9FormData.getCitizenStatus());
				eorEmployeeDataDto.setDeleted(i9FormData.getDeleted());
				eorEmployeeDataDto.setEmail(i9FormData.getEmail());
				eorEmployeeDataDto.setEmployeeStatus(i9FormData.getEmployeeStatus());
				eorEmployeeDataDto.setEmployeeType(i9FormData.getEmployeeType());
				eorEmployeeDataDto.setEmployeeTypeId(i9FormData.getEmployeeTypeId());
				eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
				eorEmployeeDataDto.setEorEmployeeMasterId(eorEmpMappingDto.getEorEmployeeMasterId());
				eorEmployeeDataDto.setEorHireDate(i9FormData.getEorHireDate());
				eorEmployeeDataDto.setEorId(eorEmpMappingDto.getEorId());
				eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
				eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
				eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());	
				eorEmployeeDataDto.setGender(i9FormData.getGender());
				eorEmployeeDataDto.setIsCompletedI9Received(i9FormData.getIsCompletedI9Received());
				eorEmployeeDataDto.setNraExpiryDate(i9FormData.getNraExpiryDate());
				eorEmployeeDataDto.setpAddressLine1(i9FormData.getAddressLine1());
				eorEmployeeDataDto.setpAddressLine2(i9FormData.getAddressLine2());
				eorEmployeeDataDto.setpAddressType("P");
				eorEmployeeDataDto.setPayFrequency(i9FormData.getPayFrequency());
				eorEmployeeDataDto.setpCity(i9FormData.getCity());
				eorEmployeeDataDto.setpCountry(i9FormData.getCountry());
				eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
				eorEmployeeDataDto.setPhone1(i9FormData.getPhone1());
				eorEmployeeDataDto.setPhone2(i9FormData.getPhone2());
				eorEmployeeDataDto.setpZip(i9FormData.getZip());
				eorEmployeeDataDto.setpState(i9FormData.getState());
				eorEmployeeDataDto.setSource(i9FormData.getSource());
				eorEmployeeDataDto.setSsn(eorEmpMappingDto.getSsn());
				eorEmployeeDataDto.setUpdateUser(i9FormData.getUpdateUser());
				eorEmployeeDataDto.setPermanentAddressIsLatest(1);
				// AddressId mapping
				eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmpMappingDto.getpEorEmployeeAddressId());
				if(w4FormData !=null) {
					eorEmployeeDataDto.setCurrentW4FederalFilingStatus(w4FormData.getFilingStatus());
					if(i9FormData.getEmployeeTypeId().equals(3)) {
						eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
					}
					eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(w4FormData.getExtraWithholding());
					eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(w4FormData.getIsMultipleJobs());
					eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(w4FormData.getDependentAmounts());
					eorEmployeeDataDto.setCurrentW4FederalOtherIncome(w4FormData.getOtherIncome());
					eorEmployeeDataDto.setCurrentW4FederalDeductions(w4FormData.getDeductions());
					eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(w4FormData.getIsFwtExempt());
					eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(w4FormData.getExemptExpiry());
					eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
					eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
					// W4FedId mapping
					eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((eorEmpMappingDto.getEorEmployeeW4FederalId()));
					eorEmployeeDataDto.setUpdateCount(0);
					if(!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip()))) {
						if(!(eorEmployeeDataDto.getpAddressLine1().equalsIgnoreCase(w4FormData.getAddressLine1()) && 
								eorEmployeeDataDto.getpCity().equalsIgnoreCase(w4FormData.getCity()) && 
								eorEmployeeDataDto.getpState().equalsIgnoreCase(w4FormData.getState())&& 
								eorEmployeeDataDto.getpCountry().equalsIgnoreCase(w4FormData.getCountry()) && 
								eorEmployeeDataDto.getpZip().equalsIgnoreCase(w4FormData.getZip()))) {
									eorEmployeeDataDto.setMailingEorEmployeeAddressId(eorEmpMappingDto.getMailingEorEmployeeAddressId());
									eorEmployeeDataDto.setMailingAddressLine1(w4FormData.getAddressLine1());
									eorEmployeeDataDto.setMailingAddressLine2(w4FormData.getAddressLine2());
									eorEmployeeDataDto.setMailingAddressType("M");
									eorEmployeeDataDto.setMailingCity(w4FormData.getCity());
									eorEmployeeDataDto.setMailingState(w4FormData.getState());
									eorEmployeeDataDto.setMailingCountry(w4FormData.getCountry());
									eorEmployeeDataDto.setMailingZip(w4FormData.getZip());
									eorEmployeeDataDto.setMailingIsMailingActive(1);
									eorEmployeeDataDto.setMailingAddressIsLatest(1);
						}
					}
				}
	 		 }
	 		if(w4FormData !=null && i9FormData == null) {
	 			eorEmployeeDataDto.setIsFMSRequest(1);
	 			eorEmployeeDataDto.setSsn(eorEmpMappingDto.getSsn());
				eorEmployeeDataDto.setBirthDate(eorEmployeeData.getBirthDate());
				eorEmployeeDataDto.setDeleted(0);
				eorEmployeeDataDto.setEorId(eorEmployeeData.getEorId());
				eorEmployeeDataDto.setEmployeeStatus(eorEmployeeData.getEmployeeStatus());
				eorEmployeeDataDto.setEmployeeType(w4FormData.getEmployeeType());
				eorEmployeeDataDto.setEmployeeTypeId(w4FormData.getEmployeeTypeId());
				eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
				eorEmployeeDataDto.setEorEmployeeMasterId(eorEmpMappingDto.getEorEmployeeMasterId());
				eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase());
				eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getMiddleInitial())) ? "" : w4FormData.getMiddleInitial().toUpperCase());
				eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase());	 			
				eorEmployeeDataDto.setCurrentW4FederalFilingStatus(w4FormData.getFilingStatus());
				eorEmployeeDataDto.setIsCompletedI9Received(0);
				eorEmployeeDataDto.setSource(source);
				if(w4FormData.getEmployeeTypeId().equals(3)) {
					eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
				}
				eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(w4FormData.getExtraWithholding());
				eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(w4FormData.getIsMultipleJobs());
				eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(w4FormData.getDependentAmounts());
				eorEmployeeDataDto.setCurrentW4FederalOtherIncome(w4FormData.getOtherIncome());
				eorEmployeeDataDto.setCurrentW4FederalDeductions(w4FormData.getDeductions());
				eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(w4FormData.getIsFwtExempt());
				eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(w4FormData.getExemptExpiry());
				eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
				eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
				// W4FedId mapping
				eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((eorEmpMappingDto.getEorEmployeeW4FederalId()));
				eorEmployeeDataDto.setUpdateCount(0);
				if(!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip()))) {
					eorEmployeeDataDto.setMailingEorEmployeeAddressId(eorEmpMappingDto.getMailingEorEmployeeAddressId());
					eorEmployeeDataDto.setMailingAddressLine1(w4FormData.getAddressLine1());
					eorEmployeeDataDto.setMailingAddressLine2(w4FormData.getAddressLine2());
					eorEmployeeDataDto.setMailingAddressType("M");
					eorEmployeeDataDto.setMailingCity(w4FormData.getCity());
					eorEmployeeDataDto.setMailingState(w4FormData.getState());
					eorEmployeeDataDto.setMailingCountry(w4FormData.getCountry());
					eorEmployeeDataDto.setMailingZip(w4FormData.getZip());
					eorEmployeeDataDto.setMailingIsMailingActive(1);
					eorEmployeeDataDto.setMailingAddressIsLatest(1);					
				}
			}
	 		if (w4FormData == null){	// when W4 is null			
				eorEmployeeDataDto.setCurrentW4FederalFilingStatus(eorEmployeeData.getCurrentW4FederalFilingStatus());
				eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(eorEmployeeData.getCurrentW4FederalExtraWithholding());
				eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(eorEmployeeData.getCurrentW4FederalIsMultipleJobs());
				eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(eorEmployeeData.getCurrentW4FederalDependentAmounts());
				eorEmployeeDataDto.setCurrentW4FederalOtherIncome(eorEmployeeData.getCurrentW4FederalOtherIncome());
				eorEmployeeDataDto.setCurrentW4FederalDeductions(eorEmployeeData.getCurrentW4FederalDeductions());
				eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(eorEmployeeData.getCurrentW4FederalIsFwtExempt());
				eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(eorEmployeeData.getCurrentW4FederalExemptExpiry());
				eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
				eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
				// W4FedId mapping
				eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((eorEmpMappingDto.getEorEmployeeW4FederalId()));
				eorEmployeeDataDto.setUpdateCount(0);
				// MailingId mapping
				if(eorEmployeeData.getMailingZip()!=null) {
					eorEmployeeDataDto.setMailingEorEmployeeAddressId(eorEmpMappingDto.getMailingEorEmployeeAddressId());
					eorEmployeeDataDto.setMailingAddressLine1(eorEmployeeData.getMailingAddressLine1());
					eorEmployeeDataDto.setMailingAddressLine2(eorEmployeeData.getMailingAddressLine2());
					eorEmployeeDataDto.setMailingAddressType("M");
					eorEmployeeDataDto.setMailingCity(eorEmployeeData.getMailingCity());
					eorEmployeeDataDto.setMailingState(eorEmployeeData.getMailingState());
					eorEmployeeDataDto.setMailingCountry(eorEmployeeData.getMailingCountry());
					eorEmployeeDataDto.setMailingZip(eorEmployeeData.getMailingZip());
					eorEmployeeDataDto.setMailingIsMailingActive(1);
					eorEmployeeDataDto.setMailingAddressIsLatest(1);
				}					
			 }
	 		// when W9 is not null
	 		 if(w9FormData != null) {
	 			 if(w9FormData.getEmployeeType().equalsIgnoreCase("CORP") && w9FormData.getEmployeeTypeId() == 2) {
	 				List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeService.getEorEmployeeCorporationById(eorEmployeeData.getEorEmployeeCorporationId());
		 			//EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(w9FormData.getEorEmployeeCorporationDto().getFedId());
		 			
		 			if (eorEmployeeData.getEmployeeType().equalsIgnoreCase("CORP") && !(corporationDtoList.get(0).getFedId().equalsIgnoreCase(w9FormData.getEorEmployeeCorporationDto().getFedId()))) {
		 			  //if existing corp has to be inactivated, call save or update here
		 				eorEmployeeDao.updateExistCorpToInactive(eorEmployeeData.getEorEmployeeCorporationId(), user, eorEmployeeData.getEorEmployeeId());
		 				eorEmployeeDataDto = createW9Employee(w9FormData);
		 				eorEmployeeService.w9EmployeeValidation(eorEmployeeDataDto);
		 				eorEmployeeDataDto = eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
		 				verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
		 				eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn() ,eorEmployeeDataDto.getEorId(),eorEmployeeDataDto.getEmployeeTypeId());
		 				return eorEmpMappingDto;
					}else {
			 			eorEmployeeDataDto.setIsFMSRequest(1);
						eorEmployeeDataDto.setBirthDate(w9FormData.getBirthDate());
						eorEmployeeDataDto.setCitizenStatus(w9FormData.getCitizenStatus());
						eorEmployeeDataDto.setDeleted(w9FormData.getDeleted());
						eorEmployeeDataDto.setEmail(w9FormData.getEmail());
						eorEmployeeDataDto.setEmployeeStatus(w9FormData.getEmployeeStatus());
						eorEmployeeDataDto.setEmployeeType(w9FormData.getEmployeeType());
						eorEmployeeDataDto.setEmployeeTypeId(w9FormData.getEmployeeTypeId());
						eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
						eorEmployeeDataDto.setEorEmployeeMasterId(eorEmpMappingDto.getEorEmployeeMasterId());
						eorEmployeeDataDto.setEorHireDate(effectiveDate);
						eorEmployeeDataDto.setEorId(eorEmpMappingDto.getEorId());
						eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w9FormData.getFirstName())) ? "" : w9FormData.getFirstName().toUpperCase());
						eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w9FormData.getMiddleInitial())) ? "" : w9FormData.getMiddleInitial().toUpperCase());
						eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w9FormData.getLastName())) ? "" : w9FormData.getLastName().toUpperCase());	
						eorEmployeeDataDto.setGender(w9FormData.getGender());
						eorEmployeeDataDto.setpAddressLine1(w9FormData.getAddressLine1());
						eorEmployeeDataDto.setpAddressLine2(w9FormData.getAddressLine2());
						eorEmployeeDataDto.setpAddressType("P");
						eorEmployeeDataDto.setPayFrequency("W");
						eorEmployeeDataDto.setpCity(w9FormData.getCity());
						eorEmployeeDataDto.setpCountry(w9FormData.getCountry());
						eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
						eorEmployeeDataDto.setPhone1(w9FormData.getPhone1());
						eorEmployeeDataDto.setPhone2(w9FormData.getPhone2());
						eorEmployeeDataDto.setpZip(w9FormData.getZip());
						eorEmployeeDataDto.setpState(w9FormData.getState());
						eorEmployeeDataDto.setSource(w9FormData.getSource());
						eorEmployeeDataDto.setSsn(eorEmpMappingDto.getSsn());
						eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
						eorEmployeeDataDto.setPermanentAddressIsLatest(1);
						eorEmployeeDataDto.setIsW9Received(1);
						eorEmployeeDataDto.setLastW9VerifiedDate(effectiveDate);
						eorEmployeeDataDto.setIsCompletedI9Received(0);
						eorEmployeeDataDto.setCorpType(w9FormData.getCorpType());
						EorEmployeeCorporationDto eorEmployeeCorporationDto = new EorEmployeeCorporationDto();
						eorEmployeeCorporationDto.setIsActive(1);
						eorEmployeeCorporationDto.setDeleted(0);
						eorEmployeeCorporationDto.setFedId(w9FormData.getEorEmployeeCorporationDto().getFedId());
						eorEmployeeCorporationDto.setCorpName(w9FormData.getEorEmployeeCorporationDto().getCorpName());
						eorEmployeeCorporationDto.setAddress1(w9FormData.getEorEmployeeCorporationDto().getAddress1());
						eorEmployeeCorporationDto.setAddress2(w9FormData.getEorEmployeeCorporationDto().getAddress2());
						eorEmployeeCorporationDto.setCity(w9FormData.getEorEmployeeCorporationDto().getCity());
						eorEmployeeCorporationDto.setState(w9FormData.getEorEmployeeCorporationDto().getState());
						eorEmployeeCorporationDto.setCountry(w9FormData.getEorEmployeeCorporationDto().getCountry());
						eorEmployeeCorporationDto.setZip(w9FormData.getEorEmployeeCorporationDto().getZip());
						eorEmployeeCorporationDto.setEorEmployeeCorporationStateDtoList(w9FormData.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList());			
						eorEmployeeCorporationDto.setUpdateUser(w9FormData.getUpdateUser());
						eorEmployeeDataDto.setEorEmployeeCorporationDto(eorEmployeeCorporationDto);
						verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
					}
	 			 }else {
		 			 throw new Exception("Invalid W9 Details");
		 		 }	 			
	 		 }
			
	 		String errMsg = "";
			if(i9FormData != null) {
				errMsg = eorEmployeeService.i9EmployeeValidation(eorEmployeeDataDto);
			}
			if(w4FormData !=null) {
				errMsg = eorEmployeeService.w4EmployeeValidation(eorEmployeeDataDto);
			}
			if(w9FormData !=null) {
				errMsg = eorEmployeeService.w9EmployeeValidation(eorEmployeeDataDto);
			}
			if(!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
				throw new Exception(errMsg);
			}
			
			eorEmployeeDataDto.setAlternateEmployeeID(eorEmployeeData.getAlternateEmployeeID());
			eorEmployeeDataDto.setAgentId(eorEmployeeData.getAgentId());
			eorEmployeeDataDto.setAgentName(eorEmployeeData.getAgentName());
			eorEmployeeDataDto.setAgentNum(eorEmployeeData.getAgentNum());
			eorEmployeeDataDto.setIsPayToAgent(eorEmployeeData.getIsPayToAgent());
			eorEmployeeDataDto.setHomeVenue(eorEmployeeData.getHomeVenue());
			eorEmployeeDataDto.setIsExpenseOnSepCheck(eorEmployeeData.getIsExpenseOnSepCheck());
			eorEmployeeDataDto.setCheckMemo(eorEmployeeData.getCheckMemo());
			eorEmployeeDataDto.setWarningMessage(eorEmployeeData.getWarningMessage());
			eorEmployeeDataDto.setHomeDivision(eorEmployeeData.getHomeDivision());
			eorEmployeeDataDto.setHomeDepartment(eorEmployeeData.getHomeDepartment());
			eorEmployeeDataDto.setEthnicity(eorEmployeeData.getEthnicity());
			eorEmployeeDataDto.setIsSsnVerified(eorEmployeeData.getIsSsnVerified());
			eorEmployeeDataDto.setTermDate(eorEmployeeData.getTermDate());
			eorEmployeeDataDto.setPaystubNotificationOptIn(eorEmployeeData.getPaystubNotificationOptIn());
			eorEmployeeDataDto.setIsPaperlessW2OptIn(eorEmployeeData.getIsPaperlessW2OptIn());
			
			if(eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && i9FormData != null && w9FormData == null) {
				eorEmployeeDataDto.setIsCompletedI9Received(0);
			}else if(eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A") && i9FormData != null && w9FormData == null) {
				eorEmployeeDataDto.setIsCompletedI9Received(1);
			}
			try {
				if(i9FormData != null || w9FormData != null) {
					String citizenStatus = validateCitizenStatus(eorEmployeeDataDto);
					eorEmployeeDataDto.setCitizenStatus(citizenStatus);
				}				  
				eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
				String noteMsg = "The Address has been modified in the batch : " + capspayTrackingId;
				noteDto.setParentTable("EOREM");
				noteDto.setParentKey(eorEmpMappingDto.getEorEmployeeId().longValue());
				noteDto.setNote(noteMsg);
				noteDto.setUpdateDatetime(effectiveDate);
				noteDto.setUpdateUser(user);
				noteDto.setDeleted(0);
				saveOrUpdateNote(noteDto);
			}catch(Exception e) {
				String noteMsg = "";
				if(eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")){
					noteMsg = "Not able to geocode address. Please verify for this permanent address |" + eorEmployeeDataDto.getpAddressLine1() + "|" + eorEmployeeDataDto.getpCity() + "|" + eorEmployeeDataDto.getpState() + "|" + eorEmployeeDataDto.getpCountry() + "|" + eorEmployeeDataDto.getpZip() + "|";
					if(eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() == null){
						eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
					}else if(eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
						eorEmployeeDataDto.setpEorEmployeeAddressId(null);
						eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);						
					}
				}
				if(eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
					if(eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null){
						eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
					}				
				}
				noteDto.setParentTable("EOREM");
				noteDto.setParentKey(eorEmpMappingDto.getEorEmployeeId().longValue());
				noteDto.setNote(noteMsg);
				noteDto.setUpdateDatetime(effectiveDate);
				noteDto.setUpdateUser(user);
				noteDto.setDeleted(0);
				saveOrUpdateNote(noteDto);
				eorEmployeeDataDto.setMessage(" Not able to geocode address. Please verify");
				if (eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() != null) {
					this.eorEmployeeDao.updateEorEmployeeCurrentW4Federal(eorEmployeeDataDto.getEorEmployeeId());
					eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId(null);
					eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
				}
			}finally {
				eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
				eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
				return eorEmpMappingDto;
			}					
	 	 }else {
			throw new Exception("Employee Doesn't Exist");
	 	 }						
	 }
	 
	 public EorEmployeeDataDto createW9Employee(W9FormDto w9FormData) throws Exception {
		 logger.info("fmsController -> createW9Employee");
		 EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		 DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		 Date today = Calendar.getInstance().getTime();
		 String effectiveDate = df.format(today);
		 eorEmployeeDataDto.setIsFMSRequest(1);
		 eorEmployeeDataDto.setSsn(w9FormData.getSsn());
		 eorEmployeeDataDto.setBirthDate(w9FormData.getBirthDate());
		 eorEmployeeDataDto.setCitizenStatus(w9FormData.getCitizenStatus());
		 eorEmployeeDataDto.setEmail(w9FormData.getEmail());
		 eorEmployeeDataDto.setPhone1(w9FormData.getPhone1());
		 eorEmployeeDataDto.setPhone2(w9FormData.getPhone2());
		 eorEmployeeDataDto.setEmployeeStatus(w9FormData.getEmployeeStatus());
		 eorEmployeeDataDto.setEmployeeType(w9FormData.getEmployeeType());
		 eorEmployeeDataDto.setEmployeeTypeId(w9FormData.getEmployeeTypeId());
		 eorEmployeeDataDto.setEorHireDate(effectiveDate);
		 eorEmployeeDataDto.setEorId(w9FormData.getEorId());
		 eorEmployeeDataDto.setFirstName(w9FormData.getFirstName().toUpperCase());
		 eorEmployeeDataDto.setMiddleInitial(w9FormData.getMiddleInitial().toUpperCase());
		 eorEmployeeDataDto.setLastName(w9FormData.getLastName().toUpperCase());
		 eorEmployeeDataDto.setGender(w9FormData.getGender());
		 eorEmployeeDataDto.setpAddressLine1(w9FormData.getAddressLine1());
		 eorEmployeeDataDto.setpAddressLine2(w9FormData.getAddressLine2());
		 eorEmployeeDataDto.setpAddressType("P");
		 eorEmployeeDataDto.setPayFrequency("W");
		 eorEmployeeDataDto.setpCity(w9FormData.getCity());
		 eorEmployeeDataDto.setpState(w9FormData.getState());
		 eorEmployeeDataDto.setpCountry(w9FormData.getCountry());
		 eorEmployeeDataDto.setpZip(w9FormData.getZip());
		 eorEmployeeDataDto.setPermanentAddressIsLatest(1);
		 eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
		 eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
		 eorEmployeeDataDto.setIsW9Received(1);
		 eorEmployeeDataDto.setLastW9VerifiedDate(effectiveDate);
		 eorEmployeeDataDto.setIsCompletedI9Received(0);
		 eorEmployeeDataDto.setDeleted(0);
		 //eorEmployeeDataDto.setIsW9Received(null);
		 //eorEmployeeDataDto.setIsW9VerificationSuccess(null);
		 eorEmployeeDataDto.setSource(w9FormData.getSource());
		 eorEmployeeDataDto.setCorpType(w9FormData.getCorpType());
		 EorEmployeeCorporationDto eorEmployeeCorporationDto = new EorEmployeeCorporationDto();
		 eorEmployeeCorporationDto.setIsActive(1);
		 eorEmployeeCorporationDto.setDeleted(0);
		 eorEmployeeCorporationDto.setFedId(w9FormData.getEorEmployeeCorporationDto().getFedId());
		 eorEmployeeCorporationDto.setCorpName(w9FormData.getEorEmployeeCorporationDto().getCorpName());
		 eorEmployeeCorporationDto.setAddress1(w9FormData.getEorEmployeeCorporationDto().getAddress1());
		 eorEmployeeCorporationDto.setAddress2(w9FormData.getEorEmployeeCorporationDto().getAddress2());
		 eorEmployeeCorporationDto.setCity(w9FormData.getEorEmployeeCorporationDto().getCity());
		 eorEmployeeCorporationDto.setState(w9FormData.getEorEmployeeCorporationDto().getState());
		 eorEmployeeCorporationDto.setCountry(w9FormData.getEorEmployeeCorporationDto().getCountry());
		 eorEmployeeCorporationDto.setZip(w9FormData.getEorEmployeeCorporationDto().getZip());
		 eorEmployeeCorporationDto.setEorEmployeeCorporationStateDtoList(w9FormData.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList());			
		 eorEmployeeCorporationDto.setUpdateUser(w9FormData.getUpdateUser());
		 eorEmployeeDataDto.setEorEmployeeCorporationDto(eorEmployeeCorporationDto);
			 
		 return eorEmployeeDataDto;
	 }
	 
	 public String validateCitizenStatus(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		 
		String citizenStatus = eorEmployeeDao.getCitizenStatusByMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
		if(citizenStatus.equalsIgnoreCase("C")) {
			return citizenStatus;
		}else if(citizenStatus.equalsIgnoreCase("G") && eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C")) {
			return eorEmployeeDataDto.getCitizenStatus();
		}else if(citizenStatus.equalsIgnoreCase("G") && !eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C")) {
			return citizenStatus;
		}else if(citizenStatus.equalsIgnoreCase("A") && eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
			return citizenStatus;
		}else if(citizenStatus.equalsIgnoreCase("A") && !eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
			return eorEmployeeDataDto.getCitizenStatus();
		}else if(citizenStatus.equalsIgnoreCase("N")) {
			return eorEmployeeDataDto.getCitizenStatus();
		}else {
			return eorEmployeeDataDto.getCitizenStatus();
		}	 
	 }
} 
