package com.capspay.dao.eor;

import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.eor.*;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.eor.*;

import java.util.List;
import java.util.Map;

public interface EorEmployeeDao {

    EorEmployeeData getEorEmployeeDataById(Integer eorEmployeeId);

    EorEmployeeCorporation getEorEmployeeCorporationEntityById(Integer eorEmployeeCorporationId);

	List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection, String filter);
			
	List<EorEmployeeSearchDto> getEorEmployeeSearchByParams(Integer eorId,
			String searchType, String searchBy, Integer startIndex,
			Integer pageSize, String sortParams, Integer isClone,Integer clientId);
	
	List<EorEmployeeSearchDto> getEorEmployeeExternalSearch(Integer eorId, Integer clientId, String SSCN);
	
	List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId, Integer clientId);

	List<EorEmployeeW4StateDto> getEorEmployeeW4StateDataDetails(Integer eorEmployeeId);
	
	List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId);
	
	Integer selectCorpSSNExists(String sscn, Integer eorId, Integer eorEmployeeId);
	
	Integer selectNonCorpSSNExists(String sscn, Integer eorId, Integer eorEmployeeId);
	
	Integer selectAlternateIDExists(String alternateEmployeeID, Integer eorId, Integer eorEmployeeId, String SSCN);
	
	EorEmployeeMaster saveOrUpdateEorEmployeeMaster(EorEmployeeMaster eorEmployeeMaster);
	
	EorEmployeeData saveOrUpdateEorEmployeeData(EorEmployeeData eorEmployeeData);
	
	Integer getEorEmployeeClientRehireExisting(Integer clientId, Integer eorEmployeeId);
	
	EorEmployeeClientRehire saveOrUpdateEorEmployeeClientRehire(EorEmployeeClientRehire eorEmployeeClientRehire);
	
	void deleteEorEmployeeClientRehire(Integer eorEmployeeClientRehireId);
	
	String selectPossibleDuplicateSsn(String pAddressLine1, String pCity, String pState, String lastName, String firstName, Integer eorId, Integer eorEmployeeId);
	
	EorEmployeePermanentAddress saveOrUpdateEorEmployeePermanentAddress(EorEmployeePermanentAddress eorEmployeePermanentAddress);
	
	EorEmployeeMailingAddress saveOrUpdateEorEmployeeMailingAddress(EorEmployeeMailingAddress eorEmployeeMailingAddress);
	
	void updateEorEmployeeAddress(Integer eorEmployeeId, String addressType);
	
	EorEmployeeW4Federal saveOrUpdateEorEmployeeW4Federal(EorEmployeeW4Federal eorEmployeeW4Federal);
	
	void updateEorEmployeeW4Federal(Integer eorEmployeeId);
	
	List<EorEmployeeClientDto> getEorEmployeeClientByEorEmployeeId(Integer eorEmployeeId);
	
	List<EorEmployeeDeductionDto> getEorEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId);
	
	Integer countPretaxDeductions(Integer eorEmployeeId, Integer currentDeductionId);

	Integer getSymmetryTaxIdByDeductionType(Integer deductionTypeId);

	EorEmployeeDeduction saveOrUpdateEorEmployeeDeduction(EorEmployeeDeduction eorEmployeeDeduction);
	
	List<EorEmployeeDirectDepositDto> getEorEmployeeDirectDepositListByEorEmployeeId(Integer eorEmployeeId);
	
	EorEmployeeDirectDeposit saveOrUpdateEorEmployeeDirectDeposit(EorEmployeeDirectDeposit eorEmployeeDirectDeposit);
	
	void updateEorEmployeeDirectDepositFlag(Integer eorEmployeeId, Integer isDirectDeposit, Integer updateUser);
	
	List<GarnishmentTypeDto> getGarnishmentTypeCombo();
	
	List<EorEmployeeGarnishmentDto> getEorEmployeeGarnishmentListByEorEmployeeId(Integer eorEmployeeId);
	
	EorEmployeeGarnishment saveOrUpdateEorEmployeeGarnishment(EorEmployeeGarnishment eorEmployeeGarnishment);
	
	List<EorEmployeeMinorTrustFundDto> getEorEmployeeMinorTrustFundListByEorEmployeeId(Integer eorEmployeeId);
	
	EorEmployeeMinorTrustFund saveOrUpdateEorEmployeeMinorTrustFund(EorEmployeeMinorTrustFund eorEmployeeMinorTrustFund);
	
	List<MinorTrustFundComboDto> getMinorTrustComboList();
	
	List<EorEmployeeCorporationDto> getEorEmployeeCorporationById(Integer eorEmployeeCorporationId);
	
	List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateListById(Integer eorEmployeeCorporationId);
	
	EorEmployeeCorporation saveOrUpdateEorEmployeeCorporation(EorEmployeeCorporation eorEmployeeCorporation);
	
	EorEmployeeCorporationState saveOrUpdateEorEmployeeCorporationState(EorEmployeeCorporationState eorEmployeeCorporationState);
	
	Integer selectCorporationFed(String fedId, Integer eorId, Integer eorEmployeeId, String corpName);
	
	List<EorEmployeeCorporationDto> getEorEmployeeCorpByTIN(String fedId);
	
	void updateEorEmployeeCorpByPrimaryKey(Integer eorEmployeeCorporationId, Integer updateUser, Integer eorEmployeeId);
	
	List<StateW4ComboDto> getW4StateComboList(Integer eorEmployeeId);
	
	List<EorEmployeeW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId);
	
	EorEmployeeW4State saveOrUpdateEorEmployeeW4State(EorEmployeeW4State w4State);
	
	EorEmployeeI9 saveOrUpdateEorEmployeeI9(EorEmployeeI9 eorEmployeeI9);
	
	Boolean hasTimeCardForEorEmployeeId(Integer eorEmployeeId);
	
	Integer checkEorEmployeeData(Integer eorEmployeeId);
	
	Boolean deleteEorEmployeeData(Integer eorEmployeeId, Integer updateCount, Integer updateUser);
	
	void setClientEmployee(Integer eorEmployeeId);
	
	void deleteEorEmployee(Integer eorEmployeeId, Integer updateUser);
	
	List<EorEmployeeCorporationDto> checkEorEmployeeCorpFEIN(String fein);
	
	List<EorEmployeeI9DocumentCombo> getDocumentsList(String listType);
	
	EorEmployeeI9Dto getI9DocumentsLIst(Integer eorEmployeeId);

	List<EorEmployeeDto> getPossibleEorEmployeeMatchList(String firstName, String lastName, String sscn, int eorId, String alternateClientEmployeeId, int clientId);
	
	void updateClientEmployee(ClientEmployee clientEmployee);
	
	String checkBankAccountExistOrNot(Integer eorEmployeePaymentId, String bankAccount, String sscnNumber);
	
	List<EorEmployeeHeadTaxOptOutDto> getEorEmployeeHeadTaxOptOutList(Integer eorEmployeeId);
	
	EorEmployeeHeadTaxOptOut saveOrUpdateEorEmployeeHeadTaxOptOut(EorEmployeeHeadTaxOptOut eorEmployeeHeadTaxOptOut);
	
	void updateEorEmployeeCurrentW4Federal(Integer eorEmployeeId);
	
	EorEmployeeCurrentW4Federal saveOrUpdateEorEmployeeCurrentW4Federal(EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal);

	List<EorEmployeeW4StateParamDto> getOregonW4EmpDetails(Integer eorEmployeeId);

	EorEmployeeEmergencyContact saveOrUpdateeorEmployeeEmergencyContact(EorEmployeeEmergencyContact eorEmployeeEmergencyContact);

	EorEmployeeEmergencyContactDto getEmployeeEmergencyContactList(Integer eorEmployeeId);

	void deleteEorEmployeeEmergencyContact(Integer eorEmployeeId, Integer updateUser);
	
	Integer checkSSNExists(String sscn, Integer eorId);
	
	Integer getEorId(Integer projectId);
	
	Integer checkAlternateIDExists(String alternateEmployeeID, Integer eorId, String SSCN);
	
	void updateAlternateEmployeeID(Integer eorEmployeeId, String alternateEmployeeID, Integer eorId, String SSCN);

	void deleteEorEmployeeCurrentStateW4InternalParams(Integer eorEmployeeId, String state, boolean currentW4);
	
	List<EorEmployeeDirectDepositDto> getEorEmployeeDDDetailsBySSN(EorEmployeeDirectDepositDto empDirectDepositDto);
	
	void deleteEorEmployeeDirectDepositData(String ssn, Integer employeeTypeId, Integer updateUser, Integer isDirectDeposit, Long payrollInputId);
	
	void updateMaryandStateW4Param(Integer eorEmployeeId, Integer updateUser);
	
	Integer getEorEmployeeClientAlternateId(Integer clientId, Integer eorEmployeeId);
	
	EorEmployeeClient saveOrUpdateEorEmployeeClient(EorEmployeeClient eorEmployeeClient);
	
	void deleteEorEmployeeClient(Integer eorEmployeeClientId, Integer updateUser);
	
	List<String> checkClientEmployeeAlternateIDExists(Integer clientEmployeeAlternateID, Integer clientId, String SSCN);
	
	String checkMinorTrustFundBankAccountExistOrNot(Integer eorEmployeeMinorTrustFundId, String bankAccount, String sscnNumber);
	
	List<EorEmployeeDirectDepositDto> getAllEorEmployeeDDDetailsBySSN(String sscn);

	Integer validateLastName(String lastName, Integer eorEmployeeId);
	
	String getBirthDate(Integer eorEmployeeId);
    
	Integer getValidZeroNet(Integer eorEmployeeDeductionId, Integer eorEmployeeId);

	Boolean checkIs401KDeduction(Integer deductionTypeId);
	
	Boolean checkIsBillableDeduction(Integer deductionTypeId);
	
	List<FMSW4StateParamDto> getFmsW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId,	Integer userId);

	void deleteEorEmployeeDirectDepositDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser);

	void deleteEorEmployeeDeductionDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser);

	void deleteEorEmployeeMTFDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser);

	List<Integer> getEorIdBySsn(String ssn);

	Integer getValidUserAccess(String eorData,String eorTab);
	
	void updatePaperlessW2OptIn(PaperlessW2Dto paperlessW2);

	Integer isSSNValid(String vlaidateSSN);

	EorEmployeeMappingDataDto getEorEmployeeMappingData(String ssn, Integer eorId,Integer employeeTypeId);

	public Map<String,Integer> getEmployeeMasterIdBySsn(String ssn);
	
	EorEmployeeDataDto getW4InfoDataDetails(Integer eorEmployeeId);
	
	String getEmployeeTypeByEmployeeTypeId(Integer employeeTypeId);

	void updateEorEmployeeAddress(String eorEmployeeId, String addressType,Integer updatedUserId);
	
	List<Integer> getEorEmployeesIdBTypeId(Integer masterId, Integer eorEmplyeeTypeId);
	
	List<String> getEmployeeSSNByDetails(String last4SSN, String firstName, String lastName, Integer employeeTypeId, Integer eorId, String fEIN);
	
	List<OnboardingDirectDepositDetailsDto> getOnboardingEmployeeDDDetailsBySSN(String ssn, Integer employeeTypeId);
	
	List<Integer> getEorEmployeesIdByTypeId(Integer masterId, Integer eorEmplyeeTypeId);

	Integer getIsGarnishmentExist(Integer eorEmployeeGarnishmentId);

    List<ClientEmployee> getEmployeeDetails(Long eorEmployeeId);

	void  updatingIsDirectDepositFlag (String ssn, Integer employeeTypeId, Long payrollInputId, Integer isDirectDeposit, String source, Integer updateUser);

	Integer checkDeductionInUse(EorEmployeeDeductionDto eorEmployeeDeductionDto);

	EorEmployeeClientRehire getEorEmployeeClientRehireData(Integer clientId, Integer eorEmployeeId);

	List<Map<String, Object>> getEmployeeDataByParams(Integer eorId, String ssn, String lastFourSsn, Integer clientId, String lastName, Integer clientAlternateId) throws Exception;

	List<Map<String, Object>> getEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId);

	List<Map<String, Object>> getEmployeeDetailsByEorEmployeeId(Integer eorEmployeeId, Integer clientId, Integer clientAlternativeId, Integer eorId) throws Exception;

	List<EorEmployeeDto> getEorEmployeeMatchList(String firstName, String lastName, String sscn, Integer eorId, Integer alternateClientEmployeeId, String taxId);

	Integer getLatestEorEmployeeIdByPaySheet(Integer eorId, String ssn);

	EorEmployeeData getFreshEorEmployeeDataById(Integer eorEmployeeId);
}
