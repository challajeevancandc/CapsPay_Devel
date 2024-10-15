package com.capspay.service.eor;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.eor.CnCAddressDto;
import com.capspay.dto.eor.EorEmployeeAlternateClientDto;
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
import com.capspay.dto.eor.EorEmployeeMappingDataDto;
import com.capspay.dto.eor.EorEmployeeMinorTrustFundDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;
import com.capspay.dto.eor.FMSW4StateParamDto;
import com.capspay.dto.eor.GarnishmentTypeDto;
import com.capspay.dto.eor.MinorTrustFundComboDto;
import com.capspay.dto.eor.OnboardingDirectDepositDetailsDto;
import com.capspay.dto.eor.OnboardingEmployeeDirectDepositFormDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.eor.EorEmployeeClientRehire;
import com.capspay.model.eor.EorEmployeeMailingAddress;

public interface EorEmployeeService {

	List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection, String filter)
			throws Exception;
	
	List<EorEmployeeSearchDto> getEorEmployeeSearchByParams(Integer eorId,
			String searchType, String searchBy, Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection, Integer clientId) throws Exception;

	List<EorEmployeeSearchDto> getEorEmployeeExternalSearch(Integer eorId, Integer clientId, String SSN) throws Exception;
	
	List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId) throws Exception;
	
	List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId) throws Exception;
	
	EorEmployeeDataDto saveOrUpdateEorEmployeeData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
	
	EorEmployeeDeleteResultDto deleteEorEmployeeData(Integer eorEmployeeId, Integer updateCount, Integer updateUser) throws Exception;
	
	List<EorEmployeeClientDto> getEorEmployeeClientByEorEmployeeId(Integer eorEmployeeId) throws Exception;
	
	List<EorEmployeeDeductionDto> getEorEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId) throws Exception;
	
	EorEmployeeDeductionDto saveOrUpdateEorEmployeeDeduction(EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception;
	
	EorEmployeeDeductionDto saveOrUpdateEorEmployeeDeduction(EorEmployeeDeductionDto eorEmployeeDeductionDto, boolean skipConcurrencyCheck) throws Exception;
	
	List<EorEmployeeDirectDepositDto> getEorEmployeeDirectDepositListByEorEmployeeId(Integer eorEmployeeId) throws Exception;
	
	List<EorEmployeeDirectDepositDto> saveOrUpdateEorEmployeeDirectDeposit(List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception;
	
	String checkDirectDepositBankAccountExistOrNot(Integer eorEmployeePaymentId, String bankAccount, String ssnNumber) throws Exception;
	
	List<GarnishmentTypeDto> getGarnishmentTypeCombo() throws Exception;
	
	List<EorEmployeeGarnishmentDto> getEorEmployeeGarnishmentListByEorEmployeeId(Integer eorEmployeeId) throws Exception;
	
	EorEmployeeGarnishmentDto saveOrUpdateEorEmployeeGarnishment(EorEmployeeGarnishmentDto eorEmployeeGarnishmentDto) throws Exception;
	
	List<EorEmployeeMinorTrustFundDto> getEorEmployeeMinorTrustFundListByEorEmployeeId(Integer eorEmployeeId) throws Exception;
	
	EorEmployeeMinorTrustFundDto saveOrUpdateEorEmployeeMinorTrustFund(EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto) throws Exception;
	
	List<MinorTrustFundComboDto> getMinorTrustComboList() throws Exception;
	
	List<EorEmployeeCorporationDto> getEorEmployeeCorporationById(Integer eorEmployeeCorporationId) throws Exception;
	
	List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateListById(Integer eorEmployeeCorporationId) throws Exception;
	
	List<StateW4ComboDto> getW4StateComboList(Integer eorEmployeeId) throws Exception;
	
	List<EorEmployeeW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId) throws Exception;
	
	List<EorEmployeeW4StateParamDto> saveOrUpdateEorEmployeeW4State(List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception;
	
	EorEmployeeCorporationDto fetchEorEmployeeCorpDataByFEIN(String fein) throws Exception;
	
	EorEmployeeMappingDataDto getEorEmployeeMappingData(String ssn,Integer eorId,Integer employeeTypeId)throws Exception;
	
	List<EorEmployeeI9DocumentCombo> getDocumentsList(String listType) throws Exception;
	
	EorEmployeeI9Dto getEmployeeI9List(Integer eorEmployeeId) throws Exception;

	List<EorEmployeeDto> getPossibleEorEmployeeMatchList(String firstName, String lastName, String ssn, int eorId);
	
	List<EorEmployeeHeadTaxOptOutDto> getEorEmployeeHeadTaxOptOutList(Integer eorEmployeeId) throws Exception;
	
	EorEmployeeHeadTaxOptOutDto saveOrUpdateEorEmployeeHeadTaxOptOut(EorEmployeeHeadTaxOptOutDto eorEmployeeHeadTaxOptOutDto) throws Exception;

	CnCAddressDto getPSDcode(CnCAddressDto cncAddressDto) throws Exception;

	EorEmployeeEmergencyContactDto getEmployeeEmergencyContactList(Integer eorEmployeeId) throws Exception;

	EorEmployeeDataDto saveEorEmployeeDraftData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;

	void deleteEorEmployeeCurrentStateW4InternalParams(Integer eorEmployeeId, String state, boolean currentW4) throws Exception;
	
	List<EorEmployeeDirectDepositDto> getEorEmployeeDDDetailsBySSN(EorEmployeeDirectDepositDto empDirectDepositDto) throws Exception;
	
	void deleteEorEmployeeDirectDepositData(String ssn, Integer employeeTypeId, Integer updateUser, Integer isDirectDeposit, Long payrollInputId) throws Exception;
	
	String saveEorEmployeeAlternateClientData(EorEmployeeAlternateClientDto eorEmployeeAlternateClientDto) throws Exception;
	
	String checkMinorTrustFundBankAccountExistOrNot(Integer eorEmployeeMinorTrustFundId, String bankAccount, String sscnNumber) throws Exception;
	
	List<EorEmployeeDirectDepositDto> getAllEorEmployeeDDDetailsBySSN(String ssn) throws Exception;
	
	String validateEorEmployeeData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;

	String validateEorEmployeeDirectDepositData(List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception;

	String validateEorEmployeeDeductions(EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception;

	String validateEorEmployeeMinorTrustFund(EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto) throws Exception;

	List<FMSW4StateParamDto> getFmsW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId, Integer userId) throws Exception;

	void deleteEorEmployeeDirectDepositDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) throws Exception;

	void deleteEorEmployeeDeductionDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) throws Exception;

	void deleteEorEmployeeMTFDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) throws Exception;

	Integer getEorId(Integer projectId);

	String validateEorEmployeeCorpData(EorEmployeeCorporationDto eorEmployeeCorporationDto) throws Exception;
	
	List <EorEmployeeCustomerNumDto> getEorEmployeeCustomerNum(Integer eorId, String customNum) throws Exception;
	
	List<Integer> getEorIdBySsn(String ssn) throws Exception;

	Integer getValidUserAccess(String eorData,String eorTab) throws Exception;

	String i9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
	
	String w4EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
	
	String w9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
	
	void insertPermanentAddress(EorEmployeeDataDto eorEmployeeDataDto);
	
	void insertMailingAddress(EorEmployeeDataDto eorEmployeeDataDto);
	
	void insertW4Fed(EorEmployeeDataDto eorEmployeeDataDto);
	
	List<String> getEmployeeSSNByDetails(String last4SSN, String firstName, String lastName, Integer employeeTypeId, Integer eorId, String fEIN);

	EorEmployeeDataDto saveEorEmployeeAsDraftData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
	
	List<OnboardingDirectDepositDetailsDto> getOnboardingEmployeeDDDetailsBySSN(String ssn, Integer employeeTypeId) throws Exception;
	
	String validateOnboardingEorEmployeeDirectDepositData(OnboardingEmployeeDirectDepositFormDto onBoardingDirectDepositDto) throws Exception;

	Integer getIsGarnishmentExist(Integer eorEmployeeGarnishmentId) throws Exception;

	List<Map<String, Object>> getEorEmployeeDetailsForAutomation(Integer eorId, String lastName, String firstName, String ssn, Integer employeeTypeId, String addressLine1, String city, String state, String zip, String country) throws Exception;

	Integer checkDeductionInUse(EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception;

	EorEmployeeMailingAddress saveOrUpdateEorEmployeeMailingAddressByAutomation (EorEmployeeMailingAddress eorEmployeeMailingAddress) throws Exception;

	public EorEmployeeClientRehire getEorEmployeeClientRehireData(Integer clientId, Integer eorEmployeeId);
}
