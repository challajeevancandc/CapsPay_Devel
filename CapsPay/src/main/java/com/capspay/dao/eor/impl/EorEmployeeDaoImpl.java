package com.capspay.dao.eor.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.common.PayrollInputCrewTimecardDto;
import com.capspay.dto.eor.*;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.eor.*;
import com.capspay.utils.CommonUtil;
import org.apache.commons.lang3.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.*;
import java.util.regex.Pattern;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class EorEmployeeDaoImpl implements EorEmployeeDao {

    private static final Logger logger = LoggerFactory.getLogger(EorEmployeeDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate rptSessionTemplate;

	@Autowired
	CommonDao commonDao;

    @Override
    public EorEmployeeData getEorEmployeeDataById(Integer eorEmployeeId) {
        return entityManager.find(EorEmployeeData.class, eorEmployeeId);
    }

    @Override
    public EorEmployeeCorporation getEorEmployeeCorporationEntityById(Integer eorEmployeeCorporationId) {
        return entityManager.find(EorEmployeeCorporation.class, eorEmployeeCorporationId);
    }

    @Override
    public List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId, String searchType, String sscn, String lastName, Integer employeeId, String phone, String corporation, String corporationFedId, String firstName, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) {
		logger.info("EorEmployeeDaoImpl -> getEorEmpolyeeSearchList");
	
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", sscn);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeMatchSSN", params);
    }

    @Override
    public List<EorEmployeeSearchDto> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy, Integer startIndex, Integer pageSize, String sortParams, Integer isClone,Integer clientId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeSearchByParams");
	
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("searchType", searchType);
		if ("AlternateEmployeeID".equalsIgnoreCase(searchType) && StringUtils.isEmpty(searchBy)) {
			params.put("searchBy", null);
		} else {
			params.put("searchBy", searchBy);
		}
		if ("clientEmployeeAlternateID".equalsIgnoreCase(searchType) && StringUtils.isEmpty(searchBy)) {
			params.put("searchBy", null);
		} else {
			params.put("searchBy", searchBy);
		}
		params.put("sortParams", sortParams);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		params.put("isClone", isClone);
		params.put("clientId", clientId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeSearchByParams", params);
    }
    
    @Override
	public List<EorEmployeeSearchDto> getEorEmployeeExternalSearch(Integer eorId, Integer clientId, String SSCN) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeExternalSearch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("SSN", SSCN);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeExternalSearch", params);
    }

    @Override
    public List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId, Integer clientId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeDataDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeDataDetails", params);
    }

	@Override
	public List<EorEmployeeW4StateDto> getEorEmployeeW4StateDataDetails(Integer eorEmployeeId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeW4StateDataDetails", params);
	}

    @Override
    public List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeClientRehireList");
	
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeClientRehireList", params);
    }

    @Override
    public Integer selectCorpSSNExists(String sscn, Integer eorId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> selectCorpSSNExists");
		int ssnExists;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", sscn);
		params.put("eorEmployeeId", eorEmployeeId);
		ssnExists = sessionTemplate.selectOne("eorEmployeeSqlMap.selectCorpSSNExists", params);
		return ssnExists;
    }

    @Override
    public Integer selectNonCorpSSNExists(String sscn, Integer eorId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> selectNonCorpSSNExists");
		int ssnExists;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", sscn);
		params.put("eorEmployeeId", eorEmployeeId);
		ssnExists = sessionTemplate.selectOne("eorEmployeeSqlMap.selectNonCorpSSNExists", params);
		return ssnExists;
    }
    
    @Override
    public Integer selectAlternateIDExists(String alternateEmployeeID, Integer eorId, Integer eorEmployeeId, String SSCN) {
		logger.info("EorEmployeeDaoImpl -> selectAlternateIDExists");
		int ssnExists;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("alternateEmployeeID", alternateEmployeeID);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("SSN", SSCN);
		ssnExists = sessionTemplate.selectOne("eorEmployeeSqlMap.selectAlternateIDExists", params);
		return ssnExists;
    }

    @Override
    public EorEmployeeMaster saveOrUpdateEorEmployeeMaster(EorEmployeeMaster eorEmployeeMaster) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeMaster");
		eorEmployeeMaster = entityManager.merge(eorEmployeeMaster);
		return eorEmployeeMaster;
    }

    @Override
    public EorEmployeeData saveOrUpdateEorEmployeeData(EorEmployeeData eorEmployeeData) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeData");
		eorEmployeeData = entityManager.merge(eorEmployeeData);
		entityManager.flush();
		return eorEmployeeData;
    }

    @Override
    public Integer getEorEmployeeClientRehireExisting(Integer clientId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> selectCorpSSNExists");
		Integer eorEmployeeClientRehireId = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("eorEmployeeId", eorEmployeeId);
		List<EorEmployeeClientRehireDto> list = sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeClientRehireExisting", params);
		if (list != null && list.size() == 1) {
		    eorEmployeeClientRehireId = list.get(0).getEorEmployeeClientRehireId();
		}
		return eorEmployeeClientRehireId;
    }

    @Override
	@Transactional(propagation = Propagation.REQUIRED)
    public EorEmployeeClientRehire saveOrUpdateEorEmployeeClientRehire(EorEmployeeClientRehire eorEmployeeClientRehire) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeClientRehire");
		eorEmployeeClientRehire = entityManager.merge(eorEmployeeClientRehire);
		return eorEmployeeClientRehire;
    }

    @Override
    public void deleteEorEmployeeClientRehire(Integer eorEmployeeClientRehireId) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeClientRehire");
		sessionTemplate.delete("eorEmployeeSqlMap.deleteEorEmployeeClientRehire", eorEmployeeClientRehireId);
    }

    @Override
    public String selectPossibleDuplicateSsn(String pAddressLine1, String pCity, String pState, String lastName, String firstName, Integer eorId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> selectPossibleDuplicateSsn");
		String otherSsn = null;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("pAddressLine1", pAddressLine1);
		params.put("pCity", pCity);
		params.put("eorId", eorId);
		params.put("pState", pState);
		params.put("lastName", lastName);
		params.put("firstName", firstName);
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		otherSsn = sessionTemplate.selectOne("eorEmployeeSqlMap.selectPossibleDuplicateSsn", params);
		return otherSsn;
    }

    @Override
    public EorEmployeePermanentAddress saveOrUpdateEorEmployeePermanentAddress(EorEmployeePermanentAddress eorEmployeePermanentAddress) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeePermanentAddress");
		eorEmployeePermanentAddress = entityManager.merge(eorEmployeePermanentAddress);
		return eorEmployeePermanentAddress;
    }

    @Override
    public EorEmployeeMailingAddress saveOrUpdateEorEmployeeMailingAddress(EorEmployeeMailingAddress eorEmployeeMailingAddress) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeMailingAddress");
		eorEmployeeMailingAddress = entityManager.merge(eorEmployeeMailingAddress);
		return eorEmployeeMailingAddress;
    }
    
    @Override
    public EorEmployeeI9 saveOrUpdateEorEmployeeI9(EorEmployeeI9 eorEmployeeI9) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeI9");
		eorEmployeeI9 = entityManager.merge(eorEmployeeI9);
		return eorEmployeeI9;
    }
    
    
    @Override
    public void updateEorEmployeeAddress(Integer eorEmployeeId, String addressType) {
		try{
			logger.info("EorEmployeeDaoImpl -> updateEorEmployeePermanentAddress");
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("eorEmployeeId", eorEmployeeId);
			params.put("addressType", addressType);
			sessionTemplate.update("eorEmployeeSqlMap.updateEorEmployeeAddress", params);
		}catch(Exception e) {
			logger.error("Error in updateEorEmployeeAddress: " + e.getMessage(), e);
		}

    }

    @Override
    public EorEmployeeW4Federal saveOrUpdateEorEmployeeW4Federal(EorEmployeeW4Federal eorEmployeeW4Federal) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeW4Federal");
		eorEmployeeW4Federal = entityManager.merge(eorEmployeeW4Federal);
		return eorEmployeeW4Federal;
    }

    @Override
    public void updateEorEmployeeW4Federal(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> updateEorEmployeeW4Federal");
		sessionTemplate.update("eorEmployeeSqlMap.updateEorEmployeeW4Federal", eorEmployeeId);
    }

    @Override
    public List<EorEmployeeClientDto> getEorEmployeeClientByEorEmployeeId(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeClientByEorEmployeeId");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeClientByEorEmployeeId", eorEmployeeId);
    }

    @Override
    public List<EorEmployeeDeductionDto> getEorEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeDeductionByEorEmployeeId");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeDeductionByEorEmployeeId", eorEmployeeId);
    }

    @Override
    public Integer countPretaxDeductions(Integer eorEmployeeId, Integer currentDeductionId) {
		logger.info("EorEmployeeDaoImpl -> countPretaxDeductions");
		Map<String, Object> params = new HashMap<>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("currentDeductionId", currentDeductionId);
		Integer count = sessionTemplate.selectOne("eorEmployeeSqlMap.countPretaxDeductions", params);
		return count != null ? count : 0;
    }

    @Override
    public Integer getSymmetryTaxIdByDeductionType(Integer deductionTypeId) {
		logger.info("EorEmployeeDaoImpl -> getSymmetryTaxIdByDeductionType for deductionTypeId: " + deductionTypeId);
		Integer symmetryTaxId = sessionTemplate.selectOne("eorEmployeeSqlMap.getSymmetryTaxIdByDeductionType", deductionTypeId);
		return symmetryTaxId;
    }

    @Override
    public EorEmployeeDeduction saveOrUpdateEorEmployeeDeduction(EorEmployeeDeduction eorEmployeeDeduction) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeDeduction");
		eorEmployeeDeduction = entityManager.merge(eorEmployeeDeduction);
		return eorEmployeeDeduction;
    }

    @Override
    public List<EorEmployeeDirectDepositDto> getEorEmployeeDirectDepositListByEorEmployeeId(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeDirectDepositListByEorEmployeeId");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeDirectDepositListByEorEmployeeId", eorEmployeeId);
    }

    @Override
    public EorEmployeeDirectDeposit saveOrUpdateEorEmployeeDirectDeposit(EorEmployeeDirectDeposit eorEmployeeDirectDeposit) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeDirectDeposit");
		eorEmployeeDirectDeposit = entityManager.merge(eorEmployeeDirectDeposit);
		return eorEmployeeDirectDeposit;
    }

    @Override
    public void updateEorEmployeeDirectDepositFlag(Integer eorEmployeeId, Integer isDirectDeposit, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> updateEorEmployeeDirectDepositFlag");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("isDirectDeposit", isDirectDeposit);
		params.put("updateUser", updateUser);
		sessionTemplate.update("eorEmployeeSqlMap.updateEorEmployeeDirectDepositFlag", params);
    }

    @Override
    public List<GarnishmentTypeDto> getGarnishmentTypeCombo() {
		logger.info("EorEmployeeDaoImpl -> getGarnishmentTypeCombo");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getGarnishmentTypeCombo");
    }

    @Override
    public List<EorEmployeeGarnishmentDto> getEorEmployeeGarnishmentListByEorEmployeeId(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeGarnishmentListByEorEmployeeId");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeGarnishmentListByEorEmployeeId", eorEmployeeId);
    }

    @Override
    public EorEmployeeGarnishment saveOrUpdateEorEmployeeGarnishment(EorEmployeeGarnishment eorEmployeeGarnishment) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeGarnishment");
		eorEmployeeGarnishment = entityManager.merge(eorEmployeeGarnishment);
		return eorEmployeeGarnishment;
    }

    @Override
    public List<EorEmployeeMinorTrustFundDto> getEorEmployeeMinorTrustFundListByEorEmployeeId(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeMinorTrustFundListByEorEmployeeId");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeMinorTrustFundListByEorEmployeeId", eorEmployeeId);
    }

    @Override
    public EorEmployeeMinorTrustFund saveOrUpdateEorEmployeeMinorTrustFund(EorEmployeeMinorTrustFund eorEmployeeMinorTrustFund) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeMinorTrustFund");
		eorEmployeeMinorTrustFund = entityManager.merge(eorEmployeeMinorTrustFund);
		return eorEmployeeMinorTrustFund;
    }

    @Override
    public List<MinorTrustFundComboDto> getMinorTrustComboList() {
		logger.info("EorEmployeeDaoImpl -> getMinorTrustComboList");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getMinorTrustComboList");
    }
    
    @Override
    public String getBirthDate(Integer eorEmployeeId) {
    	logger.info("EorEmployeeDaoImpl -> getMinorTrustComboList");
		return sessionTemplate.selectOne("eorEmployeeSqlMap.getBirthDate", eorEmployeeId);
    }
    
    @Override
	public String checkMinorTrustFundBankAccountExistOrNot(Integer eorEmployeeMinorTrustFundId, String bankAccount, String sscnNumber) {
		logger.info("EorEmployeeDaoImpl -> checkMinorTrustFundBankAccountExistOrNot");
		if (eorEmployeeMinorTrustFundId == null ||  eorEmployeeMinorTrustFundId <= 0) {
			eorEmployeeMinorTrustFundId = 0;
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeMinorTrustFundId", eorEmployeeMinorTrustFundId);
		params.put("bankAccount", bankAccount);
		params.put("ssn", sscnNumber);
	    return sessionTemplate.selectOne("eorEmployeeSqlMap.checkMinorTrustFundBankAccountExistOrNot", params);
	}
    @Override
    public void updatePaperlessW2OptIn(PaperlessW2Dto paperlessW2) {
    	logger.info("EorEmployeeDaoImpl -> updatePaperlessW2OptIn");
		sessionTemplate.update("eorEmployeeSqlMap.updatePaperlessW2OptIn",paperlessW2);
	}
    @Override
    public Integer isSSNValid(String eorSSN)
    {
    	logger.info("EorEmployeeDaoImpl -> isSSNValid");
    	return sessionTemplate.selectOne("eorEmployeeSqlMap.getSSNCount",eorSSN);
    }
   

    @Override
    public List<EorEmployeeCorporationDto> getEorEmployeeCorporationById(Integer eorEmployeeCorporationId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeCorporationById");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeCorporationById", eorEmployeeCorporationId);
    }

    @Override
    public List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateListById(Integer eorEmployeeCorporationId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeCorporationStateListById");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeCorporationStateListById", eorEmployeeCorporationId);
    }

    @Override
    public EorEmployeeCorporation saveOrUpdateEorEmployeeCorporation(EorEmployeeCorporation eorEmployeeCorporation) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeCorporation");
		eorEmployeeCorporation = entityManager.merge(eorEmployeeCorporation);
		return eorEmployeeCorporation;
    }

    @Override
    public EorEmployeeCorporationState saveOrUpdateEorEmployeeCorporationState(EorEmployeeCorporationState eorEmployeeCorporationState) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeCorporationState");
		eorEmployeeCorporationState = entityManager.merge(eorEmployeeCorporationState);
		return eorEmployeeCorporationState;
    }

    @Override
    public Integer selectCorporationFed(String fedId, Integer eorId, Integer eorEmployeeId, String corpName) {
		logger.info("EorEmployeeDaoImpl -> selectCorporationFed");
		int existingFedId = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fedId", fedId);
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("corpName", corpName);
		existingFedId = sessionTemplate.selectOne("eorEmployeeSqlMap.selectCorporationFed", params);
		return existingFedId;
    }

    @Override
    public List<EorEmployeeCorporationDto> getEorEmployeeCorpByTIN(String fedId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeCorpByTIN");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeCorpByTIN", fedId);
    }

    @Override
    public void updateEorEmployeeCorpByPrimaryKey(Integer eorEmployeeCorporationId, Integer updateUser, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> updateEorEmployeeCorpByPrimaryKey");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeCorporationId", eorEmployeeCorporationId);
		params.put("updateUser", updateUser);
		params.put("eorEmployeeId", eorEmployeeId);
		sessionTemplate.update("eorEmployeeSqlMap.updateEorEmployeeCorpByPrimaryKey", params);
    }

    @Override
    public List<StateW4ComboDto> getW4StateComboList(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getW4StateList");
		List<StateW4ComboDto> rowList = new ArrayList<StateW4ComboDto>();
		List<String> added = new ArrayList<String>();
		List<StateW4ComboDto> rsltList = sessionTemplate.selectList("eorEmployeeSqlMap.getW4StateComboList", eorEmployeeId);
		for (StateW4ComboDto row : rsltList) {
		    if (added.contains(row.getAbbreviation())) {
			continue;
		    }
		    rowList.add(row);
		    added.add(row.getAbbreviation());
		}
		if (!rowList.isEmpty()) {
		    // Add in a separator
		    StateW4ComboDto row = new StateW4ComboDto();
		    row.setAbbreviation("---");
		    row.setEffectiveDate("---");
		    row.setState("    ---");
		    rowList.add(row);
		}
		// Remove any states already owned by the employee.
		String except = "";
	
		for (String state : added) {
			except += ",'" + state + "'";
		}
		if (except.isEmpty()) {
			except = "''";
		} else {
			except = except.substring(1);
		}
		List<StateW4ComboDto> resultList = sessionTemplate.selectList("eorEmployeeSqlMap.getW4StateList", except);
		rowList.addAll(resultList);
		return rowList;
    }

    @Override
    public List<EorEmployeeW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getW4StateParamsList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("state", state);
		params.put("effectiveDate", effectiveDate);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getW4StateParamsList", params);
    }

    @Override
    public EorEmployeeW4State saveOrUpdateEorEmployeeW4State(EorEmployeeW4State w4State) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeW4State");
		w4State = entityManager.merge(w4State);
		return w4State;
    }

    @Override
    public Boolean hasTimeCardForEorEmployeeId(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> hasTimeCardForEorEmployeeId");
		Boolean hasTimeCard = null;
		hasTimeCard = (Integer) sessionTemplate.selectOne("eorEmployeeSqlMap.hasTimeCardForEorEmployeeId", eorEmployeeId) == 0 ? false : true;
		return hasTimeCard;
    }

	@Override
	public Integer checkEorEmployeeData(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> checkEorEmployeeData");
		Integer count;
		count = (Integer) sessionTemplate.selectOne("eorEmployeeSqlMap.checkEorEmployeeData", eorEmployeeId);
		return count;
	}

    @Override
    public Boolean deleteEorEmployeeData(Integer eorEmployeeId, Integer updateCount, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeData");
		Boolean deleted = null;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("updateCount", updateCount);
		params.put("updateUser", updateUser);
		deleted = (Integer) sessionTemplate.update("eorEmployeeSqlMap.deleteEorEmployeeData", params) == 0 ? false : true;
		return deleted;
    }

    @Override
    public void setClientEmployee(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> setClientEmployee");
		sessionTemplate.update("eorEmployeeSqlMap.setClientEmployee", eorEmployeeId);
    }

    public List<EorEmployeeI9DocumentCombo> getDocumentsList(String listType) {
    	logger.info("EorEmployeeDaoImpl -> getDocumentsList");
    	return sessionTemplate.selectList("eorEmployeeSqlMap.getDocumentsList", listType);
 
    }
    
    @Override
    public void deleteEorEmployee(Integer eorEmployeeId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeData");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("eorEmployeeSqlMap.deleteEorEmployee", params);
    }
    
    @Override
    public void deleteEorEmployeeEmergencyContact(Integer eorEmployeeId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeEmergencyContact");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("eorEmployeeSqlMap.deleteEorEmployeeEmergencyContact", params);
    }

    @Override
    public List<EorEmployeeCorporationDto> checkEorEmployeeCorpFEIN(String fein) {
		logger.info("EorEmployeeDaoImpl -> checkEorEmployeeCorpFEIN");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeCorpByTIN", fein);
    }

	public EorEmployeeI9Dto getI9DocumentsLIst(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getI9DocumentsLIst");
		EorEmployeeI9Dto eorEmployeeI9Dto = new EorEmployeeI9Dto();
		eorEmployeeI9Dto = sessionTemplate.selectOne( "eorEmployeeSqlMap.getI9DocumentsLIst", eorEmployeeId);
		return eorEmployeeI9Dto;
	}

	@Override
	public List<EorEmployeeDto> getPossibleEorEmployeeMatchList(String firstName, String lastName, String ssn, int eorId, String alternateClientEmployeeId, int clientId) {
		logger.info("EorEmployeeDaoImpl -> getPossibleEorEmployeeMatchList");

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", ssn);
		params.put("firstName", firstName);
		params.put("lastName", lastName);
		params.put("alternateEmployeeId", alternateClientEmployeeId);
		params.put("clientId", clientId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getPossibleEorEmployeeMatchList", params);
	}
	
	@Override
	public void updateClientEmployee(ClientEmployee clientEmployee) {
		logger.info("EorEmployeeDaoImpl -> updateClientEmployee");
		entityManager.merge(clientEmployee);
	}
	
	@Override
	public String checkBankAccountExistOrNot(Integer eorEmployeePaymentId, String bankAccount, String sscnNumber) {
		logger.info("EorEmployeeDaoImpl -> checkBankAccountExistOrNot");
		if (eorEmployeePaymentId == null ||  eorEmployeePaymentId <= 0) {
			eorEmployeePaymentId = 0;
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeePaymentId", eorEmployeePaymentId);
		params.put("bankAccount", bankAccount);
		params.put("ssn", sscnNumber);
	    return sessionTemplate.selectOne("eorEmployeeSqlMap.checkBankAccountExistOrNot", params);
	}
	
	@Override
    public List<EorEmployeeHeadTaxOptOutDto> getEorEmployeeHeadTaxOptOutList(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeHeadTaxOptOutList");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeHeadTaxOptOutList", eorEmployeeId);
    }
	
	@Override
    public EorEmployeeHeadTaxOptOut saveOrUpdateEorEmployeeHeadTaxOptOut(EorEmployeeHeadTaxOptOut eorEmployeeHeadTaxOptOut) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeHeadTaxOptOut");
		eorEmployeeHeadTaxOptOut = entityManager.merge(eorEmployeeHeadTaxOptOut);
		return eorEmployeeHeadTaxOptOut;
    }
	
	@Override
    public void updateEorEmployeeCurrentW4Federal(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> updateEorEmployeeCurrentW4Federal");
		sessionTemplate.update("eorEmployeeSqlMap.updateEorEmployeeCurrentW4Federal", eorEmployeeId);
    }
	
	@Override
    public EorEmployeeCurrentW4Federal saveOrUpdateEorEmployeeCurrentW4Federal(EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeCurrentW4Federal");
		eorEmployeeCurrentW4Federal = entityManager.merge(eorEmployeeCurrentW4Federal);
		return eorEmployeeCurrentW4Federal;
    }
	
	@Override
	public List<EorEmployeeW4StateParamDto> getOregonW4EmpDetails(Integer eorEmployeeId) {
		return sessionTemplate.selectList("eorEmployeeSqlMap.getOregonW4EmpDetails", eorEmployeeId);
	}
	
	@Override
    public Integer checkSSNExists(String sscn, Integer eorId) {
		logger.info("EorEmployeeDaoImpl -> selectNonCorpSSNExists");
		String eorEmployeeIdExists;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", sscn);
		eorEmployeeIdExists = sessionTemplate.selectOne("eorEmployeeSqlMap.checkSSNExists", params);
		if (eorEmployeeIdExists != null) {
			return Integer.parseInt(eorEmployeeIdExists);
		} else {			
			return 0;
		}
    }
	
	@Override
    public Integer getEorId(Integer projectId) {
		logger.info("EorEmployeeDaoImpl -> getEorId");
		Integer projId;
		projId = sessionTemplate.selectOne("eorEmployeeSqlMap.getEorId", projectId);
		return projId;
    }
	
	@Override
    public Integer checkAlternateIDExists(String alternateEmployeeID, Integer eorId, String SSCN) {
		logger.info("EorEmployeeDaoImpl -> checkAlternateIDExists");
		int ssnExists;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("alternateEmployeeID", alternateEmployeeID);
		params.put("SSN", SSCN);
		ssnExists = sessionTemplate.selectOne("eorEmployeeSqlMap.checkAlternateIDExists", params);
		return ssnExists;
    }
	
	@Override
	public void updateAlternateEmployeeID(Integer eorEmployeeId, String alternateEmployeeID, Integer eorId, String SSCN) {
		logger.info("EorEmployeeDaoImpl -> updateAlternateEmployeeID");

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("SSN", SSCN);
		params.put("eorId", eorId);
		params.put("alternateEmployeeID", alternateEmployeeID);
		params.put("eorEmployeeId", eorEmployeeId);
	    sessionTemplate.update("eorEmployeeSqlMap.updateAlternateEmployeeID", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public EorEmployeeEmergencyContact saveOrUpdateeorEmployeeEmergencyContact(EorEmployeeEmergencyContact eorEmployeeEmergencyContact) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateeorEmployeeEmergencyContact");
		eorEmployeeEmergencyContact = entityManager.merge(eorEmployeeEmergencyContact);
		return eorEmployeeEmergencyContact;
	}

	@Override
	public EorEmployeeEmergencyContactDto getEmployeeEmergencyContactList(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEmployeeEmergencyContactList");
		EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto = new EorEmployeeEmergencyContactDto();
		eorEmployeeEmergencyContactDto = sessionTemplate.selectOne( "eorEmployeeSqlMap.getEmployeeEmergencyContactList", eorEmployeeId);
		return eorEmployeeEmergencyContactDto;
	}

	@Override
    public void deleteEorEmployeeCurrentStateW4InternalParams(Integer eorEmployeeId, String state, boolean currentW4) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeCurrentStateW4InternalParams");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("state", state);
		if (currentW4) {
			params.put("isCurrentStateW4", 0);
		} else {
			params.put("isCurrentStateW4", 1);
		}
		sessionTemplate.update("eorEmployeeSqlMap.deleteEorEmployeeCurrentStateW4InternalParams", params);
	}
	
	@Override
	public List<EorEmployeeDirectDepositDto> getEorEmployeeDDDetailsBySSN(EorEmployeeDirectDepositDto empDirectDepositDto){
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeDDDetailsBySSN");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", empDirectDepositDto.getSsn());
		params.put("employeeTypeId", empDirectDepositDto.getEmployeeTypeId());
		return sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeDDDetailsBySSN", params);
	}
	
	@Override
    public void deleteEorEmployeeDirectDepositData(String ssn, Integer employeeTypeId, Integer updateUser, Integer isDirectDeposit, Long payrollInputId) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeDirectDepositData");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", ssn);
		params.put("employeeTypeId", employeeTypeId);		
		params.put("updateUser", updateUser);
		sessionTemplate.update("eorEmployeeSqlMap.deleteEorEmployeeDirectDepositData", params);
		this.updatingIsDirectDepositFlag(ssn, employeeTypeId, payrollInputId, isDirectDeposit, null, updateUser);
	}
	
	@Override
    public void updateMaryandStateW4Param(Integer eorEmployeeId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> updateMaryandStateW4Param");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("eorEmployeeSqlMap.updateMaryandStateW4Param", params);
	}
	
	@Override
    public Integer getEorEmployeeClientAlternateId(Integer clientId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeClientAlternateId");
		Integer eorEmployeeClientAlternateId = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("eorEmployeeId", eorEmployeeId);
		eorEmployeeClientAlternateId = sessionTemplate.selectOne("eorEmployeeSqlMap.getEorEmployeeClientAlternateId", params);
		if (eorEmployeeClientAlternateId == null) {
			eorEmployeeClientAlternateId = 0;
		}
		return eorEmployeeClientAlternateId;
    }
	
    @Override
    public EorEmployeeClient saveOrUpdateEorEmployeeClient(EorEmployeeClient eorEmployeeClient) {
		logger.info("EorEmployeeDaoImpl -> saveOrUpdateEorEmployeeClient");
		eorEmployeeClient = entityManager.merge(eorEmployeeClient);
		return eorEmployeeClient;
    }
    
    @Override
    public void deleteEorEmployeeClient(Integer eorEmployeeClientId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeClient");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeClientId", eorEmployeeClientId);
		params.put("updateUser", updateUser);
		sessionTemplate.delete("eorEmployeeSqlMap.deleteEorEmployeeClient", params);
    }
    
    @Override
    public List<String> checkClientEmployeeAlternateIDExists(Integer clientEmployeeAlternateID, Integer clientId, String SSCN) {
		logger.info("EorEmployeeDaoImpl -> checkClientEmployeeAlternateIDExists");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientEmployeeAlternateID", clientEmployeeAlternateID);
		params.put("clientId", clientId);
		params.put("SSN", SSCN);
		List<String> ssnExists = sessionTemplate.selectList("eorEmployeeSqlMap.checkClientEmployeeAlternateIDExists", params);
		return ssnExists;
    }

	@Override
	public List<EorEmployeeDirectDepositDto> getAllEorEmployeeDDDetailsBySSN(String sscn) {
		logger.info("EorEmployeeDaoImpl -> getAllEorEmployeeDDDetailsBySSN");
		return sessionTemplate.selectList("eorEmployeeSqlMap.getAllEorEmployeeDDDetailsBySSN", sscn);
	}

	@Override
	public Integer validateLastName(String lastName, Integer eorEmployeeId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("lastName", lastName);
		params.put("eorEmployeeId", eorEmployeeId);
	    return sessionTemplate.selectOne("eorEmployeeSqlMap.validateLastName",params);
		
	}
	
	@Override
	public Integer getValidZeroNet(Integer eorEmployeeDeductionId, Integer eorEmployeeId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectOne("eorEmployeeSqlMap.getValidZeroNet",params);
	}

	@Override
	public Boolean checkIs401KDeduction(Integer deductionTypeId) {
		return sessionTemplate.selectOne("eorEmployeeSqlMap.checkIs401KDeduction",deductionTypeId);
	}
	@Override
	public Boolean checkIsBillableDeduction(Integer deductionTypeId) {
		return sessionTemplate.selectOne("eorEmployeeSqlMap.checkIsBillableDeduction",deductionTypeId);
	}
	public List<FMSW4StateParamDto> getFmsW4StateParamsList(String state, String effectiveDate,
			Integer eorEmployeeId, Integer userId) {
		logger.info("EorEmployeeDaoImpl -> getFmsW4StateParamsList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("state", state);
		params.put("effectiveDate", effectiveDate);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("userId", userId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getFmsW4StateParamsList", params);
	}

	@Override
	public void deleteEorEmployeeDirectDepositDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeDirectDepositDataByEorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("updateUser", updateUser);
		params.put("eorEmployeeId", eorEmployeeId);
		sessionTemplate.delete("eorEmployeeSqlMap.deleteEorEmployeeDirectDepositDataByEorEmployeeId", params);
	}

	@Override
	public void deleteEorEmployeeDeductionDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeDeductionDataByEorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("updateUser", updateUser);
		params.put("eorEmployeeId", eorEmployeeId);
		sessionTemplate.delete("eorEmployeeSqlMap.deleteEorEmployeeDeductionDataByEorEmployeeId", params);
	}

	@Override
	public void deleteEorEmployeeMTFDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> deleteEorEmployeeMTFDataByEorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("updateUser", updateUser);
		params.put("eorEmployeeId", eorEmployeeId);
		sessionTemplate.delete("eorEmployeeSqlMap.deleteEorEmployeeMTFDataByEorEmployeeId", params);
	}

	@Override
	public List<Integer> getEorIdBySsn(String ssn) {
		logger.info("EorEmployeeDaoImpl -> getEorIdBySsn");
		List<Integer> eorIdList;
		eorIdList = sessionTemplate.selectList("eorEmployeeSqlMap.getEorIdBySsn", ssn);
		return eorIdList;
	}


	@Override
	public Integer getValidUserAccess(String eorData,String eorTab) 
	{
		logger.info("EorEmployeeDaoImpl -> getValidUserAccess");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorData", eorData);
		params.put("eorTab", eorTab);
		Integer isValidUserAccess=1;
		isValidUserAccess=sessionTemplate.selectOne("eorEmployeeSqlMap.getValidateUserAccess",params);
		return  isValidUserAccess;
	}
	
	@Override
    public EorEmployeeMappingDataDto getEorEmployeeMappingData(String ssn,Integer eorId,Integer employeeTypeId) {
    	logger.info("EorEmployeeDaoImpl -> getEorEmployeeMappingData");
    	Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", ssn);
		params.put("eorId", eorId);
		params.put("employeeTypeId", employeeTypeId);
		
		EorEmployeeMappingDataDto eorEmpDataDto=new EorEmployeeMappingDataDto();
		eorEmpDataDto=sessionTemplate.selectOne("eorEmployeeSqlMap.getEorEmployeeMapping", params);
    	return eorEmpDataDto;
	}
	@Override
	public Map<String,Integer> getEmployeeMasterIdBySsn(String ssn)
	{
		logger.info("EorEmployeeDaoImpl -> getEmployeeMasterIdBySsn");
		Map<String,Integer> mp=new HashMap<String,Integer>();
		mp=sessionTemplate.selectOne("eorEmployeeSqlMap.getEmployeeMasterIdBySsn", ssn);
		return mp;
	}
	
	@Override
    public EorEmployeeDataDto getW4InfoDataDetails(Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getW4InfoDataDetails");
		EorEmployeeDataDto w4InfoDataDto = new EorEmployeeDataDto();
		w4InfoDataDto = sessionTemplate.selectOne("eorEmployeeSqlMap.getW4InfoDataDetails", eorEmployeeId);
		return w4InfoDataDto;
    }
	
	@Override
    public String getEmployeeTypeByEmployeeTypeId(Integer employeeTypeId) {
		String employeeType;
		employeeType = sessionTemplate.selectOne("eorEmployeeSqlMap.getEmployeeTypeByEmployeeTypeId", employeeTypeId);
		return employeeType;
    }	

	@Override
    public void updateEorEmployeeAddress(String eorEmployeeId, String addressType,Integer updateUser) {
		logger.info("EorEmployeeDaoImpl -> updateEorEmployeePermanentAddress");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("addressType", addressType);
		params.put("updateUser", updateUser);
		sessionTemplate.update("eorEmployeeSqlMap.updateEorEmployeeAddress2", params);
    }
	@Override
	public List<Integer> getEorEmployeesIdBTypeId(Integer masterId, Integer eorEmplyeeTypeId){
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("masterId", masterId);
		params.put("eorEmplyeeTypeId", eorEmplyeeTypeId);
		List<Integer> eorEmployeeIds=sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeIdsByType", params);
		return eorEmployeeIds;
		
	}
	@Override
	public List<String> getEmployeeSSNByDetails(String last4SSN, String firstName, String lastName, Integer employeeTypeId, Integer eorId, String fEIN) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("last4SSN", last4SSN);
		params.put("firstName", firstName);
		params.put("lastName", lastName);
		params.put("employeeTypeId", employeeTypeId);
		params.put("eorId", eorId);
		params.put("fEIN", fEIN);
		List<String> ssn = sessionTemplate.selectList("eorEmployeeSqlMap.getEmployeeSSNByDetails", params);
		return ssn;
	}
	
	@Override
	public List<OnboardingDirectDepositDetailsDto> getOnboardingEmployeeDDDetailsBySSN(String ssn, Integer employeeTypeId){
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", ssn);
		params.put("employeeTypeId", employeeTypeId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.getOnboardingEmployeeDDDetailsBySSN", params);
	}

	@Override
	public List<Integer> getEorEmployeesIdByTypeId(Integer masterId, Integer eorEmplyeeTypeId) {

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("masterId", masterId);
		params.put("eorEmplyeeTypeId", eorEmplyeeTypeId);
		List<Integer> eorEmployeeIds=sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeIdsByType", params);
		return eorEmployeeIds;
		
		}

	@Override
	@Transactional
	public void updatingIsDirectDepositFlag(String ssn, Integer employeeTypeId, Long payrollInputId, Integer isDirectDeposit, String source, Integer updateUser){
		List<OnboardingDirectDepositDetailsDto> eorEmployeeDDDetails = this.getOnboardingEmployeeDDDetailsBySSN(ssn, employeeTypeId);
		for (OnboardingDirectDepositDetailsDto onboardingDirectDepositDetailsDto : eorEmployeeDDDetails) {
			EorEmployeeData eorEmployeeData = new EorEmployeeData();
			eorEmployeeData = commonDao.getEntityById(EorEmployeeData.class, onboardingDirectDepositDetailsDto.getEorEmployeeId());
			if(Pattern.matches("A|D|P", eorEmployeeData.getEmployeeStatus())) {
				eorEmployeeData.setIsDirectDeposit(isDirectDeposit);
				eorEmployeeData.setSource(source == null ? eorEmployeeData.getSource() : source);
				eorEmployeeData.setLastPayrollInputId(payrollInputId == null ? eorEmployeeData.getLastPayrollInputId() : payrollInputId);
				eorEmployeeData.setUpdateCount(eorEmployeeData.getUpdateCount() + 1);
				eorEmployeeData.setUpdateDatetime(new Date());
				eorEmployeeData.setUpdateUser(updateUser);
				eorEmployeeData = this.saveOrUpdateEorEmployeeData(eorEmployeeData);
			}
		}
	}

	@Override
	public Integer getIsGarnishmentExist(Integer eorEmployeeGarnishmentId) {
		Integer isGarnishmentExist = sessionTemplate.selectOne("eorEmployeeSqlMap.getIsGarnishmentExist", eorEmployeeGarnishmentId);
		return isGarnishmentExist;
	}


   public List<ClientEmployee> getEmployeeDetails(Long eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> getEmployeeDetails for eorEmployeeId"+eorEmployeeId);
		return sessionTemplate.selectList("eorEmployeeSqlMap.fetchClientEmployee", eorEmployeeId);
   }

	@Override
	public Integer checkDeductionInUse(EorEmployeeDeductionDto eorEmployeeDeductionDto) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionDto.getEorEmployeeDeductionId());
		params.put("eorEmployeeId", eorEmployeeDeductionDto.getEorEmployeeId());
		Integer isDeductionInUse = sessionTemplate.selectOne("eorEmployeeSqlMap.checkDeductionInUse", params);
		return isDeductionInUse;
	}

	@Override
	public EorEmployeeClientRehire getEorEmployeeClientRehireData(Integer clientId, Integer eorEmployeeId) {
		logger.info("EorEmployeeDaoImpl -> selectCorpSSNExists");
		EorEmployeeClientRehire eorEmployeeClientRehire = new EorEmployeeClientRehire();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("eorEmployeeId", eorEmployeeId);
		List<EorEmployeeClientRehire> list = sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeClientRehireData", params);
		if(list.isEmpty() && list.size() == 0){
			return eorEmployeeClientRehire;
		}else {
			return list.get(0);
		}
	}

	@Override
	public List<Map<String, Object>> getEmployeeDataByParams(Integer eorId, String ssn, String lastFourSsn, Integer clientId, String lastName, Integer clientAlternateId) throws Exception{
		logger.info("EorEmployeeDaoImpl -> getEmployeeDataByParams");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", ssn);
		params.put("lastFourSsn", lastFourSsn);
		params.put("clientId", clientId);
		params.put("lastName", lastName);
		params.put("clientAlternateId", clientAlternateId);
		List<Map<String, Object>> result = rptSessionTemplate.selectList("eorEmployeeSqlMap.getEmployeeDataByParams", params);
		return result;
	}

	@Override
	public List<Map<String, Object>> getEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId){
		List<Map<String, Object>> result = rptSessionTemplate.selectList("eorEmployeeSqlMap.getEmployeeDeductionByEorEmployeeId", eorEmployeeId);
		return result;
	}

	@Override
	public List<Map<String, Object>> getEmployeeDetailsByEorEmployeeId(Integer eorEmployeeId, Integer clientId, Integer clientAlternativeId, Integer eorId) throws Exception{
		logger.info("EorEmployeeDaoImpl -> getEmployeeDetailsByEorEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("clientAlternativeId", clientAlternativeId);
		params.put("eorId", eorId);
		List<Map<String, Object>> result = rptSessionTemplate.selectList("eorEmployeeSqlMap.getEmployeeDetailsByEorEmployeeId", params);
		return result;
	}

	@Override
	public List<EorEmployeeDto> getEorEmployeeMatchList(String firstName, String lastName, String ssn, Integer eorId, Integer alternateClientEmployeeId, String taxId) {
		logger.info("EorEmployeeDaoImpl -> getEorEmployeeMatchList");

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", ssn);
		params.put("firstName", firstName);
		params.put("lastName", lastName);
		params.put("alternateEmployeeId", alternateClientEmployeeId);
		params.put("taxId", taxId);
		if(CommonUtil.nullCheck(taxId).length()>0){
			params.put("employeeTypeId", 2);
		}
		else{
			params.put("employeeTypeId", "%");
		}

		List<EorEmployeeDto> eorEmpMappingList = sessionTemplate.selectList("eorEmployeeSqlMap.getEorEmployeeMatchList", params);
		return eorEmpMappingList;
	}

	@Override
	public Integer getLatestEorEmployeeIdByPaySheet(Integer eorId, String ssn){
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("ssn", ssn);

		Integer eorEmpId = sessionTemplate.selectOne("eorEmployeeSqlMap.getLatestEorEmployeeIdByPaySheet",params);
		return eorEmpId;
	}

	@Override
	public EorEmployeeData getFreshEorEmployeeDataById(Integer eorEmployeeId) {
		EorEmployeeData entity = entityManager.find(EorEmployeeData.class, eorEmployeeId);
		if (entity != null) {
			entityManager.detach(entity);
		}
		return entityManager.find(EorEmployeeData.class, eorEmployeeId);
	}
}