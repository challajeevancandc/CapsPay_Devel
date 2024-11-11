package com.capspay.controller.eor;

import java.util.ArrayList;
import java.util.List;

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
import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.eor.CnCAddressDto;
import com.capspay.dto.eor.EorEmployeeClientDto;
import com.capspay.dto.eor.EorEmployeeClientRehireDto;
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeCorporationStateDto;
import com.capspay.dto.eor.EorEmployeeCustomerNumDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.EorEmployeeDeleteResultDto;
import com.capspay.dto.eor.EorEmployeeDirectDepositDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.EorEmployeeEmergencyContactDto;
import com.capspay.dto.eor.EorEmployeeGarnishmentDto;
import com.capspay.dto.eor.EorEmployeeHeadTaxOptOutDto;
import com.capspay.dto.eor.EorEmployeeI9Dto;
import com.capspay.dto.eor.EorEmployeeMinorTrustFundDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;
import com.capspay.dto.eor.GarnishmentTypeDto;
import com.capspay.dto.eor.MinorTrustFundComboDto;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * EOR controller
 * 
 * @author svangara
 * 
 */

@RestController
public class EorEmployeeController extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(EorEmployeeController.class);

    @Autowired
    private EorEmployeeService eorEmployeeService;
    
    @Autowired
	EorEmployeeDao eorEmployeeDao;

    @RequestMapping(value = "/eorEmployeeController/getEorEmpolyeeSearchList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId, String searchType, String sscn, String lastName, Integer employeeId, String phone, String corporation, String corporationFedId, String firstName, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("EorEmployeeController -> getEorEmpolyeeSearchList");
		try {
			sscn = escapeHtml(sscn);
			firstName = escapeHtml(firstName);
			lastName = escapeHtml(lastName);
			sortDirection = escapeHtml(sortDirection);
			sortColumn = escapeHtml(sortColumn);
			filter = escapeHtml(filter);			
			corporation = escapeHtml(corporation);
			corporationFedId = escapeHtml(corporationFedId);
			phone = escapeHtml(phone);
			searchType = escapeHtml(searchType);
			List<EorEmployeeDto> eorEmployeeDto = eorEmployeeService.getEorEmpolyeeSearchList(eorId, searchType, sscn, lastName, employeeId, phone, corporation, corporationFedId, firstName, page, startIndex, pageSize, sortColumn, sortDirection, filter);
			return eorEmployeeDto;
		} catch (Exception e) {
			throw e;
		}
	} 

    /**
     * get all Eor employee search list
     * 
     * @return
     */
    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeSearchByParams", method = RequestMethod.GET,headers = "Accept=application/json")
    public @ResponseBody
	ResponseList<List<EorEmployeeSearchDto>> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, Integer clientId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeSearchByParams");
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
			if (!employeeSearchList.isEmpty()) {
			eorEmployeeSearchDto = employeeSearchList.get(employeeSearchList.size() - 1);
			employeeSearchList.remove(employeeSearchList.size() - 1);
			totalRecords = eorEmployeeSearchDto.getTotalCount();
			}

			ResponseList<List<EorEmployeeSearchDto>> responseEorEmployeeList = new ResponseList<List<EorEmployeeSearchDto>>(employeeSearchList, totalRecords, null);
			return responseEorEmployeeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return new ResponseList<List<EorEmployeeSearchDto>>(null, 0, null);
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeExternalSearch", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
    public List<EorEmployeeSearchDto> getEorEmployeeExternalSearch(Integer eorId, Integer clientId, String SSCN) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeExternalSearch");
		try {
			SSCN = escapeHtml(SSCN);
			List<EorEmployeeSearchDto> employeeSearchList = new ArrayList<EorEmployeeSearchDto>();
			employeeSearchList = eorEmployeeService.getEorEmployeeExternalSearch(eorId, clientId, SSCN);
			return employeeSearchList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeDataDetails", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeDataDetails");
		try {
			List<EorEmployeeDataDto> eorEmployeeDataDto = eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId);
			if(eorEmployeeDataDto.get(0).getLastW9VerifiedDate() == null || eorEmployeeDataDto.get(0).getLastW9VerifiedDate().isEmpty()) {
				eorEmployeeDataDto.get(0).setLastW9VerifiedDate(null);
			}
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeClientRehireList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeClientRehireList");
		try {
			List<EorEmployeeClientRehireDto> eorEmployeeClientRehireList = eorEmployeeService.getEorEmployeeClientRehireList(eorId, clientId, eorEmployeeId);
			return eorEmployeeClientRehireList;
		} catch (Exception e) {
			throw e;
		}
	}

    /**
     * For adding/Updating/Deleting(means just update deleted column)
     * eo_eor_employee(Eor employee) table data
     * 
     */
    @RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveOrUpdateEorEmployeeData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeData");
		try {
			if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()) != 0){
				String eorData=ApplicationConstants.EMPTY_STRING;
				EorEmployeeDataDto eorDataObj = new EorEmployeeDataDto();
                BeanUtils.copyProperties(eorEmployeeDataDto, eorDataObj);
				eorDataObj.setEorEmployeeCorporationDto(null);
				eorDataObj.setEorEmployeeEmergencyContactDto(null);
				ObjectMapper mapper = new ObjectMapper();
			    eorData=mapper.writeValueAsString(eorDataObj);
				
			    Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.EOR_TAB);
				
				if(isValidUser == 0)
					throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
				}
			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/deleteEorEmployeeData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDeleteResultDto deleteEorEmployeeData(Integer eorEmployeeId, Integer updateCount, Integer updateUser) throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeData");
		try {
			EorEmployeeDeleteResultDto eorEmployeeDeleteResultDto = new EorEmployeeDeleteResultDto();
			eorEmployeeDeleteResultDto = this.eorEmployeeService.deleteEorEmployeeData(eorEmployeeId, updateCount, updateUser);
			return eorEmployeeDeleteResultDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeClientByEorEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeClientDto> getEorEmployeeClientByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeClientByEorEmployeeId");
		try {
			List<EorEmployeeClientDto> eorEmployeeClientList = eorEmployeeService.getEorEmployeeClientByEorEmployeeId(eorEmployeeId);
			return eorEmployeeClientList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeDeductionByEorEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeDeductionDto> getEorEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeDeductionByEorEmployeeId");
		try {
			List<EorEmployeeDeductionDto> eorEmployeeDeductionList = eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(eorEmployeeId);
			return eorEmployeeDeductionList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDeductionDto saveOrUpdateEorEmployeeDeduction(@RequestBody EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeDeduction");
    	try {

    		if(CommonUtil.nullCheck(eorEmployeeDeductionDto.getEorEmployeeId()) != 0){
    					String eorData=ApplicationConstants.EMPTY_STRING;
    					EorEmployeeDeductionDto eorDataObj = eorEmployeeDeductionDto;
    					
    					ObjectMapper mapper = new ObjectMapper();
    				    eorData=mapper.writeValueAsString(eorDataObj);
    					
    				    Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.DED_TAB);
    				   
    					
    					if(isValidUser == 0)
    						throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
    					}
			eorEmployeeDeductionDto = encodeClass(EorEmployeeDeductionDto.class, eorEmployeeDeductionDto);
			if(CommonUtil.nullCheck(eorEmployeeDeductionDto.getDeleted()) == 1) {
				Integer deductionInUse = this.eorEmployeeService.checkDeductionInUse(eorEmployeeDeductionDto);
				if (CommonUtil.nullCheck(deductionInUse) == 1) {
					throw new Exception(ApplicationConstants.CHECK_DED_IN_USE);
				}
			}
			eorEmployeeDeductionDto = this.eorEmployeeService.saveOrUpdateEorEmployeeDeduction(eorEmployeeDeductionDto);
			return eorEmployeeDeductionDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeDirectDepositListByEorEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeDirectDepositDto> getEorEmployeeDirectDepositListByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeDirectDepositListByEorEmployeeId");
		try {
			List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositList = eorEmployeeService.getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId);
			return eorEmployeeDirectDepositList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeDirectDeposit", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	List<EorEmployeeDirectDepositDto> saveOrUpdateEorEmployeeDirectDeposit(@RequestBody List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeDirectDeposit");
    	try {

    		if(CommonUtil.nullCheck(eorEmployeeDirectDepositDto.get(0).getEorEmployeeId()) != 0){
    					String eorData=ApplicationConstants.EMPTY_STRING;
    					EorEmployeeDirectDepositDto eorDataObj = eorEmployeeDirectDepositDto.get(0);
    					
    					ObjectMapper mapper = new ObjectMapper();
    				    eorData=mapper.writeValueAsString(eorDataObj);
    					
    				    Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.DD_TAB);
    					
    					if(isValidUser == 0)
    						throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
    					}
			eorEmployeeDirectDepositDto = encodeClassList(new TypeReference<List<EorEmployeeDirectDepositDto>>(){}, eorEmployeeDirectDepositDto);
			eorEmployeeDirectDepositDto = this.eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDepositDto);
			return eorEmployeeDirectDepositDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/checkDirectDepositBankAccountExistOrNot", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public String checkDirectDepositBankAccountExistOrNot(Integer eorEmployeePaymentId, String bankAccount,String sscnNumber) throws Exception {
		logger.info("EorEmployeeController -> checkDirectDepositBankAccountExistOrNot");
		try {
			bankAccount = escapeHtml(bankAccount);
			sscnNumber = escapeHtml(sscnNumber);
			String ssn = eorEmployeeService.checkDirectDepositBankAccountExistOrNot(eorEmployeePaymentId, bankAccount, sscnNumber);
			return ssn;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getGarnishmentTypeCombo", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<GarnishmentTypeDto> getGarnishmentTypeCombo() throws Exception {
		logger.info("EorEmployeeController -> getGarnishmentTypeCombo");
		try {
			List<GarnishmentTypeDto> garnishmentTypeDto = eorEmployeeService.getGarnishmentTypeCombo();
			return garnishmentTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/getDocumentsList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
    public List<EorEmployeeI9DocumentCombo> getDocumentsList(String  listType) throws Exception {
		logger.info("EorEmployeeController -> getDocumentsList");
		try {
			listType = escapeHtml(listType);
			List<EorEmployeeI9DocumentCombo> eorEmployeeDeductionList = eorEmployeeService.getDocumentsList(listType);
			return eorEmployeeDeductionList;
		} catch (Exception e) {
			throw e;
		}
    }

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeGarnishmentListByEorEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeGarnishmentDto> getEorEmployeeGarnishmentListByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeGarnishmentListByEorEmployeeId");
		try {
			List<EorEmployeeGarnishmentDto> eorEmployeeGarnishmentList = eorEmployeeService.getEorEmployeeGarnishmentListByEorEmployeeId(eorEmployeeId);
			return eorEmployeeGarnishmentList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeGarnishment", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeGarnishmentDto saveOrUpdateEorEmployeeGarnishment(@RequestBody EorEmployeeGarnishmentDto eorEmployeeGarnishmentDto) throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeGarnishment");
		try {

			if(CommonUtil.nullCheck(eorEmployeeGarnishmentDto.getEorEmployeeId()) != 0){
						String eorData=ApplicationConstants.EMPTY_STRING;
						EorEmployeeGarnishmentDto eorDataObj = eorEmployeeGarnishmentDto;
						
						ObjectMapper mapper = new ObjectMapper();
					    eorData=mapper.writeValueAsString(eorDataObj);
						
					    Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.GRNT_TAB);
						
						if(isValidUser == 0)
							throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
						}
						Integer isGarnishmentExist = eorEmployeeService.getIsGarnishmentExist(CommonUtil.nullCheck(eorEmployeeGarnishmentDto.getEorEmployeeGarnishmentId()));
						if(CommonUtil.nullCheck(isGarnishmentExist)==1  && CommonUtil.nullCheck(eorEmployeeGarnishmentDto.getDeleted())==1){
							throw new Exception("This garnishment is in use and cannot be deleted, please use expiration date instead");
						}

			eorEmployeeGarnishmentDto = encodeClass(EorEmployeeGarnishmentDto.class, eorEmployeeGarnishmentDto);
			eorEmployeeGarnishmentDto = this.eorEmployeeService.saveOrUpdateEorEmployeeGarnishment(eorEmployeeGarnishmentDto);
			return eorEmployeeGarnishmentDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeMinorTrustFundListByEorEmployeeId", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeMinorTrustFundDto> getEorEmployeeMinorTrustFundListByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeMinorTrustFundListByEorEmployeeId");
		try {
			List<EorEmployeeMinorTrustFundDto> eorEmployeeMinorTrustFundList = eorEmployeeService.getEorEmployeeMinorTrustFundListByEorEmployeeId(eorEmployeeId);
			return eorEmployeeMinorTrustFundList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeMinorTrustFund", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	EorEmployeeMinorTrustFundDto saveOrUpdateEorEmployeeMinorTrustFund(@RequestBody EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto)
			throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeMinorTrustFund");
		try {

			if(CommonUtil.nullCheck(eorEmployeeMinorTrustFundDto.getEorEmployeeId()) != 0){
						String eorData=ApplicationConstants.EMPTY_STRING;
						EorEmployeeMinorTrustFundDto eorDataObj = eorEmployeeMinorTrustFundDto;
						
						ObjectMapper mapper = new ObjectMapper();
					    eorData=mapper.writeValueAsString(eorDataObj);
						
					    Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.TF_TAB);
						
						if(isValidUser == 0)
							throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
						}
			eorEmployeeMinorTrustFundDto = encodeClass(EorEmployeeMinorTrustFundDto.class, eorEmployeeMinorTrustFundDto);
			eorEmployeeMinorTrustFundDto = this.eorEmployeeService
					.saveOrUpdateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
			return eorEmployeeMinorTrustFundDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getMinorTrustComboList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<MinorTrustFundComboDto> getMinorTrustComboList() throws Exception {
		logger.info("EorEmployeeController -> getMinorTrustComboList");
		try {
			List<MinorTrustFundComboDto> minorTrustFundComboList = eorEmployeeService.getMinorTrustComboList();
			return minorTrustFundComboList;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/checkMinorTrustFundBankAccountExistOrNot", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public String checkMinorTrustFundBankAccountExistOrNot(Integer eorEmployeeMinorTrustFundId, String bankAccount, String sscnNumber) throws Exception {
		logger.info("EorEmployeeController -> checkMinorTrustFundBankAccountExistOrNot");
		try {
			bankAccount = escapeHtml(bankAccount);
			sscnNumber = escapeHtml(sscnNumber);
			String ssn = eorEmployeeService.checkMinorTrustFundBankAccountExistOrNot(eorEmployeeMinorTrustFundId, bankAccount, sscnNumber);
			return ssn;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeCorporationById", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeCorporationDto> getEorEmployeeCorporationById(Integer eorEmployeeCorporationId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeCorpById");
		try {
			List<EorEmployeeCorporationDto> eorEmployeeCorporationList = eorEmployeeService.getEorEmployeeCorporationById(eorEmployeeCorporationId);
			return eorEmployeeCorporationList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeCorporationStateListById", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateListById(Integer eorEmployeeCorporationId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeCorporationStateListById");
		try {
			List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateList = eorEmployeeService.getEorEmployeeCorporationStateListById(eorEmployeeCorporationId);
			return eorEmployeeCorporationStateList;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getW4StateComboList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<StateW4ComboDto> getW4StateComboList(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getW4StateList");
		try {
			List<StateW4ComboDto> stateW4ComboDto = eorEmployeeService.getW4StateComboList(eorEmployeeId);
			return stateW4ComboDto;
		} catch (Exception e) {
			throw e;
		}
	}

    @RequestMapping(value = "/eorEmployeeController/getW4StateParamsList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getW4StateList");
		try {
			state = escapeHtml(state);
			effectiveDate = escapeHtml(effectiveDate);
			List<EorEmployeeW4StateParamDto> stateW4ParamList = eorEmployeeService.getW4StateParamsList(state, effectiveDate, eorEmployeeId);
			return stateW4ParamList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeW4State", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<EorEmployeeW4StateParamDto> saveOrUpdateEorEmployeeW4State(@RequestBody List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception {
		logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeW4State");
		try {

			if(CommonUtil.nullCheck(eorEmployeeW4StateList.get(0).getEorEmployeeId()) != 0){
						String eorData=ApplicationConstants.EMPTY_STRING;
						EorEmployeeW4StateParamDto eorDataObj = eorEmployeeW4StateList.get(0);
						
						ObjectMapper mapper = new ObjectMapper();
					    eorData=mapper.writeValueAsString(eorDataObj);
						
					    Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.SW4_TAB);
						
						if(isValidUser == 0)
							throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
						}
					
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

    @RequestMapping(value = "/eorEmployeeController/fetchEorEmployeeCorpDataByFEIN", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public EorEmployeeCorporationDto fetchEorEmployeeCorpDataByFEIN(String fein) throws Exception {
		logger.info("EorEmployeeController -> fetchEorEmployeeCorpDataByFEIN");
		try {
			fein = escapeHtml(fein);
			EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(fein);
			return corporationDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/getEmployeeI9List", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public EorEmployeeI9Dto getEmployeeI9List(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEmployeeI9List");
		try {
			EorEmployeeI9Dto eorEmployeeI9Dto = eorEmployeeService.getEmployeeI9List(eorEmployeeId);
			return eorEmployeeI9Dto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/getEmployeeEmergencyContactList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public EorEmployeeEmergencyContactDto getEmployeeEmergencyContactList(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEmployeeEmergencyContactList");
		try {
			EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto = eorEmployeeService.getEmployeeEmergencyContactList(eorEmployeeId);
			return eorEmployeeEmergencyContactDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeHeadTaxOptOutList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<EorEmployeeHeadTaxOptOutDto> getEorEmployeeHeadTaxOptOutList(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeHeadTaxOptOutList");
		try {
			List<EorEmployeeHeadTaxOptOutDto> eorEmployeeHeadTaxOptOutDtoList = eorEmployeeService.getEorEmployeeHeadTaxOptOutList(eorEmployeeId);
			return eorEmployeeHeadTaxOptOutDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployeeHeadTaxOptOut", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeHeadTaxOptOutDto saveOrUpdateEorEmployeeHeadTaxOptOut(@RequestBody EorEmployeeHeadTaxOptOutDto eorEmployeeHeadTaxOptOutDto) throws Exception {
    	logger.info("EorEmployeeController -> saveOrUpdateEorEmployeeHeadTaxOptOut");
    	try {
			eorEmployeeHeadTaxOptOutDto = encodeClass(EorEmployeeHeadTaxOptOutDto.class, eorEmployeeHeadTaxOptOutDto);
			eorEmployeeHeadTaxOptOutDto = this.eorEmployeeService.saveOrUpdateEorEmployeeHeadTaxOptOut(eorEmployeeHeadTaxOptOutDto);
			return eorEmployeeHeadTaxOptOutDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @RequestMapping(value = "/eorEmployeeController/getPSDCode", method = RequestMethod.POST,headers = "Accept=application/json")
    public @ResponseBody
    CnCAddressDto getPSDCode(@RequestBody CnCAddressDto cncAddressDto) throws Exception {
    	logger.info("EorEmployeeController -> getPSDCode");
		try {
			cncAddressDto = encodeClass(CnCAddressDto.class, cncAddressDto);
			cncAddressDto = this.eorEmployeeService.getPSDcode(cncAddressDto);
			return cncAddressDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    public void setEorEmployeeService(EorEmployeeService eorEmployeeService) {
    	this.eorEmployeeService = eorEmployeeService;
    }

    @RequestMapping(value = "/eorEmployeeController/getEorEmployeeCustomerNum", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List <EorEmployeeCustomerNumDto> getEorEmployeeCustomerNum(Integer eorId, String customNum) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeCustomerNum");
		customNum = escapeHtml(customNum);
		List<EorEmployeeCustomerNumDto> eorEmployeeCustomerNum = new ArrayList<EorEmployeeCustomerNumDto>();
		try {
			eorEmployeeCustomerNum = this.eorEmployeeService.getEorEmployeeCustomerNum(eorId, customNum);
		} catch (Exception e) {
			throw e;
		}
		return eorEmployeeCustomerNum;
	}
    
    @RequestMapping(value = "/eorEmployeeController/getW4InfoDataDetails", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public EorEmployeeDataDto getW4InfoDataDetails(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeController -> getEorEmployeeDataDetails");
		try {
			EorEmployeeDataDto w4InfoDataDto = eorEmployeeDao.getW4InfoDataDetails(eorEmployeeId);
			return w4InfoDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
}
