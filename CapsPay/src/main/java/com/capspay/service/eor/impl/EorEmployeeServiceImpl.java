package com.capspay.service.eor.impl;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.*;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.eor.*;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.client.ClientService;
import com.capspay.service.common.CommonService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.NoteService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.security.UserService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.utils.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.google.gson.Gson;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.*;

/**
 * This service class performs CRUD operation for the (eor employee) table
 * 
 * @author svangara
 * 
 */
@Service(value = "eorEmployeeService")
@Transactional
public class EorEmployeeServiceImpl extends ConcurrencyControllServiceUtility implements EorEmployeeService {

	private static final Logger logger = LoggerFactory.getLogger(EorEmployeeServiceImpl.class);

	@Autowired
	EorEmployeeDao eorEmployeeDao;

	@Autowired
	SymmetryAddressVerificationService addressVerificationService;
	
	@Autowired
	EmailService emailService;
	

	@Autowired
	CommonService commonService;
	
	@Autowired
	ClientEmployeeDao clientEmployeeDao;

	@Autowired
	private ProjectDao projectDao;

	@Autowired
	UserService userService;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	CommonDao commonDao;

	@Autowired
	BatchDao batchDao;

	@Autowired
	PayrollInputDao payrollInputDao;

	@Autowired
	TimecardDao timecardDao;

	@Autowired
	NoteService noteService;

	@Autowired
	ClientService clientService;

	@Override
	public List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId, String searchType, String sscn, String lastName,
			Integer employeeId, String phone, String corporation, String corporationFedId, String firstName,
			Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter)
			throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmpolyeeSearchList");
		try {
			return eorEmployeeDao.getEorEmpolyeeSearchList(eorId, searchType, sscn, lastName, employeeId, phone,
					corporation, corporationFedId, firstName, page, startIndex, pageSize, sortColumn, sortDirection,
					filter);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeSearchDto> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy,
			Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection)
			throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeSearchByParams");
		try {
			if ((sortColumn == null) || (sortColumn.length() < 1)) {
				sortColumn = "last_name ";
			}
			if ((sortDirection == null) || (sortDirection.length() < 1)) {
				sortDirection = "ASC";
			}
			String sortParams = null;
			if ("lastName".equalsIgnoreCase(sortColumn)) {
				sortParams = "lastName " + sortDirection;
			} else if ("firstName".equalsIgnoreCase(sortColumn)) {
				sortParams = "firstName " + sortDirection;
			} else if ("ssn".equalsIgnoreCase(sortColumn)) {
				sortParams = "ssn " + sortDirection;
			} else if("alternateEmployeeID".equalsIgnoreCase(sortColumn)) {
				sortParams = "alternateEmployeeID " + sortDirection;
			} else if("employeeType".equalsIgnoreCase(sortColumn)) {
				sortParams = "employeeType " + sortDirection;
			} else if("state".equalsIgnoreCase(sortColumn)) {
				sortParams = "state " + sortDirection;
		    } else if("phone".equalsIgnoreCase(sortColumn)) {
			    sortParams = "phone " + sortDirection;
		    } else if("corporationName".equalsIgnoreCase(sortColumn)) {
			    sortParams = "corporationName " + sortDirection;
		    }
					
			return eorEmployeeDao.getEorEmployeeSearchByParams(eorId, searchType, searchBy, startIndex, pageSize, sortParams, 0);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<EorEmployeeSearchDto> getEorEmployeeExternalSearch(Integer eorId, Integer clientId, String SSCN) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeExternalSearch");
		try {
			return eorEmployeeDao.getEorEmployeeExternalSearch(eorId, clientId, SSCN);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeDataDetails");
		try {
			return eorEmployeeDao.getEorEmployeeDataDetails(eorId, eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeClientRehireList");
		try {
			return eorEmployeeDao.getEorEmployeeClientRehireList(eorId, clientId, eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public CnCAddressDto getPSDcode(CnCAddressDto cncAddressDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getPSDcode");
		try {
			AddressVerificationData avd = new AddressVerificationData();
			avd.setOriginalAddress1(cncAddressDto.getAddress1());
			avd.setOriginalAddress2(cncAddressDto.getAddress2());
			avd.setOriginalCity(cncAddressDto.getCity());
			avd.setOriginalState(cncAddressDto.getState());
			avd.setOriginalZip(cncAddressDto.getZip());

			cncAddressDto.setAddress1(getFormattedAddress(cncAddressDto.getAddress1()));
			
			avd.setOriginalAddress(cncAddressDto.getAddress1()
					+ STR_COMMA_SPACE + cncAddressDto.getAddress2()
					+ STR_COMMA_SPACE + cncAddressDto.getCity()
					+ STR_COMMA_SPACE + cncAddressDto.getState()
					+ STR_COMMA_SPACE + cncAddressDto.getZip());

			avd = addressVerificationService.psdCode(avd);
			
				cncAddressDto.setpSDCode(avd.getpSDCode());
				cncAddressDto.setpSDRate(avd.getpSDRate());
				
			return cncAddressDto;
		}
		catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		 }
	} 

	@Override
	public EorEmployeeDataDto saveOrUpdateEorEmployeeData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		try {
		
			if(eorEmployeeDataDto.getEorEmployeeMasterId() == null &&  eorEmployeeDataDto.getSsn()!=null) {
			
				Map<String, Integer> mp=this.eorEmployeeDao.getEmployeeMasterIdBySsn(eorEmployeeDataDto.getSsn());
				if(mp!=null) {
				eorEmployeeDataDto.setEorEmployeeMasterId(Integer.valueOf(mp.get("masterId")+""));
				eorEmployeeDataDto.setUpdateCount(Integer.valueOf(mp.get("updateCount")+""));
				}else if(CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US") && CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeStatus()).equalsIgnoreCase("A")) {
						AddressVerificationData avd = new AddressVerificationData();
						avd.setOriginalAddress1(eorEmployeeDataDto.getpAddressLine1());
						avd.setOriginalAddress2(EMPTY_STRING);
						avd.setOriginalCity(eorEmployeeDataDto.getpCity());
						avd.setOriginalState(eorEmployeeDataDto.getpState());
						avd.setOriginalZip(eorEmployeeDataDto.getpZip());
					eorEmployeeDataDto.setpAddressLine1(getFormattedAddress((eorEmployeeDataDto.getpAddressLine1() != null ? eorEmployeeDataDto.getpAddressLine1() : CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()))));
						avd.setOriginalAddress(eorEmployeeDataDto.getpAddressLine1()
								+ STR_COMMA_SPACE + EMPTY_STRING
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getpCity()
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getpState()
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getpZip());
						avd = addressVerificationService.geoCodeAddressNew(avd);
						if(!avd.isGeoCoded()){
							eorEmployeeDataDto.setAddressMessage("Error in "+ (eorEmployeeDataDto.getpAddressLine1() != null ? "Permanent" : "Mailing")+" Address");
							throw new Exception(ApplicationConstants.GEOCODE_ADDRESS_VALIDATION);
						}
				}
			}
			Integer empDeleted=eorEmployeeDataDto.getDeleted();
			Integer employeeId = eorEmployeeDataDto.getEorEmployeeId();
			Integer masterId=eorEmployeeDataDto.getEorEmployeeMasterId();
			Integer eorEmployeeTypeId=eorEmployeeDataDto.getEmployeeTypeId();	
			String action ="";
			

			List<Integer> eorEmployeeIds=this.eorEmployeeDao.getEorEmployeesIdByTypeId(masterId,eorEmployeeTypeId);
			if(CollectionUtils.isEmpty(eorEmployeeIds) && CommonUtil.nullCheck(employeeId) !=0) {
				eorEmployeeIds.add(employeeId);
			}
			EorEmployeeMaster eorEmployeeMaster = new EorEmployeeMaster();
			EorEmployeeData eorEmployeeData = new EorEmployeeData();
			if(eorEmployeeDataDto.getPaystubNotificationOptIn() == null) {
				eorEmployeeDataDto.setPaystubNotificationOptIn(0);
			}
			if(CommonUtil.nullCheck(eorEmployeeDataDto.getIsPaperlessW2OptIn())== 0 ) {
				eorEmployeeDataDto.setIsPaperlessW2OptIn(0);
			}
			eorEmployeeDataDto.setIsNonBinary(CommonUtil.nullCheck(eorEmployeeDataDto.getIsNonBinary()));
			Integer existingFedId = 0;
			// Integer eorEmployeeId = eorEmployeeDataDto.getEorEmployeeId();
			
			
			 //exclude Concurrency check   for fms
			 if(eorEmployeeDataDto.getIsFMSRequest()!=1){
				// check for Concurrency Control
			if (eorEmployeeDataDto.getEorEmployeeMasterId() != null && eorEmployeeDataDto.getEorEmployeeMasterId() > 0) {
				eorEmployeeMaster = getEntityById(EorEmployeeMaster.class, eorEmployeeDataDto.getEorEmployeeMasterId());
				checkConcurrencyControl(eorEmployeeMaster.getUpdateCount(), eorEmployeeDataDto.getUpdateCount());
			}
			 }
			
			if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
				existingFedId = this.eorEmployeeDao.selectCorporationFed(
						eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId(), eorEmployeeDataDto.getEorId(),
						eorEmployeeDataDto.getEorEmployeeId(), eorEmployeeDataDto.getEorEmployeeCorporationDto().getCorpName());
				if (existingFedId >= 1) {
					String corpName = eorEmployeeDataDto.getEorEmployeeCorporationDto().getCorpName();
					
					eorEmployeeDataDto.setMessage(corpName + " corporation for Employee " + eorEmployeeDataDto.getSsn() + " is already in use.");
					existingFedId = 0;
//					eorEmployeeDataDto.setpUpdateCount(-1);
				}
			}
			if (existingFedId == 0 || existingFedId == 1) {
				Boolean ssnExists = null;
				Boolean alternateIDExists = null;
				// duplicate SSN can exist if only one is active
				// When inserting corps, bypass check when status is not active.
				// non-corps get checked anyway.
				if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
					if ((eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) && !eorEmployeeDataDto.getEmployeeStatus().equals("A")) {
						ssnExists = false;
					} else if (eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) {
						ssnExists = (Integer) this.eorEmployeeDao.selectCorpSSNExists(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId()) == 0 ? false : true;
					} else {
						ssnExists = (Integer) this.eorEmployeeDao.selectNonCorpSSNExists(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId()) == 0 ? false : true;
					}
				} else {
					if (eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) {
						ssnExists = (Integer) this.eorEmployeeDao.selectCorpSSNExists(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId()) == 0 ? false : true;
					} else {
						ssnExists = (Integer) this.eorEmployeeDao.selectNonCorpSSNExists(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId()) == 0 ? false : true;
					}
				}
				if (!eorEmployeeDataDto.getEmployeeStatus().equals("A")) {
					alternateIDExists = false;
				} else if (eorEmployeeDataDto.getAlternateEmployeeID() !=null && !eorEmployeeDataDto.getAlternateEmployeeID().isEmpty()) {
					alternateIDExists = (Integer) this.eorEmployeeDao.selectAlternateIDExists(eorEmployeeDataDto.getAlternateEmployeeID(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId(), eorEmployeeDataDto.getSsn()) == 0 ? false : true;
				}
				
				if (ssnExists != null && ssnExists) {
					String type = "as an Employee ";
					String addOn = "";
					if (eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) {
						type = "as an active CORP ";
						addOn = "Only one corp can be active at a time.";
					}
					eorEmployeeDataDto.setMessage("SSN " + eorEmployeeDataDto.getSsn() + " already exists " + type + "and cannot be duplicated. " + addOn);
					return eorEmployeeDataDto;
				}
				if (alternateIDExists != null && alternateIDExists) {
					eorEmployeeDataDto.setMessage("Alternate Employee ID " + eorEmployeeDataDto.getAlternateEmployeeID() + " already exists as an Employee and cannot be duplicated.");
					return eorEmployeeDataDto;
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
				if (StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())) {
					eorEmployeeDataDto.setCitizenStatus(null);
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
				if (eorEmployeeDataDto.getSource() != null && eorEmployeeDataDto.getSource().equals("CAPSPAY") && eorEmployeeDataDto.getEmployeeStatus().equals("D")) {
					eorEmployeeDataDto.setMessage("EOR Employee cannot be save/update with employee status as Draft from CapsPay");
					return eorEmployeeDataDto;
				}
				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeMaster);

				if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
					eorEmployeeMaster.setEorEmployeeMasterId(null);
					eorEmployeeMaster.setUpdateCount(0);
					eorEmployeeMaster.setUpdateDatetime(new Date());
					eorEmployeeMaster.setCreateDatetime(new Date());
					eorEmployeeMaster = this.eorEmployeeDao.saveOrUpdateEorEmployeeMaster(eorEmployeeMaster);
					BeanUtils.copyProperties(eorEmployeeMaster, eorEmployeeDataDto);
					// an indicator that a new employee was created... for UI hints
					eorEmployeeDataDto.setNewEorEmployee(true);
                    if(eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() == 0) {
                    	eorEmployeeDataDto.setEorEmployeeMasterId(null);
                    }
					if (eorEmployeeDataDto.getAgentId() == null || eorEmployeeDataDto.getAgentId() == 0) {
						eorEmployeeDataDto.setAgentId(null);
					}
					// insert Eor Employee Data
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeData);
					eorEmployeeData.setEorEmployeeId(null);
					eorEmployeeData.setUpdateCount(0);
					if (eorEmployeeData.getSource() == null || eorEmployeeData.getSource().isEmpty()) {
						eorEmployeeData.setSource("CapsPay");
					}					
					eorEmployeeData.setUpdateDatetime(new Date());
					eorEmployeeData.setCreateDatetime(new Date());
					action ="Add";
					if(eorEmployeeDataDto.getLoiUpdateDatetime()!=null){
						eorEmployeeData.setLoiUpdateDatetime( new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(eorEmployeeDataDto.getLoiUpdateDatetime()));
					}					
					eorEmployeeData = this.eorEmployeeDao.saveOrUpdateEorEmployeeData(eorEmployeeData);
					BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
				} else {
					if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()) == 0 || CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()) < 1) {
						eorEmployeeDataDto.setNewEorEmployee(true);
						eorEmployeeData.setCreateDatetime(new Date());
						
					}
					eorEmployeeMaster.setUpdateDatetime(new Date());
					eorEmployeeMaster.setUpdateCount(eorEmployeeDataDto.getUpdateCount() + 1);
					if(eorEmployeeDataDto.getLoiUpdateDatetime()!=null){
						eorEmployeeData.setLoiUpdateDatetime( new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(eorEmployeeDataDto.getLoiUpdateDatetime()));
					}	
					//reatain master details
					if(CommonUtil.nullCheck(eorEmployeeDataDto.getIsRetainMasterData())!=1) 
					{
					eorEmployeeMaster = this.eorEmployeeDao.saveOrUpdateEorEmployeeMaster(eorEmployeeMaster);
					}
					else
                    {
						eorEmployeeMaster = getEntityById(EorEmployeeMaster.class, eorEmployeeDataDto.getEorEmployeeMasterId());
                    }
					
					// update and delete Eor Employee Data
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeData);
					eorEmployeeData.setUpdateCount(eorEmployeeDataDto.getUpdateCount() + 1);
					eorEmployeeData.setUpdateDatetime(new Date());
					eorEmployeeData = this.eorEmployeeDao.saveOrUpdateEorEmployeeData(eorEmployeeData);
					BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
					if(CommonUtil.nullCheck(eorEmployeeDataDto.getIsRetainMasterData())!=0) {
	                    BeanUtils.copyProperties(eorEmployeeMaster,eorEmployeeDataDto);
	                    }
					ClientEmployee clientEmployee = new ClientEmployee();
					BeanUtils.copyProperties(eorEmployeeDataDto, clientEmployee);
					List<ClientEmployee> clientEmployeeList = this.eorEmployeeDao.getEmployeeDetails(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()).longValue());
					if (clientEmployeeList != null && !clientEmployeeList.isEmpty()) {
						for (ClientEmployee clientemployee : clientEmployeeList) {
							if(clientemployee!=null) {
								clientEmployee.setSsn(eorEmployeeDataDto.getSsn());
								clientEmployee.setLastName(eorEmployeeDataDto.getLastName());
								clientEmployee.setFirstName(eorEmployeeDataDto.getFirstName());
								clientEmployee.setAmEmployeeNumber(eorEmployeeDataDto.getSsn());
								clientEmployee.setUpdateDatetime(new Date());
								clientEmployee.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
								clientEmployee.setUpdateCount(CommonUtil.nullCheck(clientEmployee.getUpdateCount()) + 1);
								clientEmployee.setDeleted(0);
								clientEmployee.setSource("EOR_EMP");
								clientEmployee.setClientEmployeeId(clientemployee.getClientEmployeeId());
								clientEmployee.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
								clientEmployee.setClientId(clientemployee.getClientId());
								clientEmployee.setWorkersCompTypeCode(clientemployee.getWorkersCompTypeCode());
								clientEmployee.setEmail(clientemployee.getEmail());
								clientEmployee.setSutaState(clientemployee.getSutaState());
								clientEmployee.setIsCorpInd(clientemployee.getIsCorpInd());
								clientEmployee.setIsCEDraft(clientemployee.getIsCEDraft());
								//update client employee
								this.eorEmployeeDao.updateClientEmployee(clientEmployee);
							}
						}

					}
				}

				// CRUD operation for Client Alternate Employee ID
				if (eorEmployeeDataDto.getClientId() != null && eorEmployeeDataDto.getClientEmployeeAlternateID() != null) {
					List<String> clientAlternateEmpIDExists = this.eorEmployeeDao.checkClientEmployeeAlternateIDExists(eorEmployeeDataDto.getClientEmployeeAlternateID(), eorEmployeeDataDto.getClientId(), eorEmployeeDataDto.getSsn());
					if (!clientAlternateEmpIDExists.isEmpty()) {
						String message = "Alternate Employee Id #"+ eorEmployeeDataDto.getClientEmployeeAlternateID() +" is already mapped to ";
						if (clientAlternateEmpIDExists.size() == 1) {
							message = message + clientAlternateEmpIDExists.get(0);
						} else {
							message = message + "below SSN's";
							for (String msg : clientAlternateEmpIDExists) {
								message = message +" <br>"+ msg;
							}
						}
						eorEmployeeDataDto.setMessage(message);
						return eorEmployeeDataDto;
					}
					EorEmployeeClient eorEmployeeClient = new EorEmployeeClient();
					int eorEmployeeClientId = this.eorEmployeeDao.getEorEmployeeClientAlternateId(eorEmployeeDataDto.getClientId(), eorEmployeeDataDto.getEorEmployeeId());
					if (eorEmployeeClientId != 0) {
						this.eorEmployeeDao.deleteEorEmployeeClient(eorEmployeeClientId, eorEmployeeDataDto.getUpdateUser());							
					}
					
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeClient);
					eorEmployeeClient.setEorEmployeeClientId(null);
					eorEmployeeClient.setDeleted(0);
					eorEmployeeClient.setUpdateDatetime(new Date());
					eorEmployeeClient.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeClient.setCreateDatetime(new Date());
					eorEmployeeClient.setCreatedBy(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeClient = this.eorEmployeeDao.saveOrUpdateEorEmployeeClient(eorEmployeeClient);
					BeanUtils.copyProperties(eorEmployeeClient, eorEmployeeDataDto);
				}
				
				// CRUD operation for Client Rehire Eor Employee
				if (eorEmployeeDataDto.getClientId() != null) {
					EorEmployeeClientRehire eorEmployeeClientRehire = new EorEmployeeClientRehire();
					if (eorEmployeeDataDto.getClientHireDate() == null || eorEmployeeDataDto.getClientHireDate().equals(EMPTY_STRING)) {
						eorEmployeeDataDto.setClientHireDate(null);
					}
					if (eorEmployeeDataDto.getRehireDate() == null || eorEmployeeDataDto.getRehireDate().equals(EMPTY_STRING)) {
						eorEmployeeDataDto.setRehireDate(null);
					}
					if (eorEmployeeDataDto.getClientTermDate1() == null || eorEmployeeDataDto.getClientTermDate1().equals(EMPTY_STRING)) {
						eorEmployeeDataDto.setClientTermDate1(null);
					}
					if (eorEmployeeDataDto.getClientTermDate2() == null || eorEmployeeDataDto.getClientTermDate2().equals(EMPTY_STRING)) {
						eorEmployeeDataDto.setClientTermDate2(null);
					}
					int eorEmployeeClientRehireId = this.eorEmployeeDao.getEorEmployeeClientRehireExisting(eorEmployeeDataDto.getClientId(), eorEmployeeDataDto.getEorEmployeeId());
					if (eorEmployeeClientRehireId == 0) {
						if (eorEmployeeDataDto.getRehireDate() != null || eorEmployeeDataDto.getClientHireDate() != null || eorEmployeeDataDto.getClientTermDate1() != null || eorEmployeeDataDto.getClientTermDate2() != null) {
							// insert
							BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeClientRehire);
							eorEmployeeClientRehire.setEorEmployeeClientRehireId(null);
							eorEmployeeClientRehire.setUpdateDatetime(new Date());
							eorEmployeeClientRehire.setDeleted(0);
							eorEmployeeClientRehire = this.eorEmployeeDao.saveOrUpdateEorEmployeeClientRehire(eorEmployeeClientRehire);

						}
					} else {
						if (eorEmployeeDataDto.getRehireDate() != null || eorEmployeeDataDto.getClientHireDate() != null || eorEmployeeDataDto.getClientTermDate1() != null || eorEmployeeDataDto.getClientTermDate2() != null) {
							// delete & update
							this.eorEmployeeDao.deleteEorEmployeeClientRehire(eorEmployeeClientRehireId);
							// update
							BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeClientRehire);
							eorEmployeeClientRehire.setEorEmployeeClientRehireId(null);
							eorEmployeeClientRehire.setUpdateDatetime(new Date());
							eorEmployeeClientRehire.setDeleted(0);
							eorEmployeeClientRehire = this.eorEmployeeDao.saveOrUpdateEorEmployeeClientRehire(eorEmployeeClientRehire);
						} else {
							// delete
							this.eorEmployeeDao.deleteEorEmployeeClientRehire(eorEmployeeClientRehireId);
						}
					}
					employeeId=eorEmployeeDataDto.getEorEmployeeId();
					BeanUtils.copyProperties(eorEmployeeClientRehire, eorEmployeeDataDto);
				}
				if(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId())==0)
				{
					eorEmployeeDataDto.setEorEmployeeId(employeeId);
					
				}
				// Permanent Address
				if (eorEmployeeDataDto.getPermanentAddressIsLatest() != null && eorEmployeeDataDto.getPermanentAddressIsLatest() == 1) {
					
					EorEmployeePermanentAddress eorEmployeePermanentAddress = new EorEmployeePermanentAddress();
					
					if (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") && CommonUtil.nullCheck(empDeleted) == 0) {
						
						AddressVerificationData avd = new AddressVerificationData();
						avd.setOriginalAddress1(eorEmployeeDataDto.getpAddressLine1());
						avd.setOriginalAddress2(EMPTY_STRING);
						avd.setOriginalCity(eorEmployeeDataDto.getpCity());
						avd.setOriginalState(eorEmployeeDataDto.getpState());
						avd.setOriginalZip(eorEmployeeDataDto.getpZip());

						eorEmployeeDataDto.setpAddressLine1(getFormattedAddress(eorEmployeeDataDto.getpAddressLine1()));
						
						avd.setOriginalAddress(eorEmployeeDataDto.getpAddressLine1()
								+ STR_COMMA_SPACE + EMPTY_STRING
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getpCity()
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getpState()
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getpZip());

						avd = addressVerificationService.geoCodeAddressNew(avd);

						if (avd.isGeoCoded()) {
							eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
							eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
							eorEmployeeDataDto.setpState(avd.getNormalizedState());
							eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
							eorEmployeeDataDto.setpAddressGeocode(avd.getLocationCode());
							eorEmployeeDataDto.setpMunicipalityCode(avd.getMunicipalityCode());
							eorEmployeeDataDto.setpSchoolDistrictCode(avd.getSchoolDistrictCode());
							eorEmployeeDataDto.setpTransitDistrictCode(avd.getTransitDistrictCode());
						} else {
							eorEmployeeDataDto.setAddressMessage("Error in Permanent Address");
							throw new Exception(ApplicationConstants.GEOCODE_ADDRESS_VALIDATION);
						}
					} else {
						eorEmployeeDataDto.setpAddressGeocode("");
						eorEmployeeDataDto.setpMunicipalityCode("");
						eorEmployeeDataDto.setpSchoolDistrictCode("");
						eorEmployeeDataDto.setpTransitDistrictCode("");
					}
					String otherSsn = null;
					// check if any EOR-employee in this EOR has the same name
					// and address
					otherSsn = (String) this.eorEmployeeDao.selectPossibleDuplicateSsn(
							eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(),
							eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getLastName(),
							eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getEorId(),
							eorEmployeeDataDto.getEorEmployeeId());
					if ((otherSsn != null) && (!otherSsn.isEmpty())) {
						String corpMessage = eorEmployeeDataDto.getMessage();
						if (corpMessage == null || corpMessage.equals(EMPTY_STRING)) {
							eorEmployeeDataDto.setMessage("SSN " + otherSsn + " has the same name and address - please check this.");
						} else {
							eorEmployeeDataDto.setMessage("SSN " + otherSsn + " has the same name and address - please check this." +corpMessage);
						}
						
					}
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeePermanentAddress);
					// This is a new record with no ideorEmployee id.
					if (eorEmployeePermanentAddress.getpEorEmployeeId() == null) {
						eorEmployeePermanentAddress.setpEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					}

					DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);

					// Get the date today using Calendar object.
					Date today = Calendar.getInstance().getTime();
					// Using DateFormat format method we can create a string
					// representation of a date with the defined format.
					String effctiveDate = df.format(today);
					if (!eorEmployeeIds.isEmpty()) {
						this.eorEmployeeDao.updateEorEmployeeAddress(StringUtils.join(eorEmployeeIds, ','), "P",eorEmployeeDataDto.getUpdateUser());
					}
					
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpAddressLine1())) {
						eorEmployeePermanentAddress.setpAddressLine1(null);
					}
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpAddressLine2())) {
						eorEmployeePermanentAddress.setpAddressLine2(null);
					}
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpState())) {
						eorEmployeePermanentAddress.setpState(null);
					}
					eorEmployeePermanentAddress.setpEffectiveDate(effctiveDate);
					eorEmployeePermanentAddress.setpAddressType("P");
					eorEmployeePermanentAddress.setpUpdateDatetime(new Date());
					eorEmployeePermanentAddress.setpCreateDatetime(new Date());
					eorEmployeePermanentAddress.setpUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeePermanentAddress.setpDeleted(0);
					eorEmployeePermanentAddress.setpIsLatest(1);
					eorEmployeePermanentAddress.setpIsMailingActive(0);
					eorEmployeePermanentAddress.setpUpdateCount(eorEmployeeDataDto.getUpdateCount());
					
					eorEmployeePermanentAddress.setpAddressLine1(getFormattedAddress(eorEmployeePermanentAddress.getpAddressLine1()));
					eorEmployeePermanentAddress.setpAddressLine2(getFormattedAddress(eorEmployeePermanentAddress.getpAddressLine2()));
					
					if (eorEmployeePermanentAddress.getpEorEmployeeAddressId() == null || eorEmployeePermanentAddress.getpEorEmployeeAddressId() == 0) {
						EorEmployeePermanentAddress defaultEorEmployeePermanentAddress = new EorEmployeePermanentAddress();
						List<EorEmployeePermanentAddress> eorEmployeePermanentAddressList = new ArrayList<EorEmployeePermanentAddress>();
						BeanUtils.copyProperties(eorEmployeePermanentAddress, defaultEorEmployeePermanentAddress);
						defaultEorEmployeePermanentAddress.setpEffectiveDate("2014-01-01");
						defaultEorEmployeePermanentAddress.setpIsLatest(0);
						eorEmployeePermanentAddressList.add(eorEmployeePermanentAddress);
						eorEmployeePermanentAddressList.add(defaultEorEmployeePermanentAddress);
						if (!eorEmployeePermanentAddressList.isEmpty()) {
							for (EorEmployeePermanentAddress newEorEmployeePemanentAddress : eorEmployeePermanentAddressList) {
								newEorEmployeePemanentAddress.setpEorEmployeeAddressId(null);
								eorEmployeePermanentAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(newEorEmployeePemanentAddress);							
								}
						}
						if(!eorEmployeeIds.isEmpty()) {

								for(Integer empId:eorEmployeeIds) {
									if(!empId.equals(employeeId)) {
										EorEmployeePermanentAddress eorEmployeePermanentAddress2 = new EorEmployeePermanentAddress();
										BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeePermanentAddress2);
										eorEmployeePermanentAddress2.setpEorEmployeeAddressId(null);
										eorEmployeePermanentAddress2.setpEorEmployeeId(empId);
										eorEmployeePermanentAddress2.setpUpdateDatetime(new Date());
										eorEmployeePermanentAddress2.setpIsLatest(1);
										eorEmployeePermanentAddress2 =	this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress2);
									}
									
								}
							}
					} else {
						for(Integer emplId:eorEmployeeIds) {
							
							if(emplId.equals(employeeId)) {
								eorEmployeePermanentAddress.setpEorEmployeeAddressId(null);
							eorEmployeePermanentAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress);
							BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeeDataDto);
							}
							else {
								EorEmployeePermanentAddress eorEmployeePermanentAddress2 = new EorEmployeePermanentAddress();
								BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeePermanentAddress2);
								eorEmployeePermanentAddress2.setpEorEmployeeAddressId(null);
								eorEmployeePermanentAddress2.setpEorEmployeeId(emplId);
								eorEmployeePermanentAddress2 =	this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress2);
							}
							}
					}
					
					//Update PA_RESIDENT_EXEMPTION param value default to false for MD State w4 when Res state is not PA
					if (eorEmployeePermanentAddress.getpState() != null && !eorEmployeePermanentAddress.getpState().equals("PA")) {
						this.eorEmployeeDao.updateMaryandStateW4Param(eorEmployeeDataDto.getEorEmployeeId(), eorEmployeeDataDto.getUpdateUser());
					}
					
					BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeeDataDto);

				}

				// Mailing Address
				if (eorEmployeeDataDto.getMailingAddressIsLatest() != null && eorEmployeeDataDto.getMailingAddressIsLatest() == 1) {
					EorEmployeeMailingAddress eorEmployeeMailingAddress = new EorEmployeeMailingAddress();	

					if (eorEmployeeDataDto.getMailingCountry() != null && eorEmployeeDataDto.getMailingCountry().equalsIgnoreCase("US") && CommonUtil.nullCheck(empDeleted) == 0) {
						AddressVerificationData avd = new AddressVerificationData();
						avd.setOriginalAddress1(eorEmployeeDataDto.getMailingAddressLine1());
						avd.setOriginalAddress2(EMPTY_STRING);
						avd.setOriginalCity(eorEmployeeDataDto.getMailingCity());
						avd.setOriginalState(eorEmployeeDataDto.getMailingState());
						avd.setOriginalZip(eorEmployeeDataDto.getMailingZip());
						
						eorEmployeeDataDto.setMailingAddressLine1(getFormattedAddress(eorEmployeeDataDto.getMailingAddressLine1()));
						
						avd.setOriginalAddress(eorEmployeeDataDto.getMailingAddressLine1()
								+ STR_COMMA_SPACE + EMPTY_STRING
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingCity()
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingState()
								+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingZip());

						avd = addressVerificationService.geoCodeAddressNew(avd);

						if (avd.isGeoCoded()) {
							eorEmployeeDataDto.setMailingAddressLine1(avd.getNormalizedAddress1());
							eorEmployeeDataDto.setMailingCity(avd.getNormalizedCity());
							eorEmployeeDataDto.setMailingState(avd.getNormalizedState());
							eorEmployeeDataDto.setMailingZip(avd.getNormalizedZip());
							eorEmployeeDataDto.setMailingAddressGeocode(avd.getLocationCode());
							eorEmployeeDataDto.setMailingMunicipalityCode(avd.getMunicipalityCode());
							eorEmployeeDataDto.setMailingSchoolDistrictCode(avd.getSchoolDistrictCode());
							eorEmployeeDataDto.setMailingTransitDistrictCode(avd.getTransitDistrictCode());
						} else {
							eorEmployeeDataDto.setAddressMessage("Error in Mailing Address");
							throw new Exception(ApplicationConstants.GEOCODE_ADDRESS_VALIDATION);
						}
					} else {
						eorEmployeeDataDto.setMailingAddressGeocode("");
						eorEmployeeDataDto.setMailingMunicipalityCode("");
						eorEmployeeDataDto.setMailingSchoolDistrictCode("");
						eorEmployeeDataDto.setMailingTransitDistrictCode("");
					}

					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeMailingAddress);
					// This is a new record with no eorEmployee id.
					if (eorEmployeeMailingAddress.getMailingEorEmployeeId() == null) {
						eorEmployeeMailingAddress.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					}

					DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
					Date today = Calendar.getInstance().getTime();
					String effctiveDate = df.format(today);

					if (eorEmployeeMailingAddress.getMailingEorEmployeeAddressId() != null) {
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
					}
					
					if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingAddressLine1())) {
						eorEmployeeMailingAddress.setMailingAddressLine1(null);
					}
					if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingAddressLine2())) {
						eorEmployeeMailingAddress.setMailingAddressLine2(null);
					}
					if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingState())) {
						eorEmployeeMailingAddress.setMailingState(null);
					}
					eorEmployeeMailingAddress.setMailingEffectiveDate(effctiveDate);
					eorEmployeeMailingAddress.setMailingAddressType("M");
					eorEmployeeMailingAddress.setMailingUpdateDatetime(new Date());
					eorEmployeeMailingAddress.setMailingCreateDatetime(new Date());
					eorEmployeeMailingAddress.setMailingUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeMailingAddress.setMailingDeleted(0);
					eorEmployeeMailingAddress.setMailingIsLatest(1);
					eorEmployeeMailingAddress.setMailingUpdateCount(eorEmployeeDataDto.getUpdateCount());
					//eorEmployeeMailingAddress.setMailingIsMailingActive(0);
					eorEmployeeMailingAddress.setMailingAddressLine1(getFormattedAddress(eorEmployeeMailingAddress.getMailingAddressLine1()));
					eorEmployeeMailingAddress.setMailingAddressLine2(getFormattedAddress(eorEmployeeMailingAddress.getMailingAddressLine2()));
					
					if (eorEmployeeMailingAddress.getMailingEorEmployeeAddressId() == null || eorEmployeeMailingAddress.getMailingEorEmployeeAddressId() == 0) {
						EorEmployeeMailingAddress defaultEorEmployeeMailingAddress = new EorEmployeeMailingAddress();
						List<EorEmployeeMailingAddress> eorEmployeeMailingAddressList = new ArrayList<EorEmployeeMailingAddress>();
						BeanUtils.copyProperties(eorEmployeeMailingAddress, defaultEorEmployeeMailingAddress);
						defaultEorEmployeeMailingAddress.setMailingEffectiveDate("2014-01-01");
						defaultEorEmployeeMailingAddress.setMailingIsLatest(0);
						eorEmployeeMailingAddressList.add(eorEmployeeMailingAddress);
						eorEmployeeMailingAddressList.add(defaultEorEmployeeMailingAddress);
						if (!eorEmployeeMailingAddressList.isEmpty()) {
							for (EorEmployeeMailingAddress newEorEmployeeMailingAddress : eorEmployeeMailingAddressList) {
								newEorEmployeeMailingAddress.setMailingEorEmployeeAddressId(null);
								eorEmployeeMailingAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(newEorEmployeeMailingAddress);
							}
						}
					} else {
						eorEmployeeMailingAddress.setMailingEorEmployeeAddressId(null);
						eorEmployeeMailingAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);
					}
					BeanUtils.copyProperties(eorEmployeeMailingAddress, eorEmployeeDataDto);
				}

				// W4 Federal
				if (eorEmployeeDataDto.getW4FederalIsLatest() != null && eorEmployeeDataDto.getW4FederalIsLatest() == 1) {
					EorEmployeeW4Federal eorEmployeeW4Federal = new EorEmployeeW4Federal();
					DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
					Date today = Calendar.getInstance().getTime();
					String effctiveDate = df.format(today);
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeW4Federal);

					if (eorEmployeeW4Federal.getEorEmployeeW4FederalId() != null) {
						this.eorEmployeeDao.updateEorEmployeeW4Federal(eorEmployeeDataDto.getEorEmployeeId());
					}
					
					if (eorEmployeeW4Federal.getW4FedEorEmployeeId() == null) {
						eorEmployeeW4Federal.setW4FedEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                    }
					
					if (StringUtils.isBlank(eorEmployeeW4Federal.getW4FederalExemptExpiry())) {
						eorEmployeeW4Federal.setW4FederalExemptExpiry(null);
					}
					
					if (StringUtils.isBlank(eorEmployeeW4Federal.getW4FederalSuiState())) {
						eorEmployeeW4Federal.setW4FederalSuiState(null);
					}
					
					if (StringUtils.isBlank(eorEmployeeW4Federal.getW4FederalFilingStatus())) {
						eorEmployeeW4Federal.setW4FederalFilingStatus(null);
					}
					
					eorEmployeeW4Federal.setW4FederalEffectiveDate(effctiveDate);
					eorEmployeeW4Federal.setW4FederalUpdateDatetime(new Date());
					eorEmployeeW4Federal.setW4FederalCreateDatetime(new Date());
					eorEmployeeW4Federal.setW4FederalUpdateCount(0);
					eorEmployeeW4Federal.setW4FederalUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeW4Federal.setW4FederalDeleted(0);
					eorEmployeeW4Federal.setW4FederalIsLatest(1);
					
					if (eorEmployeeW4Federal.getEorEmployeeW4FederalId() == null || eorEmployeeW4Federal.getEorEmployeeW4FederalId() == 0) {
						EorEmployeeW4Federal defaultEorEmployeeW4Federal = new EorEmployeeW4Federal();
						List<EorEmployeeW4Federal> eorEmployeeMailingAddressList = new ArrayList<EorEmployeeW4Federal>();
						BeanUtils.copyProperties(eorEmployeeW4Federal, defaultEorEmployeeW4Federal);
						defaultEorEmployeeW4Federal.setW4FederalEffectiveDate("2014-01-01");
						defaultEorEmployeeW4Federal.setW4FederalIsLatest(0);
						eorEmployeeMailingAddressList.add(eorEmployeeW4Federal);
						eorEmployeeMailingAddressList.add(defaultEorEmployeeW4Federal);
						if (!eorEmployeeMailingAddressList.isEmpty()) {
							for (EorEmployeeW4Federal newEorEmployeeW4Federal : eorEmployeeMailingAddressList) {
								newEorEmployeeW4Federal.setEorEmployeeW4FederalId(null);
								eorEmployeeW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeW4Federal(newEorEmployeeW4Federal);
							}
						}
					} else {
						eorEmployeeW4Federal.setEorEmployeeW4FederalId(null);
						eorEmployeeW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeW4Federal(eorEmployeeW4Federal);
					}
					BeanUtils.copyProperties(eorEmployeeW4Federal, eorEmployeeDataDto);
				}
				
				// Current W4 Federal
				if (eorEmployeeDataDto.getCurrentW4FederalIsLatest() != null && eorEmployeeDataDto.getCurrentW4FederalIsLatest() == 1) {
					EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal = new EorEmployeeCurrentW4Federal();
					DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
					Date today = Calendar.getInstance().getTime();
					String effctiveDate = df.format(today);
					int year = Calendar.getInstance().get(Calendar.YEAR);
					if (year < 2020) {
						effctiveDate = "2020-01-01";
					}
					
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeCurrentW4Federal);

					if (eorEmployeeCurrentW4Federal.getEorEmployeeCurrentW4FederalId() != null ) {
						this.eorEmployeeDao.updateEorEmployeeCurrentW4Federal(eorEmployeeDataDto.getEorEmployeeId());
					}
					if (eorEmployeeCurrentW4Federal.getCurrentW4FedEorEmployeeId() == null) {
						eorEmployeeCurrentW4Federal.setCurrentW4FedEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                    }
					
					if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalExemptExpiry())) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalExemptExpiry(null);
					}
					
					if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalSuiState())) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalSuiState(null);
					}
					
					if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalFilingStatus())) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalFilingStatus(null);
					}
					
					if (eorEmployeeCurrentW4Federal.getCurrentW4FederalDependentAmounts() == null) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalDependentAmounts(BigDecimal.ZERO);
					}
					
					if (eorEmployeeCurrentW4Federal.getCurrentW4FederalOtherIncome() == null) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalOtherIncome(BigDecimal.ZERO);
					}
					
					if (eorEmployeeCurrentW4Federal.getCurrentW4FederalDeductions() == null) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalDeductions(BigDecimal.ZERO);
					}
					
					if (eorEmployeeCurrentW4Federal.getCurrentW4FederalExtraWithholding() == null) {
						eorEmployeeCurrentW4Federal.setCurrentW4FederalExtraWithholding(BigDecimal.ZERO);
					}
					
					eorEmployeeCurrentW4Federal.setCurrentW4FederalEffectiveDate(effctiveDate);
					eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateDatetime(new Date());
					eorEmployeeCurrentW4Federal.setCurrentW4FederalCreateDatetime(new Date());
					eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateCount(0);
					eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeCurrentW4Federal.setCurrentW4FederalDeleted(0);
					eorEmployeeCurrentW4Federal.setCurrentW4FederalIsLatest(1);
					eorEmployeeCurrentW4Federal.setIsCurrentW4Federal(1);
					eorEmployeeCurrentW4Federal.setCurrentW4FederalNumAllowances(null);
					
					if (eorEmployeeCurrentW4Federal.getEorEmployeeCurrentW4FederalId() == null || eorEmployeeCurrentW4Federal.getEorEmployeeCurrentW4FederalId() == 0) {
						EorEmployeeCurrentW4Federal defaultEorEmployeeCurrentW4Federal = new EorEmployeeCurrentW4Federal();
						List<EorEmployeeCurrentW4Federal> eorEmployeeCurrentW4List = new ArrayList<EorEmployeeCurrentW4Federal>();
						BeanUtils.copyProperties(eorEmployeeCurrentW4Federal, defaultEorEmployeeCurrentW4Federal);
						defaultEorEmployeeCurrentW4Federal.setCurrentW4FederalEffectiveDate("2014-01-01");
						defaultEorEmployeeCurrentW4Federal.setCurrentW4FederalIsLatest(0);
						eorEmployeeCurrentW4List.add(eorEmployeeCurrentW4Federal);
						eorEmployeeCurrentW4List.add(defaultEorEmployeeCurrentW4Federal);
						if (!eorEmployeeCurrentW4List.isEmpty()) {
							for (EorEmployeeCurrentW4Federal newEorEmployeeCurrentW4Federal : eorEmployeeCurrentW4List) {
								newEorEmployeeCurrentW4Federal.setEorEmployeeCurrentW4FederalId(null);
								eorEmployeeCurrentW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeCurrentW4Federal(newEorEmployeeCurrentW4Federal);
							}
						}
					} else {
						eorEmployeeCurrentW4Federal.setEorEmployeeCurrentW4FederalId(null);
						eorEmployeeCurrentW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeCurrentW4Federal(eorEmployeeCurrentW4Federal);
					}
					BeanUtils.copyProperties(eorEmployeeCurrentW4Federal, eorEmployeeDataDto);
				}

				// Corp
				if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
					EorEmployeeCorporation eorEmployeeCorporation = new EorEmployeeCorporation();
					BeanUtils.copyProperties(eorEmployeeDataDto.getEorEmployeeCorporationDto(), eorEmployeeCorporation);
					eorEmployeeCorporation.setAddress1(getFormattedAddress(eorEmployeeCorporation.getAddress1()));
					eorEmployeeCorporation.setAddress2(getFormattedAddress(eorEmployeeCorporation.getAddress2()));
					eorEmployeeCorporation.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
					
					if (eorEmployeeCorporation.getIsSameAsPermanentAddress() != null && eorEmployeeCorporation.getIsSameAsPermanentAddress() == 1) {
						eorEmployeeCorporation.setAddress1(eorEmployeeDataDto.getpAddressLine1());
						eorEmployeeCorporation.setAddress2(eorEmployeeDataDto.getpAddressLine2());
						eorEmployeeCorporation.setCity(eorEmployeeDataDto.getpCity());
						eorEmployeeCorporation.setState(eorEmployeeDataDto.getpState());
						eorEmployeeCorporation.setCountry(eorEmployeeDataDto.getpCountry());
						eorEmployeeCorporation.setZip(eorEmployeeDataDto.getpZip());
					} else if (eorEmployeeCorporation.getIsSameAsMailingAddress() != null && eorEmployeeCorporation.getIsSameAsMailingAddress() == 1) {
						eorEmployeeCorporation.setAddress1(eorEmployeeDataDto.getMailingAddressLine1());
						eorEmployeeCorporation.setAddress2(eorEmployeeDataDto.getMailingAddressLine2());
						eorEmployeeCorporation.setCity(eorEmployeeDataDto.getMailingCity());
						eorEmployeeCorporation.setState(eorEmployeeDataDto.getMailingState());
						eorEmployeeCorporation.setCountry(eorEmployeeDataDto.getMailingCountry());
						eorEmployeeCorporation.setZip(eorEmployeeDataDto.getMailingZip());
					}
                        
					if (eorEmployeeCorporation.getEorEmployeeCorporationId() == null || eorEmployeeCorporation.getEorEmployeeCorporationId() <= 0) {
						Integer id;
						List<EorEmployeeCorporationDto> existingCorp = this.eorEmployeeDao.getEorEmployeeCorpByTIN(eorEmployeeCorporation.getFedId());
						if (!existingCorp.isEmpty()) {
							id = existingCorp.get(0).getEorEmployeeCorporationId();
							eorEmployeeCorporation.setEorEmployeeCorporationId(id);
							eorEmployeeCorporation.setEorId(existingCorp.get(0).getEorId());
							eorEmployeeCorporation.setUpdateCount(0);
							eorEmployeeCorporation.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
							eorEmployeeCorporation.setUpdateDatetime(new Date());
							eorEmployeeCorporation = this.eorEmployeeDao.saveOrUpdateEorEmployeeCorporation(eorEmployeeCorporation);
						} else {
							eorEmployeeCorporation.setEorEmployeeCorporationId(null);
							eorEmployeeCorporation.setEorId(eorEmployeeDataDto.getEorId());
							eorEmployeeCorporation.setUpdateCount(0);
							eorEmployeeCorporation.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
							eorEmployeeCorporation.setUpdateDatetime(new Date());
							eorEmployeeCorporation = this.eorEmployeeDao.saveOrUpdateEorEmployeeCorporation(eorEmployeeCorporation);
						}

					} else {
						eorEmployeeCorporation.setUpdateCount(eorEmployeeDataDto.getEorEmployeeCorporationDto().getUpdateCount() + 1);
						eorEmployeeCorporation.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
						eorEmployeeCorporation.setUpdateDatetime(new Date());
						eorEmployeeCorporation = this.eorEmployeeDao.saveOrUpdateEorEmployeeCorporation(eorEmployeeCorporation);
					}
					
					if (eorEmployeeDataDto.getEorEmployeeCorporationId() == null || !eorEmployeeDataDto.getEorEmployeeCorporationId().equals(eorEmployeeCorporation.getEorEmployeeCorporationId())) {
						eorEmployeeData.setEorEmployeeCorporationId(eorEmployeeCorporation.getEorEmployeeCorporationId());
						eorEmployeeDataDto.setEorEmployeeCorporationId(eorEmployeeCorporation.getEorEmployeeCorporationId());
						this.eorEmployeeDao.updateEorEmployeeCorpByPrimaryKey(eorEmployeeDataDto.getEorEmployeeCorporationId(), eorEmployeeDataDto.getUpdateUser(), eorEmployeeDataDto.getEorEmployeeId());
					}
					
					BeanUtils.copyProperties(eorEmployeeCorporation, eorEmployeeDataDto.getEorEmployeeCorporationDto());
                      
					// Corp State
					if (eorEmployeeDataDto.getEorEmployeeCorporationId() != null) {
						if (eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList() != null
								&& !eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList().isEmpty()) {
							for (EorEmployeeCorporationStateDto corporationStateDto : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
								EorEmployeeCorporationState corporationState = new EorEmployeeCorporationState();
								corporationStateDto.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
								corporationStateDto.setEorEmployeeCorporationId(eorEmployeeDataDto.getEorEmployeeCorporationId());
								if(corporationStateDto.getDeleted() == null) {
									corporationStateDto.setDeleted(0);
								}
								// Integer eorEmployeeCorporationId = eorEmployeeDataDto.getEorEmployeeCorporationId();
								BeanUtils.copyProperties(corporationStateDto, corporationState);
								if (corporationState.getEorEmployeeCorporationStateId() == null || corporationState.getEorEmployeeCorporationStateId() <= 0) {
									if (corporationState.getEorEmployeeCorporationId() == null || corporationState.getEorEmployeeCorporationId() == 0) {
										corporationState.setEorEmployeeCorporationId(eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationId());
									}
									corporationState.setEorEmployeeCorporationStateId(null);
									corporationState.setUpdateCount(0);
								} else {
									corporationState.setUpdateCount(corporationStateDto.getUpdateCount() + 1);
								}
								if (!"".equals(CommonUtil.nullCheck(corporationStateDto.getEddRegistrationNumber()))) {
									if (corporationStateDto.getEddRegistrationNumber().length() > 10) {
										throw new Exception("CA Edd Registration Number should not exceed 10 characters");
									}
								}
								corporationState.setUpdateDatetime(new Date());
								corporationState.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
								if("CA".equals(corporationState.getState())){
									corporationState.setEddRegistrationNumber(("".equals(CommonUtil.nullCheck(corporationStateDto.getEddRegistrationNumber()))) ? null : corporationStateDto.getEddRegistrationNumber());
								}else{
									corporationState.setEddRegistrationNumber(null);
								}
								corporationState = this.eorEmployeeDao.saveOrUpdateEorEmployeeCorporationState(corporationState);
								BeanUtils.copyProperties(corporationState, corporationStateDto);
							}
						}
					}
				}
				

				EorEmployeeEmergencyContactDto eorEmployeeEmergecyContactInfo = eorEmployeeDataDto.getEorEmployeeEmergencyContactDto();
				String emrgCName="";
				if (eorEmployeeEmergecyContactInfo != null) {
					emrgCName=eorEmployeeEmergecyContactInfo.getName();
					if(eorEmployeeEmergecyContactInfo.getEorEmployeeEmergencyContactId()!= null && (CommonUtil.nullCheck(eorEmployeeDataDto.getIsEmergencyContactFormEmpty())==1)) {
						EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
						BeanUtils.copyProperties(eorEmployeeEmergecyContactInfo, eorEmployeeEmergencyContact);
						eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
						eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
						eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
						//eorEmployeeEmergencyContact.setDeleted(1);
						//eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
						for(Integer empId:eorEmployeeIds) {
						this.eorEmployeeDao.deleteEorEmployeeEmergencyContact(empId, eorEmployeeEmergencyContact.getUpdateUser());
						}
						BeanUtils.copyProperties(eorEmployeeEmergencyContact, eorEmployeeDataDto.getEorEmployeeEmergencyContactDto());
						
					}  if (!"".equals(CommonUtil.nullCheck(emrgCName))) {
						EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
						BeanUtils.copyProperties(eorEmployeeEmergecyContactInfo, eorEmployeeEmergencyContact);
						
						// Save/Update/Delete Eor Employee Emergency Contact
						if (eorEmployeeEmergencyContact.getEorEmployeeEmergencyContactId() == null || eorEmployeeEmergencyContact.getEorEmployeeEmergencyContactId() <= 0) {
							eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
							eorEmployeeEmergencyContact.setUpdateCount(0);
							eorEmployeeEmergencyContact.setCreateDatetime(new Date());
						} else {
							eorEmployeeEmergencyContact.setUpdateCount(CommonUtil.nullCheck(eorEmployeeEmergencyContact.getUpdateCount()) + 1);
						}
						eorEmployeeEmergencyContact.setDeleted(0);
						eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
						eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
						eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
						eorEmployeeEmergencyContact.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
						eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
						BeanUtils.copyProperties(eorEmployeeEmergencyContact, eorEmployeeDataDto.getEorEmployeeEmergencyContactDto());
						if(!eorEmployeeIds.isEmpty()) {
						for(Integer empId:eorEmployeeIds) {
							if(empId.equals(employeeId)) {
								eorEmployeeEmergencyContact.setEorEmployeeId(empId);
								eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
							BeanUtils.copyProperties(eorEmployeeEmergencyContact, eorEmployeeDataDto.getEorEmployeeEmergencyContactDto());
						}
							else {
								EorEmployeeEmergencyContact eorEmployeeEmergencyContact2=new EorEmployeeEmergencyContact();
								BeanUtils.copyProperties(eorEmployeeEmergencyContact,eorEmployeeEmergencyContact2);
								eorEmployeeEmergencyContact2.setEorEmployeeId(empId);
								eorEmployeeEmergencyContact2.setUpdateDatetime(new Date());
								eorEmployeeEmergencyContact2.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
								EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto=this.eorEmployeeDao.getEmployeeEmergencyContactList(empId);
								if(eorEmployeeEmergencyContactDto !=null) {
								eorEmployeeEmergencyContact2.setEorEmployeeEmergencyContactId(eorEmployeeEmergencyContactDto.getEorEmployeeEmergencyContactId());
								eorEmployeeEmergencyContact2.setUpdateCount(eorEmployeeEmergencyContactDto.getUpdateCount()+1);								
								
								}
								else {
									eorEmployeeEmergencyContact2.setEorEmployeeEmergencyContactId(0L);
									eorEmployeeEmergencyContact2.setUpdateCount(0);		
								}
								eorEmployeeEmergencyContact2 = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact2);
							}
							}
					}
					} else if(!eorEmployeeIds.isEmpty()) {
						
						EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
						EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto=this.eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeIds.get(0));
						if(eorEmployeeEmergencyContactDto != null) {
						BeanUtils.copyProperties(eorEmployeeEmergencyContactDto,eorEmployeeEmergencyContact);
						for(Integer empIds:eorEmployeeIds) {
							if(!empIds.equals(employeeId)) {
						eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
						eorEmployeeEmergencyContact.setEorEmployeeId(empIds);
						eorEmployeeEmergencyContact.setUpdateCount(eorEmployeeEmergencyContactDto.getUpdateCount()+1);
						eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
						eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
						eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
						
							}
							}
						}
					}
					
				}else if(!eorEmployeeIds.isEmpty()) {
					
					EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
					EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto=this.eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeIds.get(0));
					if(eorEmployeeEmergencyContactDto != null) {
					BeanUtils.copyProperties(eorEmployeeEmergencyContactDto,eorEmployeeEmergencyContact);
					for(Integer empIds:eorEmployeeIds) {
						if(!empIds.equals(employeeId)) {
					eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
					eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeData.getEorEmployeeId());
					eorEmployeeEmergencyContact.setUpdateCount(eorEmployeeEmergencyContactDto.getUpdateCount()+1);
					eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
					eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
					
						}
						}
					}
				}
			}
			if (eorEmployeeData.getEorEmployeeId() != null && eorEmployeeData.getEorEmployeeId() > 0) {
				Map<String, Object> input = new HashMap<String, Object>();
				input.put("employee_id", eorEmployeeData.getEorEmployeeId());
				input.put("action", action.equals("") ? "Update" : action);
				input.put("userId", eorEmployeeDataDto.getUpdateUser());
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});
			}
			return eorEmployeeDataDto;

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	private String getFormattedAddress(String addressLine) {
		
		if (addressLine != null && !addressLine.equals(EMPTY_STRING) && (addressLine.contains("PO BOX") || addressLine.contains("P.O. BOX") || addressLine.contains("P O BOX")) && Character.isDigit(addressLine.charAt(0))) {
			
			Matcher matcher = Pattern.compile("\\d+").matcher(addressLine);
			matcher.find();
			int i = Integer.parseInt(matcher.group());
			addressLine = "P.O. BOX " + i;
		}
		
		return addressLine;
	}

	@Override
	public EorEmployeeDeleteResultDto deleteEorEmployeeData(Integer eorEmployeeId, Integer updateCount,Integer updateUser) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeData");
		EorEmployeeDeleteResultDto eorEmployeeResultDto = new EorEmployeeDeleteResultDto();
		if (this.eorEmployeeDao.hasTimeCardForEorEmployeeId(eorEmployeeId)) {
			eorEmployeeResultDto.setHasExistingTimeCards(true);
			return eorEmployeeResultDto;
		}
		try {
			boolean deleted = this.eorEmployeeDao.deleteEorEmployeeData(eorEmployeeId, updateCount, updateUser);
			if (deleted) {
				this.eorEmployeeDao.setClientEmployee(eorEmployeeId);
			}
			this.eorEmployeeDao.deleteEorEmployee(eorEmployeeId, updateUser);
			this.eorEmployeeDao.deleteEorEmployeeEmergencyContact(eorEmployeeId, updateUser);
			eorEmployeeResultDto.setDeleted(deleted);
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("employee_id", eorEmployeeId);
			input.put("action", "Delete");
			input.put("userId", updateUser);
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
			return eorEmployeeResultDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeClientDto> getEorEmployeeClientByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeClientByEorEmployeeId");
		try {
			return eorEmployeeDao.getEorEmployeeClientByEorEmployeeId(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeDeductionDto> getEorEmployeeDeductionByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeDeductionByEorEmployeeId");
		try {
			return eorEmployeeDao.getEorEmployeeDeductionByEorEmployeeId(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public EorEmployeeDeductionDto saveOrUpdateEorEmployeeDeduction(EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception {			
		Boolean skipConcurrencyCheck = false;
		if(eorEmployeeDeductionDto.getIsFMSRequest()==1)
		{
			skipConcurrencyCheck=true;
		}
		return saveOrUpdateEorEmployeeDeduction(eorEmployeeDeductionDto, skipConcurrencyCheck);		
	}

	@Override
	public EorEmployeeDeductionDto saveOrUpdateEorEmployeeDeduction(EorEmployeeDeductionDto eorEmployeeDeductionDto, boolean skipConcurrencyCheck) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeDeduction");
		try {
			EorEmployeeDeduction eorEmployeeDeduction = new EorEmployeeDeduction();
			// check for Concurrency Control
			
		    if (eorEmployeeDeductionDto.getEorEmployeeDeductionId() != null && eorEmployeeDeductionDto.getEorEmployeeDeductionId() > 0) {
				eorEmployeeDeduction = getEntityById(EorEmployeeDeduction.class, eorEmployeeDeductionDto.getEorEmployeeDeductionId());
				if (!skipConcurrencyCheck && eorEmployeeDeduction != null) {
					checkConcurrencyControl(eorEmployeeDeduction.getUpdateCount(), eorEmployeeDeductionDto.getUpdateCount());
				} else {
					eorEmployeeDeductionDto.setUpdateCount(eorEmployeeDeduction.getUpdateCount());
				}
			}
			BeanUtils.copyProperties(eorEmployeeDeductionDto, eorEmployeeDeduction);
			if (eorEmployeeDeduction.getEorEmployeeDeductionId() == null || eorEmployeeDeduction.getEorEmployeeDeductionId() <= 0) {
				eorEmployeeDeduction.setEorEmployeeDeductionId(null);
				eorEmployeeDeduction.setUpdateCount(0);
				if (!skipConcurrencyCheck) {
					eorEmployeeDeduction.setDeleted(0);
				}
				eorEmployeeDeduction.setCreateDatetime(new Date());
			} else {
				eorEmployeeDeduction.setUpdateCount(eorEmployeeDeductionDto.getUpdateCount() + 1);
			}
			eorEmployeeDeduction.setUpdateDatetime(new Date());
			if (eorEmployeeDeduction.getClientId() == null || eorEmployeeDeduction.getClientId() == 0) {
				eorEmployeeDeduction.setClientId(null);
			}
			if (eorEmployeeDeduction.getDeductionTypeId() == null || eorEmployeeDeduction.getDeductionTypeId() == 0) {
				eorEmployeeDeduction.setDeductionTypeId(null);
			}
			if (eorEmployeeDeduction.getEorEmployeeId() == null || eorEmployeeDeduction.getEorEmployeeId() == 0) {
				eorEmployeeDeduction.setEorEmployeeId(null);
			}
			if (eorEmployeeDeduction.getInvoiceGroupId() == null || eorEmployeeDeduction.getInvoiceGroupId() == 0) {
				eorEmployeeDeduction.setInvoiceGroupId(null);
			}
			if (eorEmployeeDeduction.getVendorId() == null || eorEmployeeDeduction.getVendorId() == 0) {
				eorEmployeeDeduction.setVendorId(null);
			}
			if (eorEmployeeDeduction.getContractUnionId() == null || eorEmployeeDeduction.getContractUnionId() == 0) {
				eorEmployeeDeduction.setContractUnionId(null);
			}
			if (eorEmployeeDeduction.getUnionLocalId() == null || eorEmployeeDeduction.getUnionLocalId() == 0) {
				eorEmployeeDeduction.setUnionLocalId(null);
			}
			if (eorEmployeeDeduction.getIsRestrictToClientParent() == null || eorEmployeeDeduction.getIsRestrictToClientParent() == 0) {
				eorEmployeeDeduction.setIsRestrictToClientParent(0);
			}
			eorEmployeeDeduction = this.eorEmployeeDao.saveOrUpdateEorEmployeeDeduction(eorEmployeeDeduction);
			BeanUtils.copyProperties(eorEmployeeDeduction, eorEmployeeDeductionDto);
	
			return eorEmployeeDeductionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeDirectDepositDto> getEorEmployeeDirectDepositListByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeDirectDepositListByEorEmployeeId");
		try {
			return this.eorEmployeeDao.getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeDirectDepositDto> saveOrUpdateEorEmployeeDirectDeposit(List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositListDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeDirectDeposit");
		try {
			for (EorEmployeeDirectDepositDto eorEmployeeDirectDepositDto : eorEmployeeDirectDepositListDto) {
				eorEmployeeDirectDepositDto.setBankAccount(eorEmployeeDirectDepositDto.getBankAccount().trim());
				if(eorEmployeeDirectDepositDto.getBankRoute() != null) {
					boolean validation = CommonUtil.validateBankRoutingNumber(eorEmployeeDirectDepositDto.getBankRoute().trim());
					if(!validation) {
						throw new Exception("Invalid bank routing number. Please verify.");
					}
				}
				EorEmployeeDirectDeposit eorEmployeeDirectDeposit = new EorEmployeeDirectDeposit();
				// check for Concurrency Control
				if (eorEmployeeDirectDepositDto.getEorEmployeePaymentId() != null && eorEmployeeDirectDepositDto.getEorEmployeePaymentId() > 0) {
					eorEmployeeDirectDeposit = getEntityById(EorEmployeeDirectDeposit.class, eorEmployeeDirectDepositDto.getEorEmployeePaymentId());
					if (eorEmployeeDirectDepositDto.getIsFMSRequest() == 0) {
						checkConcurrencyControl(eorEmployeeDirectDeposit.getUpdateCount(), eorEmployeeDirectDepositDto.getUpdateCount());
					}
				}
				
				BeanUtils.copyProperties(eorEmployeeDirectDepositDto, eorEmployeeDirectDeposit);
				if (eorEmployeeDirectDeposit.getEorEmployeePaymentId() == null || eorEmployeeDirectDeposit.getEorEmployeePaymentId() <= 0) {
					eorEmployeeDirectDeposit.setEorEmployeePaymentId(null);
					eorEmployeeDirectDeposit.setUpdateCount(0);
					eorEmployeeDirectDeposit.setDeleted(0);
					eorEmployeeDirectDeposit.setCreateDatetime(new Date());
				} else {
					eorEmployeeDirectDeposit.setUpdateCount(eorEmployeeDirectDepositDto.getUpdateCount() + 1);
				}
				eorEmployeeDirectDeposit.setUpdateDatetime(new Date());
				eorEmployeeDirectDeposit = this.eorEmployeeDao.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDeposit);
				
				BeanUtils.copyProperties(eorEmployeeDirectDeposit, eorEmployeeDirectDepositDto);
			}
			/*if (eorEmployeeDirectDepositListDto.get(0).getIsDirectDeposit() != null) {
				this.eorEmployeeDao.updateEorEmployeeDirectDepositFlag(eorEmployeeDirectDepositListDto.get(0).getEorEmployeeId(), eorEmployeeDirectDepositListDto.get(0).getIsDirectDeposit(), eorEmployeeDirectDepositListDto.get(0).getUpdateUser());
			}*/
			return eorEmployeeDirectDepositListDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkDirectDepositBankAccountExistOrNot(Integer eorEmployeePaymentId, String bankAccount,
			String sscnNumber) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeGarnishmentListByEorEmployeeId");
		try {
			String sscn = eorEmployeeDao.checkBankAccountExistOrNot(eorEmployeePaymentId, bankAccount, sscnNumber);
			if (!StringUtils.isEmpty(sscn)) {
				return "Bank Account is already used with another SSN " + sscn ;
			}
			return null;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<GarnishmentTypeDto> getGarnishmentTypeCombo() throws Exception {
		logger.info("EorEmployeeServiceImpl -> getGarnishmentTypeCombo");
		try {
			return this.eorEmployeeDao.getGarnishmentTypeCombo();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeGarnishmentDto> getEorEmployeeGarnishmentListByEorEmployeeId(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeGarnishmentListByEorEmployeeId");
		try {
			return this.eorEmployeeDao.getEorEmployeeGarnishmentListByEorEmployeeId(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public EorEmployeeGarnishmentDto saveOrUpdateEorEmployeeGarnishment(EorEmployeeGarnishmentDto eorEmployeeGarnishmentDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeDirectDeposit");
		try {
			EorEmployeeGarnishment eorEmployeeGarnishment = new EorEmployeeGarnishment();
			// check for Concurrency Control
			if (eorEmployeeGarnishmentDto.getEorEmployeeGarnishmentId() != null && eorEmployeeGarnishmentDto.getEorEmployeeGarnishmentId() > 0) {
				eorEmployeeGarnishment = getEntityById(EorEmployeeGarnishment.class, eorEmployeeGarnishmentDto.getEorEmployeeGarnishmentId());
				checkConcurrencyControl(eorEmployeeGarnishment.getUpdateCount(), eorEmployeeGarnishmentDto.getUpdateCount());
			}
			if (eorEmployeeGarnishmentDto.getEffectiveDate() == null || eorEmployeeGarnishmentDto.getEffectiveDate().equals(EMPTY_STRING)) {
				eorEmployeeGarnishmentDto.setEffectiveDate(null);
			}
			if (eorEmployeeGarnishmentDto.getExpiryDate() == null || eorEmployeeGarnishmentDto.getExpiryDate().equals(EMPTY_STRING)) {
				eorEmployeeGarnishmentDto.setExpiryDate(null);
			}
			if (eorEmployeeGarnishmentDto.getReceived668D() == null || eorEmployeeGarnishmentDto.getReceived668D().equals(EMPTY_STRING)) {
				eorEmployeeGarnishment.setReceived668D(null);
			}
			if (eorEmployeeGarnishmentDto.getVendorId() == null || eorEmployeeGarnishmentDto.getVendorId() == 0) {
				eorEmployeeGarnishmentDto.setVendorId(null);
			}
			if (eorEmployeeGarnishmentDto.getCreditGarnishmentTypeId() == null || eorEmployeeGarnishmentDto.getCreditGarnishmentTypeId() == 0) {
				eorEmployeeGarnishmentDto.setCreditGarnishmentTypeId(null);
			}
			if (eorEmployeeGarnishmentDto.getGarnishmentTypeId() == null || eorEmployeeGarnishmentDto.getGarnishmentTypeId() == 0) {
				eorEmployeeGarnishmentDto.setGarnishmentTypeId(null);
			}
			BeanUtils.copyProperties(eorEmployeeGarnishmentDto, eorEmployeeGarnishment);
			if (eorEmployeeGarnishment.getEorEmployeeGarnishmentId() == null || eorEmployeeGarnishment.getEorEmployeeGarnishmentId() <= 0) {
				eorEmployeeGarnishment.setEorEmployeeGarnishmentId(null);
				eorEmployeeGarnishment.setUpdateCount(0);
				eorEmployeeGarnishment.setDeleted(0);
				eorEmployeeGarnishment.setCreateDatetime(new Date());
			} else {
				eorEmployeeGarnishment.setUpdateCount(eorEmployeeGarnishmentDto.getUpdateCount() + 1);
			}

			eorEmployeeGarnishment.setUpdateDatetime(new Date());
			eorEmployeeGarnishment = this.eorEmployeeDao.saveOrUpdateEorEmployeeGarnishment(eorEmployeeGarnishment);
			BeanUtils.copyProperties(eorEmployeeGarnishment, eorEmployeeGarnishmentDto);
			return eorEmployeeGarnishmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeMinorTrustFundDto> getEorEmployeeMinorTrustFundListByEorEmployeeId(Integer eorEmployeeId)
			throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeMinorTrustFundListByEorEmployeeId");
		try {
			return this.eorEmployeeDao.getEorEmployeeMinorTrustFundListByEorEmployeeId(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public EorEmployeeMinorTrustFundDto saveOrUpdateEorEmployeeMinorTrustFund(EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeMinorTrustFund");
		try {
			EorEmployeeMinorTrustFund eorEmployeeMinorTrustFund = new EorEmployeeMinorTrustFund();
			// check for Concurrency Control
			if (eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId() != null && eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId() > 0) {
				eorEmployeeMinorTrustFund = getEntityById(EorEmployeeMinorTrustFund.class, eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId());
				if(eorEmployeeMinorTrustFundDto.getIsFMSRequest()!=1) {
				checkConcurrencyControl(eorEmployeeMinorTrustFund.getUpdateCount(), eorEmployeeMinorTrustFundDto.getUpdateCount());
				}
			}

			DateFormat df = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
			Date today = new Date();
			String effctiveDate = df.format(today);
			if (eorEmployeeMinorTrustFundDto.getVendorId() == null || eorEmployeeMinorTrustFundDto.getVendorId() == 0) {
				eorEmployeeMinorTrustFundDto.setVendorId(null);
			}
			if (eorEmployeeMinorTrustFundDto.getVendor2Id() == null || eorEmployeeMinorTrustFundDto.getVendor2Id() == 0) {
				eorEmployeeMinorTrustFundDto.setVendor2Id(null);
			}
			BeanUtils.copyProperties(eorEmployeeMinorTrustFundDto, eorEmployeeMinorTrustFund);
			if (eorEmployeeMinorTrustFund.getEorEmployeeMinorTrustFundId() == null || eorEmployeeMinorTrustFund.getEorEmployeeMinorTrustFundId() <= 0) {
				eorEmployeeMinorTrustFund.setEorEmployeeMinorTrustFundId(null);
				eorEmployeeMinorTrustFund.setUpdateCount(0);
				eorEmployeeMinorTrustFund.setDeleted(0);
				eorEmployeeMinorTrustFund.setEffectiveDate(effctiveDate);
				eorEmployeeMinorTrustFund.setCreateDatetime(new Date());
			} else {
				eorEmployeeMinorTrustFund.setUpdateCount(eorEmployeeMinorTrustFundDto.getUpdateCount() + 1);
			}

			eorEmployeeMinorTrustFund.setUpdateDatetime(new Date());
			eorEmployeeMinorTrustFund = this.eorEmployeeDao.saveOrUpdateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFund);
			BeanUtils.copyProperties(eorEmployeeMinorTrustFund, eorEmployeeMinorTrustFundDto);
			return eorEmployeeMinorTrustFundDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<MinorTrustFundComboDto> getMinorTrustComboList() throws Exception {
		logger.info("EorEmployeeServiceImpl -> getMinorTrustComboList");
		try {
			return this.eorEmployeeDao.getMinorTrustComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeCorporationDto> getEorEmployeeCorporationById(Integer eorEmployeeCorporationId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeCorpById");
		try {
			return this.eorEmployeeDao.getEorEmployeeCorporationById(eorEmployeeCorporationId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateListById(Integer eorEmployeeCorporationId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeCorporationStateListById");
		try {
			return this.eorEmployeeDao.getEorEmployeeCorporationStateListById(eorEmployeeCorporationId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeI9DocumentCombo> getDocumentsList(String listType) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getDocumentsList");
		try {
			return this.eorEmployeeDao.getDocumentsList(listType);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<StateW4ComboDto> getW4StateComboList(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getW4StateList");
		try {
			return eorEmployeeDao.getW4StateComboList(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getW4StateParamsList");
		try {
			if (effectiveDate != null && effectiveDate.equals("---")) {
				effectiveDate = EMPTY_STRING;
			}
			List<EorEmployeeW4StateParamDto> stateParamList = eorEmployeeDao.getW4StateParamsList(state, effectiveDate, eorEmployeeId);
			return stateParamList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeW4StateParamDto> saveOrUpdateEorEmployeeW4State(List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeW4State");
		List<EorEmployeeW4StateParamDto> w4StateParamDtoList = new ArrayList<EorEmployeeW4StateParamDto>();
		try {
			DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
			Date today = Calendar.getInstance().getTime();
			String effectiveDate = df.format(today);
			if (eorEmployeeW4StateList != null && !eorEmployeeW4StateList.isEmpty()) {
				for (EorEmployeeW4StateParamDto w4StateParamDto : eorEmployeeW4StateList) {
					EorEmployeeW4State w4State = new EorEmployeeW4State();
					BeanUtils.copyProperties(w4StateParamDto, w4State);
					if (w4State.getDeleted() == 1) {
						w4State.setUpdateCount(1);
						w4State.setUpdateDatetime(new Date());
					} else {
						if (w4State.getEorEmployeeW4StateId() == null || w4State.getEorEmployeeW4StateId() < 1) {
							w4State.setEorEmployeeW4StateId(null);
						}
						w4State.setUpdateCount(0);
						w4State.setEffectiveDate(effectiveDate);
						w4State.setCreateDatetime(new Date());
						w4State.setUpdateDatetime(new Date());
					}
					w4State = this.eorEmployeeDao.saveOrUpdateEorEmployeeW4State(w4State);
					BeanUtils.copyProperties(w4State, w4StateParamDto);
					w4StateParamDtoList.add(w4StateParamDto);
				}
			}
			return w4StateParamDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public EorEmployeeCorporationDto fetchEorEmployeeCorpDataByFEIN(String fein) throws Exception {
		logger.info("EorEmployeeServiceImpl -> fetchEorEmployeeCorpDataByFEIN");
		try {
			EorEmployeeCorporationDto corporationDto = new EorEmployeeCorporationDto();
			List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeDao.checkEorEmployeeCorpFEIN(fein);
			if (corporationDtoList.size() == 0) {
				return null;
			}
			if (corporationDtoList.size() != 1) {
				corporationDto.setMessage("More than one Corporation was found for TIN/EIN '" + fein + "'!");
				return corporationDto;
			}

			EorEmployeeCorporationDto corp = corporationDtoList.get(0);

			BeanUtils.copyProperties(corp, corporationDto);
			List<EorEmployeeCorporationStateDto> states = eorEmployeeDao.getEorEmployeeCorporationStateListById(corporationDto.getEorEmployeeCorporationId());
			corporationDto.setEorEmployeeCorporationStateDtoList(states);
			return corporationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public EorEmployeeI9Dto getEmployeeI9List(Integer eorEmployeeId) throws Exception {
		EorEmployeeI9Dto eorEmployeeI9Dto = new EorEmployeeI9Dto();
		eorEmployeeI9Dto = eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId);	
		return eorEmployeeI9Dto;
		
	}
	public void setEorEmployeeDao(EorEmployeeDao eorEmployeeDao) {
		this.eorEmployeeDao = eorEmployeeDao;
	}

	@Override
	public List<EorEmployeeDto> getPossibleEorEmployeeMatchList(String firstName, String lastName, String sscn, int eorId) {
		logger.info("EorEmployeeServiceImpl -> getPossibleEorEmployeeMatchList");
		try {
			firstName = firstName != null ? firstName + "%" : "%";
			lastName = lastName != null ? lastName + "%" : "%";
			sscn = sscn != null ? sscn + "%" : "%";
			return eorEmployeeDao.getPossibleEorEmployeeMatchList(firstName, lastName, sscn, eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<EorEmployeeHeadTaxOptOutDto> getEorEmployeeHeadTaxOptOutList(Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeHeadTaxOptOutList");
		try {
			return this.eorEmployeeDao.getEorEmployeeHeadTaxOptOutList(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public EorEmployeeHeadTaxOptOutDto saveOrUpdateEorEmployeeHeadTaxOptOut(EorEmployeeHeadTaxOptOutDto eorEmployeeHeadTaxOptOutDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveOrUpdateEorEmployeeHeadTaxOptOut");
		try {
			EorEmployeeHeadTaxOptOut eorEmployeeHeadTaxOptOut = new EorEmployeeHeadTaxOptOut();
			// check for Concurrency Control
			if (eorEmployeeHeadTaxOptOutDto.getEorEmployeeHeadTaxOptOutId() != null && eorEmployeeHeadTaxOptOutDto.getEorEmployeeHeadTaxOptOutId() > 0) {
				eorEmployeeHeadTaxOptOut = getEntityById(EorEmployeeHeadTaxOptOut.class, eorEmployeeHeadTaxOptOutDto.getEorEmployeeHeadTaxOptOutId());
				checkConcurrencyControl(eorEmployeeHeadTaxOptOut.getUpdateCount(), eorEmployeeHeadTaxOptOutDto.getUpdateCount());
			}
			if (eorEmployeeHeadTaxOptOutDto.getNonSymmetryTaxId() == null || eorEmployeeHeadTaxOptOutDto.getNonSymmetryTaxId() == 0) {
				eorEmployeeHeadTaxOptOutDto.setNonSymmetryTaxId(null);
			}
			BeanUtils.copyProperties(eorEmployeeHeadTaxOptOutDto, eorEmployeeHeadTaxOptOut);
			Date date = new Date();
			DateFormat dateFormat = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
            String effectiveDate = dateFormat.format(date);
			if (eorEmployeeHeadTaxOptOut.getEorEmployeeHeadTaxOptOutId() == null || eorEmployeeHeadTaxOptOut.getEorEmployeeHeadTaxOptOutId() <= 0) {
				eorEmployeeHeadTaxOptOut.setEorEmployeeHeadTaxOptOutId(null);
				eorEmployeeHeadTaxOptOut.setUpdateCount(0);
				eorEmployeeHeadTaxOptOut.setDeleted(0);
				eorEmployeeHeadTaxOptOut.setEffectiveDate(effectiveDate);
				eorEmployeeHeadTaxOptOut.setCreateDatetime(new Date());
			} else {
				eorEmployeeHeadTaxOptOut.setUpdateCount(eorEmployeeHeadTaxOptOutDto.getUpdateCount() + 1);
			}
			eorEmployeeHeadTaxOptOut.setUpdateDatetime(new Date());
			eorEmployeeHeadTaxOptOut = this.eorEmployeeDao.saveOrUpdateEorEmployeeHeadTaxOptOut(eorEmployeeHeadTaxOptOut);
			BeanUtils.copyProperties(eorEmployeeHeadTaxOptOut, eorEmployeeHeadTaxOptOutDto);
			return eorEmployeeHeadTaxOptOutDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public EorEmployeeDataDto saveEorEmployeeDraftData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveEorEmployeeData");
		try {
			String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING;
			if(eorEmployeeDataDto.getEorEmployeeMasterId() == null &&  eorEmployeeDataDto.getSsn()!=null) {
				
				Map<String, Integer> mp=this.eorEmployeeDao.getEmployeeMasterIdBySsn(eorEmployeeDataDto.getSsn());
				if(mp!=null) {
				eorEmployeeDataDto.setEorEmployeeMasterId(Integer.valueOf(mp.get("masterId")+""));
				eorEmployeeDataDto.setUpdateCount(Integer.valueOf(mp.get("updateCount")+""));
				}
			}
			Integer employeeId = eorEmployeeDataDto.getEorEmployeeId();
			Integer masterId=eorEmployeeDataDto.getEorEmployeeMasterId();
			Integer eorEmployeeTypeId=eorEmployeeDataDto.getEmployeeTypeId();	
			String action ="";
			
			List<Integer> eorEmployeeIds=this.eorEmployeeDao.getEorEmployeesIdBTypeId(masterId,eorEmployeeTypeId);
			
			EorEmployeeMaster eorEmployeeMaster = new EorEmployeeMaster();
			EorEmployeeData eorEmployeeData = new EorEmployeeData();
			
			// check for Concurrency Control
			if (eorEmployeeDataDto.getEorEmployeeMasterId() != null && eorEmployeeDataDto.getEorEmployeeMasterId() > 0) {
				eorEmployeeMaster = getEntityById(EorEmployeeMaster.class, eorEmployeeDataDto.getEorEmployeeMasterId());
				checkConcurrencyControl(eorEmployeeMaster.getUpdateCount(), eorEmployeeDataDto.getUpdateCount());
			}
			if(eorEmployeeDataDto.getProjectId() !=null && CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) == 0) {
				Integer eorId = this.eorEmployeeDao.getEorId(eorEmployeeDataDto.getProjectId());
				if(CommonUtil.nullCheck(eorId)==0) {
					throw new Exception(ApplicationConstants.EorId_NULL_BY_ProjectId+" "+eorEmployeeDataDto.getProjectId());
				}
				eorEmployeeDataDto.setEorId(eorId);
			}
			errMsg=CommonUtil.checkSSNIsValidOrNot(CommonUtil.nullCheck(eorEmployeeDataDto.getSsn()));
			if(!emptyString.equals(errMsg.trim())) {
				throw new Exception(errMsg);
			}
			if(CommonUtil.nullCheck(eorEmployeeDataDto.getProjectId())==0 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) == 0) {
				throw new Exception(ApplicationConstants.EorId_validation);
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
			
			else {
				eorEmployeeData.setSource(eorEmployeeDataDto.getSource());
			}
			int ssnExists = 0;
//			Boolean alternateIDExists = null;
			// duplicate SSN can exist if only one is active
			// When inserting corps, bypass check when status is not active.
			// non-corps get checked anyway.
			if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
				ssnExists = this.eorEmployeeDao.checkSSNExists(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId());
			}
			
//			if (!eorEmployeeDataDto.getAlternateEmployeeID().isEmpty()) {
//				alternateIDExists = (Integer) this.eorEmployeeDao.checkAlternateIDExists(eorEmployeeDataDto.getAlternateEmployeeID(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getSsn()) == 0 ? false : true;
//			}
			
			if (ssnExists > 0) {
//				throw new Exception("SSN " + eorEmployeeDataDto.getSsn() + " already exists as an Employee and cannot be duplicated.");
				eorEmployeeDataDto.setEorEmployeeId(ssnExists);
				eorEmployeeDao.updateAlternateEmployeeID(eorEmployeeDataDto.getEorEmployeeId(), eorEmployeeDataDto.getAlternateEmployeeID(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getSsn());
				return eorEmployeeDataDto;
			}
//			if (alternateIDExists != null && alternateIDExists) {
//				throw new Exception("Alternate Employee ID " + eorEmployeeDataDto.getAlternateEmployeeID() + " already exists as an Employee and cannot be duplicated.");
//			}
			
			//default Employee Type as W2
			eorEmployeeDataDto.setEmployeeTypeId(1);
			eorEmployeeDataDto.setPayFrequency("W");
			eorEmployeeDataDto.setEmployeeStatus("D");
			eorEmployeeDataDto.setCitizenStatus("");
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
			eorEmployeeDataDto.setIsNonBinary(CommonUtil.nullCheck(eorEmployeeDataDto.getIsNonBinary()));
			BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeMaster);

			if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
				eorEmployeeMaster.setEorEmployeeMasterId(null);
				eorEmployeeMaster.setUpdateCount(0);
				eorEmployeeMaster.setUpdateDatetime(new Date());
				eorEmployeeMaster.setCreateDatetime(new Date());
				action ="Add";
				eorEmployeeMaster = this.eorEmployeeDao.saveOrUpdateEorEmployeeMaster(eorEmployeeMaster);
				BeanUtils.copyProperties(eorEmployeeMaster, eorEmployeeDataDto);
				// an indicator that a new employee was created... for UI hints
				eorEmployeeDataDto.setNewEorEmployee(true);
                if(eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() == 0) {
                	eorEmployeeDataDto.setEorEmployeeMasterId(null);
                }
				if (eorEmployeeDataDto.getAgentId() == null || eorEmployeeDataDto.getAgentId() == 0) {
					eorEmployeeDataDto.setAgentId(null);
				}
				// insert Eor Employee Data
				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeData);
				eorEmployeeData.setEorEmployeeId(null);
				eorEmployeeData.setUpdateCount(0);
				//eorEmployeeData.setSource("MyCnC");
				eorEmployeeData.setUpdateDatetime(new Date());
				eorEmployeeData.setCreateDatetime(new Date());
				eorEmployeeData = this.eorEmployeeDao.saveOrUpdateEorEmployeeData(eorEmployeeData);
				BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
			}else if(eorEmployeeDataDto.getEorEmployeeMasterId() != null && eorEmployeeDataDto.getEorEmployeeMasterId() >= 1 &&  eorEmployeeDataDto.getEorEmployeeId() == null ) {
				eorEmployeeMaster.setUpdateDatetime(new Date());
				eorEmployeeMaster = this.eorEmployeeDao.saveOrUpdateEorEmployeeMaster(eorEmployeeMaster);
				BeanUtils.copyProperties(eorEmployeeMaster, eorEmployeeDataDto);
								EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
				eorEmpMappingDto = getEorEmployeeMappingData(eorEmployeeDataDto.getSsn() ,eorEmployeeDataDto.getEorId(),eorEmployeeDataDto.getEmployeeTypeId());
				
				if (eorEmployeeDataDto.getAgentId() == null || eorEmployeeDataDto.getAgentId() == 0) {
					eorEmployeeDataDto.setAgentId(null);
				}
				// insert Eor Employee Data
				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeData);
				if(eorEmpMappingDto!=null) {
					eorEmployeeData.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
					eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
					eorEmployeeData.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeData.setUpdateDatetime(new Date());
					action ="Update";
					}
				else {
					eorEmployeeData.setEorEmployeeId(null);
					eorEmployeeData.setUpdateCount(0);
					//eorEmployeeData.setSource("MyCnC");
					eorEmployeeData.setUpdateDatetime(new Date());
					eorEmployeeData.setCreateDatetime(new Date());
					action ="Add";
				}
				
				eorEmployeeData = this.eorEmployeeDao.saveOrUpdateEorEmployeeData(eorEmployeeData);
				//eorEmployeeDataDto.setEorEmployeeId(eorEmployeeData.getEorEmployeeId());
				BeanUtils.copyProperties(eorEmployeeData,eorEmployeeDataDto);
				}
				employeeId=eorEmployeeData.getEorEmployeeId();

			// Current W4 Federal
			if (eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() == null || eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() < 1) {
				EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal = new EorEmployeeCurrentW4Federal();
				DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
				Date today = Calendar.getInstance().getTime();
				String effctiveDate = df.format(today);
				
				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeCurrentW4Federal);
				
				if (eorEmployeeCurrentW4Federal.getCurrentW4FedEorEmployeeId() == null) {
					eorEmployeeCurrentW4Federal.setCurrentW4FedEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                }
				
				if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalFilingStatus())) {
					eorEmployeeCurrentW4Federal.setCurrentW4FederalFilingStatus("5");
				}
				eorEmployeeCurrentW4Federal.setCurrentW4FederalExtraWithholding(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsMultipleJobs(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalDependentAmounts(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalOtherIncome(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalDeductions(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsFwtExempt(0);
				//eorEmployeeCurrentW4Federal.setCurrentW4FederalJobPensionTotal(BigDecimal.ZERO);
				
				if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalExemptExpiry())) {
					eorEmployeeCurrentW4Federal.setCurrentW4FederalExemptExpiry(null);
				}
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSpecifySuiState(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSuiResState(0);
				if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalSuiState())) {
					eorEmployeeCurrentW4Federal.setCurrentW4FederalSuiState(null);
				}
				eorEmployeeCurrentW4Federal.setCurrentW4FederalEffectiveDate(effctiveDate);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateDatetime(new Date());
				eorEmployeeCurrentW4Federal.setCurrentW4FederalCreateDatetime(new Date());
				eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateCount(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateUser(eorEmployeeDataDto.getUpdateUser());
				eorEmployeeCurrentW4Federal.setCurrentW4FederalDeleted(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsLatest(1);
				eorEmployeeCurrentW4Federal.setIsCurrentW4Federal(1);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsIrsStatusLock(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalNumAllowances(null);
				/*
				 * if (eorEmployeeCurrentW4Federal.getIncludeGTLIncomeInFIT() == null) {
				 * eorEmployeeCurrentW4Federal.setIncludeGTLIncomeInFIT(0); }
				 */
				
				eorEmployeeCurrentW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeCurrentW4Federal(eorEmployeeCurrentW4Federal);
				
				BeanUtils.copyProperties(eorEmployeeCurrentW4Federal, eorEmployeeDataDto);
			}
			
			EorEmployeeEmergencyContactDto eorEmployeeEmergecyContactInfo = eorEmployeeDataDto.getEorEmployeeEmergencyContactDto();
			
			if (eorEmployeeEmergecyContactInfo != null &&  !"".equals(CommonUtil.nullCheck(eorEmployeeEmergecyContactInfo.getName()))) {
				
				EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
				BeanUtils.copyProperties(eorEmployeeEmergecyContactInfo, eorEmployeeEmergencyContact);
				
				// Save/Update/Delete Eor Employee Emergency Contact
				if (eorEmployeeEmergencyContact.getEorEmployeeEmergencyContactId() == null || eorEmployeeEmergencyContact.getEorEmployeeEmergencyContactId() <= 0) {
					eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
					eorEmployeeEmergencyContact.setUpdateCount(0);
					eorEmployeeEmergencyContact.setDeleted(0);
					eorEmployeeEmergencyContact.setCreateDatetime(new Date());
				}
				eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
				eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
				eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
				eorEmployeeEmergencyContact.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
				//new Emergency contact
				eorEmployeeEmergencyContact=this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);			

				for(Integer empId:eorEmployeeIds) {
					if(empId.equals(employeeId)) {
						eorEmployeeEmergencyContact.setEorEmployeeId(empId);
						eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
					BeanUtils.copyProperties(eorEmployeeEmergencyContact, eorEmployeeDataDto.getEorEmployeeEmergencyContactDto());
				}
					else {
						EorEmployeeEmergencyContact eorEmployeeEmergencyContact2=new EorEmployeeEmergencyContact();
						BeanUtils.copyProperties(eorEmployeeEmergencyContact,eorEmployeeEmergencyContact2);
						eorEmployeeEmergencyContact2.setEorEmployeeId(empId);
						EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto=this.eorEmployeeDao.getEmployeeEmergencyContactList(empId);
						if(eorEmployeeEmergencyContactDto !=null)
						{
							eorEmployeeEmergencyContact2.setEorEmployeeEmergencyContactId(eorEmployeeEmergencyContactDto.getEorEmployeeEmergencyContactId());
							eorEmployeeEmergencyContact2.setUpdateCount(CommonUtil.nullCheck(eorEmployeeEmergencyContactDto.getUpdateCount())+1);	
						}
						else {
							eorEmployeeEmergencyContact2.setEorEmployeeEmergencyContactId(0L);
							eorEmployeeEmergencyContact2.setUpdateCount(0);	
						}
						eorEmployeeEmergencyContact2.setUpdateDatetime(new Date());					
						eorEmployeeEmergencyContact2.setUpdateUser(eorEmployeeDataDto.getUpdateUser());				
						eorEmployeeEmergencyContact2 = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact2);
					}
					}
				}
			else if(!eorEmployeeIds.isEmpty()) {
				EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
				EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto=this.eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeIds.get(0));
				if(eorEmployeeEmergencyContactDto !=null)
				{	BeanUtils.copyProperties(eorEmployeeEmergencyContactDto,eorEmployeeEmergencyContact);			
					eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
					eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					eorEmployeeEmergencyContact.setUpdateCount(CommonUtil.nullCheck(eorEmployeeEmergencyContactDto.getUpdateCount())+1);
					eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());	
					eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
					eorEmployeeEmergencyContact.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
					for(Integer empIds:eorEmployeeIds) {
						if(!empIds.equals(employeeId)) {
							eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
						}
					}
				}
			}
			
			// Permanent Address
			if (eorEmployeeDataDto.getpEorEmployeeAddressId() == null || eorEmployeeDataDto.getpEorEmployeeAddressId() < 1) {
				
				EorEmployeePermanentAddress eorEmployeePermanentAddress = new EorEmployeePermanentAddress();
				if(!EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()))){
					if(eorEmployeeDataDto.getpCountry().length() <= 1 || eorEmployeeDataDto.getpCountry().length() > 2){
						throw new Exception("Country must be of 2 digits");
					}
				}else {
					throw new Exception("Country must not be blank");
				}

				if (StringUtils.isBlank(eorEmployeeDataDto.getpState()) && ("US".equalsIgnoreCase(eorEmployeeDataDto.getpCountry()))) {
					throw new Exception("State must not be blank");
				}
				if (StringUtils.isBlank(eorEmployeeDataDto.getpZip()) && ("US".equalsIgnoreCase(eorEmployeeDataDto.getpCountry()))) {
					throw new Exception("Zip Code must not be blank");
				}
				if(!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()))){
					if (CommonUtil.nullCheck(eorEmployeeDataDto.getpZip().length()) < 5 && ("US".equalsIgnoreCase(eorEmployeeDataDto.getpCountry()))) {
						throw new Exception("Zip code should be at least of 5 digits");
					}else if(eorEmployeeDataDto.getpZip().length() > 10) {
						throw new Exception("Zip code should not be more than 10 digits");
					}
				}
				boolean isGeoCodeSuccess = true;
				if ("US".equalsIgnoreCase(eorEmployeeDataDto.getpCountry()) && CommonUtil.nullCheck(eorEmployeeDataDto.getDeleted()) == 0) {
					
					AddressVerificationData avd = new AddressVerificationData();
					avd.setOriginalAddress1(eorEmployeeDataDto.getpAddressLine1());
					avd.setOriginalAddress2(EMPTY_STRING);
					avd.setOriginalCity(eorEmployeeDataDto.getpCity());
					avd.setOriginalState(eorEmployeeDataDto.getpState());
					avd.setOriginalZip(eorEmployeeDataDto.getpZip());

					eorEmployeeDataDto.setpAddressLine1(getFormattedAddress(eorEmployeeDataDto.getpAddressLine1()));
					
					avd.setOriginalAddress(eorEmployeeDataDto.getpAddressLine1()
							+ STR_COMMA_SPACE + EMPTY_STRING
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getpCity()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getpState()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getpZip());

					avd = addressVerificationService.geoCodeAddressNew(avd);

					if (avd.isGeoCoded()) {
						eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
						eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
						eorEmployeeDataDto.setpState(avd.getNormalizedState());
						eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
						eorEmployeeDataDto.setpAddressGeocode(avd.getLocationCode());
						eorEmployeeDataDto.setpMunicipalityCode(avd.getMunicipalityCode());
						eorEmployeeDataDto.setpSchoolDistrictCode(avd.getSchoolDistrictCode());
						eorEmployeeDataDto.setpTransitDistrictCode(avd.getTransitDistrictCode());
					} else {
//						throw new Exception("Not able to geocode address. Please verify");
						isGeoCodeSuccess = false;
						sendMails(eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getLastName());
					}
				} else {
					eorEmployeeDataDto.setpAddressGeocode("");
					eorEmployeeDataDto.setpMunicipalityCode("");
					eorEmployeeDataDto.setpSchoolDistrictCode("");
					eorEmployeeDataDto.setpTransitDistrictCode("");
				}
				if (isGeoCodeSuccess) {
					String otherSsn = null;
					// check if any EOR-employee in this EOR has the same name
					// and address
					otherSsn = (String) this.eorEmployeeDao.selectPossibleDuplicateSsn(
							eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(),
							eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getLastName(),
							eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getEorId(),
							eorEmployeeDataDto.getEorEmployeeId());
					if ((otherSsn != null) && (!otherSsn.isEmpty())) {
						otherSsn = otherSsn.replace(otherSsn.substring(0, 6), "XXX-XX");
						String corpMessage = eorEmployeeDataDto.getMessage();
						if (corpMessage == null || corpMessage.equals(EMPTY_STRING)) {
							eorEmployeeDataDto.setMessage("SSN " + otherSsn + " has the same name and address - please check this.");
						} else {
							eorEmployeeDataDto.setMessage("SSN " + otherSsn + " has the same name and address - please check this." +corpMessage);
						}						
					}
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeePermanentAddress);
					// This is a new record with no ideorEmployee id.
					if (eorEmployeePermanentAddress.getpEorEmployeeId() == null) {
						eorEmployeePermanentAddress.setpEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					}
	
					DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
					if(CollectionUtils.isNotEmpty(eorEmployeeIds)) {
						String	eorEmployeeIdsStr=StringUtils.join(eorEmployeeIds, ',');
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeIdsStr, "P",eorEmployeeDataDto.getUpdateUser());
					}
					// Get the date today using Calendar object.
					Date today = Calendar.getInstance().getTime();
					// Using DateFormat format method we can create a string
					// representation of a date with the defined format.
					String effctiveDate = df.format(today);
							
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpAddressLine1())) {
						eorEmployeePermanentAddress.setpAddressLine1(null);
					}
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpAddressLine2())) {
						eorEmployeePermanentAddress.setpAddressLine2(null);
					}
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpState())) {
						eorEmployeePermanentAddress.setpState(null);
					}
					eorEmployeePermanentAddress.setpEffectiveDate(effctiveDate);
					eorEmployeePermanentAddress.setpAddressType("P");
					eorEmployeePermanentAddress.setpUpdateDatetime(new Date());
					eorEmployeePermanentAddress.setpCreateDatetime(new Date());
					eorEmployeePermanentAddress.setpUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeePermanentAddress.setpDeleted(0);
					eorEmployeePermanentAddress.setpIsLatest(1);
					eorEmployeePermanentAddress.setpIsMailingActive(0);
					eorEmployeePermanentAddress.setpUpdateCount(0);
					
					eorEmployeePermanentAddress.setpAddressLine1(getFormattedAddress(eorEmployeePermanentAddress.getpAddressLine1()));
					eorEmployeePermanentAddress.setpAddressLine2(getFormattedAddress(eorEmployeePermanentAddress.getpAddressLine2()));
					
					eorEmployeePermanentAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress);
					BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeeDataDto);
					if(!eorEmployeeIds.isEmpty()) {
						for(Integer empId:eorEmployeeIds) {
								if(!empId.equals(employeeId)) {
									EorEmployeePermanentAddress eorEmployeePermanentAddress2 = new EorEmployeePermanentAddress();
									BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeePermanentAddress2);
									eorEmployeePermanentAddress2.setpEorEmployeeAddressId(null);
									eorEmployeePermanentAddress2.setpEorEmployeeId(empId);
									eorEmployeePermanentAddress2.setpUpdateDatetime(new Date());
									eorEmployeePermanentAddress2.setpIsLatest(1);
									eorEmployeePermanentAddress2 =	this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress2);
								}
								
							}
						}
				}
			}
			
			// Mailing Address
			if (eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null || eorEmployeeDataDto.getMailingEorEmployeeAddressId() < 1) {
				EorEmployeeMailingAddress eorEmployeeMailingAddress = new EorEmployeeMailingAddress();
				if(!EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()))){
					if(eorEmployeeDataDto.getMailingCountry().length() <= 1 || eorEmployeeDataDto.getMailingCountry().length() > 2){
						throw new Exception("Country must be of 2 digits");
					}
				}
				if(!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()))) {
					if (eorEmployeeDataDto.getMailingZip().length() < 5 && ("US".equalsIgnoreCase(eorEmployeeDataDto.getMailingCountry()))) {
						throw new Exception("Mailing Address : Zip code should be at least of 5 digits");
					}else if(eorEmployeeDataDto.getMailingZip().length() > 10) {
						throw new Exception("Mailing Address : Zip code should not be more than 10 digits");
					}
				}

				if ("US".equalsIgnoreCase(eorEmployeeDataDto.getMailingCountry()) && CommonUtil.nullCheck(eorEmployeeDataDto.getDeleted()) == 0) {
					AddressVerificationData avd = new AddressVerificationData();
					avd.setOriginalAddress1(eorEmployeeDataDto.getMailingAddressLine1());
					avd.setOriginalAddress2(EMPTY_STRING);
					avd.setOriginalCity(eorEmployeeDataDto.getMailingCity());
					avd.setOriginalState(eorEmployeeDataDto.getMailingState());
					avd.setOriginalZip(eorEmployeeDataDto.getMailingZip());
					
					eorEmployeeDataDto.setMailingAddressLine1(getFormattedAddress(eorEmployeeDataDto.getMailingAddressLine1()));
					
					avd.setOriginalAddress(eorEmployeeDataDto.getMailingAddressLine1()
							+ STR_COMMA_SPACE + EMPTY_STRING
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingCity()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingState()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingZip());

					avd = addressVerificationService.geoCodeAddressNew(avd);

					if (avd.isGeoCoded()) {
						eorEmployeeDataDto.setMailingAddressLine1(avd.getNormalizedAddress1());
						eorEmployeeDataDto.setMailingCity(avd.getNormalizedCity());
						eorEmployeeDataDto.setMailingState(avd.getNormalizedState());
						eorEmployeeDataDto.setMailingZip(avd.getNormalizedZip());
						eorEmployeeDataDto.setMailingAddressGeocode(avd.getLocationCode());
						eorEmployeeDataDto.setMailingMunicipalityCode(avd.getMunicipalityCode());
						eorEmployeeDataDto.setMailingSchoolDistrictCode(avd.getSchoolDistrictCode());
						eorEmployeeDataDto.setMailingTransitDistrictCode(avd.getTransitDistrictCode());
					} else {
						throw new Exception("Mailing Address : "+ApplicationConstants.GEOCODE_ADDRESS_VALIDATION);
					}
				} else {
					eorEmployeeDataDto.setMailingAddressGeocode("");
					eorEmployeeDataDto.setMailingMunicipalityCode("");
					eorEmployeeDataDto.setMailingSchoolDistrictCode("");
					eorEmployeeDataDto.setMailingTransitDistrictCode("");
				}

				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeMailingAddress);
				// This is a new record with no eorEmployee id.
				if (eorEmployeeMailingAddress.getMailingEorEmployeeId() == null) {
					eorEmployeeMailingAddress.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
				}

				DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
				Date today = Calendar.getInstance().getTime();
				String effctiveDate = df.format(today);
				
				if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingAddressLine1())) {
					eorEmployeeMailingAddress.setMailingAddressLine1(null);
				}
				if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingAddressLine2())) {
					eorEmployeeMailingAddress.setMailingAddressLine2(null);
				}
				if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingState())) {
					eorEmployeeMailingAddress.setMailingState(null);
				}
				eorEmployeeMailingAddress.setMailingEffectiveDate(effctiveDate);
				eorEmployeeMailingAddress.setMailingAddressType("M");
				eorEmployeeMailingAddress.setMailingUpdateDatetime(new Date());
				eorEmployeeMailingAddress.setMailingCreateDatetime(new Date());
				eorEmployeeMailingAddress.setMailingUpdateUser(eorEmployeeDataDto.getUpdateUser());
				eorEmployeeMailingAddress.setMailingDeleted(0);
				eorEmployeeMailingAddress.setMailingIsLatest(1);
				eorEmployeeMailingAddress.setMailingUpdateCount(eorEmployeeDataDto.getUpdateCount());
				eorEmployeeMailingAddress.setMailingIsMailingActive(1);
				eorEmployeeMailingAddress.setMailingAddressLine1(getFormattedAddress(eorEmployeeMailingAddress.getMailingAddressLine1()));
				eorEmployeeMailingAddress.setMailingAddressLine2(getFormattedAddress(eorEmployeeMailingAddress.getMailingAddressLine2()));
				
				eorEmployeeMailingAddress.setMailingEorEmployeeAddressId(null);
				if (!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1())) ||
						!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity())) ||
						!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState())) ||
						!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip())) ||
						!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()))) {
					eorEmployeeMailingAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);
					BeanUtils.copyProperties(eorEmployeeMailingAddress, eorEmployeeDataDto);

				}else{
					commonDao.saveAPILog("EorEmployeeServiceImpl", "saveEorEmployeeDraftData", "Mailing Address is not saved due to empty fields"+CommonUtil.nullCheck(eorEmployeeDataDto.getFirstName())+","+CommonUtil.nullCheck(eorEmployeeDataDto.getLastName())+","+eorEmployeeDataDto.getSsn().substring(eorEmployeeDataDto.getSsn().length()-4), CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser().toString()));
				}
			}
			if (eorEmployeeDataDto.getEorEmployeeId() != null && eorEmployeeDataDto.getEorEmployeeId() > 0) {
				Map<String, Object> input = new HashMap<String, Object>();
				input.put("employee_id", eorEmployeeDataDto.getEorEmployeeId());
				input.put("action", "".equalsIgnoreCase(action) ? "Update" : action);
				input.put("userId", eorEmployeeDataDto.getUpdateUser());
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});
			}
			
			return eorEmployeeDataDto;

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	


	@Override
	public EorEmployeeEmergencyContactDto getEmployeeEmergencyContactList(Integer eorEmployeeId) throws Exception {
		EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto = new EorEmployeeEmergencyContactDto();
		eorEmployeeEmergencyContactDto = eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId);	
		return eorEmployeeEmergencyContactDto;
	}
	
	private void sendMails(String firstName, String lastName) {

		List<String> coordinatorsEmails = new ArrayList<String>();
		String ccmails = null;
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		logger.info("EorEmployeeServiceImpl -> Server Environment " + serverEnvironment);
		
		String subject = serverEnvironment + " - CapsPay - Geocode Failure Alert";
		String message = "<html><head>\r\n" + 
				"<style>table, th, td {border: 1px solid black;}table {width : 20%}</style>\r\n" + 
				"</head><body><table>\r\n" + 
				"<caption><b>User Details</caption>\r\n" + 
				"<tr><td><b/>Last Name</td><td>" + lastName + "</td></tr>\r\n" + 
				"<tr><td><b/>First Name</td><td>" + firstName + "</td></tr>\r\n" + 
				"</table></body></html>";
		
		coordinatorsEmails.add("Capspay.tech@CastandCrew.com");
		coordinatorsEmails.add("Fms.Tech@CastandCrew.com");
		if (serverEnvironment.equals("UAT") || serverEnvironment.equals("INT-UAT") || serverEnvironment.equals("STAGE") || serverEnvironment.equals("PROD") ) {
			coordinatorsEmails.add("showard@capspayroll.com");
		}
		if (serverEnvironment.equals("PROD")) {
			subject = "CapsPay - Geocode Failure Alert";
		}
		
		ccmails = StringUtils.join(coordinatorsEmails, ',');
		emailService.sendEmailInHTMLFormat(ccmails, ApplicationConstants.EMPTY_STRING, subject, message);
	}

	@Override
	public void deleteEorEmployeeCurrentStateW4InternalParams(Integer eorEmployeeId, String state, boolean currentW4) throws Exception {
		logger.info("EorEmployeeServiceImpl -> deleteEorEmployeeCurrentStateW4InternalParams");
		try {
			eorEmployeeDao.deleteEorEmployeeCurrentStateW4InternalParams(eorEmployeeId, state, currentW4);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@Override
	public List<EorEmployeeDirectDepositDto> getEorEmployeeDDDetailsBySSN(EorEmployeeDirectDepositDto empDirectDepositDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeDDDetailsBySSN");
		try {
			List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto = eorEmployeeDao.getEorEmployeeDDDetailsBySSN(empDirectDepositDto);
			return eorEmployeeDirectDepositDto;
		} catch (Exception e) {
			throw e;
		}		
	}
	
	@Override
	public void deleteEorEmployeeDirectDepositData(String ssn, Integer employeeTypeId, Integer updateUser, Integer isDirectDeposit, Long payrollInputId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> deleteEorEmployeeDirectDepositData");
		try {
			eorEmployeeDao.deleteEorEmployeeDirectDepositData(ssn, employeeTypeId, updateUser, isDirectDeposit, payrollInputId);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@Override
	public String saveEorEmployeeAlternateClientData(EorEmployeeAlternateClientDto eorEmployeeAlternateClientDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> saveEorEmployeeAlternateClientData");
		String message = null;
		List<String> clientAlternateEmpIDExists = this.eorEmployeeDao.checkClientEmployeeAlternateIDExists(eorEmployeeAlternateClientDto.getClientEmployeeAlternateID(), eorEmployeeAlternateClientDto.getClientId(), eorEmployeeAlternateClientDto.getSsn());
		if (!clientAlternateEmpIDExists.isEmpty()) {
			message = "Alternate Employee Id #"+ eorEmployeeAlternateClientDto.getClientEmployeeAlternateID() +" is already mapped to ";
			if (clientAlternateEmpIDExists.size() == 1) {
				message = message + clientAlternateEmpIDExists.get(0);
			} else {
				message = message + "below SSN's";
				for (String msg : clientAlternateEmpIDExists) {
					message = message +" <br>"+ msg;
				}
			}
			throw new Exception(message);
		}
		EorEmployeeClient eorEmployeeClient = new EorEmployeeClient();
		int eorEmployeeClientId = this.eorEmployeeDao.getEorEmployeeClientAlternateId(eorEmployeeAlternateClientDto.getClientId(), eorEmployeeAlternateClientDto.getEorEmployeeId());
		if (eorEmployeeClientId != 0) {
			this.eorEmployeeDao.deleteEorEmployeeClient(eorEmployeeClientId, eorEmployeeAlternateClientDto.getUpdateUser());
		}
		BeanUtils.copyProperties(eorEmployeeAlternateClientDto, eorEmployeeClient);
		eorEmployeeClient.setEorEmployeeClientId(null);
		eorEmployeeClient.setDeleted(0);
		eorEmployeeClient.setUpdateDatetime(new Date());
		eorEmployeeClient.setUpdateUser(eorEmployeeAlternateClientDto.getUpdateUser());
		eorEmployeeClient.setCreateDatetime(new Date());
		eorEmployeeClient.setCreatedBy(eorEmployeeAlternateClientDto.getUpdateUser());
		eorEmployeeClient = this.eorEmployeeDao.saveOrUpdateEorEmployeeClient(eorEmployeeClient);
		message = "Alternate Employee Id is saved successfully";
		return message;
	}
	
	@Override
	public String checkMinorTrustFundBankAccountExistOrNot(Integer eorEmployeeMinorTrustFundId, String bankAccount, String sscnNumber) throws Exception {
		logger.info("EorEmployeeServiceImpl -> checkMinorTrustFundBankAccountExistOrNot");
		try {
			String sscn = eorEmployeeDao.checkMinorTrustFundBankAccountExistOrNot(eorEmployeeMinorTrustFundId, bankAccount, sscnNumber);
			if (!StringUtils.isEmpty(sscn)) {
				return "Bank Account is already used with another SSN " + sscn ;
			}
			return null;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorEmployeeDirectDepositDto> getAllEorEmployeeDDDetailsBySSN(String ssn) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getAllEorEmployeeDDDetailsBySSN");
		try {
			List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto = eorEmployeeDao.getAllEorEmployeeDDDetailsBySSN(ssn);
			return eorEmployeeDirectDepositDto;
		} catch (Exception e) {
			throw e;
		}		
	}
	
	@Override
	public String validateEorEmployeeData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		String errorMsg = "";
		SimpleDateFormat ft = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
		
		errorMsg = CommonUtil.checkSSNIsValidOrNot(eorEmployeeDataDto.getSsn());
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getFirstName())) {
			errorMsg += errorMsg.length()>0 ? " | 'firstName' is a required field" : "'firstName' is a required field" ;
		}else if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", eorEmployeeDataDto.getFirstName().trim())) {
			errorMsg += errorMsg.length()>0 ? " | 'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getLastName())){
			errorMsg += errorMsg.length()>0 ? " | 'lastName' is a required field" : "'lastName' is a required field" ;
		}else if (!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", eorEmployeeDataDto.getLastName().trim())) {
			errorMsg += errorMsg.length()>0 ? " | 'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getGender())) {
			errorMsg += errorMsg.length()>0 ? " | 'Gender' is a required field" : "'Gender' is a required field" ;
		}else if (!Pattern.matches("[M|F|N]", eorEmployeeDataDto.getGender().trim())) {
			errorMsg += errorMsg.length()>0 ? " | 'Gender' can accept only M or F or N" : "Gender' can accept only M or F or N" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())) {
			errorMsg += errorMsg.length()>0 ? " | 'citizenStatus' is a required field" : "'citizenStatus' is a required field" ;
		}else {
			if (!Pattern.matches("C|G|A|N", eorEmployeeDataDto.getCitizenStatus())) {
				errorMsg += errorMsg.length()>0 ? " | 'Invalid 'citizenStatus'" : "Invalid 'citizenStatus'" ;
			}else if ((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) 
						&& eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) {
				errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp";
			}else if(eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
				errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA...'" : "The only valid Employee Types for a Non-Res Alien start with 'NRA...'";
			}
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeStatus())) {
			errorMsg += errorMsg.length()>0 ? " | 'employeeStatus' is a required field" : "'employeeStatus' is a required field" ;
		}else if (!Pattern.matches("A|N|I|T|D|P", eorEmployeeDataDto.getEmployeeStatus().trim())) { 
			errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus' " : "Invalid 'employeeStatus'" ;
		}else if(Pattern.matches("T", eorEmployeeDataDto.getEmployeeStatus().trim()) && StringUtils.isBlank(eorEmployeeDataDto.getTermDate())){
			errorMsg += errorMsg.length()>0 ? " | You must have a valid 'Term Date' if Employee Status is Terminated" : "You must have a valid 'Term Date' if Employee Status is Terminated" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType())) {
			errorMsg += errorMsg.length()>0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field" ;		  
		}else {
			List<EmployeeTypeComboDto> lstEmpType = commonService.getEmployeeTypeComboList();
			if(lstEmpType.stream().filter(emp -> emp.getEmployeeType().equals(eorEmployeeDataDto.getEmployeeType())) 
					.collect(Collectors.toList()).size() == 0 ) {
				errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus'" : "Invalid 'employeeStatus'" ;
			}else {
				if(!StringUtils.isBlank(eorEmployeeDataDto.getSsn()) && !StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())){
					if (eorEmployeeDataDto.getEmployeeType().startsWith("NRA") && StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
						errorMsg += errorMsg.length()>0 ? " | 'NRA Expiry Date should be specified for NRA Employees" : "NRA Expiry Date should be specified for NRA Employees" ;
					}else if((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) 
							&& !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP"))){
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'";
					}
					else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N") && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP") 
							|| eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("FOR"))) {
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'" : "The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'";
					}
					else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA..." : "The only valid Employee Types for a Non-Res Alien start with 'NRA...";
					}
				}
				
			}
		}
		
		if(isValidNumber(eorEmployeeDataDto.getIsPayToAgent(), false) && eorEmployeeDataDto.getIsPayToAgent()==1 
				&& !isValidNumber(eorEmployeeDataDto.getAgentId(), true)) {
				errorMsg += errorMsg.length()>0 ? " | Pay to Agent is selected so there must be a valid Agent Number" : "Pay to Agent is selected so there must be a valid Agent Number";
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getPayFrequency())) {
			errorMsg += errorMsg.length()>0 ? " | 'payFrequency' is a required field" : "'payFrequency' is a required field" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getpAddressLine1())) {
			errorMsg += errorMsg.length()>0 ? " | 'pAddressLine1' is a required field" : "'pAddressLine1' is a required field" ;		  
		}
		if(StringUtils.isBlank(eorEmployeeDataDto.getpCity())) {
			errorMsg += errorMsg.length()>0 ? " | 'pCity' is a required field" : "'pCity' is a required field" ;		  
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getpCountry())) {
			errorMsg += errorMsg.length()>0 ? " | 'pCountry' is a required field" : "'pCountry' is a required field" ;		  
		}else {
			if((eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") || eorEmployeeDataDto.getpCountry().equalsIgnoreCase("CA"))
							&& StringUtils.isBlank(eorEmployeeDataDto.getpState())){
				errorMsg += errorMsg.length()>0 ? " | 'pState' is a required field" : "'pState' is a required field" ;
			}
		}
		if(StringUtils.isBlank(eorEmployeeDataDto.getpZip())) {
			errorMsg += errorMsg.length()>0 ? " | 'pZip' is a required field" : "'pZip' is a required field" ;		//2  
		}else if(eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") && (eorEmployeeDataDto.getpZip().length() < 5 
					|| (eorEmployeeDataDto.getpZip().contains("-") ? !Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getpZip().split("-")[0]) :
						!Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getpZip())))){
				errorMsg += errorMsg.length()>0 ? " | Zip code should be at least of 5 digits" : "Zip code should be at least of 5 digits";
			}
			if(!StringUtils.isBlank(eorEmployeeDataDto.getpCountry()) 
					&& (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") || eorEmployeeDataDto.getpCountry().equalsIgnoreCase("USA"))
					&& (eorEmployeeDataDto.getpZip().contains("-") ? !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeDataDto.getpZip()) :
						!Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getpZip()))){
					//&& (!Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getpZip()) || !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeDataDto.getpZip()))) {
				errorMsg += errorMsg.length()>0 ? " | Zip is not valid for "+eorEmployeeDataDto.getpCountry() : "Zip is not valid for "+eorEmployeeDataDto.getpCountry();
			}
		
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getEorHireDate())) {
			errorMsg += errorMsg.length()>0 ? " | 'eorHireDate' is a required field" : "'eorHireDate' is a required field" ;		  
		}
		if(StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
			errorMsg += errorMsg.length()>0 ? " | 'birthDate' is a required field" : "'birthDate' is a required field" ;		  
		}else {
			boolean invalidBirthDate = CommonUtil.birthDateCheckForHundredYears(eorEmployeeDataDto.getBirthDate());
			if(invalidBirthDate){
				errorMsg += errorMsg.length()>0 ? " | Please enter a valid 'birthDate'" : "Please enter a valid 'birthDate'" ;
			}
		}		
//		try {
//			if(ft.parse(eorEmployeeDataDto.getBirthDate()).after(eorEmployeeDataDto.getEorHireDate())) {
//				errorMsg += errorMsg.length()>0 ? " | Hire date should not be before Birth date" : "Hire date should not be before Birth date"; 
//			}
//		} catch (java.text.ParseException e) {
//			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
//		}
		
		//Validation for corp
		if(!StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType()) && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP") && eorEmployeeDataDto.getEorEmployeeCorporationDto()!=null) {
			if (!StringUtils.isBlank(eorEmployeeDataDto.getCorpType())) {
				this.validateEorEmployeeCorpData(eorEmployeeDataDto.getEorEmployeeCorporationDto());
			} else {
				errorMsg += errorMsg.length()>0 ? " | 'Corporation type is required for Loan Outs" : "'Corporation type is required for Loan Outs" ;
			}
		}
		
		//Emergency contact validation
		if(isValidNumber(eorEmployeeDataDto.getIsEmergencyContactFormEmpty(), false) 
				&& eorEmployeeDataDto.getIsEmergencyContactFormEmpty()==0) {
			
			if((!StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getZip()) && eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getZip().length()<5)
					|| ((eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getZip().contains("-") ? 
							!Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getZip().split("-")[0]) :
								!Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getZip())))) {
				errorMsg += errorMsg.length()>0 ? " | Emergency contact zip code should be at least of 5 digits" : "Emergency contact zip code should be at least of 5 digits";
			}
			
			if(StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getAddress1())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getAddress2())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getCity())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getZip())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getState())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getCountry())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getRelationship())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getHomephone())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getMobilephone())
					|| StringUtils.isBlank(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getDayphone())){
						
				errorMsg += errorMsg.length()>0 ? " | Emergency contact Name cannot be blank" : "Emergency contact Name cannot be blank";
			}
		}
		
		// employee current w4 fed validations
		int age=0;
		if(!StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())){
			int birthYear = Integer.parseInt(eorEmployeeDataDto.getBirthDate().trim().substring(0,4));
			int nowYear = LocalDate.now().getYear();
			age = nowYear - birthYear;
		}
			
			if(age<=12 && !StringUtils.isBlank(eorEmployeeDataDto.getCurrentW4FederalFilingStatus()) && eorEmployeeDataDto.getCurrentW4FederalFilingStatus().equals("2")) {
				if(!(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("NRA - FWT Exempt (8233 on file)") && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("NRA - FWT & SSEC/Medi Exempt (8233 & Totalization Agreement on file)")
						&& eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("NRA Student visa - FWT @ 14% SSEC/MEDI/FUTA/SUTA/SDI Exempt") && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("Foreigner - Only allowed for work outside US"))) {
					errorMsg += errorMsg.length()>0 ? " | 'W4 Federal Data Error', Age is less than 12 so status must be single." :  "'W4 Federal Data Error', Age is less than 12 so status must be single.";
				}
			}
			if(age<=18 && !StringUtils.isBlank(eorEmployeeDataDto.getCurrentW4FederalFilingStatus()) && eorEmployeeDataDto.getCurrentW4FederalFilingStatus().equals("2")) {
				errorMsg += errorMsg.length()>0 ? " | 'W4 Federal Data Error', Maritial status is Married and employee age is less than 18, Please verify." : "'W4 Federal Data Error', Maritial status is Married and employee age is less than 18, Please verify.";
			}
			if(CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsSpecifySuiState())== 1 && "".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalSuiState())) ) {
				errorMsg += errorMsg.length()>0 ? " | 'W4 Federal Data Error', Sui State must be a valid state if Specify Sui State is checked." : "'W4 Federal Data Error', Sui State must be a valid state if Specify Sui State is checked.";
			}
			if(eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt() != null && eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt() == 1 && StringUtils.isBlank(eorEmployeeDataDto.getCurrentW4FederalExemptExpiry())) {
				errorMsg += errorMsg.length()>0 ? " | 'W4 Federal Data Error', Exempt Expiry must be a valid date if Is FWT Exempt is checked." : "'W4 Federal Data Error', Exempt Expiry must be a valid date if Is FWT Exempt is checked." ;
			}

		if(!isValidNumber(eorEmployeeDataDto.getUpdateUser(), true)) {
			errorMsg += errorMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
		}
		
		if(!StringUtils.isBlank(errorMsg)) {
			throw new Exception(errorMsg);
		}
		return null;
	}
	
	boolean isValidNumber(Integer x, boolean isZeroValid) {
		Integer var = x;//new Integer(x);
		boolean status = false;
		
		if(isZeroValid) {
			status = (var!=null && var!=0) ? true : false;
		}else {
			status = (var != null) ? true : false;
		}
		return status;
	}
	
	boolean isValidBigDecimal(BigDecimal bigDec, boolean isZeroValid) {
		boolean status = false;
		
		if(isZeroValid) {
			status = (bigDec!=null && bigDec.compareTo(BigDecimal.ZERO)!=0) ? true : false;
		}else {
			status = bigDec!=null ? true : false;
		}
		return status;
	}
	
	boolean isValidBankRoute(String bankRoute) {
		int sum=0;
		int bankRouting2Digit;
		char[] bankRouteArr=bankRoute.toCharArray();
		boolean status=false;
		
		if(Pattern.matches("4|5|9", bankRoute.substring(0, 1))) {
    		status = false;
    	}
		
		sum = 3*(Integer.parseInt(bankRouteArr[0]+"")+Integer.parseInt(bankRouteArr[3]+"")+Integer.parseInt(bankRouteArr[6]+""))+
				7*(Integer.parseInt(bankRouteArr[1]+"")+Integer.parseInt(bankRouteArr[4]+"")+Integer.parseInt(bankRouteArr[7]+""))+
				Integer.parseInt(bankRouteArr[2]+"")+Integer.parseInt(bankRouteArr[5]+"")+Integer.parseInt(bankRouteArr[8]+"");
		
    	bankRouting2Digit = Integer.parseInt(bankRoute.substring(0, 2));
    	if(sum%10 != 0 || !((bankRouting2Digit >= 0 && bankRouting2Digit <= 12) || (bankRouting2Digit >= 21 && bankRouting2Digit <= 32) 
    			|| (bankRouting2Digit >= 61 && bankRouting2Digit <= 72) || bankRouting2Digit == 80)) {
    		status=false;
    	}else {
    		status=true;
    	}
    	sum=0;
    	return status;
	}
	
	public String validateEorEmployeeDirectDepositData(List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
		String errorMessage = "";
		int sum=0;
		char[] bankRoute;
		int bankRouting2Digit;
		List<EorEmployeeDirectDepositDto> eorEmployeeDDDetails = null;
		String ssn = null;
		if(eorEmployeeDirectDepositDto.isEmpty()|| eorEmployeeDirectDepositDto.size() == 0) {
			errorMessage="At Least one order of payment must be added to save Direct Deposit ";
			return errorMessage;
		} 
		if (!eorEmployeeDirectDepositDto.isEmpty()) {
			if (eorEmployeeDirectDepositDto.size() > 3) {
				throw new Exception("Fail, CapsPay cannot allowed to save more than 3 order of payments");
			}
			ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
			eorEmployeeDDDetails  = this.getAllEorEmployeeDDDetailsBySSN(ssn);
		}
		
		String splitBy = eorEmployeeDirectDepositDto.get(0).getSplitBy();
		String bankName = eorEmployeeDirectDepositDto.get(0).getBankName();
		String bankRouteNum = eorEmployeeDirectDepositDto.get(0).getBankRoute();
		String bankAccount = eorEmployeeDirectDepositDto.get(0).getBankAccount();
		Integer totalPercent = 0;
		if (!eorEmployeeDDDetails.isEmpty()) {
			for (EorEmployeeDirectDepositDto ddSortDto : eorEmployeeDirectDepositDto) {
				String sscn = this.checkDirectDepositBankAccountExistOrNot(ddSortDto.getEorEmployeePaymentId(), ddSortDto.getBankAccount(), ddSortDto.getSsn());
				if (!StringUtils.isEmpty(sscn)) {
					errorMessage="Bank Account is already used with another SSN"+sscn.replace(sscn.substring(0, 5), "XXX-XX-");
					return errorMessage;
				}
				if(!(splitBy.equalsIgnoreCase(ddSortDto.getSplitBy()))) {
					throw new Exception("Only one method can be used to divide payments. Please select all Flat or all Percentage splits");
				}
				if (eorEmployeeDirectDepositDto.size() == 1 && ddSortDto.getSplitBy().equals("P") && ddSortDto.getPercentAmount() == 0) {
					ddSortDto.setPercentAmount(100);
				}
				if (ddSortDto.getSplitBy().equals("P")) {
					totalPercent = totalPercent + ddSortDto.getPercentAmount();
				}
				ddSortDto.setIsFMSRequest(1);
				if(StringUtils.isBlank(ddSortDto.getBankName())) {
					errorMessage = "'Bank Name' is a required field";
				}else if(ddSortDto.getBankName().length() > 78) {
					errorMessage = "'Bank Name' should not exceed 78 characters";
				}
				if(StringUtils.isBlank(ddSortDto.getBankAccount())) {
					errorMessage += errorMessage.length() > 0 ? " | 'Bank Account' is a required field" : " 'Bank Account' is a required field";
				}
				if(StringUtils.isBlank(ddSortDto.getBankRoute())) {
					errorMessage += errorMessage.length() > 0 ? " | 'Bank Route' is a required field" : " 'Bank Route' is a required field" ;
				}else {
					if(Pattern.matches("4|5|9", ddSortDto.getBankRoute().substring(0, 1))) {
						errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
					}
					if(ddSortDto.getBankRoute().length() < 9) {
						errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
					}
					sum=0;
					bankRoute=ddSortDto.getBankRoute().toCharArray();
					for(int i=0 ; i<bankRoute.length; i++) {
						sum+=Integer.parseInt(bankRoute[i]+"");
					}
					bankRouting2Digit = Integer.parseInt(ddSortDto.getBankRoute().substring(0, 2));
					if(sum%10 != 0 && !((bankRouting2Digit >= 0 && bankRouting2Digit <= 12) || (bankRouting2Digit >= 21 && bankRouting2Digit <= 32) 
							|| (bankRouting2Digit >= 61 && bankRouting2Digit <= 72) || bankRouting2Digit == 80)) {
						errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number":"Invalid bank routing number";
					}
				}
				if(StringUtils.isBlank(ddSortDto.getSplitBy())) {
					errorMessage += errorMessage.length() > 0 ? " | splitBy is a required field": "splitBy is a required field";
				}else {
					if(ddSortDto.getSplitBy().equals("P") && (!(isValidNumber(ddSortDto.getPercentAmount(), false))
							|| ddSortDto.getPercentAmount()==0)) {
						errorMessage += errorMessage.length() > 0 ? " | Percentage Amount should be greater than 0":"Percentage Amount should be greater than 0";
					}
				}
			}
			if (splitBy != null && splitBy.equals("P") && totalPercent != 100) {
				throw new Exception("Fail, Check your percentages. Please make sure the percentage amounts add up to 100%");
			}
			if((eorEmployeeDirectDepositDto.size() == 2 && (bankName.equalsIgnoreCase(eorEmployeeDirectDepositDto.get(1).getBankName()) && bankRouteNum.equalsIgnoreCase(eorEmployeeDirectDepositDto.get(1).getBankRoute()) && bankAccount.equalsIgnoreCase(eorEmployeeDirectDepositDto.get(1).getBankAccount())))
				||(eorEmployeeDirectDepositDto.size() == 3 && (bankName.equalsIgnoreCase(eorEmployeeDirectDepositDto.get(2).getBankName()) && bankRouteNum.equalsIgnoreCase(eorEmployeeDirectDepositDto.get(2).getBankRoute()) && bankAccount.equalsIgnoreCase(eorEmployeeDirectDepositDto.get(2).getBankAccount())))){
				throw new Exception("Payment with same Bank Name, Bank Route and Bank Account cannot be duplicated");
			}
			if(splitBy.equals("F")) {
				if ((eorEmployeeDirectDepositDto.size() == 1 && eorEmployeeDirectDepositDto.get(0).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
						||(eorEmployeeDirectDepositDto.size() == 2 && eorEmployeeDirectDepositDto.get(1).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
						||(eorEmployeeDirectDepositDto.size() == 3 && eorEmployeeDirectDepositDto.get(2).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)) {
					throw new Exception("Payment Error, The last payment must accept the available balance. Please indicate $0.00 amount for the last payment.");
				}
			}
		} else {
			throw new Exception("Fail, Employee with SSN "+ssn.replace(ssn.substring(0, 5), "XXX-XX-")+" not found");
		}
		if(errorMessage.length()>0) {
			throw new Exception(errorMessage);
		}
		return errorMessage;
	}

	@Override
	public String validateEorEmployeeDeductions(EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception {
		String errorMessage = "";
		
			if(StringUtils.isBlank(eorEmployeeDeductionDto.getDeductionType())) {
				errorMessage += "'Deduction Type' is a required field";
			}
			if(StringUtils.isBlank(eorEmployeeDeductionDto.getCalculateOn())) {
				errorMessage += errorMessage.length()>0 ? " | 'Calculate On' is a required field" : " 'Calculate On' is a required field";
			}
			if(eorEmployeeDeductionDto.getIsZeroNet() == 1 && isValidBigDecimal(eorEmployeeDeductionDto.getNetCheckMinimum(), false) && eorEmployeeDeductionDto.getNetCheckMinimum().compareTo(new BigDecimal("0.00")) !=0) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Net Check Minimum must be 0.00 if Zero Net Check is checked." :"'Deduction Error', Net Check Minimum must be 0.00 if Zero Net Check is checked.";
			}
			if(!isValidBigDecimal(eorEmployeeDeductionDto.getCapLifetimeAmount(), false)) {
				eorEmployeeDeductionDto.setCapLifetimeAmount(BigDecimal.ZERO);
			}
			if(!isValidBigDecimal(eorEmployeeDeductionDto.getCapYtdAmount(), false)) {
				eorEmployeeDeductionDto.setCapYtdAmount(BigDecimal.ZERO);
			}
			if(!isValidBigDecimal(eorEmployeeDeductionDto.getCapMonthAmount(), false)) {
				eorEmployeeDeductionDto.setCapMonthAmount(BigDecimal.ZERO);
			}
			if(!isValidBigDecimal(eorEmployeeDeductionDto.getCapCheckAmount(), false)) {
				eorEmployeeDeductionDto.setCapCheckAmount(BigDecimal.ZERO);
			}
			if(!isValidBigDecimal(eorEmployeeDeductionDto.getCapWorkPeriodAmount(), false)) {
				eorEmployeeDeductionDto.setCapWorkPeriodAmount(BigDecimal.ZERO);
			}
			if(!StringUtils.isBlank(eorEmployeeDeductionDto.getBankAccount()) && StringUtils.isBlank(eorEmployeeDeductionDto.getBankRoute())) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Bank Route cannot be blank if Bank Account is not blank." : "'Deduction Error', Bank Route cannot be blank if Bank Account is not blank.";
			}
			if(!StringUtils.isBlank(eorEmployeeDeductionDto.getBankRoute()) && StringUtils.isBlank(eorEmployeeDeductionDto.getBankAccount())) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Bank Account cannot be blank if Bank Route is not blank." : " | 'Deduction Error', Bank Account cannot be blank if Bank Route is not blank.";
			}
			if(StringUtils.isBlank(eorEmployeeDeductionDto.getCalculateBy())) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Calculate By cannot be blank." : " | 'Deduction Error', Calculate By cannot be blank.";
			}
			if(eorEmployeeDeductionDto.getIsActive() == 0) {
				errorMessage += errorMessage.length()>0 ? "'Deduction Error', An Inactive Reason needs to be selected if Active is not checked!" : "'Deduction Error', An Inactive Reason needs to be selected if Active is not checked!";
			}
			if(eorEmployeeDeductionDto.getIsRestrictToClientParent() == 1 && eorEmployeeDeductionDto.getIsBillableDeduction() == 0) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Billable Deduction is required and a  clients needs to be selected" : "'Deduction Error', Billable Deduction is required and a clients needs to be selected";
			}
			if(eorEmployeeDeductionDto.getIsRestrictToClient() == 1 && StringUtils.isBlank(eorEmployeeDeductionDto.getClientName())) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Restrict to client is checked and a clients needs to be selected" : "'Deduction Error', Restrict to client is checked and a clients needs to be selected";
			}
			if(eorEmployeeDeductionDto.getCalculateBy().equalsIgnoreCase("P") && eorEmployeeDeductionDto.getIsZeroNet() == 1 && eorEmployeeDeductionDto.getCalculateRate().compareTo(new BigDecimal("100.00")) != -1 ) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', Amount/Percentage cannot be 100 or more when the Calculate By is Percentage and Zero Net Check is checked." : "'Deduction Error', Amount/Percentage cannot be 100 or more when the Calculate By is Percentage and Zero Net Check is checked.";
			}
			if(isValidNumber(eorEmployeeDeductionDto.getDeductionTypeId(), true) && !isValidNumber(eorEmployeeDeductionDto.getUnionLocalId(), true)) {
				Boolean isDeduction401k = this.eorEmployeeDao.checkIs401KDeduction(eorEmployeeDeductionDto.getDeductionTypeId());
				Boolean isBillableDeduction = this.eorEmployeeDao.checkIsBillableDeduction(eorEmployeeDeductionDto.getDeductionTypeId());
				if(isDeduction401k) {
				errorMessage += errorMessage.length()>0 ? " | 'Deduction Error', For 401K a Union is required." :  " | 'Deduction Error', For 401K a Union is required.";
			} 
				if(isBillableDeduction) {
					errorMessage += errorMessage.length()>0 ? " | Billable Deduction is required and  a client needs to be selected." :  " Billable Deduction is required and  a client needs to be selected.";
				}
			}
			if(!isValidNumber(eorEmployeeDeductionDto.getUpdateUser(), true)) {
				errorMessage += errorMessage.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
			}
			if(isValidNumber(eorEmployeeDeductionDto.getEorEmployeeDeductionId(), true)) {
				   Integer  countDeductions = this.eorEmployeeDao.getValidZeroNet(eorEmployeeDeductionDto.getEorEmployeeDeductionId(), eorEmployeeDeductionDto.getEorEmployeeId());
				if (countDeductions >= 1 && eorEmployeeDeductionDto.getIsZeroNet() == 1) {
					errorMessage += errorMessage.length()>0 ? "Deduction Error', Only (1) one 'Zero Net' Deduction is allowed." :  "Deduction Error', Only (1) one 'Zero Net' Deduction is allowed.";

					}
			}
			if(eorEmployeeDeductionDto.getUpdateCount() == null) {
			     eorEmployeeDeductionDto.setUpdateCount(0);
				
			}
			if(errorMessage.length()>0) {
	        	throw new Exception(errorMessage);
	        }
	    
		return null;
	}
	
	@Override
	public String validateEorEmployeeMinorTrustFund(EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto) throws Exception {
		String errorMsg="";
		String birthDate="";
		String []birthDateArr;
		int birthYr=0, expYr=0;

		if(StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getState())) {
			errorMsg += errorMsg.length()>0 ? "Minor Trust Fund Error - state is a required field" : "Minor Trust Fund Error - state is a required field";
		}else {
			List<MinorTrustFundComboDto> minorTrustInfoLst = getMinorTrustComboList();
			List<MinorTrustFundComboDto> selectedStateDetails = minorTrustInfoLst.stream()
					.filter(e -> e.getState().equalsIgnoreCase(eorEmployeeMinorTrustFundDto.getState()))
					.collect(Collectors.toList());
			MinorTrustFundComboDto minortrustFundDto = selectedStateDetails.get(0);

			if(StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getExpiryDate())){
				birthDate=this.eorEmployeeDao.getBirthDate(eorEmployeeMinorTrustFundDto.getEorEmployeeId());
				birthDateArr = birthDate.split("-");
				birthYr = Integer.parseInt(birthDateArr[0]);
				expYr = birthYr+minortrustFundDto.getCutOffAge();
				eorEmployeeMinorTrustFundDto.setExpiryDate(expYr+"-"+birthDateArr[1]+"-"+birthDateArr[2]);
			}
			if(isValidBigDecimal(eorEmployeeMinorTrustFundDto.getMinimumContract(), false)){
				eorEmployeeMinorTrustFundDto.setMinimumContract(minortrustFundDto.getMinimumContractAmount());
			}
			if(isValidBigDecimal(eorEmployeeMinorTrustFundDto.getWithholdPercent(), false)){
				eorEmployeeMinorTrustFundDto.setWithholdPercent(minortrustFundDto.getPercentage());
			}

			if(isValidNumber(eorEmployeeMinorTrustFundDto.getIsActive(), false)) {
				eorEmployeeMinorTrustFundDto.setIsActive(1);
			}
			if(!StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankName()) && !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankRoute()) && !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankAccount())){
				if(!isValidBankRoute(eorEmployeeMinorTrustFundDto.getBankRoute().trim())) {
					errorMsg += errorMsg.length()>0 ? "| 'Minor Trust Fund Alert', Invalid bank routing number" : "'Minor Trust Fund Alert', Invalid bank routing number";
				}
			}else if(!StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankName()) || !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankRoute()) || !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankAccount())){
				errorMsg += errorMsg.length()>0 ? "| 'Minor Trust Fund Error' - Please enter Bank Name" : " 'Minor Trust Fund Error' - Please enter Bank Name, Bank Route and Account number";
			}
			if(!StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankAddress()) && !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankCity()) 
					&& !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankState()) && !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getZip())){
				if(eorEmployeeMinorTrustFundDto.getZip().trim().length() < 5) {
					errorMsg += errorMsg.length()>0 ? "| Minor Trust Fund Error - Zip code should be at least of 5 digits" : "Minor Trust Fund Error - Zip code should be at least of 5 digits";
				}
				if(!Pattern.matches("^\\d{5}$", eorEmployeeMinorTrustFundDto.getZip().trim())
						&& !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeMinorTrustFundDto.getZip().trim())) {
					errorMsg += errorMsg.length()>0 ? "| Minor Trust Fund Error - zip is not valid" : "Minor Trust Fund Error - zip is not valid";
				} 
			}else if(!StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankAddress()) || !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankCity()) 
					|| !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getBankState()) || !StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getZip())){
				errorMsg += errorMsg.length()>0 ? "| 'Minor Trust Fund Error' - Please enter Bank Name" : " 'Minor Trust Fund Error' - Please enter Bank Address, City, State and Zip Code";
			}

			if(StringUtils.isBlank(eorEmployeeMinorTrustFundDto.getPreferredPaymentMethod())){
				errorMsg += errorMsg.length()>0 ? "| Minor Trust Fund Error - Preferred payment method is a required field" : "Minor Trust Fund Error - Preferred payment method is a required field";
			}else {
				if(!eorEmployeeMinorTrustFundDto.getPreferredPaymentMethod().equalsIgnoreCase("Check")
						&& !eorEmployeeMinorTrustFundDto.getPreferredPaymentMethod().equalsIgnoreCase("EFT")) {
					errorMsg += errorMsg.length()>0 ? "| Minor Trust Fund Error - Invalid 'Payment Method' value" : "Minor Trust Fund Error - Invalid 'Payment Method' value";
				}
			}
			if(!isValidNumber(eorEmployeeMinorTrustFundDto.getUpdateUser(), true)) {
				errorMsg += errorMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
			}				
		}

		if(errorMsg.length()>0) {
			throw new Exception(errorMsg);
		}

		return null;
	}

	@Override
	public List<FMSW4StateParamDto> getFmsW4StateParamsList(String state, String effectiveDate,
			Integer eorEmployeeId, Integer userId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getFmsW4StateParamsList");
		try {
			if (effectiveDate != null && effectiveDate.equals("---")) {
				effectiveDate = EMPTY_STRING;
			}
			List<FMSW4StateParamDto> stateParamList = eorEmployeeDao.getFmsW4StateParamsList(state, effectiveDate, eorEmployeeId, userId);
			return stateParamList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public void deleteEorEmployeeDirectDepositDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser)
			throws Exception {
		eorEmployeeDao.deleteEorEmployeeDirectDepositDataByEorEmployeeId(eorEmployeeId,updateUser);
	}

	@Override
	public void deleteEorEmployeeDeductionDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser)
			throws Exception {
		eorEmployeeDao.deleteEorEmployeeDeductionDataByEorEmployeeId(eorEmployeeId,updateUser);
	}

	@Override
	public void deleteEorEmployeeMTFDataByEorEmployeeId(Integer eorEmployeeId, Integer updateUser) throws Exception {
		eorEmployeeDao.deleteEorEmployeeMTFDataByEorEmployeeId(eorEmployeeId,updateUser);
	}

	@Override
	public Integer getEorId(Integer projectId) {
		return eorEmployeeDao.getEorId(projectId);
	}

	@Override
	public String validateEorEmployeeCorpData(EorEmployeeCorporationDto eorEmployeeCorporationDto) throws Exception {

		String errorMsg = "";
		if(eorEmployeeCorporationDto!=null) {
			if(StringUtils.isBlank(eorEmployeeCorporationDto.getFedId())) {
				errorMsg += errorMsg.length()>0 ? " | 'fedId' is a required field" : "'fedId' is a required field";
			}else {
				if(!Pattern.matches("^\\d{9}$", eorEmployeeCorporationDto.getFedId())) {
					errorMsg += errorMsg.length()>0 ? " | The Federal Registration Id must be nine(9) digits" : "The Federal Registration Id must be nine(9) digits";
				}
			}
			
			if(StringUtils.isBlank(eorEmployeeCorporationDto.getCorpName())) {
				errorMsg += errorMsg.length()>0 ? " | 'corpName' is a required field" : "'corpName' is a required field";
			}
			
			if(!StringUtils.isBlank(eorEmployeeCorporationDto.getCountry()) 
					&& eorEmployeeCorporationDto.getCountry().equalsIgnoreCase("US") ) {
				
				if(!StringUtils.isBlank(eorEmployeeCorporationDto.getZip()) && 
						(eorEmployeeCorporationDto.getZip().length() < 5 
							|| (eorEmployeeCorporationDto.getZip().contains("-") ? 
									!Pattern.matches("^\\d{5}$", eorEmployeeCorporationDto.getZip().split("-")[0]) :
										!Pattern.matches("^\\d{5,}$", eorEmployeeCorporationDto.getZip())))){
						errorMsg += errorMsg.length()>0 ? " |  Corporation  Zip code should be at least of 5 digits" : " Corporation  Zip code should be at least of 5 digits";
				}
				
				if(eorEmployeeCorporationDto.getCountry().equalsIgnoreCase("CA") 
						&& StringUtils.isBlank(eorEmployeeCorporationDto.getState())) {
					errorMsg += errorMsg.length()>0 ? " | Corporate state must not be blank" : "Corporate state must not be blank";
				}
			}
			
		}else {
			errorMsg += errorMsg.length()>0 ? " | Corporation data required when employee type is corp":"Corporation data required when employee type is corp";
		}
		
		if(eorEmployeeCorporationDto.getIsSameAsMailingAddress() != null && eorEmployeeCorporationDto.getIsSameAsMailingAddress()==1
				&& eorEmployeeCorporationDto.getIsActive() != null && eorEmployeeCorporationDto.getIsActive() == 0){
			
			errorMsg += errorMsg.length()>0 ? "Mailing Address cannot be inactivated when Corp tab is using 'Same as Mailing Address'" : "Mailing Address cannot be inactivated when Corp tab is using 'Same as Mailing Address'";
		}
		if(!StringUtils.isBlank(errorMsg)) {
			throw new Exception(errorMsg);
		}
		return null;
	}

	@Override
	public List<Integer> getEorIdBySsn(String ssn) throws Exception {
		return eorEmployeeDao.getEorIdBySsn(ssn);
	}


	@Override
	public Integer getValidUserAccess(String eorData,String eorTab) throws Exception 
	{
		logger.info("EorEmployeeServiceImpl -> getValidUserAccess");
		Integer isValidUserAccess = 1;
		try {
		isValidUserAccess = eorEmployeeDao.getValidUserAccess(eorData,eorTab);
		}catch (Exception e) {
			throw e;
		}
		return isValidUserAccess;
	}
	
	@Override
	public EorEmployeeMappingDataDto getEorEmployeeMappingData(String ssn,Integer eorId,Integer employeeTypeId) {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeMappingData");
		return eorEmployeeDao.getEorEmployeeMappingData(ssn,eorId,employeeTypeId);
	}
	
	@Override
	public String i9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> employeeValidationCheck");
		String errorMsg = "";
		Boolean dobCheck = eorEmployeeDataDto.getEorEmployeeId() == null ? true : "IPCP".equalsIgnoreCase(eorEmployeeDataDto.getSource()) ? false  : true;
		
		errorMsg = CommonUtil.checkSSNIsValidOrNot(eorEmployeeDataDto.getSsn());
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getFirstName())) {
				errorMsg += errorMsg.length()>0 ? " | 'firstName' is a required field" : "'firstName' is a required field" ;
		}else if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", eorEmployeeDataDto.getFirstName().trim())) {
			errorMsg += errorMsg.length()>0 ? " | 'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getLastName())){
			errorMsg += errorMsg.length()>0 ? " | 'lastName' is a required field" : "'lastName' is a required field" ;
		}else if (!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", eorEmployeeDataDto.getLastName().trim())) {
			errorMsg += errorMsg.length()>0 ? " | 'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMiddleInitial()).length()>2){
			errorMsg += errorMsg.length()>0 ? " | 'Middle Initial' shouldn't exceed two characters" : "'Middle Initial' shouldn't exceed two characters" ;
			eorEmployeeDataDto.setMiddleInitial(eorEmployeeDataDto.getMiddleInitial().substring(0, 2));
		} 
		if(!CommonUtil.nullCheck(eorEmployeeDataDto.getMiddleInitial()).isEmpty()){
		  if(!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", CommonUtil.nullCheck(eorEmployeeDataDto.getMiddleInitial()))) {
			errorMsg += errorMsg.length()>0 ? " | 'Middle Initial' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'Middle Initial' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
		  }
		}			
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getGender())) {
			errorMsg += errorMsg.length()>0 ? " | 'Gender' is a required field" : "'Gender' is a required field" ;
		}else if (!Pattern.matches("[M|F|N]", eorEmployeeDataDto.getGender().trim())) {
			errorMsg += errorMsg.length()>0 ? " | 'Gender' can accept only M or F or N" : "Gender' can accept only M or F or N" ;
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())) {
			errorMsg += errorMsg.length()>0 ? " | 'citizenStatus' is a required field" : "'citizenStatus' is a required field" ;
		}else {
			if (!Pattern.matches("C|G|A|N", eorEmployeeDataDto.getCitizenStatus())) {
				errorMsg += errorMsg.length()>0 ? " | 'Invalid 'citizenStatus'" : "Invalid 'citizenStatus'" ;
			}else if ((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) 
						&& eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) {
				errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp";
			}else if(eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
				errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA...'" : "The only valid Employee Types for a Non-Res Alien start with 'NRA...'";
			}
		}
		if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeStatus())) {
			errorMsg += errorMsg.length()>0 ? " | 'employeeStatus' is a required field" : "'employeeStatus' is a required field" ;
		}else if (!Pattern.matches("A|N|I|T|D|P", eorEmployeeDataDto.getEmployeeStatus().trim())) { 
			errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus' " : "Invalid 'employeeStatus'" ;
		}else if(Pattern.matches("T", eorEmployeeDataDto.getEmployeeStatus().trim()) && StringUtils.isBlank(eorEmployeeDataDto.getTermDate())){
			errorMsg += errorMsg.length()>0 ? " | You must have a valid 'Term Date' if Employee Status is Terminated" : "You must have a valid 'Term Date' if Employee Status is Terminated" ;
		}
		if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType())) {
			errorMsg += errorMsg.length()>0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field" ;		  
		}else {
			List<EmployeeTypeComboDto> lstEmpType = commonService.getEmployeeTypeComboList();
			if(lstEmpType.stream().filter(emp -> emp.getEmployeeType().equals(eorEmployeeDataDto.getEmployeeType())) 
					.collect(Collectors.toList()).size() == 0 ) {
				errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus'" : "Invalid 'employeeStatus'" ;
			}else {
				if(!StringUtils.isBlank(eorEmployeeDataDto.getSsn()) && !StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())){
					if (eorEmployeeDataDto.getEmployeeType().startsWith("NRA") && StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
						errorMsg += errorMsg.length()>0 ? " | 'NRA Expiry Date should be specified for NRA Employees" : "NRA Expiry Date should be specified for NRA Employees" ;
					}else if((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) 
							&& !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP"))){
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'";
					}
					else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N") && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP") 
							|| eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("FOR"))) {
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'" : "The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'";
					}
					else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA..." : "The only valid Employee Types for a Non-Res Alien start with 'NRA...";
					}
				}
				
			}
		}
			
		if(StringUtils.isBlank(eorEmployeeDataDto.getpAddressLine1())) {
			errorMsg += errorMsg.length()>0 ? " | 'AddressLine1' is a required field" : "'AddressLine1' is a required field" ;		  
		}else if(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).length()>50) {
			if(eorEmployeeDataDto.getEorEmployeeId() != null) {
				errorMsg += errorMsg.length()>0 ? " | 'AddressLine1' shouldn't exceed fifty characters" : "'AddressLine1' shouldn't exceed fifty characters" ;
			}
			eorEmployeeDataDto.setpAddressLine1(eorEmployeeDataDto.getpAddressLine1().substring(0, 50));
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine2()).length()>50) {
			if(eorEmployeeDataDto.getEorEmployeeId() != null) {
				errorMsg += errorMsg.length()>0 ? " | 'AddressLine2' shouldn't exceed fifty characters" : "'AddressLine2' shouldn't exceed fifty characters" ;
			}
			eorEmployeeDataDto.setpAddressLine2(eorEmployeeDataDto.getpAddressLine2().substring(0, 50));
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getpCity())) {
			errorMsg += errorMsg.length()>0 ? " | 'City' is a required field" : "'City' is a required field" ;		  
		}else if(CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).length()>50) {
			if(eorEmployeeDataDto.getEorEmployeeId() != null) {
				errorMsg += errorMsg.length()>0 ? " | 'City' shouldn't exceed fifty characters" : "'City' shouldn't exceed fifty characters" ;
			}			
			eorEmployeeDataDto.setpCity(eorEmployeeDataDto.getpCity().substring(0, 50));
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).length()>2){
			if(eorEmployeeDataDto.getEorEmployeeId() != null) {
				errorMsg += errorMsg.length()>0 ? " | 'State' shouldn't exceed two characters" : "'State' shouldn't exceed two characters" ;
			}			
			String iso = eorEmployeeDao.getIsoByCountry(eorEmployeeDataDto.getpState());
			if(iso != null && !iso.equalsIgnoreCase("US")) {
				eorEmployeeDataDto.setpCountry(iso);
				eorEmployeeDataDto.setpState("");
			}else {
				eorEmployeeDataDto.setpState(eorEmployeeDataDto.getpState().substring(0, 2));
			}			
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getpCountry())) {
			errorMsg += errorMsg.length()>0 ? " | 'Country' is a required field" : "'Country' is a required field" ;		  
		}else if(eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") && StringUtils.isBlank(eorEmployeeDataDto.getpState())){
				errorMsg += errorMsg.length()>0 ? " | 'State' is a required field" : "'State' is a required field" ;			
		}else if(eorEmployeeDataDto.getpCountry().length()>2) {			
				String iso = eorEmployeeDao.getIsoByCountry(eorEmployeeDataDto.getpCountry());
				if(iso != null) {
					eorEmployeeDataDto.setpCountry(iso);
				}else {
					eorEmployeeDataDto.setpCountry("");
				}
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getpZip())) {
			errorMsg += errorMsg.length()>0 ? " | 'Zip' is a required field" : "'Zip' is a required field" ;		//2  
		}else if(eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")&&(eorEmployeeDataDto.getpZip().length() < 5 || (eorEmployeeDataDto.getpZip().contains("-") ? !Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getpZip().split("-")[0]) : !Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getpZip())))){
			errorMsg += errorMsg.length()>0 ? " | Zip code should be at least of 5 digits" : "Zip code should be at least of 5 digits";
		}
		if(!StringUtils.isBlank(eorEmployeeDataDto.getpCountry()) 
				&& (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") || eorEmployeeDataDto.getpCountry().equalsIgnoreCase("USA"))
				&& (eorEmployeeDataDto.getpZip().contains("-") ? !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeDataDto.getpZip()) :
					!Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getpZip()))){
				//&& (!Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getpZip()) || !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeDataDto.getpZip()))) {
			errorMsg += errorMsg.length()>0 ? " | Zip is not valid for "+eorEmployeeDataDto.getpCountry() : "Zip is not valid for "+eorEmployeeDataDto.getpCountry();
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
			//errorMsg += errorMsg.length()>0 ? " | 'birthDate' is a required field" : "'birthDate' is a required field" ;
			 Calendar cal = Calendar.getInstance();
			 SimpleDateFormat sdf = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
			 cal.add(Calendar.YEAR, -99); // to get previous year add -1
			 cal.set(Calendar.MONTH, 0);	
			 cal.set(Calendar.DATE, 1);
			 Date nextYear = cal.getTime();
			 String strDate = sdf.format(nextYear);
			 eorEmployeeDataDto.setBirthDate(strDate);
		}else if(dobCheck) {
			boolean invalidBirthDate = CommonUtil.birthDateCheckForHundredYears(eorEmployeeDataDto.getBirthDate());
			if(invalidBirthDate) {
				errorMsg += errorMsg.length()>0 ? " | Please enter a valid 'birthDate'" : "Please enter a valid 'birthDate'" ;
			}
		} 		 
		 
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())==0){
			errorMsg += errorMsg.length()>0 ? "|" +ApplicationConstants.Empty_EmployeeTypeID : ApplicationConstants.Empty_EmployeeTypeID ;
		}else {
			String employeeType = eorEmployeeDao.getEmployeeTypeByEmployeeTypeId(eorEmployeeDataDto.getEmployeeTypeId());
			if(!CommonUtil.nullCheck(employeeType).equalsIgnoreCase(eorEmployeeDataDto.getEmployeeType())) {
				errorMsg += errorMsg.length()>0 ? " | 'employeeType' is not matching" : "'employeeType' is not matching" ;
			}
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()) == 0) {
			errorMsg += errorMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
		}
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getSource()).isEmpty()) {
			errorMsg += errorMsg.length()>0 ? " | 'Source' cannot be null/empty" : "'Source' cannot be null/empty" ;
		}
		//Validation for corp
		if(!StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType()) && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP") && eorEmployeeDataDto.getEorEmployeeCorporationDto()!=null) {
			this.validateEorEmployeeCorpData(eorEmployeeDataDto.getEorEmployeeCorporationDto());
		}				
		return errorMsg;
	}
	
	@Override
	public String w4EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> w4EmployeeValidation");
		String errorMsg = "";
		
		errorMsg = CommonUtil.checkSSNIsValidOrNot(eorEmployeeDataDto.getSsn());
		
		if(!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getFirstName()))) {
			if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", eorEmployeeDataDto.getFirstName().trim())) {
				errorMsg += errorMsg.length()>0 ? " | 'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
			}
		}
		if(!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getLastName()))) {
			if (!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", eorEmployeeDataDto.getLastName().trim())) {
				errorMsg += errorMsg.length()>0 ? " | 'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
			}
		}
		if (!Pattern.matches("A|N|I|T|D|P", eorEmployeeDataDto.getEmployeeStatus().trim())) { 
			errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus' " : "Invalid 'employeeStatus'" ;
		}else if(Pattern.matches("T", eorEmployeeDataDto.getEmployeeStatus().trim()) && StringUtils.isBlank(eorEmployeeDataDto.getTermDate())){
			errorMsg += errorMsg.length()>0 ? " | You must have a valid 'Term Date' if Employee Status is Terminated" : "You must have a valid 'Term Date' if Employee Status is Terminated" ;
		}
		if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType())) {
			errorMsg += errorMsg.length()>0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field" ;		  
		}else {
			List<EmployeeTypeComboDto> lstEmpType = commonService.getEmployeeTypeComboList();
			if(lstEmpType.stream().filter(emp -> emp.getEmployeeType().equals(eorEmployeeDataDto.getEmployeeType())) 
					.collect(Collectors.toList()).size() == 0 ) {
				errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus'" : "Invalid 'employeeStatus'" ;
			}else {
				if(!StringUtils.isBlank(eorEmployeeDataDto.getSsn()) && !StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())){
					if (eorEmployeeDataDto.getEmployeeType().startsWith("NRA") && StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
						errorMsg += errorMsg.length()>0 ? " | 'NRA Expiry Date should be specified for NRA Employees" : "NRA Expiry Date should be specified for NRA Employees" ;
					}else if((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) 
							&& !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP"))){
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'";
					}
					else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N") && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP") 
							|| eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("FOR"))) {
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'" : "The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'";
					}
					else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
						errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA..." : "The only valid Employee Types for a Non-Res Alien start with 'NRA...";
					}
				}
				
			}
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()).length()>50) {
			eorEmployeeDataDto.setMailingAddressLine1(eorEmployeeDataDto.getMailingAddressLine1().substring(0, 50));
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine2()).length()>50) {
			eorEmployeeDataDto.setMailingAddressLine2(eorEmployeeDataDto.getMailingAddressLine2().substring(0, 50));
		}
		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity()).length()>50) {
			eorEmployeeDataDto.setMailingCity(eorEmployeeDataDto.getMailingCity().substring(0, 50));
		}		
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState()).length()>2) {
			eorEmployeeDataDto.setMailingState(eorEmployeeDataDto.getMailingState().substring(0, 2));
		}
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()).length()>10) {
			eorEmployeeDataDto.setMailingZip(eorEmployeeDataDto.getMailingZip().substring(0, 10));
		}
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()).length()>2) {			
			String iso = eorEmployeeDao.getIsoByCountry(eorEmployeeDataDto.getMailingCountry());
			if(iso != null) {
				eorEmployeeDataDto.setMailingCountry(iso);
			}else {
				eorEmployeeDataDto.setMailingCountry("");
			}
		}
		
		if(StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
			 Calendar cal = Calendar.getInstance();
			 SimpleDateFormat sdf = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
			 cal.add(Calendar.YEAR, -99); // to get previous year add -1
			 cal.set(Calendar.MONTH, 0);
			 cal.set(Calendar.DATE, 1);
			 Date nextYear = cal.getTime();
			 String strDate = sdf.format(nextYear);
			 eorEmployeeDataDto.setBirthDate(strDate);
		}
		 
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())==0){
			errorMsg+= ApplicationConstants.Empty_EmployeeTypeID;
		}
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()) == 0) {
			errorMsg += errorMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
		}
		if(CommonUtil.nullCheck(eorEmployeeDataDto.getSource()).isEmpty()) {
			errorMsg += errorMsg.length()>0 ? " | 'Source' cannot be null/empty" : "'Source' cannot be null/empty" ;
		}		
		return errorMsg;
	}
	
	@Override
	public String w9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("EorEmployeeServiceImpl -> w4EmployeeValidation");
		String errorMsg = "";
		errorMsg = i9EmployeeValidation(eorEmployeeDataDto);
		EorEmployeeCorporationDto eorEmployeeCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();
		
		if(eorEmployeeCorporationDto!=null) {
			if(StringUtils.isBlank(eorEmployeeCorporationDto.getFedId())) {
				errorMsg += errorMsg.length()>0 ? " | 'fedId' is a required field" : "'fedId' is a required field";
			}else {
				if(!Pattern.matches("^\\d{9}$", eorEmployeeCorporationDto.getFedId())) {
					errorMsg += errorMsg.length()>0 ? " | The Federal Registration Id must be nine(9) digits" : "The Federal Registration Id must be nine(9) digits";
				}
			}
			
			if(StringUtils.isBlank(eorEmployeeCorporationDto.getCorpName())) {
				errorMsg += errorMsg.length()>0 ? " | 'corpName' is a required field" : "'corpName' is a required field";
			}
			
			if(!StringUtils.isBlank(eorEmployeeCorporationDto.getCountry()) 
					&& eorEmployeeCorporationDto.getCountry().equalsIgnoreCase("US") ) {
				
				if(!StringUtils.isBlank(eorEmployeeCorporationDto.getZip()) && 
						(eorEmployeeCorporationDto.getZip().length() < 5 
							|| (eorEmployeeCorporationDto.getZip().contains("-") ? 
									!Pattern.matches("^\\d{5}$", eorEmployeeCorporationDto.getZip().split("-")[0]) :
										!Pattern.matches("^\\d{5,}$", eorEmployeeCorporationDto.getZip())))){
						errorMsg += errorMsg.length()>0 ? " |  Corporation  Zip code should be at least of 5 digits" : " Corporation  Zip code should be at least of 5 digits";
				}
				
				if(eorEmployeeCorporationDto.getCountry().equalsIgnoreCase("CA") 
						&& StringUtils.isBlank(eorEmployeeCorporationDto.getState())) {
					errorMsg += errorMsg.length()>0 ? " | Corporate state must not be blank" : "Corporate state must not be blank";
				}
			}
			
		}else {
			errorMsg += errorMsg.length()>0 ? " | Corporation data required when employee type is corp":"Corporation data required when employee type is corp";
		}
		
		if(eorEmployeeCorporationDto.getIsSameAsMailingAddress() != null && eorEmployeeCorporationDto.getIsSameAsMailingAddress()==1
				&& eorEmployeeCorporationDto.getIsActive() != null && eorEmployeeCorporationDto.getIsActive() == 0){
			
			errorMsg += errorMsg.length()>0 ? "Mailing Address cannot be inactivated when Corp tab is using 'Same as Mailing Address'" : "Mailing Address cannot be inactivated when Corp tab is using 'Same as Mailing Address'";
		}			
		return errorMsg;
	}
	
	@Override
	public void insertPermanentAddress(EorEmployeeDataDto eorEmployeeDataDto) {
		logger.info("EorEmployeeServiceImpl -> insertPermanentAddress");
		
		EorEmployeePermanentAddress eorEmployeePermanentAddress = new EorEmployeePermanentAddress();
		eorEmployeePermanentAddress.setpEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
		eorEmployeePermanentAddress.setpAddressLine1(eorEmployeeDataDto.getpAddressLine1());
		eorEmployeePermanentAddress.setpAddressLine2(eorEmployeeDataDto.getpAddressLine2());
		eorEmployeePermanentAddress.setpEffectiveDate(eorEmployeeDataDto.getpEffectiveDate());
		eorEmployeePermanentAddress.setpAddressType(eorEmployeeDataDto.getpAddressType());
		eorEmployeePermanentAddress.setpCity(eorEmployeeDataDto.getpCity());
		eorEmployeePermanentAddress.setpState(eorEmployeeDataDto.getpState());
		eorEmployeePermanentAddress.setpCountry(eorEmployeeDataDto.getpCountry());
		eorEmployeePermanentAddress.setpZip(eorEmployeeDataDto.getpZip());
		eorEmployeePermanentAddress.setpIsLatest(1);
		eorEmployeePermanentAddress.setpUpdateUser(eorEmployeeDataDto.getUpdateUser());
		eorEmployeePermanentAddress.setpUpdateDatetime(new Date());
		eorEmployeePermanentAddress.setpDeleted(0);			
		eorEmployeePermanentAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress);
	}
	
	@Override
	public void insertMailingAddress(EorEmployeeDataDto eorEmployeeDataDto) {
		logger.info("EorEmployeeServiceImpl -> insertMailingAddress");
		
		EorEmployeeMailingAddress eorEmployeeMailingAddress = new EorEmployeeMailingAddress();
		eorEmployeeMailingAddress.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
		eorEmployeeMailingAddress.setMailingAddressLine1(eorEmployeeDataDto.getMailingAddressLine1());
		eorEmployeeMailingAddress.setMailingAddressLine2(eorEmployeeDataDto.getMailingAddressLine2());
		eorEmployeeMailingAddress.setMailingAddressType(eorEmployeeDataDto.getMailingAddressType());
		eorEmployeeMailingAddress.setMailingEffectiveDate(eorEmployeeDataDto.getMailingEffectiveDate());
		eorEmployeeMailingAddress.setMailingCity(eorEmployeeDataDto.getMailingCity());
		eorEmployeeMailingAddress.setMailingState(eorEmployeeDataDto.getMailingState());
		eorEmployeeMailingAddress.setMailingCountry(eorEmployeeDataDto.getMailingCountry());
		eorEmployeeMailingAddress.setMailingZip(eorEmployeeDataDto.getMailingZip());
		eorEmployeeMailingAddress.setMailingIsLatest(1);
		eorEmployeeMailingAddress.setMailingUpdateUser(eorEmployeeDataDto.getUpdateUser());
		eorEmployeeMailingAddress.setMailingUpdateDatetime(new Date());	
		eorEmployeeMailingAddress.setMailingIsMailingActive(1);
		eorEmployeeMailingAddress.setMailingDeleted(0);				
		eorEmployeeMailingAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);
	}
	
	@Override
	public void insertW4Fed(EorEmployeeDataDto eorEmployeeDataDto) {
		logger.info("EorEmployeeServiceImpl -> insertW4Fed");
		DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
		Date today = Calendar.getInstance().getTime();
		String effectiveDate = df.format(today);
		EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal = new EorEmployeeCurrentW4Federal();
		eorEmployeeCurrentW4Federal.setCurrentW4FedEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalFilingStatus(eorEmployeeDataDto.getCurrentW4FederalFilingStatus());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalEffectiveDate(effectiveDate);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalExtraWithholding(eorEmployeeDataDto.getCurrentW4FederalExtraWithholding());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalIsFwtExempt(eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalExemptExpiry(eorEmployeeDataDto.getCurrentW4FederalExemptExpiry());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSuiResState(0);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSpecifySuiState(0);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalSuiState(eorEmployeeDataDto.getCurrentW4FederalSuiState());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalIsIrsStatusLock(0);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateDatetime(new Date());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalCreateDatetime(new Date());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateCount(0);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateUser(eorEmployeeDataDto.getUpdateUser());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalDeleted(0);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalIsLatest(1);
		eorEmployeeCurrentW4Federal.setIsCurrentW4Federal(1);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalNumAllowances(null);
		eorEmployeeCurrentW4Federal.setCurrentW4FederalIsMultipleJobs(eorEmployeeDataDto.getCurrentW4FederalIsMultipleJobs());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalDependentAmounts(eorEmployeeDataDto.getCurrentW4FederalDependentAmounts());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalOtherIncome(eorEmployeeDataDto.getCurrentW4FederalOtherIncome());
		eorEmployeeCurrentW4Federal.setCurrentW4FederalDeductions(eorEmployeeDataDto.getCurrentW4FederalDeductions());		
		eorEmployeeCurrentW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeCurrentW4Federal(eorEmployeeCurrentW4Federal);
	}
	
	@Override
	public List<String> getEmployeeSSNByDetails(String last4SSN, String firstName, String lastName, Integer employeeTypeId, Integer eorId, String fEIN) {
		last4SSN = last4SSN == null ? null : last4SSN.isEmpty() ? null : last4SSN;
		firstName = firstName == null ? null : firstName.isEmpty() ? null : firstName;
		lastName = lastName == null ? null : lastName.isEmpty() ? null : lastName;
		fEIN = fEIN == null ? null : fEIN.isEmpty() ? null : fEIN;
		List<String> ssn = this.eorEmployeeDao.getEmployeeSSNByDetails(last4SSN, firstName, lastName, employeeTypeId, eorId, fEIN);
		return ssn;
	}
	
	public String validateOnboardingEorEmployeeDirectDepositData(OnboardingEmployeeDirectDepositFormDto onBoardingDirectDepositDto) throws Exception {
		String errorMessage = "";
		List<OnboardingDirectDepositDetailsDto> eorEmployeeDDDetails = null;
		String ssn = null;
		if(onBoardingDirectDepositDto.getDirectDeposits().isEmpty()|| onBoardingDirectDepositDto.getDirectDeposits().size() == 0) {
			errorMessage="At Least one order of payment must be added to save Direct Deposit ";
			return errorMessage;
		}		
		if (onBoardingDirectDepositDto.getDirectDeposits().size() > 3) {
			errorMessage = ApplicationConstants.DD_ORDER_OF_PAYMENTS;
			return errorMessage;
		}
		ssn = onBoardingDirectDepositDto.getSsn();
		eorEmployeeDDDetails  = this.getOnboardingEmployeeDDDetailsBySSN(ssn, onBoardingDirectDepositDto.getEmployeeTypeId());		
		
		String splitBy = onBoardingDirectDepositDto.getDirectDeposits().get(0).getSplitBy();
		String bankName = onBoardingDirectDepositDto.getDirectDeposits().get(0).getBankName();
		String bankRouteNum = onBoardingDirectDepositDto.getDirectDeposits().get(0).getBankRoute();
		String bankAccount = onBoardingDirectDepositDto.getDirectDeposits().get(0).getBankAccount();
		Integer totalPercent = 0;
		if (!eorEmployeeDDDetails.isEmpty()) {
			for (OnboardingDirectDepositDetailsDto ddSortDto : onBoardingDirectDepositDto.getDirectDeposits()) {
				String sscn = this.checkDirectDepositBankAccountExistOrNot(ddSortDto.getEorEmployeePaymentId(), ddSortDto.getBankAccount(), onBoardingDirectDepositDto.getSsn());
				if (!StringUtils.isEmpty(sscn)) {
					errorMessage="Bank Account is already used with another SSN"+sscn.replace(sscn.substring(0, 51), "XXX-XX-");
					return errorMessage;
				}
				if(!(splitBy.equalsIgnoreCase(ddSortDto.getSplitBy()))) {
					errorMessage = "Only one method can be used to divide payments. Please select all Flat or all Percentage splits";
					return errorMessage;
				}
				if (onBoardingDirectDepositDto.getDirectDeposits().size() == 1 && ddSortDto.getSplitBy().equals("P") && ddSortDto.getPercentAmount() == 0) {
					ddSortDto.setPercentAmount(100);
				}
				if (ddSortDto.getSplitBy().equals("P")) {
					totalPercent = totalPercent + ddSortDto.getPercentAmount();
					ddSortDto.setLimitAmount(BigDecimal.ZERO);
				}
				ddSortDto.setIsFMSRequest(1);
				if(StringUtils.isBlank(ddSortDto.getBankName())) {
					errorMessage = "'Bank Name' is a required field";
				}else if(ddSortDto.getBankName().length() > 78) {
					errorMessage = ApplicationConstants.DD_BANK_NAME_RANGE;
				}
				
				if(StringUtils.isBlank(ddSortDto.getBankAccount())) {
					errorMessage += errorMessage.length() > 0 ? " | 'Bank Account' is a required field" : " 'Bank Account' is a required field";
				}
				else if(ddSortDto.getBankAccount().length() > 17) {
					errorMessage += errorMessage.length() > 0 ? " | 'Bank Account' should not exceed 17 digits " : "'Bank Account' should not exceed 17 digits";					
				}
				else if(!ddSortDto.getBankAccount().matches("[0-9]+")){
					errorMessage += errorMessage.length() > 0 ? " | "+ ApplicationConstants.Invalid_Bank_Account_Number : ApplicationConstants.Invalid_Bank_Account_Number;
				}
				
				if(StringUtils.isBlank(ddSortDto.getBankRoute())) {
					errorMessage += errorMessage.length() > 0 ? " | 'Bank Route' is a required field" : " 'Bank Route' is a required field" ;
				}else {
					if(Pattern.matches("4|5|9", ddSortDto.getBankRoute().substring(0, 1))) {
						errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
					}else if(ddSortDto.getBankRoute().length() < 9) {
						errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
					}else {
						boolean validation = CommonUtil.validateBankRoutingNumber(ddSortDto.getBankRoute().trim());
						if(!validation) {
							errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
						}
					}					
				}
				if(StringUtils.isBlank(ddSortDto.getSplitBy())) {
					errorMessage += errorMessage.length() > 0 ? " | splitBy is a required field": "splitBy is a required field";
				}else {
					if(ddSortDto.getSplitBy().equals("P") && (!(isValidNumber(ddSortDto.getPercentAmount(), false))
							|| ddSortDto.getPercentAmount()==0)) {
						errorMessage += errorMessage.length() > 0 ? " | Percentage Amount should be greater than 0":"Percentage Amount should be greater than 0";
					}
				}
				if(!errorMessage.isEmpty()) {
					return errorMessage;
				}
			}			
			if (splitBy != null && splitBy.equals("P") && totalPercent != 100) {				
				errorMessage = "Fail, Check your percentages. Please make sure the percentage amounts add up to 100%";
				return errorMessage;
			}
			if((onBoardingDirectDepositDto.getDirectDeposits().size() == 2 && (bankName.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(1).getBankName()) && bankRouteNum.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(1).getBankRoute()) && bankAccount.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(1).getBankAccount())))
				||(onBoardingDirectDepositDto.getDirectDeposits().size() == 3 && (bankName.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(2).getBankName()) && bankRouteNum.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(2).getBankRoute()) && bankAccount.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(2).getBankAccount())))){
				errorMessage = "Payment with same Bank Name, Bank Route and Bank Account cannot be duplicated";
				return errorMessage;
			}
			if(splitBy.equals("F")) {
				if ((onBoardingDirectDepositDto.getDirectDeposits().size() == 1 && onBoardingDirectDepositDto.getDirectDeposits().get(0).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
						||(onBoardingDirectDepositDto.getDirectDeposits().size() == 2 && onBoardingDirectDepositDto.getDirectDeposits().get(1).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
						||(onBoardingDirectDepositDto.getDirectDeposits().size() == 3 && onBoardingDirectDepositDto.getDirectDeposits().get(2).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)) {
					errorMessage = "Payment Error, The last payment must accept the available balance. Please indicate $0.00 amount for the last payment.";
					return errorMessage;
				}
			}
		} else {
			errorMessage = "Fail, Employee with SSN "+ssn.replace(ssn.substring(0, 5), "XXX-XX-")+" not found";
		}
		return errorMessage;
	}
	
	@Override
	public List<OnboardingDirectDepositDetailsDto> getOnboardingEmployeeDDDetailsBySSN(String ssn, Integer employeeTypeId) throws Exception {
		try {
			List<OnboardingDirectDepositDetailsDto> onboardingEmployeeDirectDepositDto = eorEmployeeDao.getOnboardingEmployeeDDDetailsBySSN(ssn, employeeTypeId);
			return onboardingEmployeeDirectDepositDto;
		} catch (Exception e) {
			throw e;
		}		
	}
	@Override
	public Integer getIsGarnishmentExist(Integer eorEmployeeGarnishmentId) throws Exception
	{
		return eorEmployeeDao.getIsGarnishmentExist(eorEmployeeGarnishmentId);
	}

	@Override
	public EorEmployeeDataDto saveEorEmployeeAsDraftData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		try {
			String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING;
			String action ="";
			if (StringUtils.isBlank(eorEmployeeDataDto.getSsn())
					|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSource()))
					|| CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser())==0
					|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getFirstName()))
					|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getLastName()))
					|| CommonUtil.nullCheck(eorEmployeeDataDto.getProjectId()) == 0
					|| CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId()) == 0) {
				throw CommonUtil.invalidParams;
			} else {
				errMsg=CommonUtil.checkSSNIsValidOrNot(CommonUtil.nullCheck(eorEmployeeDataDto.getSsn()));
			}
			if (!emptyString.equals(errMsg.trim())) {
				throw new Exception(errMsg);
			}
			if (!SourceUtil.checkSource(eorEmployeeDataDto.getSource())) {
				throw new Exception("Invalid Source");
			}
			if (eorEmployeeDataDto.getFirstName().length() > 45) {
				throw new Exception("First name cannot be more than 45 characters");
			}
			if (eorEmployeeDataDto.getLastName().length() > 45) {
				throw new Exception("Last name cannot be more than 45 characters");
			}
			if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) != 0 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) != 3 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) != 1) {
				throw new Exception("Invalid Eor");
			}
			if (userService.isExternalUser(eorEmployeeDataDto.getUpdateUser(), null, eorEmployeeDataDto.getProjectId()) != 1) {
				throw new Exception("Invalid User");
			}
			Map<String, Object> projectDetails = new HashMap<String, Object>();
			Integer isActive = null;

			projectDetails = projectDao.checkProjectId(eorEmployeeDataDto.getProjectId());
			if(projectDetails!=null) {
				isActive = (Integer) projectDetails.get("isActive");
			}
			if (CommonUtil.nullCheck(isActive) == 0) {
				throw new Exception("Invalid project");
			}
			eorEmployeeDataDto.setFirstName(eorEmployeeDataDto.getFirstName().toUpperCase());
			eorEmployeeDataDto.setLastName(eorEmployeeDataDto.getLastName().toUpperCase());

			if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) == 0) {
				Integer eorId = this.eorEmployeeDao.getEorId(eorEmployeeDataDto.getProjectId());
				if (CommonUtil.nullCheck(eorId) == 0) {
					throw new Exception("No eor found for this Project");
				}
				eorEmployeeDataDto.setEorId(eorId);
			}
			if (!"W2".equalsIgnoreCase(this.eorEmployeeDao.getEmployeeTypeByEmployeeTypeId(eorEmployeeDataDto.getEmployeeTypeId()))) {
				throw new Exception(ApplicationConstants.INVALID_EMPLOYEETYPEID);
			}
			Map<String, Object> clientDetails = projectDao.getClientDetailsByProjectId(eorEmployeeDataDto.getProjectId());
			if(clientDetails!=null && clientDetails.size()>0)	{
				Integer clientId = (Integer) clientDetails.get("clientId");
				eorEmployeeDataDto.setClientId(clientId);
			}
			if (eorEmployeeDataDto.getEorEmployeeMasterId() == null && eorEmployeeDataDto.getSsn() != null) {
				EorEmployeeMappingDataDto eorEmpMappingDtoData = new EorEmployeeMappingDataDto();
				eorEmpMappingDtoData = getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
				if (eorEmpMappingDtoData != null) {
					ClientEmployeeDto clientEmployeeDto = new ClientEmployeeDto();

					eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDtoData.getEorEmployeeId());
					eorEmployeeDataDto.setEorId(eorEmpMappingDtoData.getEorId());

					clientEmployeeDto = clientEmployeeDao.getClientEmployeeByClientIdAndEorEmployeeId(eorEmployeeDataDto.getClientId(), eorEmployeeDataDto.getEorEmployeeId());
					if(clientEmployeeDto!=null && clientEmployeeDto.getClientEmployeeId()!=null){
						eorEmployeeDataDto.setClientEmployeeId(clientEmployeeDto.getClientEmployeeId());
					}
                   /* if(clientEmployeeDto.getClientEmployeeId() == null){
						ClientEmployee clientEmployee = new ClientEmployee();
						clientEmployee = this.createDraftClientEmployeeFromEorEmployeeData(eorEmployeeDataDto);
						eorEmployeeDataDto.setClientEmployeeId(clientEmployee.getClientEmployeeId());
						eorEmployeeDataDto.setMessage("Eor Employee already exists and Draft Client Employee Created");
					}else{
						eorEmployeeDataDto.setMessage("Eor Employee already exists");
					}*/
					eorEmployeeDataDto.setMessage("Eor Employee already exists");
					return eorEmployeeDataDto;
				}
			}
			Map<String, Integer> mp = this.eorEmployeeDao.getEmployeeMasterIdBySsn(eorEmployeeDataDto.getSsn());
			if (mp != null) {
				eorEmployeeDataDto.setEorEmployeeMasterId(Integer.valueOf(mp.get("masterId") + ""));
				eorEmployeeDataDto.setUpdateCount(Integer.valueOf(mp.get("updateCount") + ""));
			}

			Integer employeeId = eorEmployeeDataDto.getEorEmployeeId();
			Integer masterId = eorEmployeeDataDto.getEorEmployeeMasterId();
			Integer eorEmployeeTypeId = eorEmployeeDataDto.getEmployeeTypeId();

			List<Integer> eorEmployeeIds = this.eorEmployeeDao.getEorEmployeesIdByTypeId(masterId, eorEmployeeTypeId);

			EorEmployeeMaster eorEmployeeMaster = new EorEmployeeMaster();
			EorEmployeeData eorEmployeeData = new EorEmployeeData();

			// check for Concurrency Control
			if (eorEmployeeDataDto.getEorEmployeeMasterId() != null && eorEmployeeDataDto.getEorEmployeeMasterId() > 0) {
				eorEmployeeMaster = getEntityById(EorEmployeeMaster.class, eorEmployeeDataDto.getEorEmployeeMasterId());
				//	checkConcurrencyControl(eorEmployeeMaster.getUpdateCount(), eorEmployeeDataDto.getUpdateCount());
			}


			if (eorEmployeeDataDto.getAlternateEmployeeID() == null) {
				eorEmployeeDataDto.setAlternateEmployeeID("");
			} else {
				eorEmployeeData.setSource(eorEmployeeDataDto.getSource());
			}
			int ssnExists = 0;
			if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
				ssnExists = this.eorEmployeeDao.checkSSNExists(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId());
			}

			if (ssnExists > 0) {
				eorEmployeeDataDto.setEorEmployeeId(ssnExists);
				eorEmployeeDao.updateAlternateEmployeeID(eorEmployeeDataDto.getEorEmployeeId(), eorEmployeeDataDto.getAlternateEmployeeID(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getSsn());
				return eorEmployeeDataDto;
			}

			//default Employee Type as W2
			eorEmployeeDataDto.setEmployeeTypeId(1);
			eorEmployeeDataDto.setPayFrequency("W");
			eorEmployeeDataDto.setEmployeeStatus("D");
			eorEmployeeDataDto.setCitizenStatus("");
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
				eorEmployeeDataDto.setEorHireDate(null);
			}
			eorEmployeeDataDto.setIsCompletedI9Received(0);
			eorEmployeeDataDto.setDeleted(0);
			eorEmployeeDataDto.setEmployeeDeleted(0);
			eorEmployeeDataDto.setIsSsnVerified(0);

			BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeMaster);

			if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
				eorEmployeeMaster.setEorEmployeeMasterId(null);
				eorEmployeeMaster.setUpdateCount(0);
				eorEmployeeMaster.setUpdateDatetime(new Date());
				eorEmployeeMaster.setCreateDatetime(new Date());
				action = "Add";
				eorEmployeeMaster = this.eorEmployeeDao.saveOrUpdateEorEmployeeMaster(eorEmployeeMaster);
				BeanUtils.copyProperties(eorEmployeeMaster, eorEmployeeDataDto);
				// an indicator that a new employee was created... for UI hints
				eorEmployeeDataDto.setNewEorEmployee(true);
				if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() == 0) {
					eorEmployeeDataDto.setEorEmployeeMasterId(null);
				}
				if (eorEmployeeDataDto.getAgentId() == null || eorEmployeeDataDto.getAgentId() == 0) {
					eorEmployeeDataDto.setAgentId(null);
				}
				// insert Eor Employee Data
				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeData);
				eorEmployeeData.setEorEmployeeId(null);
				eorEmployeeData.setUpdateCount(0);
				//eorEmployeeData.setSource("MyCnC");
				eorEmployeeData.setUpdateDatetime(new Date());
				eorEmployeeData.setCreateDatetime(new Date());
				eorEmployeeData = this.eorEmployeeDao.saveOrUpdateEorEmployeeData(eorEmployeeData);
				BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
			} else if (eorEmployeeDataDto.getEorEmployeeMasterId() != null && eorEmployeeDataDto.getEorEmployeeMasterId() >= 1 && eorEmployeeDataDto.getEorEmployeeId() == null) {
				eorEmployeeMaster.setUpdateDatetime(new Date());
				action = "Update";
				eorEmployeeMaster = this.eorEmployeeDao.saveOrUpdateEorEmployeeMaster(eorEmployeeMaster);
				BeanUtils.copyProperties(eorEmployeeMaster, eorEmployeeDataDto);
				EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
				eorEmpMappingDto = getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());

				if (eorEmployeeDataDto.getAgentId() == null || eorEmployeeDataDto.getAgentId() == 0) {
					eorEmployeeDataDto.setAgentId(null);
				}
				// insert Eor Employee Data
				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeData);
				if (eorEmpMappingDto != null) {
					eorEmployeeData.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
					eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
					eorEmployeeData.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeData.setUpdateDatetime(new Date());
				} else {
					eorEmployeeData.setEorEmployeeId(null);
					eorEmployeeData.setUpdateCount(0);
					//eorEmployeeData.setSource("MyCnC");
					eorEmployeeData.setUpdateDatetime(new Date());
					eorEmployeeData.setCreateDatetime(new Date());
				}

				eorEmployeeData = this.eorEmployeeDao.saveOrUpdateEorEmployeeData(eorEmployeeData);
				//eorEmployeeDataDto.setEorEmployeeId(eorEmployeeData.getEorEmployeeId());
				BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
			}
			employeeId = eorEmployeeData.getEorEmployeeId();

			// Current W4 Federal
			if (eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() == null || eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() < 1) {
				EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal = new EorEmployeeCurrentW4Federal();
				DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
				Date today = Calendar.getInstance().getTime();
				String effctiveDate = df.format(today);

				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeCurrentW4Federal);

				if (eorEmployeeCurrentW4Federal.getCurrentW4FedEorEmployeeId() == null) {
					eorEmployeeCurrentW4Federal.setCurrentW4FedEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
				}

				if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalFilingStatus())) {
					eorEmployeeCurrentW4Federal.setCurrentW4FederalFilingStatus("5");
				}
				eorEmployeeCurrentW4Federal.setCurrentW4FederalExtraWithholding(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsMultipleJobs(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalDependentAmounts(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalOtherIncome(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalDeductions(BigDecimal.ZERO);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsFwtExempt(0);
				//eorEmployeeCurrentW4Federal.setCurrentW4FederalJobPensionTotal(BigDecimal.ZERO);

				if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalExemptExpiry())) {
					eorEmployeeCurrentW4Federal.setCurrentW4FederalExemptExpiry(null);
				}
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSpecifySuiState(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSuiResState(0);
				if (StringUtils.isBlank(eorEmployeeCurrentW4Federal.getCurrentW4FederalSuiState())) {
					eorEmployeeCurrentW4Federal.setCurrentW4FederalSuiState(null);
				}
				eorEmployeeCurrentW4Federal.setCurrentW4FederalEffectiveDate(effctiveDate);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateDatetime(new Date());
				eorEmployeeCurrentW4Federal.setCurrentW4FederalCreateDatetime(new Date());
				eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateCount(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateUser(eorEmployeeDataDto.getUpdateUser());
				eorEmployeeCurrentW4Federal.setCurrentW4FederalDeleted(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsLatest(1);
				eorEmployeeCurrentW4Federal.setIsCurrentW4Federal(1);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalIsIrsStatusLock(0);
				eorEmployeeCurrentW4Federal.setCurrentW4FederalNumAllowances(null);
				/*if (eorEmployeeCurrentW4Federal.getIncludeGTLIncomeInFIT() == null) {
					eorEmployeeCurrentW4Federal.setIncludeGTLIncomeInFIT(0);
				}*/

				eorEmployeeCurrentW4Federal = this.eorEmployeeDao.saveOrUpdateEorEmployeeCurrentW4Federal(eorEmployeeCurrentW4Federal);

				BeanUtils.copyProperties(eorEmployeeCurrentW4Federal, eorEmployeeDataDto);
			}

			EorEmployeeEmergencyContactDto eorEmployeeEmergecyContactInfo = eorEmployeeDataDto.getEorEmployeeEmergencyContactDto();

			if (eorEmployeeEmergecyContactInfo != null && !(eorEmployeeEmergecyContactInfo.getName().isEmpty())) {

				EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
				BeanUtils.copyProperties(eorEmployeeEmergecyContactInfo, eorEmployeeEmergencyContact);

				// Save/Update/Delete Eor Employee Emergency Contact
				if (eorEmployeeEmergencyContact.getEorEmployeeEmergencyContactId() == null || eorEmployeeEmergencyContact.getEorEmployeeEmergencyContactId() <= 0) {
					eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
					eorEmployeeEmergencyContact.setUpdateCount(0);
					eorEmployeeEmergencyContact.setDeleted(0);
					eorEmployeeEmergencyContact.setCreateDatetime(new Date());
				}
				eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
				eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
				eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
				//eorEmployeeEmergencyContact.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
				//new Emergency contact
				eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
				for (Integer empId : eorEmployeeIds) {
					if (empId.equals(employeeId)) {
						eorEmployeeEmergencyContact.setEorEmployeeId(empId);
						eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
						BeanUtils.copyProperties(eorEmployeeEmergencyContact, eorEmployeeDataDto.getEorEmployeeEmergencyContactDto());
					} else {
						EorEmployeeEmergencyContact eorEmployeeEmergencyContact2 = new EorEmployeeEmergencyContact();
						BeanUtils.copyProperties(eorEmployeeEmergencyContact, eorEmployeeEmergencyContact2);
						eorEmployeeEmergencyContact2.setEorEmployeeId(empId);
						EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto = this.eorEmployeeDao.getEmployeeEmergencyContactList(empId);
						if (eorEmployeeEmergencyContactDto != null) {
							eorEmployeeEmergencyContact2.setEorEmployeeEmergencyContactId(eorEmployeeEmergencyContactDto.getEorEmployeeEmergencyContactId());
							eorEmployeeEmergencyContact2.setUpdateCount(eorEmployeeEmergencyContactDto.getUpdateCount() + 1);
						} else {
							eorEmployeeEmergencyContact2.setEorEmployeeEmergencyContactId(0L);
							eorEmployeeEmergencyContact2.setUpdateCount(0);
						}
						eorEmployeeEmergencyContact2.setUpdateDatetime(new Date());
						eorEmployeeEmergencyContact2.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
						eorEmployeeEmergencyContact2 = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact2);
					}
				}
			} else if (eorEmployeeIds.size() > 0) {
				EorEmployeeEmergencyContact eorEmployeeEmergencyContact = new EorEmployeeEmergencyContact();
				EorEmployeeEmergencyContactDto eorEmployeeEmergencyContactDto = this.eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeIds.get(0));
				if (eorEmployeeEmergencyContactDto != null) {
					BeanUtils.copyProperties(eorEmployeeEmergencyContactDto, eorEmployeeEmergencyContact);
					eorEmployeeEmergencyContact.setEorEmployeeEmergencyContactId(null);
					eorEmployeeEmergencyContact.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					eorEmployeeEmergencyContact.setUpdateCount(eorEmployeeEmergencyContactDto.getUpdateCount() + 1);
					eorEmployeeEmergencyContact.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeeEmergencyContact.setUpdateDatetime(new Date());
					//eorEmployeeEmergencyContact.setLastPayrollInputId(eorEmployeeDataDto.getLastPayrollInputId());
					for (Integer empIds : eorEmployeeIds) {
						if (!empIds.equals(employeeId)) {
							eorEmployeeEmergencyContact = this.eorEmployeeDao.saveOrUpdateeorEmployeeEmergencyContact(eorEmployeeEmergencyContact);
						}
					}
				}
			}

			// Permanent Address
			if ((eorEmployeeDataDto.getpEorEmployeeAddressId() == null || eorEmployeeDataDto.getpEorEmployeeAddressId() < 1) && !"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()))) {

				EorEmployeePermanentAddress eorEmployeePermanentAddress = new EorEmployeePermanentAddress();
				//commented below code for capspayone
				boolean isGeoCodeSuccess = true;
				if (eorEmployeeDataDto.getpCountry() != null && eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") && eorEmployeeDataDto.getDeleted() == 0) {

					AddressVerificationData avd = new AddressVerificationData();
					avd.setOriginalAddress1(eorEmployeeDataDto.getpAddressLine1());
					avd.setOriginalAddress2(EMPTY_STRING);
					avd.setOriginalCity(eorEmployeeDataDto.getpCity());
					avd.setOriginalState(eorEmployeeDataDto.getpState());
					avd.setOriginalZip(eorEmployeeDataDto.getpZip());

					eorEmployeeDataDto.setpAddressLine1(getFormattedAddress(eorEmployeeDataDto.getpAddressLine1()));

					avd.setOriginalAddress(eorEmployeeDataDto.getpAddressLine1()
							+ STR_COMMA_SPACE + EMPTY_STRING
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getpCity()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getpState()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getpZip());

					avd = addressVerificationService.geoCodeAddressNew(avd);

					if (avd.isGeoCoded()) {
						eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
						eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
						eorEmployeeDataDto.setpState(avd.getNormalizedState());
						eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
						eorEmployeeDataDto.setpAddressGeocode(avd.getLocationCode());
						eorEmployeeDataDto.setpMunicipalityCode(avd.getMunicipalityCode());
						eorEmployeeDataDto.setpSchoolDistrictCode(avd.getSchoolDistrictCode());
						eorEmployeeDataDto.setpTransitDistrictCode(avd.getTransitDistrictCode());
					} else {
//						throw new Exception("Not able to geocode address. Please verify");
						isGeoCodeSuccess = false;
						sendMails(eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getLastName());
					}
				} else {
					eorEmployeeDataDto.setpAddressGeocode("");
					eorEmployeeDataDto.setpMunicipalityCode("");
					eorEmployeeDataDto.setpSchoolDistrictCode("");
					eorEmployeeDataDto.setpTransitDistrictCode("");
				}
				if (isGeoCodeSuccess) {
					String otherSsn = null;
					// check if any EOR-employee in this EOR has the same name
					// and address
					otherSsn = (String) this.eorEmployeeDao.selectPossibleDuplicateSsn(
							eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(),
							eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getLastName(),
							eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getEorId(),
							eorEmployeeDataDto.getEorEmployeeId());
					if ((otherSsn != null) && (!otherSsn.isEmpty())) {
						otherSsn = otherSsn.replace(otherSsn.substring(0, 6), "XXX-XX");
						String corpMessage = eorEmployeeDataDto.getMessage();
						if (corpMessage == null || corpMessage.equals(EMPTY_STRING)) {
							eorEmployeeDataDto.setMessage("SSN " + otherSsn + " has the same name and address - please check this.");
						} else {
							eorEmployeeDataDto.setMessage("SSN " + otherSsn + " has the same name and address - please check this." + corpMessage);
						}
					}
					BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeePermanentAddress);
					// This is a new record with no ideorEmployee id.
					if (eorEmployeePermanentAddress.getpEorEmployeeId() == null) {
						eorEmployeePermanentAddress.setpEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
					}

					DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
					if (eorEmployeeIds.size() > 0) {
						String eorEmployeeIdsStr = StringUtils.join(eorEmployeeIds, ',');
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeIdsStr, "P", eorEmployeeDataDto.getUpdateUser());
					}
					// Get the date today using Calendar object.
					Date today = Calendar.getInstance().getTime();
					// Using DateFormat format method we can create a string
					// representation of a date with the defined format.
					String effctiveDate = df.format(today);

					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpAddressLine1())) {
						eorEmployeePermanentAddress.setpAddressLine1(null);
					}
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpAddressLine2())) {
						eorEmployeePermanentAddress.setpAddressLine2(null);
					}
					if (StringUtils.isBlank(eorEmployeePermanentAddress.getpState())) {
						eorEmployeePermanentAddress.setpState(null);
					}
					eorEmployeePermanentAddress.setpEffectiveDate(effctiveDate);
					eorEmployeePermanentAddress.setpAddressType("P");
					eorEmployeePermanentAddress.setpUpdateDatetime(new Date());
					eorEmployeePermanentAddress.setpCreateDatetime(new Date());
					eorEmployeePermanentAddress.setpUpdateUser(eorEmployeeDataDto.getUpdateUser());
					eorEmployeePermanentAddress.setpDeleted(0);
					eorEmployeePermanentAddress.setpIsLatest(1);
					eorEmployeePermanentAddress.setpIsMailingActive(0);
					eorEmployeePermanentAddress.setpUpdateCount(0);

					eorEmployeePermanentAddress.setpAddressLine1(getFormattedAddress(eorEmployeePermanentAddress.getpAddressLine1()));
					eorEmployeePermanentAddress.setpAddressLine2(getFormattedAddress(eorEmployeePermanentAddress.getpAddressLine2()));

					eorEmployeePermanentAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress);
					BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeeDataDto);
					if (eorEmployeeIds.size() > 0) {
						for (Integer empId : eorEmployeeIds) {
							if (!empId.equals(employeeId)) {
								EorEmployeePermanentAddress eorEmployeePermanentAddress2 = new EorEmployeePermanentAddress();
								BeanUtils.copyProperties(eorEmployeePermanentAddress, eorEmployeePermanentAddress2);
								eorEmployeePermanentAddress2.setpEorEmployeeAddressId(null);
								eorEmployeePermanentAddress2.setpEorEmployeeId(empId);
								eorEmployeePermanentAddress2.setpUpdateDatetime(new Date());
								eorEmployeePermanentAddress2.setpIsLatest(1);
								eorEmployeePermanentAddress2 = this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress2);
							}

						}
					}
				}
			}

			// Mailing Address
			if ((eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null || eorEmployeeDataDto.getMailingEorEmployeeAddressId() < 1) && !"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()))) {
				EorEmployeeMailingAddress eorEmployeeMailingAddress = new EorEmployeeMailingAddress();
				//commented below code for capspayone
				/*
				 * if (StringUtils.isBlank(eorEmployeeDataDto.getMailingState()) &&
				 * (eorEmployeeDataDto.getMailingCountry().equalsIgnoreCase("US"))) { throw new
				 * Exception("Mailing Address : State must not be blank"); } if
				 * (StringUtils.isBlank(eorEmployeeDataDto.getMailingZip()) &&
				 * (eorEmployeeDataDto.getMailingCountry().equalsIgnoreCase("US"))) { throw new
				 * Exception("Mailing Address : Zip Code must not be blank"); } if
				 * (eorEmployeeDataDto.getMailingZip().length() < 5 &&
				 * (eorEmployeeDataDto.getMailingCountry().equalsIgnoreCase("US"))) { throw new
				 * Exception("Mailing Address : Zip code should be at least of 5 digits"); }
				 */

				if (eorEmployeeDataDto.getMailingCountry() != null && eorEmployeeDataDto.getMailingCountry().equalsIgnoreCase("US") && eorEmployeeDataDto.getDeleted() == 0) {
					AddressVerificationData avd = new AddressVerificationData();
					avd.setOriginalAddress1(eorEmployeeDataDto.getMailingAddressLine1());
					avd.setOriginalAddress2(EMPTY_STRING);
					avd.setOriginalCity(eorEmployeeDataDto.getMailingCity());
					avd.setOriginalState(eorEmployeeDataDto.getMailingState());
					avd.setOriginalZip(eorEmployeeDataDto.getMailingZip());

					eorEmployeeDataDto.setMailingAddressLine1(getFormattedAddress(eorEmployeeDataDto.getMailingAddressLine1()));

					avd.setOriginalAddress(eorEmployeeDataDto.getMailingAddressLine1()
							+ STR_COMMA_SPACE + EMPTY_STRING
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingCity()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingState()
							+ STR_COMMA_SPACE + eorEmployeeDataDto.getMailingZip());

					avd = addressVerificationService.geoCodeAddressNew(avd);

					if (avd.isGeoCoded()) {
						eorEmployeeDataDto.setMailingAddressLine1(avd.getNormalizedAddress1());
						eorEmployeeDataDto.setMailingCity(avd.getNormalizedCity());
						eorEmployeeDataDto.setMailingState(avd.getNormalizedState());
						eorEmployeeDataDto.setMailingZip(avd.getNormalizedZip());
						eorEmployeeDataDto.setMailingAddressGeocode(avd.getLocationCode());
						eorEmployeeDataDto.setMailingMunicipalityCode(avd.getMunicipalityCode());
						eorEmployeeDataDto.setMailingSchoolDistrictCode(avd.getSchoolDistrictCode());
						eorEmployeeDataDto.setMailingTransitDistrictCode(avd.getTransitDistrictCode());
					} else {
						throw new Exception("Mailing Address : Not able to geocode address. Please verify");
					}
				} else {
					eorEmployeeDataDto.setMailingAddressGeocode("");
					eorEmployeeDataDto.setMailingMunicipalityCode("");
					eorEmployeeDataDto.setMailingSchoolDistrictCode("");
					eorEmployeeDataDto.setMailingTransitDistrictCode("");
				}

				BeanUtils.copyProperties(eorEmployeeDataDto, eorEmployeeMailingAddress);
				// This is a new record with no eorEmployee id.
				if (eorEmployeeMailingAddress.getMailingEorEmployeeId() == null) {
					eorEmployeeMailingAddress.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
				}

				DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
				Date today = Calendar.getInstance().getTime();
				String effctiveDate = df.format(today);

				if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingAddressLine1())) {
					eorEmployeeMailingAddress.setMailingAddressLine1(null);
				}
				if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingAddressLine2())) {
					eorEmployeeMailingAddress.setMailingAddressLine2(null);
				}
				if (StringUtils.isBlank(eorEmployeeMailingAddress.getMailingState())) {
					eorEmployeeMailingAddress.setMailingState(null);
				}
				eorEmployeeMailingAddress.setMailingEffectiveDate(effctiveDate);
				eorEmployeeMailingAddress.setMailingAddressType("M");
				eorEmployeeMailingAddress.setMailingUpdateDatetime(new Date());
				eorEmployeeMailingAddress.setMailingCreateDatetime(new Date());
				eorEmployeeMailingAddress.setMailingUpdateUser(eorEmployeeDataDto.getUpdateUser());
				eorEmployeeMailingAddress.setMailingDeleted(0);
				eorEmployeeMailingAddress.setMailingIsLatest(1);
				eorEmployeeMailingAddress.setMailingUpdateCount(eorEmployeeDataDto.getUpdateCount());
				eorEmployeeMailingAddress.setMailingIsMailingActive(0);
				eorEmployeeMailingAddress.setMailingAddressLine1(getFormattedAddress(eorEmployeeMailingAddress.getMailingAddressLine1()));
				eorEmployeeMailingAddress.setMailingAddressLine2(getFormattedAddress(eorEmployeeMailingAddress.getMailingAddressLine2()));

				eorEmployeeMailingAddress.setMailingEorEmployeeAddressId(null);
				eorEmployeeMailingAddress = this.eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);

				BeanUtils.copyProperties(eorEmployeeMailingAddress, eorEmployeeDataDto);
			}
			/*if(eorEmployeeDataDto.getClientEmployeeId() == null){
				ClientEmployee clientEmployee = new ClientEmployee();
				clientEmployee = this.createDraftClientEmployeeFromEorEmployeeData(eorEmployeeDataDto);
				eorEmployeeDataDto.setClientEmployeeId(clientEmployee.getClientEmployeeId());
			}*/
			if (eorEmployeeDataDto.getEorEmployeeId() != null && eorEmployeeDataDto.getEorEmployeeId() > 0) {
				Map<String, Object> input = new HashMap<String, Object>();
				input.put("employee_id", eorEmployeeDataDto.getEorEmployeeId());
				input.put("action", action.equals("") ? "Update" : action);
				input.put("userId", eorEmployeeDataDto.getUpdateUser());
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});
			}
			return eorEmployeeDataDto;

		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}
	@Override
	public List<Map<String, Object>> getEorEmployeeDetailsForAutomation(Integer eorId, String lastName, String firstName, String ssn, Integer employeeTypeId, String addressLine1, String city, String state, String zip, String country) throws Exception {
		try {
			List<Map<String, Object>> eorEmployeeDetails = eorEmployeeDao.getEorEmployeeDetailsForAutomation(eorId, lastName, firstName, ssn, employeeTypeId, addressLine1, city, state, zip, country);
			return eorEmployeeDetails;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public Integer checkDeductionInUse(EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception
	{
		return eorEmployeeDao.checkDeductionInUse(eorEmployeeDeductionDto);
	}

	@Override
	public EorEmployeeMailingAddress saveOrUpdateEorEmployeeMailingAddressByAutomation (EorEmployeeMailingAddress eorEmployeeMailingAddress) throws Exception {
		eorEmployeeMailingAddress = eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);
		return eorEmployeeMailingAddress;
	}

	@Override
	public EorEmployeeMaster getEmployeeNameDetailsBySsn(String ssn) throws Exception {
		EorEmployeeMaster employeeNameDetails = new EorEmployeeMaster();
		employeeNameDetails = eorEmployeeDao.getEmployeeNameDetailsBySsn(ssn);
		return employeeNameDetails;
	}

	public void autoCreateOrUpdateEmployee(Long batchId, String packageTrackingId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			ObjectMapper mapper = new ObjectMapper();
			// Create Request Data
			List<PayrollInputDataDto> i9EmployeeCreateData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, CREATE_I9_EMPLOYEE);
			List<PayrollInputDataDto> w4EmployeeCreateData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, CREATE_W4_EMPLOYEE);
			List<PayrollInputDataDto> w9EmployeeCreateData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, CREATE_W9_EMPLOYEE);
			// Update Request Data
			List<PayrollInputDataDto> i9EmployeeUpdateData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, UPDATE_I9_EMPLOYEE);
			List<PayrollInputDataDto> w4EmployeeUpdateData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, UPDATE_W4_EMPLOYEE);
			List<PayrollInputDataDto> w9EmployeeUpdateData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, UPDATE_W9_EMPLOYEE);
			// DD Data
			List<PayrollInputDataDto> employeeFormDDData = batchDao.getPayrollInputDataForCreateAndUpdate(batchId, packageTrackingId, DD_BY_FORM);
			String trackingId = batchId == null ? packageTrackingId : String.valueOf(batchId);
			String sourceValue = batchId == null ? "Package Tracking Id" : FileStatusEnum.Batch.getStatus();
			Set<String> ssnList = new HashSet<String>();
			Set<String> w9SSNList = new HashSet<String>();
			Set<String> i9CreatedList = new HashSet<String>();
			// W9 Create and I9 Create
			if (!w9EmployeeCreateData.isEmpty() && !i9EmployeeCreateData.isEmpty()) {
				for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					I9FormDto i9FormData = new I9FormDto();
					PayrollInput payrollInputI9 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
					i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
					if (i9FormData.getSsn().length() == 9) {
						for (PayrollInputDataDto w9CreateFormList : w9EmployeeCreateData) {
							EmployeeFormDataDto onBoardingEmployeeDataDto1 = null;
							PayrollInput payrollInputW9 = new PayrollInput();
							PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
							W9FormDto w9FormData = new W9FormDto();
							payrollInputW9 = commonDao.getEntityById(PayrollInput.class, w9CreateFormList.getPayrollInputId());
							onBoardingEmployeeDataDto1 = mapper.readValue(w9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
							w9FormData = onBoardingEmployeeDataDto1.getW9FormDto();
							packageTrackingDetailsDto = onBoardingEmployeeDataDto1.getPackageTrackingDetailsDto();
							Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
							String ssnI9Length = CommonUtil.nullCheck(i9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(i9FormData.getSsn()) : i9FormData.getSsn().substring(5, 9);
							if (CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9) {
								if (ssnI9Length.equalsIgnoreCase(w9FormData.getSsn()) && CommonUtil.nullCheck(i9FormData.getFirstName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getFirstName())) && CommonUtil.nullCheck(i9FormData.getLastName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getLastName()))) {
									w9FormData.setSsn(i9FormData.getSsn());
								}
							}
							if (i9FormData.getSsn().equals(w9FormData.getSsn())) {
								ssnList.add(i9FormData.getSsn());
								w9SSNList.add(i9FormData.getSsn().substring(5, 9));
								String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
								if (w9SSNCheck.isEmpty()) {
									if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
										batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
									}
									if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0 && !CommonUtil.nullCheck(w9FormData.getCorpTypeCombined()).equals(ApplicationConstants.EMPTY_STRING)) {
										this.createW9Employee(w9FormData, onBoardingEmployeeDataDto, fileInputId, batchId, payrollInputW9, payrollInputI9, packageTrackingDetailsDto.getPackageTrackingId());
									} else {
										// Update in TC Review Log
										batchDao.saveFileReviewLog(fileInputId, "W9 Create Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
									}
								} else {
									String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
									batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
							}
						}
					}
				}
				// Checking CORP mismatch employee
				for (PayrollInputDataDto w9CreateFormList : w9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto1 = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
					W9FormDto w9FormData = new W9FormDto();
					onBoardingEmployeeDataDto1 = mapper.readValue(w9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					w9FormData = onBoardingEmployeeDataDto1.getW9FormDto();
					packageTrackingDetailsDto = onBoardingEmployeeDataDto1.getPackageTrackingDetailsDto();
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
					if (!w9SSNList.contains(ssnW9Length)) {
						if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
							batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
						}
						batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : SSN is mismatch" + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
					}
				}
				// Creating I9 Employee
				for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					I9FormDto i9FormData = new I9FormDto();
					PayrollInput payrollInput = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInput = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
					i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
					if (!ssnList.contains(i9FormData.getSsn())) {
						i9CreatedList.add(i9FormData.getSsn());
						this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
					}
				}
			}
			// W9 Create and I9 Update
			if (!w9EmployeeCreateData.isEmpty() && !i9EmployeeUpdateData.isEmpty()) {
				Set<String> w9CreateUpdateList = new HashSet<String>();
				for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					I9FormDto i9FormData = new I9FormDto();
					PayrollInput payrollInputI9 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
					i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
					if (i9FormData.getSsn().length() == 9) {
						for (PayrollInputDataDto w9CreateFormList : w9EmployeeCreateData) {
							EmployeeFormDataDto onBoardingEmployeeDataDto1 = null;
							PayrollInput payrollInputW9 = new PayrollInput();
							PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
							W9FormDto w9FormData = new W9FormDto();
							payrollInputW9 = commonDao.getEntityById(PayrollInput.class, w9CreateFormList.getPayrollInputId());
							onBoardingEmployeeDataDto1 = mapper.readValue(w9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
							w9FormData = onBoardingEmployeeDataDto1.getW9FormDto();
							packageTrackingDetailsDto = onBoardingEmployeeDataDto1.getPackageTrackingDetailsDto();
							Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
							String ssnI9Length = CommonUtil.nullCheck(i9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(i9FormData.getSsn()) : i9FormData.getSsn().substring(5, 9);
							if (CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9) {
								if (ssnI9Length.equalsIgnoreCase(w9FormData.getSsn()) && CommonUtil.nullCheck(i9FormData.getFirstName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getFirstName())) && CommonUtil.nullCheck(i9FormData.getLastName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getLastName()))) {
									w9FormData.setSsn(i9FormData.getSsn());
								}
							}
							if (i9FormData.getSsn().equals(w9FormData.getSsn())) {
								w9CreateUpdateList.add(i9FormData.getSsn());
								String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
								if (w9SSNCheck.isEmpty()) {
									if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
										batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
									}
									if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0 && !CommonUtil.nullCheck(w9FormData.getCorpTypeCombined()).equals(ApplicationConstants.EMPTY_STRING)) {
										this.createW9Employee(w9FormData, onBoardingEmployeeDataDto, fileInputId, batchId, payrollInputW9, payrollInputI9, packageTrackingDetailsDto.getPackageTrackingId());
									} else {
										// Update in TC Review Log
										batchDao.saveFileReviewLog(fileInputId, "W9 Create Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
									}
								} else {
									String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
									batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
							}
						}
					}
				}
				for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputI9 = new PayrollInput();
					I9FormDto i9FormData = new I9FormDto();
					onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
					i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
					if (!w9CreateUpdateList.contains(i9FormData.getSsn())) {
						this.updateEmployee(onBoardingEmployeeDataDto, payrollInputI9);
					}
				}
			}
			// Only W9 Create
			if (!w9EmployeeCreateData.isEmpty() && i9EmployeeCreateData.isEmpty() && i9EmployeeUpdateData.isEmpty()) {
				for (PayrollInputDataDto w9FormList : w9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
					W9FormDto w9FormData = new W9FormDto();
					onBoardingEmployeeDataDto = mapper.readValue(w9FormList.getPayrollInput(), EmployeeFormDataDto.class);
					w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
					packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
					if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
						batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
					} else {
						batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments : Corp creation is skipped due to no I9 information provided" + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
					}
				}
			}
			// W9 Update and I9 Create
			if (!w9EmployeeUpdateData.isEmpty() && !i9EmployeeCreateData.isEmpty()) {
				Set<String> w9UpdateSSNList = new HashSet<String>();
				for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingI9EmployeeDataDto = null;
					I9FormDto i9FormData = new I9FormDto();
					onBoardingI9EmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					i9FormData = onBoardingI9EmployeeDataDto.getI9FormDto();
					for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
						EmployeeFormDataDto onBoardingEmployeeDataDto = null;
						PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
						W9FormDto w9FormData = new W9FormDto();
						PayrollInput w9PayrollInput = new PayrollInput();
						onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
						w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
						w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
						packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
						Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
						if (w9FormData.getSsn().equals(i9FormData.getSsn())) {
							w9UpdateSSNList.add(w9FormData.getSsn());
							String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
							if (w9SSNCheck.isEmpty()) {
								if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
								if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
									this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, i9FormData, packageTrackingDetailsDto.getPackageTrackingId());
								} else {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
							} else {
								String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
						}
					}
				}
				// Only I9 Create
				for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					I9FormDto i9FormData = new I9FormDto();
					PayrollInput payrollInput = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInput = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
					i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
					if (!ssnList.isEmpty()) {
						if (!ssnList.contains(i9FormData.getSsn())) {
							if (w9UpdateSSNList.isEmpty()) {
								i9CreatedList.add(i9FormData.getSsn());
								this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
							} else {
								if (!w9UpdateSSNList.contains(i9FormData.getSsn())) {
									i9CreatedList.add(i9FormData.getSsn());
									this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
								}
							}
						}
					} else {
						if (w9UpdateSSNList.isEmpty()) {
							i9CreatedList.add(i9FormData.getSsn());
							this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
						} else {
							if (!w9UpdateSSNList.contains(i9FormData.getSsn())) {
								i9CreatedList.add(i9FormData.getSsn());
								this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
							}
						}
					}
				}
				// Only W9 Update
				for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
					W9FormDto w9FormData = new W9FormDto();
					PayrollInput w9PayrollInput = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
					w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
					packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					if (w9UpdateSSNList.isEmpty()) {
						String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
						if (w9SSNCheck.isEmpty()) {
							if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
							if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
								this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null, packageTrackingDetailsDto.getPackageTrackingId());
							} else {
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
						} else {
							String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
							batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
						}
					} else {
						if (!w9UpdateSSNList.contains(w9FormData.getSsn())) {
							String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
							if (w9SSNCheck.isEmpty()) {
								if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
								if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
									this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null, packageTrackingDetailsDto.getPackageTrackingId());
								} else {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
							} else {
								String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
						}
					}
				}
			}
			// W9 Update and I9 Update
			if (!w9EmployeeUpdateData.isEmpty() && !i9EmployeeUpdateData.isEmpty()) {
				Set<String> w9UpdateEmployeeList = new HashSet<String>();
				for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingI9EmployeeDataDto = null;
					I9FormDto i9UpdateFormData = new I9FormDto();
					onBoardingI9EmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					i9UpdateFormData = onBoardingI9EmployeeDataDto.getI9FormDto();
					for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
						EmployeeFormDataDto onBoardingEmployeeDataDto = null;
						PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
						W9FormDto w9UpdateFormData = new W9FormDto();
						PayrollInput w9PayrollInput = new PayrollInput();
						onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
						w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
						w9UpdateFormData = onBoardingEmployeeDataDto.getW9FormDto();
						packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
						Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
						if (w9UpdateFormData.getSsn().equals(i9UpdateFormData.getSsn())) {
							w9UpdateEmployeeList.add(w9UpdateFormData.getSsn());
							String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9UpdateFormData.getSsn());
							if (w9SSNCheck.isEmpty()) {
								if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9UpdateFormData.getComments()))) {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9UpdateFormData.getComments() + " | " + "SSN : " + w9UpdateFormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9UpdateFormData.getLastName() + " | " + "FirstName : " + w9UpdateFormData.getFirstName(), trackingId, sourceValue, w9UpdateFormData.getUpdateUser());
								}
								if (CommonUtil.nullCheck(w9UpdateFormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9UpdateFormData.getIsReviewRequired()) == 0) {
									this.updateW9Employee(w9UpdateFormData, fileInputId, batchId, w9PayrollInput, i9UpdateFormData, packageTrackingDetailsDto.getPackageTrackingId());
								} else {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9UpdateFormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9UpdateFormData.getLastName() + " | " + "FirstName : " + w9UpdateFormData.getFirstName(), trackingId, sourceValue, w9UpdateFormData.getUpdateUser());
								}
							} else {
								String ssnW9Length = CommonUtil.nullCheck(w9UpdateFormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9UpdateFormData.getSsn()) : w9UpdateFormData.getSsn().substring(5, 9);
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9UpdateFormData.getLastName() + " | " + "FirstName : " + w9UpdateFormData.getFirstName(), trackingId, sourceValue, w9UpdateFormData.getUpdateUser());
							}
						}
					}
				}
				// Only I9 Update
				for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputI9 = new PayrollInput();
					I9FormDto i9FormData = new I9FormDto();
					onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
					i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
					this.updateEmployee(onBoardingEmployeeDataDto, payrollInputI9);
				}
				// Only W9 Update
				for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
					W9FormDto w9FormData = new W9FormDto();
					PayrollInput w9PayrollInput = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
					w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
					packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					if (w9UpdateEmployeeList.isEmpty()) {
						String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
						if (w9SSNCheck.isEmpty()) {
							if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
							if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
								this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null, packageTrackingDetailsDto.getPackageTrackingId());
							} else {
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
						} else {
							String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
							batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
						}
					} else {
						if (!w9UpdateEmployeeList.contains(w9FormData.getSsn())) {
							String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
							if (w9SSNCheck.isEmpty()) {
								if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
								if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
									this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null, packageTrackingDetailsDto.getPackageTrackingId());
								} else {
									batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
								}
							} else {
								String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
								batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
							}
						}
					}
				}
			}
			// Only W9 Update
			if (!w9EmployeeUpdateData.isEmpty() && i9EmployeeCreateData.isEmpty() && i9EmployeeUpdateData.isEmpty()) {
				for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
					W9FormDto w9FormData = new W9FormDto();
					PayrollInput w9PayrollInput = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
					w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
					packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
					if (w9SSNCheck.isEmpty()) {
						if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
							batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
						}
						if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
							this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null, packageTrackingDetailsDto.getPackageTrackingId());
						} else {
							batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
						}
					} else {
						String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
						batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
					}
				}
			}
			// I9 Create and W4 Create
			if (!i9EmployeeCreateData.isEmpty() && !w4EmployeeCreateData.isEmpty()) {
				Set<String> ssnCreateI9List = new HashSet<String>();
				Set<String> i9ListToBeCreated = new HashSet<String>();
				for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
					I9FormDto createI9Data = new I9FormDto();
					PayrollInput payrollInputI9 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					createI9Data = onBoardingEmployeeDataDto.getI9FormDto();
					packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
					String ssnI9Length = CommonUtil.nullCheck(createI9Data.getSsn()).length() < 9 ? CommonUtil.nullCheck(createI9Data.getSsn()) : createI9Data.getSsn().substring(5, 9);
					if (CommonUtil.nullCheck(createI9Data.getIsSkipped()) == 1) {
						batchDao.saveFileReviewLog(fileInputId, "Create I9 Employee : isSkipped" + " | " + "SSN : " + ssnI9Length + " | " + "LastName : " + createI9Data.getLastName() + " | " + "FirstName : " + createI9Data.getFirstName(), trackingId, sourceValue, createI9Data.getUpdateUser());
					} else {
						if(!i9EmployeeCreateData.isEmpty() && !w4EmployeeCreateData.isEmpty() && !w9EmployeeCreateData.isEmpty()) {
							for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
								EmployeeFormDataDto w4OnboardingEmployeeDataDto = null;
								W4FormDto createW4Data = new W4FormDto();
								w4OnboardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
								createW4Data = w4OnboardingEmployeeDataDto.getW4FormDto();
								if (createW4Data.getSsn().equals(createI9Data.getSsn())) {
									i9ListToBeCreated.add(createI9Data.getSsn());
								}
							}
							if(!i9ListToBeCreated.isEmpty()){
								if(i9ListToBeCreated.contains(createI9Data.getSsn())){
									if(!i9CreatedList.isEmpty()){
										if(!i9CreatedList.contains(createI9Data.getSsn())){
											ssnCreateI9List.add(createI9Data.getSsn());
											this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
										}
									}else{
										ssnCreateI9List.add(createI9Data.getSsn());
										this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
									}
								}
							}
						}else{
							ssnCreateI9List.add(createI9Data.getSsn());
							this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
						}
					}
				}
				for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputW4 = new PayrollInput();
					W4FormDto createW4Data = new W4FormDto();
					onBoardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					createW4Data = onBoardingEmployeeDataDto.getW4FormDto();
					payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4CreateFormList.getPayrollInputId());
					if (!ssnCreateI9List.isEmpty() && ssnCreateI9List.contains(createW4Data.getSsn())) {
						Thread.sleep(1000); //This is regarding for Effective Date for Fed W4
						this.updateEmployee(onBoardingEmployeeDataDto, payrollInputW4);
					} else if(ssnCreateI9List.isEmpty() && !i9CreatedList.isEmpty() && i9CreatedList.contains(createW4Data.getSsn())){
						Thread.sleep(1000); //This is regarding for Effective Date for Fed W4
						this.updateEmployee(onBoardingEmployeeDataDto, payrollInputW4);
					}else {
						this.createEmployee(onBoardingEmployeeDataDto, payrollInputW4, ApplicationConstants.EMPTY_STRING);
					}
				}
			} else if (!w4EmployeeCreateData.isEmpty()) {// Only W4 Create
				for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputW4 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4CreateFormList.getPayrollInputId());
					this.createEmployee(onBoardingEmployeeDataDto, payrollInputW4, ApplicationConstants.EMPTY_STRING);
				}
			}
			// Only I9 Create
			if (!i9EmployeeCreateData.isEmpty() && w4EmployeeCreateData.isEmpty() && w9EmployeeCreateData.isEmpty() && w9EmployeeUpdateData.isEmpty()) {
				for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputI9 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
					this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
				}
			}
			// Only I9 Update
			if (!i9EmployeeUpdateData.isEmpty() && w9EmployeeCreateData.isEmpty() && w9EmployeeUpdateData.isEmpty()) {
				for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputI9 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
					this.updateEmployee(onBoardingEmployeeDataDto, payrollInputI9);
				}
			}
			// Only W4 Create
			if (!w4EmployeeCreateData.isEmpty() && i9EmployeeCreateData.isEmpty()) {
				for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputW4 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4CreateFormList.getPayrollInputId());
					this.createEmployee(onBoardingEmployeeDataDto, payrollInputW4, ApplicationConstants.EMPTY_STRING);
				}
			}
			// Only W4 Update
			if (!w4EmployeeUpdateData.isEmpty()) {
				for (PayrollInputDataDto w4UpdateFormList : w4EmployeeUpdateData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto = null;
					PayrollInput payrollInputW4 = new PayrollInput();
					onBoardingEmployeeDataDto = mapper.readValue(w4UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
					payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4UpdateFormList.getPayrollInputId());
					Thread.sleep(1000); //This is regarding for Effective Date for Fed W4
					this.updateEmployee(onBoardingEmployeeDataDto, payrollInputW4);
				}
			}
			if (!employeeFormDDData.isEmpty()) {
				Map<String, List<OnboardingDirectDepositDetailsDto>> eorEmployeePayrollMap = new HashMap<String, List<OnboardingDirectDepositDetailsDto>>();
				Map<String, OnboardingEmployeeDirectDepositFormDto> ddFormDtoMap = new HashMap<String, OnboardingEmployeeDirectDepositFormDto>();
				Map<String, List<OnboardingEmployeeDirectDepositFormDto>> ddFormDtoMap2 = new HashMap<String, List<OnboardingEmployeeDirectDepositFormDto>>();
				List<OnboardingDirectDepositDetailsDto> detailsDtoList = new ArrayList<OnboardingDirectDepositDetailsDto>();
				PayrollInput payrollInput = null;
				Set<String> testSSN = new HashSet<String>();
				for (PayrollInputDataDto ddList2 : employeeFormDDData) {
					EmployeeFormDataDto onBoardingEmployeeDataDto2 = null;
					onBoardingEmployeeDataDto2 = mapper.readValue(ddList2.getPayrollInput(), EmployeeFormDataDto.class);
					OnboardingEmployeeDirectDepositFormDto onBoardingDDDataDto3 = null;
					PackageTrackingDetailsDto packageTrackingDetailsDto = null;
					packageTrackingDetailsDto = onBoardingEmployeeDataDto2.getPackageTrackingDetailsDto();
					onBoardingDDDataDto3 = onBoardingEmployeeDataDto2.getDdFormDto();
					onBoardingDDDataDto3.setPayrollInputId(ddList2.getPayrollInputId());
					onBoardingDDDataDto3.setFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys());
					Integer corpSSN = 0, eorId = 0;
					List<String> checkSsn = new ArrayList<String>();
					if(CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).isEmpty() && onBoardingDDDataDto3.getFedId() != null && CommonUtil.nullCheck(onBoardingDDDataDto3.getFedId()).length() > 0){
						eorId = clientService.getEorIdByClientId(packageTrackingDetailsDto.getClientId());
						checkSsn = this.getEmployeeSSNByDetails(null, onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getLastName(), onBoardingDDDataDto3.getEmployeeTypeId(), eorId, onBoardingDDDataDto3.getFedId());
						if (checkSsn == null || checkSsn.size() == 0) {
							corpSSN = 1;
							batchDao.saveFileReviewLog(fileInputId, "DD Validation : No CORP employee found | FedId : " +onBoardingDDDataDto3.getFedId() + "| LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
						}else {
							onBoardingDDDataDto3.setSsn(checkSsn.get(0));
							onBoardingDDDataDto3.setIsDDSkipped(0);
						}
					} else if (!CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).isEmpty() && CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).length() >= 4 && CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).length() < 9) {
						eorId = clientService.getEorIdByClientId(packageTrackingDetailsDto.getClientId());
						String ddSSN = onBoardingDDDataDto3.getSsn().length() == 4 ? onBoardingDDDataDto3.getSsn() : onBoardingDDDataDto3.getSsn().substring(onBoardingDDDataDto3.getSsn().length()-4);
						checkSsn = this.getEmployeeSSNByDetails(ddSSN, onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getLastName(), onBoardingDDDataDto3.getEmployeeTypeId(), eorId, null);
						if (checkSsn == null || checkSsn.size() == 0) {
							corpSSN = 1;
							batchDao.saveFileReviewLog(fileInputId, "DD Validation : No employee found for | SSN : "+ ddSSN + "| LastName : " + onBoardingDDDataDto3.getLastName() + "| FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
						}else {
							onBoardingDDDataDto3.setSsn(checkSsn.get(0));
							onBoardingDDDataDto3.setIsDDSkipped(0);
						}
					}
					String ssnErrorMsg = CommonUtil.checkSSNIsValidOrNot(onBoardingDDDataDto3.getSsn());
					if (ssnErrorMsg.isEmpty() && corpSSN == 0) {
						if (!ddFormDtoMap2.containsKey(onBoardingDDDataDto3.getSsn()+onBoardingDDDataDto3.getEmployeeTypeId())) {
							List<OnboardingEmployeeDirectDepositFormDto> onBoardingDDDtoList = new ArrayList<OnboardingEmployeeDirectDepositFormDto>();
							onBoardingDDDtoList.add(onBoardingDDDataDto3);
							ddFormDtoMap2.put(onBoardingDDDataDto3.getSsn()+onBoardingDDDataDto3.getEmployeeTypeId(), onBoardingDDDtoList);
						} else {
							List<OnboardingEmployeeDirectDepositFormDto> onBoardingDDDtoList = new ArrayList<OnboardingEmployeeDirectDepositFormDto>();
							onBoardingDDDtoList.add(onBoardingDDDataDto3);
							ddFormDtoMap2.get(onBoardingDDDataDto3.getSsn()+onBoardingDDDataDto3.getEmployeeTypeId()).addAll(onBoardingDDDtoList);
						}
						if (onBoardingDDDataDto3.getIsDDSkipped() == 1) {
							testSSN.add(onBoardingDDDataDto3.getSsn()+onBoardingDDDataDto3.getEmployeeTypeId());
							batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Skipped.getStatus() + ":" + " | " + "SSN : " + onBoardingDDDataDto3.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
						} else if (onBoardingDDDataDto3.getIsDDReviewRequired() == 1 && onBoardingDDDataDto3.getIsDDSkipped() == 0) {
							batchDao.saveFileReviewLog(fileInputId, "DD Review Required :" + " | " + "SSN : " + onBoardingDDDataDto3.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
						}
						for (OnboardingDirectDepositDetailsDto ddDetailsList : onBoardingDDDataDto3.getDirectDeposits()) {
							if (!ddDetailsList.getComments().isEmpty()) {
								batchDao.saveFileReviewLog(fileInputId, "DD Comments : " + ddDetailsList.getComments() + " | " + "SSN : " + onBoardingDDDataDto3.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
							}
							if (CommonUtil.nullCheck(ddDetailsList.getIsDDTermination()) == 1) {
								onBoardingDDDataDto3.setIsDirectDepositActive(0);
							}
						}
					} else if (corpSSN == 0){
						String chkLengthSSN = CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).length() < 9 ? onBoardingDDDataDto3.getSsn() : onBoardingDDDataDto3.getSsn().substring(5, 9);
						batchDao.saveFileReviewLog(fileInputId, "DD Validation : " + ssnErrorMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
						for (OnboardingDirectDepositDetailsDto ddDetailsList : onBoardingDDDataDto3.getDirectDeposits()) {
							if (!ddDetailsList.getComments().isEmpty()) {
								batchDao.saveFileReviewLog(fileInputId, "DD Comments : " + ddDetailsList.getComments() + " | " + "SSN : " + onBoardingDDDataDto3.getSsn() + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), trackingId, sourceValue, onBoardingDDDataDto3.getUpdateUser());
							}
						}
					}
				}
				for (String s : testSSN) {
					ddFormDtoMap2.remove(s);
				}

				for ( Map.Entry<String, List<OnboardingEmployeeDirectDepositFormDto>> ddNewPayload : ddFormDtoMap2.entrySet()) {
					List<OnboardingEmployeeDirectDepositFormDto> onBoardingDDDataDto = ddNewPayload.getValue();
					for (OnboardingEmployeeDirectDepositFormDto dd : onBoardingDDDataDto) {
						OnboardingEmployeeDirectDepositFormDto onBoardingDDDataDto2 = new OnboardingEmployeeDirectDepositFormDto();
						BeanUtils.copyProperties(dd, onBoardingDDDataDto2);
						onBoardingDDDataDto2.setDirectDeposits(null);
						detailsDtoList = dd.getDirectDeposits();
						ddFormDtoMap.put(dd.getSsn()+dd.getEmployeeTypeId(), onBoardingDDDataDto2);
						if (!eorEmployeePayrollMap.containsKey(dd.getSsn()+dd.getEmployeeTypeId())) {
							List<OnboardingDirectDepositDetailsDto> detailsDtoList2 = new ArrayList<OnboardingDirectDepositDetailsDto>();
							detailsDtoList2.addAll(detailsDtoList);
							eorEmployeePayrollMap.put(dd.getSsn()+dd.getEmployeeTypeId(), detailsDtoList2);
						} else {
							List<OnboardingDirectDepositDetailsDto> detailsDtoList2 = new ArrayList<OnboardingDirectDepositDetailsDto>();
							detailsDtoList2.addAll(detailsDtoList);
							eorEmployeePayrollMap.get(dd.getSsn()+dd.getEmployeeTypeId()).addAll(detailsDtoList2);
						}
					}
				}

				for ( Map.Entry<String, OnboardingEmployeeDirectDepositFormDto> entry : ddFormDtoMap.entrySet()) {
					for ( Map.Entry<String, List<OnboardingDirectDepositDetailsDto>> entry1 : eorEmployeePayrollMap.entrySet()) {
						if (entry1.getKey().equals(entry.getKey())) {
							entry.getValue().setDirectDeposits(entry1.getValue());
							payrollInput = commonDao.getEntityById(PayrollInput.class, entry.getValue().getPayrollInputId());
							this.saveOrUpdateDDByForm(entry.getValue(), payrollInput, packageTrackingId);
						}
					}
				}
			}
		} catch (Exception e) {
			String exceptionMsg = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e);
			commonDao.saveAPILog(methodName, "autoCreateOrUpdateEmployee", exceptionMsg, null);
			throw e;
		}
	}

	public EorEmployeeMappingDataDto createEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput, String isDraft) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
		EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
		NoteDto noteDto = new NoteDto();
		DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		Date today = Calendar.getInstance().getTime();
		String effectiveDate = df.format(today);
		String source = "", ssnCheck = "", employeeType = "", firstName = "", lastName = "", employeeFormType = "", errMsg = "", employeeStatus = "", fileKeys = "", sourceValue = "";
		Integer user = 0, eorId = 0, employeeTypeId = 0, fileInputId = 0, ssnCount = 0;
		Boolean isEmployeeExists = true;
		if (i9FormData != null || w4FormData != null) {
			source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
			ssnCheck = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
			employeeType = i9FormData != null ? i9FormData.getEmployeeType() : w4FormData.getEmployeeType();
			eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
			user = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getUpdateUser()) : CommonUtil.nullCheck(w4FormData.getUpdateUser());
			employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
			employeeStatus = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getEmployeeStatus()) : "";
			if (i9FormData != null) {
				firstName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase();
				lastName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase();
				employeeFormType = "Create I9 Employee";
			} else {
				firstName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase();
				lastName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase();
				employeeFormType = "Create W4 Employee";
			}
		}
		String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
		sourceValue = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? FileStatusEnum.Batch.getStatus() : "Package Tracking Id";
		fileKeys = trackingDetailsData != null ? trackingDetailsData.getFileKeys() : ApplicationConstants.EMPTY_STRING;
		// convert your data to json
		if (!ApplicationConstants.EMPTY_STRING.equals(fileKeys)) {
			fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys);
		}
		String chkLengthSSN = CommonUtil.nullCheck(ssnCheck).length() < 9 ? CommonUtil.nullCheck(ssnCheck) : ssnCheck.substring(5, 9);
		errMsg = CommonUtil.checkSSNIsValidOrNot(ssnCheck);
		if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
			if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
				batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
			}
			commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", errMsg + firstName + lastName, user.toString());
			eorEmpMappingDto.setExceptionMessage(errMsg);
			return eorEmpMappingDto;
		}
		if (StringUtils.isBlank(employeeType)) {
			errMsg += errMsg.length() > 0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field";
		}
		if (CommonUtil.nullCheck(employeeTypeId) == 0) {
			errMsg += errMsg.length() > 0 ? " | 'employeeTypeId' is a required field" : "'employeeTypeId' is a required field";
		}
		if (CommonUtil.nullCheck(user) == 0) {
			errMsg += errMsg.length() > 0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
		}
		if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
			if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
				batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
			}
			eorEmpMappingDto.setExceptionMessage(errMsg);
			commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", errMsg + firstName + lastName, user.toString());
			return eorEmpMappingDto;
		}
		//check whether new/existing EOR
		EorEmployeeMappingDataDto eorEmpMappingDto1 = new EorEmployeeMappingDataDto();
		if (CommonUtil.nullCheck(source).equals("IPCP")) {
			List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(eorId, lastName, firstName, ssnCheck, employeeTypeId, null, null, null, null, null);
			if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
				for ( Map<String, Object> eorEmployeeData : eorEmployeeDetails ) {
					if("A".equals(eorEmployeeData.get("Status")) && "A".equalsIgnoreCase(employeeStatus)){ //Active Employee
						isEmployeeExists = true;
						eorEmpMappingDto1 = this.updateEmployee(employeeFormDataDto, payrollInput);
						return eorEmpMappingDto1;
					}else{
						isEmployeeExists = false;
					}
				}
				if(!isEmployeeExists){
					if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
						batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": Possible duplicate to be verified " + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
					}
					eorEmpMappingDto1.setExceptionMessage("Employee Already Exists");
					commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", "Employee Already Exists | SSN : "+ chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, user.toString());
					return eorEmpMappingDto1;
				}
			}
		}else {
			ssnCount = this.eorEmployeeDao.isSSNValid(ssnCheck);
			eorEmpMappingDto1 = this.getEorEmployeeMappingData(ssnCheck, eorId, employeeTypeId);
			if (CommonUtil.nullCheck(ssnCount) == 1 && eorEmpMappingDto1 != null) {
				isEmployeeExists = false;
				if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
					batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": Employee Already Exists" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
				}
				eorEmpMappingDto1.setExceptionMessage("Employee Already Exists");
				commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", "Employee Already Exists " + firstName + lastName, user.toString());
				return eorEmpMappingDto1;
			}
		}
		if(isEmployeeExists){
			try {
				if (i9FormData != null) {
					if (CommonUtil.nullCheck(i9FormData.getIsSkipped()) == 0) {
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "I9 Create Started" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						eorEmployeeDataDto = i9EmployeeDataMapping(employeeFormDataDto, fileInputId);
						if (CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							commonDao.saveAPILog(methodName, "I9 Create Validation | " + capspayTrackingId, eorEmployeeDataDto.getMessage(), user.toString());
						} else if (!CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
							eorEmpMappingDto.setExceptionMessage("I9 Create Validation : " + eorEmployeeDataDto.getMessage());
							commonDao.saveAPILog(methodName, "I9 Create Validation", eorEmployeeDataDto.getMessage(), user.toString());
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						}
						if (CommonUtil.nullCheck(source).equals("IPCP") && eorEmployeeDataDto.getMessage() != null && eorEmployeeDataDto.getMessage().contains("has the same name and address")) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Possible duplicate to be verified (same address) " + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							eorEmpMappingDto.setExceptionMessage("I9 Create : has the same name and address with other ssn.");
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						}
						if (!ApplicationConstants.EMPTY_STRING.equals(isDraft)) {
							eorEmployeeDataDto.setEmployeeStatus("D");
						}
						eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
						this.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "I9 Create Completed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						if (CommonUtil.nullCheck(source).equals("IPCP")) {
							this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from Batch - "+capspayTrackingId);
						}
						if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
							String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
							this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
						} else {
							boolean valid = CommonUtil.dateCheck(i9FormData.getBirthDate());
							if (!valid) {
								String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
								this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
							}
						}
						if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
							String msg = "I9 employer signature not provided in Batch:" + capspayTrackingId;
							this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
						}
					} else {
						//tc review log when isSkipped 1
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, i9FormData.getUpdateUser());
						}
						eorEmpMappingDto.setExceptionMessage("I9_Create : isSkipped");
						return eorEmpMappingDto;
					}
				}
			} catch (Exception e) {
				String errorDuringI9Create = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
				if (e.getMessage() == null || e.getMessage().isEmpty()) {
					eorEmpMappingDto.setExceptionMessage(e.getMessage());
					if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
						batchDao.saveFileReviewLog(fileInputId, "I9 Create Failed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
					}
					commonDao.saveAPILog(methodName, "Create I9 Employee | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName +" | batchId : " + capspayTrackingId, errorDuringI9Create, user.toString());
					payrollInput.setIsErrored(1);
					payrollInput.setIsProcessed(0);
					payrollInput.setUpdatedOn(new Date());
					payrollInput.setException(errorDuringI9Create);
					payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
					return eorEmpMappingDto;
				}
				String addMsg = eorEmployeeDataDto.getMessage();
				if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
					if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
						batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Error in Permanent Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
					}
					if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
						String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
						this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
					} else {
						boolean valid = CommonUtil.dateCheck(i9FormData.getBirthDate());
						if (!valid) {
							String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
							this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
						}
					}
					if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
						String msg = "I9 employer signature not provided in Batch:" + capspayTrackingId;
						this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
					}
					this.insertPermanentAddress(eorEmployeeDataDto);
					this.insertW4Fed(eorEmployeeDataDto);
				} else if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
						batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Error in Mailing Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
					}
					if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
						String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
						this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
					} else {
						boolean valid = CommonUtil.dateCheck(i9FormData.getBirthDate());
						if (!valid) {
							String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
							this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
						}
					}
					if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
						String msg = "I9 employer signature not provided in Batch:" + capspayTrackingId;
						this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
					}
					this.insertMailingAddress(eorEmployeeDataDto);
					this.insertW4Fed(eorEmployeeDataDto);
				}
				if (e.getMessage().contains("Symmetry")) {
					this.insertPermanentAddress(eorEmployeeDataDto);
					this.insertW4Fed(eorEmployeeDataDto);
					eorEmployeeDataDto.setMessage(addMsg + " | " + e.getMessage());
				} else {
					eorEmpMappingDto.setExceptionMessage(e.getMessage());
					commonDao.saveAPILog(methodName, "Create I9 Employee | " + capspayTrackingId, errorDuringI9Create, user.toString());
					return eorEmpMappingDto;
				}
			}
			try {
				if (w4FormData != null) {
					if (CommonUtil.nullCheck(w4FormData.getIsSkipped()) == 0) {
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "W4 Create Started" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						eorEmployeeDataDto = w4EmployeeDataMapping(employeeFormDataDto, fileInputId, employeeFormType, payrollInput.getPayrollInputId());
						if (CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							commonDao.saveAPILog(methodName, "W4 Create Validation | " + capspayTrackingId, eorEmployeeDataDto.getMessage(), user.toString());
						} else if (!CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
							eorEmpMappingDto.setExceptionMessage("W4 Create Validation : " + eorEmployeeDataDto.getMessage());
							commonDao.saveAPILog(methodName, "W4 Create Validation", eorEmployeeDataDto.getMessage(), user.toString());
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						}
						eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
						this.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "W4 Create Completed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						if (CommonUtil.nullCheck(source).equals("IPCP")) {
							this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from Batch - "+capspayTrackingId);
						}
					} else {
						//tc review log when isSkipped 1
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, w4FormData.getUpdateUser());
						}
						eorEmpMappingDto.setExceptionMessage("W4_Create : isSkipped");
						return eorEmpMappingDto;
					}
				}
			} catch (Exception e) {
				String errorDuringW4Create = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
				EorEmployeeMappingDataDto exceptionMappingDto = new EorEmployeeMappingDataDto();
				if (e.getMessage() == null || e.getMessage().isEmpty()) {
					exceptionMappingDto.setExceptionMessage(e.getMessage());
					commonDao.saveAPILog(methodName, "Create W4 Employee | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName +" | batchId : " + capspayTrackingId, errorDuringW4Create, user.toString());
					payrollInput.setIsErrored(1);
					payrollInput.setIsProcessed(0);
					payrollInput.setException(errorDuringW4Create);
					payrollInput.setUpdatedOn(new Date());
					payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
					return exceptionMappingDto;
				}
				String addMsg = eorEmployeeDataDto.getMessage();
				if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
					if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
						batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : Error in Permanent Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
					}
					this.insertPermanentAddress(eorEmployeeDataDto);
				} else if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
						batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : Error in Mailing Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
					}
					this.insertMailingAddress(eorEmployeeDataDto);
				}
				if (e.getMessage().contains("I9 & W4 SSN Not Matched")) {
					commonDao.saveAPILog(methodName, employeeFormType, "I9 & W4 SSN Not Matched", user.toString());
					exceptionMappingDto.setExceptionMessage(e.getMessage());
					return exceptionMappingDto;
				} else if (e.getMessage().contains("SSN")) {
					commonDao.saveAPILog(methodName, employeeFormType, e.getMessage() + "", user.toString());
					exceptionMappingDto.setExceptionMessage(e.getMessage());
					return exceptionMappingDto;
				}
				if (!e.getMessage().contains("SSN")) {
					eorEmployeeDataDto.setMessage(addMsg + " | Not able to geocode address. Please verify");
					this.insertW4Fed(eorEmployeeDataDto);
				} else {
					exceptionMappingDto.setExceptionMessage(e.getMessage());
					commonDao.saveAPILog(methodName, employeeFormType, errorDuringW4Create, user.toString());
					return exceptionMappingDto;
				}
			}
			payrollInput.setIsErrored(0);
			payrollInput.setIsProcessed(1);
			payrollInput.setUpdatedOn(new Date());
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
			eorEmpMappingDto = this.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
			if (eorEmpMappingDto != null) {
				eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
			}
			return eorEmpMappingDto;
		}
		return eorEmpMappingDto;
	}

	public EorEmployeeMappingDataDto updateEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
		EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
		NoteDto noteDto = new NoteDto();
		String source = "", ssn = "", employeeFormType = "", firstName = "", lastName = "", fileKeys = "", sourceValue = "";
		Integer user = 0, eorId = 0, employeeTypeId = 0, eorEmployeeId = 0, fileInputId = 0;
		if (i9FormData != null || w4FormData != null) {
			source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
			ssn = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
			eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
			firstName = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getFirstName()).toUpperCase() : CommonUtil.nullCheck(w4FormData.getFirstName()).toUpperCase();
			lastName = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getLastName()).toUpperCase() : CommonUtil.nullCheck(w4FormData.getLastName()).toUpperCase();
			user = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getUpdateUser()) : CommonUtil.nullCheck(w4FormData.getUpdateUser());
			employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
			eorEmployeeId = i9FormData != null ? i9FormData.getEorEmployeeId() : w4FormData.getEorEmployeeId();
			employeeFormType = i9FormData != null ? "Update I9 Employee" : "Update W4 Employee";
		}
		eorEmployeeDataDto.setUpdateUser(user);
		String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
		sourceValue = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? FileStatusEnum.Batch.getStatus() : "Package Tracking Id";
		fileKeys = trackingDetailsData == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys();
		if (!ApplicationConstants.EMPTY_STRING.equals(fileKeys)) {
			fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys);
		}
		String chkLengthSSN = CommonUtil.nullCheck(ssn).length() < 9 ? CommonUtil.nullCheck(ssn) : ssn.substring(5, 9);
		String ssnValidation = CommonUtil.checkSSNIsValidOrNot(ssn);
		if (!ApplicationConstants.EMPTY_STRING.equals(ssnValidation)) {
			eorEmpMappingDto.setExceptionMessage(ssnValidation);
			if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
				batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + ssnValidation + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
			}
			commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE", ssnValidation + " | " + eorEmployeeId, user.toString());
			return eorEmpMappingDto;
		}
		EorEmployeeMappingDataDto employeeMappingDto = new EorEmployeeMappingDataDto();
		employeeMappingDto = this.getEorEmployeeMappingData(ssn, eorId, employeeTypeId);
		if (employeeMappingDto != null && CommonUtil.nullCheck(employeeMappingDto.getEorEmployeeMasterId()) == 0) {
			if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
				batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + ApplicationConstants.EOR_MASTERID_NOTMATCHING + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
			}
			employeeMappingDto.setExceptionMessage(ApplicationConstants.EOR_MASTERID_NOTMATCHING);
			commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE", ApplicationConstants.EOR_MASTERID_NOTMATCHING, user.toString());
			return employeeMappingDto;
		}
		DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		Date today = Calendar.getInstance().getTime();
		String effectiveDate = df.format(today);
		// when eorEmpMappingDto is not null
		if (employeeMappingDto != null) {
			// when I9 is not null
			eorEmployeeId = eorEmployeeId != null ? eorEmployeeId : CommonUtil.nullCheck(employeeMappingDto.getEorEmployeeId());
			List<EorEmployeeDataDto> eorEmployeeDataDtos = this.getEorEmployeeDataDetails(eorId, eorEmployeeId);
			EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
			BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
			try {
				if (i9FormData != null) {
					i9FormData.setEorEmployeeId(eorEmployeeId);
					if (CommonUtil.nullCheck(i9FormData.getIsSkipped()) == 0) {
						if (i9FormData.getEmployeeStatus() == null) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : 'employeeStatus' is a required field | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							eorEmpMappingDto.setExceptionMessage("'employeeStatus' is a required field");
							commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9", "'employeeStatus' is a required field" + eorEmployeeId, user.toString());
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						} else if (eorEmployeeData.getEmployeeStatus().equalsIgnoreCase("A") && i9FormData.getEmployeeStatus().equalsIgnoreCase("D")) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : Employee with 'Active' status cannot be updated with 'Draft' | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							eorEmpMappingDto.setExceptionMessage("Employee with 'Active' status cannot be updated with 'Draft'");
							commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9", "Employee with 'Active' status cannot be updated with 'Draft'" + eorEmployeeId, user.toString());
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						}
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "I9 Update Started : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						eorEmployeeDataDto = i9EmployeeDataMapping(employeeFormDataDto, fileInputId);
						if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "I9 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
							commonDao.saveAPILog(methodName, "I9 Update Validation", eorEmployeeDataDto.getMessage(), user.toString());
							eorEmpMappingDto.setExceptionMessage("I9 Update Validation : " + eorEmployeeDataDto.getMessage());
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						} else if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "I9 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
							commonDao.saveAPILog(methodName, "I9 Update Validation" , eorEmployeeDataDto.getMessage(), user.toString());
						}
						eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
						this.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "I9 Update Completed : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
					} else {
						//tc review log when isSkipped 1
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						eorEmpMappingDto.setExceptionMessage("I9_Update : isSkipped");
						return eorEmpMappingDto;
					}
				}

			} catch (Exception e) {
				String noteMsg = "";
				String errorDuringI9Update = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
				if (e.getMessage() == null || e.getMessage().isEmpty()) {
					commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9 | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName + " | batchId :" + capspayTrackingId, errorDuringI9Update, user.toString());
					payrollInput.setIsErrored(1);
					payrollInput.setIsProcessed(0);
					payrollInput.setUpdatedOn(new Date());
					payrollInput.setException(errorDuringI9Update);
					payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
					eorEmpMappingDto.setExceptionMessage(e.getMessage());
					return eorEmpMappingDto;
				}
				if (e.getMessage().contains("Symmetry")) {
					noteMsg = e.getMessage();
				}
				if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
					noteMsg = "Not able to geocode address. Please verify for this permanent address |" + eorEmployeeDataDto.getpAddressLine1() + "|" + eorEmployeeDataDto.getpCity() + "|" + eorEmployeeDataDto.getpState() + "|" + eorEmployeeDataDto.getpCountry() + "|" + eorEmployeeDataDto.getpZip() + "|";
					if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() == null) {
						this.insertPermanentAddress(eorEmployeeDataDto);
					} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
						eorEmployeeDataDto.setpEorEmployeeAddressId(null);
						this.insertPermanentAddress(eorEmployeeDataDto);
					}
				}
				if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
					if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null) {
						this.insertMailingAddress(eorEmployeeDataDto);
					} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
						eorEmployeeDataDto.setMailingEorEmployeeAddressId(null);
						this.insertMailingAddress(eorEmployeeDataDto);
					}
				}
				noteMsg = noteMsg.isEmpty() ? e.getMessage() : noteMsg;
				this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, noteMsg);
				eorEmpMappingDto.setExceptionMessage(e.getMessage());
				return eorEmpMappingDto;
			}

			try {
				if (w4FormData != null) {
					if (CommonUtil.nullCheck(w4FormData.getIsSkipped()) == 0) {
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "W4 Update Started : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						eorEmployeeDataDto = w4EmployeeDataMapping(employeeFormDataDto, fileInputId, employeeFormType, payrollInput.getPayrollInputId());
						if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "W4 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
							commonDao.saveAPILog(methodName, "W4 Update Validation", eorEmployeeDataDto.getMessage(), user.toString());
							eorEmpMappingDto.setExceptionMessage("W4 Update Validation : " + eorEmployeeDataDto.getMessage());
							payrollInput.setIsErrored(0);
							payrollInput.setIsProcessed(1);
							payrollInput.setUpdatedOn(new Date());
							payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
							return eorEmpMappingDto;
						} else if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
							if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
								batchDao.saveFileReviewLog(fileInputId, "W4 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
							}
							this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
							commonDao.saveAPILog(methodName, "W4 Update Validation " , eorEmployeeDataDto.getMessage(), user.toString());
						}
						eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
						this.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, "W4 Update Completed : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
					} else {
						//tc review log when isSkipped 1
						if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
							batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
						}
						eorEmpMappingDto.setExceptionMessage("W4_Update : isSkipped");
						return eorEmpMappingDto;
					}
				}
			} catch (Exception e) {
				String noteMsg = "";
				String errorDuringW4Update = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
				if (e.getMessage() == null || e.getMessage().isEmpty()) {
					commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_W4 | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName + " | batchId :" + capspayTrackingId, errorDuringW4Update, user.toString());
					payrollInput.setIsErrored(1);
					payrollInput.setIsProcessed(0);
					payrollInput.setException(errorDuringW4Update);
					payrollInput.setUpdatedOn(new Date());
					payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
					eorEmpMappingDto.setExceptionMessage(e.getMessage());
					return eorEmpMappingDto;
				}
				if (e.getMessage().contains("Symmetry")) {
					noteMsg = e.getMessage();
				}
				if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
					noteMsg = "Not able to geocode address. Please verify for this permanent address |" + eorEmployeeDataDto.getpAddressLine1() + "|" + eorEmployeeDataDto.getpCity() + "|" + eorEmployeeDataDto.getpState() + "|" + eorEmployeeDataDto.getpCountry() + "|" + eorEmployeeDataDto.getpZip() + "|";
					if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() == null) {
						this.insertPermanentAddress(eorEmployeeDataDto);
					} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
						eorEmployeeDataDto.setpEorEmployeeAddressId(null);
						this.insertPermanentAddress(eorEmployeeDataDto);
					}
				}
				if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
					noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
					if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null) {
						this.insertMailingAddress(eorEmployeeDataDto);
					} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
						this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
						eorEmployeeDataDto.setMailingEorEmployeeAddressId(null);
						this.insertMailingAddress(eorEmployeeDataDto);
					}
				}
				if (e.getMessage().contains("SSN")) {
					eorEmpMappingDto.setExceptionMessage(e.getMessage());
					return eorEmpMappingDto;
				} else if (e.getMessage().contains("Not able to geocode address for W4")) {
					eorEmpMappingDto.setExceptionMessage(e.getMessage());
					return eorEmpMappingDto;
				}
				this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, noteMsg);
				eorEmployeeDataDto.setMessage(" Not able to geocode address. Please verify");
				if (eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() != null) {
					this.eorEmployeeDao.updateEorEmployeeCurrentW4Federal(eorEmployeeDataDto.getEorEmployeeId());
					eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId(null);
					this.insertW4Fed(eorEmployeeDataDto);
				}
			}
			Integer errCount = 0;
			if (i9FormData != null) {
				if (i9FormData.getIsReviewRequired() != 0 || i9FormData.getIsSkipped() != 0) {
					if (trackingDetailsData != null && trackingDetailsData.getCapspayTrackingId() != null) {
						Long batchId = Long.parseLong(trackingDetailsData.getCapspayTrackingId());
						timecardDao.updatingIsCalcError(eorEmployeeDataDto.getSsn(), batchId, user, fileKeys);
						errCount++;
					}
				}
			}
			if (w4FormData != null) {
				if (w4FormData.getIsReviewRequired() != 0 || w4FormData.getIsSkipped() != 0) {
					if (errCount < 1) {
						if (trackingDetailsData != null && trackingDetailsData.getCapspayTrackingId() != null) {
							Long batchId = Long.parseLong(trackingDetailsData.getCapspayTrackingId());
							timecardDao.updatingIsCalcError(eorEmployeeDataDto.getSsn(), batchId, user, fileKeys);
						}
					}
				}
			}
			payrollInput.setIsErrored(0);
			payrollInput.setIsProcessed(1);
			payrollInput.setUpdatedOn(new Date());
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
			eorEmpMappingDto = this.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
			if (eorEmpMappingDto != null) {
				eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
			}
			return eorEmpMappingDto;
		} else {
			if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
				batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : Employee Doesn't Exist", capspayTrackingId, sourceValue, user);
			}
			EorEmployeeMappingDataDto eorEmpMappingDataDto = new EorEmployeeMappingDataDto();
			eorEmpMappingDataDto.setExceptionMessage("Employee Doesn't Exist");
			return eorEmpMappingDataDto;
		}
	}

	public EorEmployeeDataDto i9EmployeeDataMapping(EmployeeFormDataDto employeeFormDataDto, Integer fileInputId) throws Exception {
		logger.info("fmsController -> i9EmployeeDataMapping");
		I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		//W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
		String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
		NoteDto noteDto = new NoteDto();
		EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		Date today = Calendar.getInstance().getTime();
		String effectiveDate = df.format(today);
		Integer checkAddressFlag = 0;
		String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING, errorMessage = ApplicationConstants.EMPTY_STRING;
		List<EorEmployeeDataDto> eorEmployeeDataDtos = this.getEorEmployeeDataDetails(i9FormData.getEorId(), i9FormData.getEorEmployeeId());
		if (!eorEmployeeDataDtos.isEmpty()) {
			EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
			BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
		}
		if (i9FormData != null) {
			eorEmployeeDataDto.setIsFMSRequest(1);
			if (eorEmployeeDataDtos.isEmpty()) {
				eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? "" : i9FormData.getEmail());
			} else {
				eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? eorEmployeeDataDto.getEmail() : i9FormData.getEmail());
			}
			if (eorEmployeeDataDtos.isEmpty()) {
				eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? "" : i9FormData.getPhone1());
			} else {
				eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? eorEmployeeDataDto.getPhone1() : i9FormData.getPhone1());
			}
			eorEmployeeDataDto.setCitizenStatus(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
			eorEmployeeDataDto.setEmployeeStatus(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmployeeStatus())) ? "" : i9FormData.getEmployeeStatus());
			eorEmployeeDataDto.setEmployeeType(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmployeeType())) ? "" : i9FormData.getEmployeeType());
			eorEmployeeDataDto.setEmployeeTypeId(i9FormData.getEmployeeTypeId());
			eorEmployeeDataDto.setEorId(i9FormData.getEorId());
			eorEmployeeDataDto.setGender(emptyString.equals(CommonUtil.nullCheck(i9FormData.getGender())) ? "N" : i9FormData.getGender());
			eorEmployeeDataDto.setIsCompletedI9Received(CommonUtil.nullCheck(i9FormData.getIsCompletedI9Received()) == 0 ? 0 : i9FormData.getIsCompletedI9Received());
			eorEmployeeDataDto.setNraExpiryDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getNraExpiryDate())) ? "" : i9FormData.getNraExpiryDate());
			eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
			eorEmployeeDataDto.setPhone2(i9FormData.getPhone2());

			eorEmployeeDataDto.setSsn(i9FormData.getSsn());
			eorEmployeeDataDto.setUpdateUser(i9FormData.getUpdateUser());
			eorEmployeeDataDto.setDeleted(0);
			//Checking Country, if Country length is greater than 2
			if (CommonUtil.nullCheck(i9FormData.getCountry()).length() > 2) {
				String iso = eorEmployeeDao.getIsoByCountry(i9FormData.getCountry());
				if (iso != null) {
					i9FormData.setCountry(iso);
				}
			}
			//default fed w4 setup
			if (eorEmployeeDataDtos.isEmpty()) {
				eorEmployeeDataDto.setFirstName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
				eorEmployeeDataDto.setMiddleInitial(emptyString.equals(CommonUtil.nullCheck(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
				eorEmployeeDataDto.setLastName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
				eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
				eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
				eorEmployeeDataDto.setPayFrequency(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPayFrequency())) ? "W" : i9FormData.getPayFrequency());
				eorEmployeeDataDto.setCurrentW4FederalFilingStatus("5");
				eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(BigDecimal.ZERO);
				eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(0);
				eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(BigDecimal.ZERO);
				eorEmployeeDataDto.setCurrentW4FederalOtherIncome(BigDecimal.ZERO);
				eorEmployeeDataDto.setCurrentW4FederalDeductions(BigDecimal.ZERO);
				eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(0);
				eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(null);
				eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
				eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(null);
				eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.nullCheck(i9FormData.getSource())) ? "" : i9FormData.getSource());
				if (!emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ||
						!emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCity())) ||
						!emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getState())) ||
						!emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCountry())) ||
						!emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getZip()))) {
					eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
					eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
					eorEmployeeDataDto.setpAddressType("P");
					eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCity())) ? "" : i9FormData.getCity());
					eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
					eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.nullCheck(i9FormData.getState())) ? "" : i9FormData.getState());
					eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.nullCheck(i9FormData.getZip())) ? "" : i9FormData.getZip());
					eorEmployeeDataDto.setPermanentAddressIsLatest(1);
				}

				if (ApplicationConstants.EMPTY_STRING.equals(eorEmployeeDataDto.getBirthDate())) {
					eorEmployeeDataDto.setEmployeeStatus("A");
				} else {
					boolean valid = CommonUtil.dateCheck(eorEmployeeDataDto.getBirthDate());
					if (!valid) {
						eorEmployeeDataDto.setEmployeeStatus("A");
						eorEmployeeDataDto.setBirthDate(ApplicationConstants.EMPTY_STRING);
					}
				}
				//Checking I9 Employee Validation
				if (i9FormData != null) {
					errMsg = this.i9EmployeeValidation(eorEmployeeDataDto);
				}
				if (!emptyString.equals(errMsg.trim())) {
					eorEmployeeDataDto.setEmployeeStatus("D");
					eorEmployeeDataDto.setIsCompletedI9Received(0);
					eorEmployeeDataDto.setMessage(errMsg);
				} else if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
					eorEmployeeDataDto.setEmployeeStatus("A");
					eorEmployeeDataDto.setIsCompletedI9Received(0);
				} else if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 1) {
					eorEmployeeDataDto.setEmployeeStatus("A");
					eorEmployeeDataDto.setIsCompletedI9Received(1);
				}
				if (i9FormData != null) {
					if ((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) && eorEmployeeDataDto.getIsCompletedI9Received() == 1) {
						eorEmployeeDataDto.setEmployeeStatus("A");
					} else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
						eorEmployeeDataDto.setEmployeeStatus("D");
						eorEmployeeDataDto.setIsCompletedI9Received(0);
					}
				}
				try {
					if (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")) {
						AddressVerificationData avd = getAddressVerificationData(eorEmployeeDataDto);
						avd = addressVerificationService.geoCodeAddressNew(avd);
						if (avd.isGeoCoded()) {
							eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
							eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
							eorEmployeeDataDto.setpState(avd.getNormalizedState());
							eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
							List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
							if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
								if(eorEmployeeDataDto.getSource().equals("IPCP")){
									eorEmployeeDataDto.setMessage("SSN " + eorEmployeeDetails.get(0).get("SSN") + "has the same name and address - please check this.");
									return eorEmployeeDataDto;
								}
							}
						} else if (!avd.isGeoCoded()) {
							eorEmployeeDataDto.setEmployeeStatus("D");
							eorEmployeeDataDto.setIsCompletedI9Received(0);
						}
					}else{
						List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
						if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
							if(eorEmployeeDataDto.getSource().equals("IPCP")){
								eorEmployeeDataDto.setMessage("SSN " + eorEmployeeDetails.get(0).get("SSN") + "has the same name and address - please check this.");
								return eorEmployeeDataDto;
							}
						}
					}
				} catch (Exception e) {
					// TODO: handle exception
					eorEmployeeDataDto.setEmployeeStatus("D");
					eorEmployeeDataDto.setIsCompletedI9Received(0);
				}

			} else if (!eorEmployeeDataDtos.isEmpty()) {
				String existingSource = emptyString.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSource())) ? i9FormData.getSource() : eorEmployeeDataDto.getSource();
				eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.nullCheck(i9FormData.getSource())) ? "" : i9FormData.getSource());
				eorEmployeeDataDto.setPayFrequency(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPayFrequency())) ? eorEmployeeDataDto.getPayFrequency() : i9FormData.getPayFrequency());
				if (!eorEmployeeDataDto.getSource().equals("TTCO")) {
					eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
				}
				if (!eorEmployeeDataDto.getSource().equals("IPCP")) {
					eorEmployeeDataDto.setFirstName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
					eorEmployeeDataDto.setMiddleInitial(emptyString.equals(CommonUtil.nullCheck(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
					eorEmployeeDataDto.setLastName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
					eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? eorEmployeeDataDto.getBirthDate() : i9FormData.getBirthDate());
				} else if (eorEmployeeDataDto.getSource().equals("IPCP")) {
					if (!CommonUtil.nullCheck(eorEmployeeDataDto.getFirstName()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getFirstName()))) {
						errorMessage += "From I9 in Batch " + capspayTrackingId + " | 'First Name' field is not matching";
					}
					if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMiddleInitial()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getMiddleInitial()))) {
						errorMessage += errorMessage.length() > 0 ? " | 'Middle Initial' field is not matching'" : "From I9 in Batch " + capspayTrackingId + " | 'Middle Initial' field is not matching";
					}
					if (!CommonUtil.nullCheck(eorEmployeeDataDto.getLastName()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getLastName()))) {
						errorMessage += errorMessage.length() > 0 ? " | 'Last Name' field is not matching" : "From I9 in Batch " + capspayTrackingId + " | 'Last Name' field is not matching";
					}
					if (!eorEmployeeDataDto.getBirthDate().equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
						errorMessage += errorMessage.length() > 0 ? " | 'Birth Date' field is not matching" : "From I9 in Batch " + capspayTrackingId + " | 'Birth Date' field is not matching";
					}
					if (!errorMessage.isEmpty()) {
						this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), errorMessage);
					}
				}
				// Setting Existing source without changing the source CPAY - 1575
				eorEmployeeDataDto.setSource(existingSource);
				// Validating Citizen Status
				if (!eorEmployeeDataDto.getCitizenStatus().isEmpty()) {
					eorEmployeeDataDto = validateCitizenStatus(eorEmployeeDataDto);
				}
				// Comparing Existing With Payload Values For Permanent Address
				if (CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine1()))
						&& CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine2()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine2()))
						&& CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCity()))
						&& CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getState()))
						&& CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCountry()))) {
					if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
						if ((CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).substring(0, 5)).equals(CommonUtil.nullCheck(i9FormData.getZip()))) {
							eorEmployeeDataDto.setPermanentAddressIsLatest(0);
						}
					} else if (CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getZip()))) {
						eorEmployeeDataDto.setPermanentAddressIsLatest(0);
					}
				} else {
					eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
					eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
					eorEmployeeDataDto.setpAddressType("P");
					eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCity())) ? "" : i9FormData.getCity());
					eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
					eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.nullCheck(i9FormData.getState())) ? "" : i9FormData.getState());
					eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.nullCheck(i9FormData.getZip())) ? "" : i9FormData.getZip());
					eorEmployeeDataDto.setPermanentAddressIsLatest(1);
					checkAddressFlag = 1;
				}
				//Checking I9 Employee Validation
				if (i9FormData != null) {
					errMsg = this.i9EmployeeValidation(eorEmployeeDataDto);
				}
				if (!emptyString.equals(errMsg.trim())) {
					if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
						eorEmployeeDataDto.setIsCompletedI9Received(0);
						eorEmployeeDataDto.setMessage(errMsg);
					} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
						//throw new Exception("Validation Failed : " + errMsg + " | " + capspayTrackingId + " | I9-A");
						eorEmployeeDataDto.setMessage(errMsg);
					}
				} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
					eorEmployeeDataDto.setEmployeeStatus("A");
					eorEmployeeDataDto.setIsCompletedI9Received(1);
				} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
					eorEmployeeDataDto.setIsCompletedI9Received(1);
				}
				if(emptyString.equals(errMsg.trim()) && checkAddressFlag == 1){
					String noteMsg = CommonUtil.nullCheck(i9FormData.getSource()).equalsIgnoreCase("IPCP") ? "The Address has been modified by " +i9FormData.getSource()+" in the batch : " + capspayTrackingId : "The Address has been modified by " +i9FormData.getSource();
					this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), noteMsg);
				}
			}
		}
		return eorEmployeeDataDto;
	}

	public EorEmployeeDataDto w4EmployeeDataMapping(EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, String employeeFormType, Long payrollInputId) throws Exception {
		logger.info("fmsController -> w4EmployeeDataMapping");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
		EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
		NoteDto noteDto = new NoteDto();
		PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
		String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
		String sourceValue = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? FileStatusEnum.Batch.getStatus() : "Package Tracking Id";
		DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		Date today = Calendar.getInstance().getTime();
		String effectiveDate = df.format(today);
		String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING;
		String chkLengthSSN = CommonUtil.nullCheck(w4FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w4FormData.getSsn()) : w4FormData.getSsn().substring(5, 9);
		errMsg = CommonUtil.checkSSNIsValidOrNot(w4FormData.getSsn());
		if (!emptyString.equals(errMsg.trim())) {
			if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
				batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + w4FormData.getLastName() + " | " + "FirstName : " + w4FormData.getFirstName(), capspayTrackingId, sourceValue, w4FormData.getUpdateUser());
			}
			commonDao.saveAPILog(methodName, "W4_Employee", errMsg + w4FormData.getEorEmployeeId(), w4FormData.getUpdateUser().toString());
			throw new Exception(errMsg);
		}
		if (i9FormData != null && w4FormData != null) {
			if (!CommonUtil.nullCheck(i9FormData.getSsn()).equals(CommonUtil.nullCheck(w4FormData.getSsn()))) {
				commonDao.saveAPILog(methodName, "W4_Employee", "I9 & W4 SSN Not Matched: " + i9FormData.getEorEmployeeId(), i9FormData.getUpdateUser().toString());
				throw new Exception("I9 & W4 SSN Not Matched");
			}
		}
		// Checking Country from Sys_Iso_Country table
		if (CommonUtil.nullCheck(w4FormData.getCountry()).length() > 2) {
			String iso = eorEmployeeDao.getIsoByCountry(w4FormData.getCountry());
			if (iso != null) {
				w4FormData.setCountry(iso);
			}
		}
		try {
			List<EorEmployeeDataDto> eorEmployeeW4DataDtos = new ArrayList<>();
			EorEmployeeMappingDataDto eorEmpMappingDto = this.getEorEmployeeMappingData(w4FormData.getSsn(), w4FormData.getEorId(), w4FormData.getEmployeeTypeId());
			if (eorEmpMappingDto != null && CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()) > 0) {
				eorEmployeeW4DataDtos = this.getEorEmployeeDataDetails(w4FormData.getEorId(), eorEmpMappingDto.getEorEmployeeId());
			}
			if (eorEmployeeW4DataDtos.isEmpty()) {
				if (w4FormData.getEmployeeTypeId().equals(3)) {
					eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
				}
				eorEmployeeDataDto.setIsFMSRequest(1);
				eorEmployeeDataDto.setSsn(w4FormData.getSsn());
				eorEmployeeDataDto.setEmployeeStatus("D");
				eorEmployeeDataDto.setPayFrequency("W");
				eorEmployeeDataDto.setEmployeeType(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getEmployeeType())) ? "" : w4FormData.getEmployeeType());
				eorEmployeeDataDto.setEmployeeTypeId(w4FormData.getEmployeeTypeId());
				eorEmployeeDataDto.setEorId(w4FormData.getEorId());
				eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase());
				eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getMiddleInitial())) ? "" : w4FormData.getMiddleInitial().toUpperCase());
				eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase());
				eorEmployeeDataDto.setIsCompletedI9Received(0);
				if (CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) == 0) {
					eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
					eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
					eorEmployeeDataDto.setMailingAddressType("M");
					eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
					eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
					eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
					eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
					eorEmployeeDataDto.setMailingIsMailingActive(1);
					eorEmployeeDataDto.setMailingAddressIsLatest(1);
				} else {
					eorEmployeeDataDto.setMailingAddressIsLatest(0);
				}
				eorEmployeeDataDto.setSource(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getSource())) ? "" : w4FormData.getSource());
				eorEmployeeDataDto.setUpdateUser(w4FormData.getUpdateUser());
				eorEmployeeDataDto.setDeleted(0);
				eorEmployeeDataDto.setCurrentW4FederalFilingStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFilingStatus())) ? "" : w4FormData.getFilingStatus());
				eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(CommonUtil.nullCheck(w4FormData.getExtraWithholding()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getExtraWithholding());
				eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
				eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
				eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
				eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDeductions());
				eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()) == 0 ? 0 : w4FormData.getIsFwtExempt());
				eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getExemptExpiry())) ? "" : w4FormData.getExemptExpiry());
				eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
				eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
				eorEmployeeDataDto.setpUpdateDatetime(null);
				if (eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt() == 1 && eorEmployeeDataDto.getCurrentW4FederalExemptExpiry().isEmpty()) {
					Calendar cal = Calendar.getInstance();
					SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
					cal.add(Calendar.YEAR, +1); // to get previous year add -1
					cal.set(Calendar.MONTH, 1);
					cal.set(Calendar.DATE, 15);
					Date nextYearDate = cal.getTime();
					String strDate = sdf.format(nextYearDate);
					eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(strDate);
				}
				//New W4 Employee Validation
				errMsg = this.w4EmployeeValidation(eorEmployeeDataDto);
				if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
					eorEmployeeDataDto.setIsCompletedI9Received(0);
					eorEmployeeDataDto.setMessage(errMsg);
				}
			} else if (!eorEmployeeW4DataDtos.isEmpty()) {
				EorEmployeeDataDto eorEmployeeData = eorEmployeeW4DataDtos.get(0);
				BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
				// Checking IsSameAsPermanentAddress for Mailing Address
				commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating mailing address :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId() , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
				if (CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) == 1) {
					EorEmployeeMailingAddress mailingAdd = new EorEmployeeMailingAddress();
					EorEmployeeMailingAddress mailingSameAsPermanentAdd = new EorEmployeeMailingAddress();
					try {
						if (eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
							mailingAdd = commonDao.getEntityById(EorEmployeeMailingAddress.class, eorEmployeeDataDto.getMailingEorEmployeeAddressId());
							mailingAdd.setMailingUpdateDatetime(today);
							mailingAdd.setMailingUpdateUser(w4FormData.getUpdateUser());
							mailingAdd.setMailingUpdateCount(CommonUtil.nullCheck(mailingAdd.getMailingUpdateCount()) + 1);
							mailingAdd.setMailingIsLatest(0);
							//mailingAdd.setLastPayrollInputId(payrollInputId);
							this.saveOrUpdateEorEmployeeMailingAddressByAutomation(mailingAdd);
							commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating is latest zero to current mailing address :" + CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) + " &&&& " + eorEmployeeDataDto.getMailingEorEmployeeAddressId() + " &&& **** last payroll inp: " + payrollInputId, CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
						}
						// creating an inactive mailing address row when  mailing address is Same as permanent address
						mailingSameAsPermanentAdd.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
						mailingSameAsPermanentAdd.setMailingCreateDatetime(today);
						mailingSameAsPermanentAdd.setMailingAddressLine1(eorEmployeeDataDto.getpAddressLine1());
						mailingSameAsPermanentAdd.setMailingAddressLine2(eorEmployeeDataDto.getpAddressLine2());
						mailingSameAsPermanentAdd.setMailingCity(eorEmployeeDataDto.getpCity());
						mailingSameAsPermanentAdd.setMailingState(eorEmployeeDataDto.getpState());
						mailingSameAsPermanentAdd.setMailingCountry(eorEmployeeDataDto.getpCountry());
						mailingSameAsPermanentAdd.setMailingZip(eorEmployeeDataDto.getpZip());
						mailingSameAsPermanentAdd.setMailingUpdateUser(w4FormData.getUpdateUser());
						mailingSameAsPermanentAdd.setMailingIsLatest(0);
						mailingSameAsPermanentAdd.setMailingEffectiveDate(effectiveDate);
						mailingSameAsPermanentAdd.setMailingDeleted(0);
						mailingSameAsPermanentAdd.setMailingUpdateDatetime(today);
						mailingSameAsPermanentAdd.setMailingUpdateCount(1);
						mailingSameAsPermanentAdd.setMailingAddressType("M");
						mailingSameAsPermanentAdd.setMailingIsMailingActive(1);
						mailingSameAsPermanentAdd.setLastPayrollInputId(payrollInputId);
						this.saveOrUpdateEorEmployeeMailingAddressByAutomation(mailingSameAsPermanentAdd);
						commonDao.saveAPILog(methodName, "Update_W4_Employee", "adding new row as mailing address with perminant :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId()+" &&& **** last payroll inp: "+payrollInputId , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
					} catch (Exception e) {
						eorEmployeeDataDto.setMailingAddressIsLatest(0);
						commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating mailing address 'is_latest' column | "+ExceptionUtils.getStackTrace(e)+" | "+ w4FormData.getFirstName() +" | " + w4FormData.getLastName(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
					}
					eorEmployeeDataDto.setMailingAddressIsLatest(0);
				} else {
					AddressVerificationData avd = new AddressVerificationData();
					avd.setOriginalAddress1(w4FormData.getAddressLine1());
					avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
					avd.setOriginalCity(w4FormData.getCity());
					avd.setOriginalState(w4FormData.getState());
					avd.setOriginalZip(w4FormData.getZip());
					avd.setOriginalAddress(w4FormData.getAddressLine1()
							+ ApplicationConstants.STR_COMMA_SPACE + ApplicationConstants.EMPTY_STRING
							+ ApplicationConstants.STR_COMMA_SPACE + w4FormData.getCity()
							+ ApplicationConstants.STR_COMMA_SPACE + w4FormData.getState()
							+ ApplicationConstants.STR_COMMA_SPACE + w4FormData.getZip());

					avd = addressVerificationService.geoCodeAddressNew(avd);
					if (avd.isGeoCoded()) {
						w4FormData.setAddressLine1(avd.getNormalizedAddress1());
						w4FormData.setCity(avd.getNormalizedCity());
						w4FormData.setState(avd.getNormalizedState());
						w4FormData.setZip(avd.getNormalizedZip());
					} else {
						String noteMsg = "Not able to geocode address. While W4 mailing address |" + w4FormData.getAddressLine1() + "|" + w4FormData.getCity() + "|" + w4FormData.getState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + w4FormData.getZip() + "|";
						this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), noteMsg);
						throw new Exception("Not able to geocode address for W4. Please verify");
					}
					// Comparing Existing With Payload Values For Mailing Address
					if (CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine1()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine2()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine2()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCity()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getState()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCountry()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getZip()))) {
						eorEmployeeDataDto.setMailingAddressIsLatest(0);
					} else {
						if (emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()))
								&& emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity()))
								&& emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState()))
								&& emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()))
								&& emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()))) {
							if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
								if (!(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine1())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCity())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getState())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCountry())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getZip())))) {
									eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
									eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
									eorEmployeeDataDto.setMailingAddressType("M");
									eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
									eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
									eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
									eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
									eorEmployeeDataDto.setMailingIsMailingActive(1);
									eorEmployeeDataDto.setMailingAddressIsLatest(1);
								}
							} else if (!CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
								if (!(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine1())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCity())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCountry())) &&
										CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getZip())))) {
									eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
									eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
									eorEmployeeDataDto.setMailingAddressType("M");
									eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
									eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
									eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
									eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
									eorEmployeeDataDto.setMailingIsMailingActive(1);
									eorEmployeeDataDto.setMailingAddressIsLatest(1);
								}
							}
						} else {
							eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
							eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
							eorEmployeeDataDto.setMailingAddressType("M");
							eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
							eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
							eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
							eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
							eorEmployeeDataDto.setMailingIsMailingActive(1);
							eorEmployeeDataDto.setMailingAddressIsLatest(1);
						}
					}
				}
				// Checking IRS Lock for updating W4 Fed
				if (CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsIrsStatusLock()) != 1) {
					// Comparing Existing With Payload Values For W4Federal
					if (CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalFilingStatus()).equals(CommonUtil.nullCheck(w4FormData.getFilingStatus()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalExtraWithholding()).equals(CommonUtil.nullCheck(w4FormData.getExtraWithholding()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsMultipleJobs()).equals(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalDependentAmounts()).equals(CommonUtil.nullCheck(w4FormData.getDependentAmounts()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalOtherIncome()).equals(CommonUtil.nullCheck(w4FormData.getOtherIncome()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalDeductions()).equals(CommonUtil.nullCheck(w4FormData.getDeductions()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt()).equals(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()))
							&& CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalExemptExpiry()).equals(CommonUtil.nullCheck(w4FormData.getExemptExpiry()))) {
						eorEmployeeDataDto.setCurrentW4FederalIsLatest(0);
					} else {
						eorEmployeeDataDto.setCurrentW4FederalFilingStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFilingStatus())) ? eorEmployeeDataDto.getCurrentW4FederalFilingStatus() : w4FormData.getFilingStatus());
						if (w4FormData.getEmployeeTypeId().equals(3)) {
							eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
						}
						eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(CommonUtil.nullCheck(w4FormData.getExtraWithholding()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getExtraWithholding());
						eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
						eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
						eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
						eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDeductions());
						eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()) == 0 ? 0 : w4FormData.getIsFwtExempt());
						eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getExemptExpiry())) ? "" : w4FormData.getExemptExpiry());
						eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
						eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
						if (eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt() == 1 && eorEmployeeDataDto.getCurrentW4FederalExemptExpiry().isEmpty()) {
							Calendar cal = Calendar.getInstance();
							SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
							cal.add(Calendar.YEAR, +1); // to get previous year add -1
							cal.set(Calendar.MONTH, 1);
							cal.set(Calendar.DATE, 15);
							Date nextYearDate = cal.getTime();
							String strDate = sdf.format(nextYearDate);
							eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(strDate);
						}
					}
				} else {
					String noteMsg = "Received Fed W4 update through onboarding automation batch : |'" + capspayTrackingId + "'|- Not updated due to Locked IRS status.";
					this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, w4FormData.getUpdateUser(), noteMsg);
				}
				// Setting Existing source without changing the source CPAY - 1575
				eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSource())) ? w4FormData.getSource() : eorEmployeeDataDto.getSource());
				eorEmployeeDataDto.setUpdateUser(CommonUtil.nullCheck(w4FormData.getUpdateUser()));
				//W4 Employee Validation
				errMsg = this.w4EmployeeValidation(eorEmployeeDataDto);
				if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
					if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
						eorEmployeeDataDto.setIsCompletedI9Received(0);
						eorEmployeeDataDto.setMessage(errMsg);
					} else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
						//throw new Exception("Validation Failed : " + errMsg + " | " + capspayTrackingId + " | W4-A");
						eorEmployeeDataDto.setMessage(errMsg);
					}
				}
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Update_W4_Employee", e.getMessage() +" | "+ w4FormData.getEorEmployeeId(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
			throw new Exception(e.getMessage());
		}
		return eorEmployeeDataDto;
	}

	public void createW9Employee(W9FormDto w9FormData, EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, PayrollInput i9PayrollInput, String packageTrackingId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
		// Get the date today using Calendar object.
		Date today = Calendar.getInstance().getTime();
		String effectiveDate = df.format(today), emptyString = ApplicationConstants.EMPTY_STRING;
		I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
		String trackingId = batchId == null ? packageTrackingId : String.valueOf(batchId);
		String sourceValue = batchId == null ? "Package Tracking Id" : FileStatusEnum.Batch.getStatus();
		fileInputId = CommonUtil.nullCheck(fileInputId);
		try {
			String firstName = w9FormData.getFirstName() != null ? w9FormData.getFirstName() : i9FormData.getFirstName();
			String lastName = w9FormData.getLastName() != null ? w9FormData.getLastName() : i9FormData.getLastName();
			String middleName = w9FormData.getMiddleInitial() != null ? w9FormData.getMiddleInitial() : i9FormData.getMiddleInitial();
			if (CommonUtil.nullCheck(firstName).isEmpty() || CommonUtil.nullCheck(lastName).isEmpty()) {
				// get call for employee name details
				EorEmployeeMaster employeeNameDetails = this.getEmployeeNameDetailsBySsn(w9FormData.getSsn());
				if (employeeNameDetails != null) {
					firstName = employeeNameDetails.getFirstName();
					lastName = employeeNameDetails.getLastName();
					middleName = employeeNameDetails.getMiddleInitial();
				}
			}
			batchDao.saveFileReviewLog(fileInputId, "W9 Create Started:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
			EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
			List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(w9FormData.getEorId(), lastName, firstName, w9FormData.getSsn(), w9FormData.getEmployeeTypeId(), null, null, null, null, null);
			if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
				// Corp employee already exists.
				for ( Map<String, Object> eorEmployeeData : eorEmployeeDetails ) {
					if("A".equals(eorEmployeeData.get("Status")) && "A".equalsIgnoreCase(w9FormData.getEmployeeStatus())){ //Active Employee
						this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, i9FormData, packageTrackingId);
						return;
					}
				}
				batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : Possible duplicate to be verified" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
				return;
			} else {
				// Create CORP Employee
				eorEmployeeDataDto.setEmployeeStatus(emptyString.equals(CommonUtil.nullCheck(w9FormData.getEmployeeStatus())) ? "P" : w9FormData.getEmployeeStatus());
				eorEmployeeDataDto.setCorpType(emptyString.equals(CommonUtil.nullCheck(w9FormData.getCorpTypeCombined())) ? "" : w9FormData.getCorpTypeCombined());
				if ((eorEmployeeDataDto.getCorpType().equalsIgnoreCase("C") || eorEmployeeDataDto.getCorpType().equalsIgnoreCase("S") || eorEmployeeDataDto.getCorpType().equalsIgnoreCase("I")) && CommonUtil.nullCheck(w9FormData.getCorpTypeW9()).equalsIgnoreCase("I")) {
					if (CommonUtil.nullCheck(w9FormData.getIsIRSReceived()) == 1) {
						eorEmployeeDataDto.setEmployeeStatus("P");
						if (eorEmployeeDataDto.getCorpType().equalsIgnoreCase("I") && CommonUtil.nullCheck(w9FormData.getCorpTypeW9()).equalsIgnoreCase("I")) {
							eorEmployeeDataDto.setCorpType(null);
						}
					} else if (CommonUtil.nullCheck(w9FormData.getIsIRSReceived()) == 0) {
						batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Creating W2 draft employee, no IRS form received." + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
						String isDraft = "D";
						this.createEmployee(employeeFormDataDto, i9PayrollInput, isDraft);
						return;
					}
				} else if (w9FormData.getCorpTypeCombined().equalsIgnoreCase("P") || w9FormData.getCorpTypeCombined().equalsIgnoreCase("K")) {
					if (w9FormData.getIs1065TRFReceived() == 1) {
						eorEmployeeDataDto.setEmployeeStatus("P");
					} else if (w9FormData.getIs1065TRFReceived() == 0) {
						batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Creating W2 draft employee, no 1065TRF form received " + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
						String isDraft = "D";
						this.createEmployee(employeeFormDataDto, i9PayrollInput, isDraft);
						return;
					}
				} else if (!Pattern.matches("C|S|L|K|P", w9FormData.getCorpTypeCombined())) {
					batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Invalid Corp Type" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
					return;
				}
				eorEmployeeDataDto.setIsFMSRequest(1);
				eorEmployeeDataDto.setSsn(w9FormData.getSsn());
				eorEmployeeDataDto.setEorId(w9FormData.getEorId());
				eorEmployeeDataDto.setCitizenStatus(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
				eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
				eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? "" : i9FormData.getEmail());
				eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? "" : i9FormData.getPhone1());
				eorEmployeeDataDto.setPhone2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone2())) ? "" : i9FormData.getPhone2());
				eorEmployeeDataDto.setEmployeeType(emptyString.equals(CommonUtil.nullCheck(w9FormData.getEmployeeType())) ? "CORP" : w9FormData.getEmployeeType());
				eorEmployeeDataDto.setEmployeeTypeId(CommonUtil.nullCheck(w9FormData.getEmployeeTypeId()) == 0 ? 2 : w9FormData.getEmployeeTypeId());
				eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
				eorEmployeeDataDto.setFirstName(CommonUtil.nullCheck(firstName).toUpperCase());
				eorEmployeeDataDto.setMiddleInitial(CommonUtil.nullCheck(middleName).toUpperCase());
				eorEmployeeDataDto.setLastName(CommonUtil.nullCheck(lastName).toUpperCase());
				eorEmployeeDataDto.setGender(emptyString.equals(CommonUtil.nullCheck(i9FormData.getGender())) ? "N" : i9FormData.getGender());
				eorEmployeeDataDto.setPayFrequency("W");
				eorEmployeeDataDto.setpAddressLine1(i9FormData.getAddressLine1());
				eorEmployeeDataDto.setpAddressLine2(i9FormData.getAddressLine2());
				eorEmployeeDataDto.setpCity(i9FormData.getCity());
				eorEmployeeDataDto.setpState(i9FormData.getState());
				eorEmployeeDataDto.setpCountry(i9FormData.getCountry());
				eorEmployeeDataDto.setpZip(i9FormData.getZip());
				eorEmployeeDataDto.setpAddressType("P");
				eorEmployeeDataDto.setPermanentAddressIsLatest(1);
				// Checking country if it is more than 2 characters
				if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).length() > 2) {
					String iso = eorEmployeeDao.getIsoByCountry(eorEmployeeDataDto.getpCountry());
					if (iso != null) {
						eorEmployeeDataDto.setpCountry(iso);
					}
				}
				if (emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1())) ||
						emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpCity())) ||
						emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpState())) ||
						emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry())) ||
						emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()))) {
					eorEmployeeDataDto.setEmployeeStatus("P");
					batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: CORP employee status changed to pending due to incomplete I9 address" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
				}
				try {
					if (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")) {
						AddressVerificationData avd = getAddressVerificationData(eorEmployeeDataDto);
						avd = addressVerificationService.geoCodeAddressNew(avd);
						if (avd.isGeoCoded()) {
							eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
							eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
							eorEmployeeDataDto.setpState(avd.getNormalizedState());
							eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
							List<Map<String, Object>> eorEmployeeAddressDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
							if (eorEmployeeAddressDetails != null && eorEmployeeAddressDetails.size() > 0) {
								batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Possible duplicate to be verified (same address)" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
								return;
							}
						} else if (!avd.isGeoCoded()) {
							eorEmployeeDataDto.setEmployeeStatus("P");
						}
					} else {
						List<Map<String, Object>> eorEmployeeAddressDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
						if (eorEmployeeAddressDetails != null && eorEmployeeAddressDetails.size() > 0) {
							batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Possible duplicate to be verified " + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
							return;
						}
					}
				} catch (Exception e) {
					// TODO: handle exception
					eorEmployeeDataDto.setEmployeeStatus("P");
				}
				eorEmployeeDataDto.setIsW9Received(1);
				eorEmployeeDataDto.setLastW9VerifiedDate(effectiveDate);
				eorEmployeeDataDto.setIsCompletedI9Received(i9FormData.getIsCompletedI9Received());
				eorEmployeeDataDto.setDeleted(0);
				eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
				eorEmployeeDataDto.setSource(w9FormData.getSource());
				if (w9FormData.getOnboardingEorEmployeeCorporationDto() != null) {
					EorEmployeeCorporationDto eorEmployeeCorporationDto = new EorEmployeeCorporationDto();
					eorEmployeeCorporationDto.setIsActive(1);
					eorEmployeeCorporationDto.setDeleted(0);
					eorEmployeeCorporationDto.setFedId(w9FormData.getOnboardingEorEmployeeCorporationDto().getFedId());
					eorEmployeeCorporationDto.setCorpName(w9FormData.getOnboardingEorEmployeeCorporationDto().getCorpName());
					eorEmployeeCorporationDto.setAddress1(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1());
					eorEmployeeCorporationDto.setAddress2(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress2())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress2());
					eorEmployeeCorporationDto.setCity(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getCity());
					eorEmployeeCorporationDto.setState(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getState())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getState());
					eorEmployeeCorporationDto.setCountry(w9FormData.getOnboardingEorEmployeeCorporationDto().getCountry());
					eorEmployeeCorporationDto.setZip(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getZip());
					if (emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getAddress1())
							|| emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getState())
							|| emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getCity())
							|| emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getZip())) {
						eorEmployeeDataDto.setEmployeeStatus("P");
						batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: W9 employee status changed to pending due to incomplete CORP address" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
					}
					eorEmployeeCorporationDto.setEorEmployeeCorporationStateDtoList(w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList());
					eorEmployeeCorporationDto.setUpdateUser(w9FormData.getUpdateUser());
					eorEmployeeCorporationDto.setIsSameAsMailingAddress(0);
					eorEmployeeCorporationDto.setIsSameAsPermanentAddress(0);
					eorEmployeeDataDto.setEorEmployeeCorporationDto(eorEmployeeCorporationDto);
				} else {
					batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: CORP employee is skipped due to, there was no CORP information provided" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
					return;
				}
				if (w9FormData.getIsLOIReceived() == 1) {
					Calendar cal = Calendar.getInstance();
					eorEmployeeDataDto.setLoiUpdateDatetime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(cal.getTime()));
					eorEmployeeDataDto.setIsLOIReceivedDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
					cal.add(Calendar.YEAR, 1);
					eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
					eorEmployeeDataDto.setIsLOIReceived(1);
					eorEmployeeDataDto.setIsW9Received(1);
					eorEmployeeDataDto.setLastW9VerifiedDate(effectiveDate);
					eorEmployeeDataDto.setLoiUserId(w9FormData.getUpdateUser().toString());
				}

				String errorMessage = this.w9EmployeeValidation(eorEmployeeDataDto);
				if (!emptyString.equals(errorMessage)) {
					batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: |" + errorMessage + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
					eorEmployeeDataDto.setEmployeeStatus("P");
				}
				eorEmployeeDataDto.setLastPayrollInputId(w9PayrollInput.getPayrollInputId());
				this.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
				batchDao.saveFileReviewLog(fileInputId, "W9 Create Completed:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
				this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from Batch - " + batchId);
			}
		} catch (Exception e) {
			// TODO: handle exception
			String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage()+ ":" + ExceptionUtils.getStackTrace(e);
			w9PayrollInput.setException(errorMessage);
			payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, w9FormData.getUpdateUser());
			commonDao.saveAPILog(methodName, "Create W9 Employee", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e), w9FormData.getUpdateUser().toString());
		}
	}

	public void updateW9Employee(W9FormDto w9FormData, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, I9FormDto i9FormData, String packageTrackingId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String emptyString = ApplicationConstants.EMPTY_STRING;
		String trackingId = batchId == null ? packageTrackingId : String.valueOf(batchId);
		String sourceValue = batchId == null ? "Package Tracking Id" : FileStatusEnum.Batch.getStatus();
		fileInputId = CommonUtil.nullCheck(fileInputId);
		try {
			batchDao.saveFileReviewLog(fileInputId, "W9 Update Started:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
			EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
			EorEmployeeMappingDataDto w9EmpMappingDto = new EorEmployeeMappingDataDto();
			w9EmpMappingDto = this.getEorEmployeeMappingData(w9FormData.getSsn(), w9FormData.getEorId(), w9FormData.getEmployeeTypeId());
			if (w9EmpMappingDto != null) {
				List<EorEmployeeDataDto> eorEmployeeDataDtos = this.getEorEmployeeDataDetails(w9FormData.getEorId(), w9EmpMappingDto.getEorEmployeeId());
				EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
				BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
				List<EorEmployeeCorporationDto> corporationDtoList = this.getEorEmployeeCorporationById(eorEmployeeDataDto.getEorEmployeeCorporationId());
				if (!corporationDtoList.isEmpty()) {
					EorEmployeeCorporationDto employeeCorporationDto = corporationDtoList.get(0);
					eorEmployeeDataDto.setEorEmployeeCorporationDto(employeeCorporationDto);
					if (("A".equalsIgnoreCase(eorEmployeeDataDto.getEmployeeStatus()) || "P".equalsIgnoreCase(eorEmployeeDataDto.getEmployeeStatus())) && corporationDtoList.get(0).getIsActive() == 1 && CommonUtil.nullCheck(corporationDtoList.get(0).getFedId()).equals(w9FormData.getOnboardingEorEmployeeCorporationDto().getFedId())) {
						// Comparing Existing Values With Payload Values For CORP Address
						if (!CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getAddress1()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1()))
								|| !CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getCity()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity()))
								|| !CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getState()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getState()))
								|| !CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getZip()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip()))) {
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setAddress1(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1());
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setCity(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity());
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setState(w9FormData.getOnboardingEorEmployeeCorporationDto().getState());
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setZip(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip());
							eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateUser(w9FormData.getUpdateUser());
							eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
						}
						if (eorEmployeeDataDto.getIsLOIReceived() == 1 && w9FormData.getIsLOIReceived() == 1) {
							Calendar cal = Calendar.getInstance();
							eorEmployeeDataDto.setLoiUpdateDatetime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(cal.getTime()));
							eorEmployeeDataDto.setIsLOIReceivedDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
							cal.add(Calendar.YEAR, 1);
							eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
							eorEmployeeDataDto.setLoiUserId(w9FormData.getUpdateUser().toString());
						}
						if (i9FormData != null) {
							if (CommonUtil.nullCheck(i9FormData.getCountry()).length() > 2) {
								String iso = eorEmployeeDao.getIsoByCountry(i9FormData.getCountry());
								if (iso != null) {
									i9FormData.setCountry(iso);
								}
							}
							eorEmployeeDataDto.setEmail(!CommonUtil.nullCheck(eorEmployeeDataDto.getEmail()).equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? CommonUtil.nullCheck(i9FormData.getEmail()) : eorEmployeeDataDto.getEmail());
							eorEmployeeDataDto.setPhone1(!CommonUtil.nullCheck(eorEmployeeDataDto.getPhone1()).equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? CommonUtil.nullCheck(i9FormData.getPhone1()) : eorEmployeeDataDto.getPhone1());
							eorEmployeeDataDto.setPhone2(!CommonUtil.nullCheck(eorEmployeeDataDto.getPhone2()).equals(CommonUtil.nullCheck(i9FormData.getPhone2())) ? CommonUtil.nullCheck(i9FormData.getPhone2()) : eorEmployeeDataDto.getPhone2());
							if (CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine1()))
									&& CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine2()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine2()))
									&& CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCity()))
									&& CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getState()))
									&& CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCountry()))) {
								if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
									if ((CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).substring(0, 5)).equals(CommonUtil.nullCheck(i9FormData.getZip()))) {
										eorEmployeeDataDto.setPermanentAddressIsLatest(0);
									}
								} else if (CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getZip()))) {
									eorEmployeeDataDto.setPermanentAddressIsLatest(0);
								}
							} else {
								eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
								eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
								eorEmployeeDataDto.setpAddressType("P");
								eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCity())) ? "" : i9FormData.getCity());
								eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
								eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.nullCheck(i9FormData.getState())) ? "" : i9FormData.getState());
								eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.nullCheck(i9FormData.getZip())) ? "" : i9FormData.getZip());
								eorEmployeeDataDto.setPermanentAddressIsLatest(1);
							}
						}
						eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSource())) ? w9FormData.getSource() : eorEmployeeDataDto.getSource());
						String errorMessage = this.w9EmployeeValidation(eorEmployeeDataDto);
						if (!emptyString.equals(errorMessage)) {
							batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation:| " + errorMessage + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
						}
						eorEmployeeDataDto.setLastPayrollInputId(w9PayrollInput.getPayrollInputId());
						this.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
						batchDao.saveFileReviewLog(fileInputId, "W9 Update Completed:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
					}
				} else {
					batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : CORP employee doesn't exist" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
				}
			} else if (w9EmpMappingDto == null) {
				batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : No CORP employee found" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
			}
		} catch (Exception e) {
			// TODO: handle exception
			String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage();
			w9PayrollInput.setException(errorMessage);
			payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, w9FormData.getUpdateUser());
			commonDao.saveAPILog(methodName, "Update W9 Employee", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e), w9FormData.getUpdateUser().toString());
		}
	}

	// @RequestMapping(value = "/fmsController/saveOrUpdateDDByForm", method = RequestMethod.POST, headers = "Accept=application/json")
	public String saveOrUpdateDDByForm(OnboardingEmployeeDirectDepositFormDto onBoardingDirectDepositDto, PayrollInput payrollInput, String packageTrackingId) throws Exception {
		Gson gson = new Gson();
		String errorMessage = "";
		String ssn = onBoardingDirectDepositDto.getSsn();
		List<OnboardingDirectDepositDetailsDto> onboardingEmployeeDirectDepositDto = onBoardingDirectDepositDto.getDirectDeposits();
		Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(onBoardingDirectDepositDto.getFileReferenceId());
		String trackingId = onBoardingDirectDepositDto.getBatchId() == null ? packageTrackingId : String.valueOf(onBoardingDirectDepositDto.getBatchId());
		String sourceValue = onBoardingDirectDepositDto.getBatchId() == null ? "Package Tracking Id" : FileStatusEnum.Batch.getStatus();
		try {
			//Updating into File Review Log table
			String consolidatedDDPayload = gson.toJson(onBoardingDirectDepositDto);
			payrollInput.setPayrollInputSent(consolidatedDDPayload);
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, onBoardingDirectDepositDto.getUpdateUser());
			batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Started.getStatus() + " | " + "SSN : " + ssn.substring(5, 9) + " | " + "LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), trackingId, sourceValue, onBoardingDirectDepositDto.getUpdateUser());
			if(CommonUtil.nullCheck(onBoardingDirectDepositDto.getIsDirectDepositActive()) == 0) {
				eorEmployeeDao.updatingIsDirectDepositFlag(ssn, onBoardingDirectDepositDto.getEmployeeTypeId(), payrollInput.getPayrollInputId(), onBoardingDirectDepositDto.getIsDirectDepositActive(), onBoardingDirectDepositDto.getSource(), onBoardingDirectDepositDto.getUpdateUser());
				batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.Terminating_DD.getStatus()+" | "+"SSN : "+ssn.substring(5, 9)+" | "+"LastName : "+onBoardingDirectDepositDto.getLastName()+" | "+"FirstName : "+onBoardingDirectDepositDto.getFirstName(), trackingId, sourceValue, onBoardingDirectDepositDto.getUpdateUser());
				batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Completed.getStatus()+" | "+"SSN : "+ssn.substring(5, 9)+" | "+"LastName : "+onBoardingDirectDepositDto.getLastName()+" | "+"FirstName : "+onBoardingDirectDepositDto.getFirstName(), trackingId, sourceValue, onBoardingDirectDepositDto.getUpdateUser());
				return errorMessage = ApplicationConstants.Inactivating_DD;
			}
			errorMessage = this.validateOnboardingEorEmployeeDirectDepositData(onBoardingDirectDepositDto);
			if (!ApplicationConstants.EMPTY_STRING.equals(errorMessage)) {
				onBoardingDirectDepositDto.setIsDDSkipped(1);
				String employeeDDDataList = gson.toJson(onBoardingDirectDepositDto);
				payrollInput.setPayrollInputSent(employeeDDDataList);
				payrollInput.setException(errorMessage);
				payrollInputDao.saveOrUpdatePayrollInput(payrollInput, onBoardingDirectDepositDto.getUpdateUser());
				batchDao.saveFileReviewLog(fileInputId, "DD Validation : " + FileStatusEnum.DD_Errored.getStatus() + " due to validation errors : " + errorMessage + " | SSN : " + ssn.substring(5, 9) + " | " + " LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), trackingId, sourceValue, onBoardingDirectDepositDto.getUpdateUser());
				return errorMessage;
			} else {
				List<OnboardingDirectDepositDetailsDto> sortEorEmployeeDirectDepositList = new ArrayList<OnboardingDirectDepositDetailsDto>();
				for (OnboardingDirectDepositDetailsDto ddSortDto : onboardingEmployeeDirectDepositDto) {
					sortEorEmployeeDirectDepositList.add(ddSortDto);
				}
				//deleting all the DD records
				this.deleteEorEmployeeDirectDepositData(ssn,onBoardingDirectDepositDto.getEmployeeTypeId(),onBoardingDirectDepositDto.getUpdateUser(), 0, payrollInput.getPayrollInputId());
				List<OnboardingDirectDepositDetailsDto> eorEmployeeDDDetails = this.getOnboardingEmployeeDDDetailsBySSN(ssn, onBoardingDirectDepositDto.getEmployeeTypeId());
				if (!eorEmployeeDDDetails.isEmpty()) {
					List<OnboardingDirectDepositDetailsDto> fmsEorEmployeeDirectDepositList = new ArrayList<OnboardingDirectDepositDetailsDto>();
					for (int i = 0; i < sortEorEmployeeDirectDepositList.size(); i++) {
						OnboardingDirectDepositDetailsDto eorEmployeeDirectDeposit = new OnboardingDirectDepositDetailsDto();
						BeanUtils.copyProperties(sortEorEmployeeDirectDepositList.get(i), eorEmployeeDirectDeposit);
						eorEmployeeDirectDeposit.setIsFMSRequest(1);
						eorEmployeeDirectDeposit.setLastPayrollInputId(payrollInput.getPayrollInputId());
						fmsEorEmployeeDirectDepositList.add(eorEmployeeDirectDeposit);
					}
					List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
					for (OnboardingDirectDepositDetailsDto empId : eorEmployeeDDDetails) {
						for (OnboardingDirectDepositDetailsDto onboardingDtoList : fmsEorEmployeeDirectDepositList) {
							EorEmployeeDirectDepositDto eorEmployeeDirectDepositDto = new EorEmployeeDirectDepositDto();
							onboardingDtoList.setEorEmployeeId(empId.getEorEmployeeId());
							BeanUtils.copyProperties(onboardingDtoList, eorEmployeeDirectDepositDto);
							eorEmployeeDirectDepositDto.setUpdateUser(onBoardingDirectDepositDto.getUpdateUser());
							eorEmployeeDirectDepositList.add(eorEmployeeDirectDepositDto);
						}
					}
					this.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDepositList);
					eorEmployeeDao.updatingIsDirectDepositFlag(ssn, onBoardingDirectDepositDto.getEmployeeTypeId(), payrollInput.getPayrollInputId(), onBoardingDirectDepositDto.getIsDirectDepositActive(), onBoardingDirectDepositDto.getSource(), onBoardingDirectDepositDto.getUpdateUser());
					errorMessage = "Direct Deposit information updated successfully";
					batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Completed.getStatus() + " | " + "SSN : " + onBoardingDirectDepositDto.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), trackingId, sourceValue, onBoardingDirectDepositDto.getUpdateUser());
					return errorMessage;
				} else {
					throw new Exception("Fail, Employee with SSN " + ssn.replace(ssn.substring(0, 5), "XXX-XX-") + " not found");
				}
			}
		} catch (Exception e) {
			errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage();
			batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Errored.getStatus(), trackingId, sourceValue, onBoardingDirectDepositDto.getUpdateUser());
			payrollInput.setException(errorMessage);
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, onBoardingDirectDepositDto.getUpdateUser());
			return errorMessage = "Direct Deposit information is unsuccessful";
		}
	}

	public EorEmployeeDataDto validateCitizenStatus(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		logger.info("fmsController -> validateCitizenStatus");
		String citizenStatus = eorEmployeeDao.getCitizenStatusByMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
		if (citizenStatus == null) return eorEmployeeDataDto;
		if (citizenStatus.equalsIgnoreCase("C")) {
			eorEmployeeDataDto.setCitizenStatus(citizenStatus);
			return eorEmployeeDataDto;
		} else if (citizenStatus.equalsIgnoreCase("G") && eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C")) {
			return eorEmployeeDataDto;
		} else if (citizenStatus.equalsIgnoreCase("G") && !eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C")) {
			eorEmployeeDataDto.setCitizenStatus(citizenStatus);
			return eorEmployeeDataDto;
		} else if (citizenStatus.equalsIgnoreCase("A") && eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
			eorEmployeeDataDto.setCitizenStatus(citizenStatus);
			return eorEmployeeDataDto;
		} else if (citizenStatus.equalsIgnoreCase("A") && !eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
			return eorEmployeeDataDto;
		} else if (citizenStatus.equalsIgnoreCase("N")) {
			if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A")) {
				eorEmployeeDataDto.setEmployeeStatus("D");
				eorEmployeeDataDto.setEmployeeType("NRAWV");
				eorEmployeeDataDto.setEmployeeTypeId(3);
				return eorEmployeeDataDto;
			}
			return eorEmployeeDataDto;
		} else {
			return eorEmployeeDataDto;
		}
	}

	public void insertingMessageIntoNotes(Long eorEmployeeId, String parentTable, String effectiveDate, Integer updateUser, String message) throws Exception {
		NoteDto noteDto = new NoteDto();
		noteDto.setParentTable(parentTable);
		noteDto.setParentKey(eorEmployeeId);
		noteDto.setNote(message);
		noteDto.setUpdateDatetime(effectiveDate);
		noteDto.setUpdateUser(updateUser);
		noteDto.setDeleted(0);
		noteService.saveOrUpdateNote(noteDto);
	}

	private static AddressVerificationData getAddressVerificationData(EorEmployeeDataDto eorEmployeeDataDto) {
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
		return avd;
	}
}