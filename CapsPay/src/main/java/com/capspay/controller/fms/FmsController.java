package com.capspay.controller.fms;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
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
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.EorEmployeeDirectDepositDto;
import com.capspay.dto.eor.EorEmployeeMinorTrustFundDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class FmsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FmsController.class);
	
	@Autowired
    private EorEmployeeService eorEmployeeService;
		
	@RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		try {
			logger.info("FmsController -> saveEorEmployeeDraftData");
			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeDraftData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDirectDeposit", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	String saveOrUpdateEorEmployeeDirectDeposit(@RequestBody List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
		try {
			logger.info("FmsController -> saveOrUpdateEorEmployeeDirectDeposit");
			
			String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
			
			String errorMessage = null;
						
			List<EorEmployeeDirectDepositDto> sortEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
			for (EorEmployeeDirectDepositDto ddSortDto : eorEmployeeDirectDepositDto) {
				if (ddSortDto.getDeleted() == 0) {
					sortEorEmployeeDirectDepositList.add(ddSortDto);
				}
			}
			
			//deleting all the DD records
			eorEmployeeService.deleteEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto.get(0));
			
			if (!sortEorEmployeeDirectDepositList.isEmpty()) {
				if (sortEorEmployeeDirectDepositList.size() > 3) {
					throw new Exception("Fail, CapsPay cannot allowed to save more than 3 order of payrments");
				}
				List<EorEmployeeDirectDepositDto> eorEmployeeDDDetails = eorEmployeeService.getEorEmployeeDDDetailsBySSN(ssn);
				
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
					errorMessage = "Direct Deposit information updated successfully";
				} else {
					throw new Exception("Fail, Employee with SSN "+ssn.replace(ssn.substring(0, 5), "XXX-XX-")+" not found");
				}
			} else {
				errorMessage = "Direct Deposit information updated successfully";
			}
			return errorMessage;
		} catch (Exception e) {
			throw e;
		}
	}
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveOrUpdateEorEmployeeData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		try {
			logger.info("FMSController -> saveOrUpdateEorEmployeeData");
			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			//eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);
			
			if(eorEmployeeDataDto.getEorEmployeeCorporationDto()!= null && eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId() != null) {
				EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
				if(corporationDto != null && corporationDto.getMessage() != null) {
					throw new Exception(corporationDto.getMessage());
				}
				else if(corporationDto != null){
					eorEmployeeDataDto.setEorEmployeeCorporationDto(corporationDto);
				}
			}
			eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeW4State", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<EorEmployeeW4StateParamDto> saveOrUpdateEorEmployeeW4State(@RequestBody List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception {
		
		try {
			logger.info("FMSController -> saveOrUpdateEorEmployeeW4State");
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
		try {
			logger.info("FMSController -> saveOrUpdateEorEmployeeDeduction");
			String errorMessage = null;
			//this.eorEmployeeService.validateEorEmployeeDeductions(eorEmployeeDeductionDto); 
			eorEmployeeDeductionDto = encodeClass(EorEmployeeDeductionDto.class, eorEmployeeDeductionDto);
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
		try {
			logger.info("FmsController -> saveOrUpdateEorEmployeeDD");
			String errorMessage = null;
				if(eorEmployeeDirectDepositDto.isEmpty()|| eorEmployeeDirectDepositDto.size() == 0) {
					errorMessage="At Least one order of payment must be added to save Direct Deposit ";
					return errorMessage;
				} 
			
			for (EorEmployeeDirectDepositDto ddSortDto : eorEmployeeDirectDepositDto) {
				//this.eorEmployeeService.validateEorEmployeeDirectDepositData(ddSortDto);
				String sscn = eorEmployeeService.checkDirectDepositBankAccountExistOrNot(ddSortDto.getEorEmployeePaymentId(), ddSortDto.getBankAccount(), ddSortDto.getSsn());
				if (!StringUtils.isEmpty(sscn)) {
					errorMessage="Bank Account is already used with another SSN"+sscn.replace(sscn.substring(0, 5), "XXX-XX-");
					return errorMessage;
				}
			}
			
			
			String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
									
			List<EorEmployeeDirectDepositDto> sortEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
			for (EorEmployeeDirectDepositDto ddSortDto : eorEmployeeDirectDepositDto) {
				if (ddSortDto.getDeleted() == 0) {
					sortEorEmployeeDirectDepositList.add(ddSortDto);
				}
			}
			
			//deleting all the DD records
			eorEmployeeService.deleteEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto.get(0));
			
			if (!sortEorEmployeeDirectDepositList.isEmpty()) {
				if (sortEorEmployeeDirectDepositList.size() > 3) {
					throw new Exception("Fail, CapsPay cannot allowed to save more than 3 order of payrments");
				}
				List<EorEmployeeDirectDepositDto> eorEmployeeDDDetails = eorEmployeeService.getAllEorEmployeeDDDetailsBySSN(ssn);
				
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
						String splitBy = sortEorEmployeeDirectDepositList.get(0).getSplitBy();
						for (int i = 0; i < sortEorEmployeeDirectDepositList.size(); i++) {
							EorEmployeeDirectDepositDto eorEmployeeDirectDeposit = new EorEmployeeDirectDepositDto();
							BeanUtils.copyProperties(sortEorEmployeeDirectDepositList.get(i), eorEmployeeDirectDeposit);
							if(!(splitBy.equalsIgnoreCase(eorEmployeeDirectDeposit.getSplitBy()))) {
								throw new Exception("Only one method can be used to divide payments. Please select all Flat or all Percentage splits");
							}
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
						if(splitBy.equals("F")) {
							if ((sortEorEmployeeDirectDepositList.size() == 1 && eorEmployeeDirectDepositDto.get(0).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
									||(sortEorEmployeeDirectDepositList.size() == 2 && eorEmployeeDirectDepositDto.get(1).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
									||(sortEorEmployeeDirectDepositList.size() == 3 && eorEmployeeDirectDepositDto.get(2).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)) {
								throw new Exception("Payment Error, The last payment must accept the available balance. Please indicate $0.00 amount for the last payment.");
							}
						}
					}
					
					eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(fmsEorEmployeeDirectDepositList);
					errorMessage = "Direct Deposit information updated successfully";
				} else {
					throw new Exception("Fail, Employee with SSN "+ssn.replace(ssn.substring(0, 5), "XXX-XX-")+" not found");
				}
			} else {
				errorMessage = "Direct Deposit information updated successfully";
			}
			return errorMessage;
					
		} catch (Exception e) {
			throw e;
		}
	}
	 @RequestMapping(value = "/fmsController/getEorEmployeeSearchByParams", method = RequestMethod.GET)
	    public @ResponseBody
		ResponseList<List<EorEmployeeSearchDto>> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection) throws Exception {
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
				employeeSearchList = eorEmployeeService.getEorEmployeeSearchByParams(eorId, searchType, searchBy, page, startIndex, pageSize, sortColumn, sortDirection);
				eorEmployeeSearchDto = employeeSearchList.get(employeeSearchList.size() - 1);
				employeeSearchList.remove(employeeSearchList.size() - 1);
				totalRecords = eorEmployeeSearchDto.getTotalCount();
				ResponseList<List<EorEmployeeSearchDto>> responseEorEmployeeList = new ResponseList<List<EorEmployeeSearchDto>>(employeeSearchList, totalRecords, null);
				return responseEorEmployeeList;
			} catch (Exception e) {
				e.printStackTrace();
				return new ResponseList<List<EorEmployeeSearchDto>>(null, 0, null);
			}
		}
	 
	 @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeMinorTrustFund", method = RequestMethod.POST, headers = "Accept=application/json")
		public @ResponseBody
		EorEmployeeMinorTrustFundDto saveOrUpdateEorEmployeeMinorTrustFund(@RequestBody EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto)
				throws Exception {
			try {
				logger.info("FMS Controller -> saveOrUpdateEorEmployeeMinorTrustFund");
				eorEmployeeMinorTrustFundDto = encodeClass(EorEmployeeMinorTrustFundDto.class, eorEmployeeMinorTrustFundDto);
				eorEmployeeService.validateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
				eorEmployeeMinorTrustFundDto = this.eorEmployeeService
						.saveOrUpdateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
				return eorEmployeeMinorTrustFundDto;
			} catch (Exception e) {
				throw e;
			}
		}
}