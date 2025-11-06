
package com.capspay.service.projects.impl;

import java.math.BigDecimal;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.EorEmployeeEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectEmployeeEventProducerFPSProxy;
import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.eor.AgentMaintenanceDao;
import com.capspay.dao.setup.ContractDao;
import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dao.setup.ContractUnionScheduleDao;
import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dao.system.HireLocationDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.combo.*;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.capspay.dto.eor.ProjectEmployeeEventDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.client.Project;
import com.capspay.model.projects.*;
import com.capspay.model.setup.PaymentType;
import com.capspay.model.system.TimeCardType;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.timecard.TimecardGross;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.timecard.Expense;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectEmployeeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Service(value = "projectEmployeeService")
@Transactional
public class ProjectEmployeeServiceImpl extends ConcurrencyControllServiceUtility implements ProjectEmployeeService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeServiceImpl.class);

	@Autowired
	ProjectEmployeeDao projectEmployeeDao;

	@Autowired
	ClientEmployeeDao clientEmployeeDao;

	@Autowired
	ClientEmployeeService clientEmployeeService;

	@Autowired
	BatchDao batchDao;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	private ExpenseDao expenseDao;

	@Autowired
	HourTimecardController hourTimecardController;
	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	ContractUnionScheduleDao contractUnionScheduleDao;

	@Autowired
	ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao;

	@Autowired
	AgentMaintenanceDao agentMaintenanceDao;

	@Autowired
	HireLocationDao hireLocationDao;

	@Autowired
	ContractDao contractDao;

	@Autowired
	ContractUnionDao contractUnionDao;

	@Autowired
	CrewTimecardDao crewTimecardDao;


    @Autowired
    ProjectEmployeeEventProducerFPSProxy projectEmployeeEventProducerFPSProxy;

	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter, Integer isShowAllEmployees) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeList");
		try {
			StringBuilder filterParams = CommonUtil.getFilterParams(filter);
			List<ProjectEmployeeDto> projectEmployeeList = projectEmployeeDao.getProjectEmployeeList(projectId, page, startIndex, pageSize, sortColumn, sortDirection, filterParams.toString(), isShowAllEmployees);
			
					return projectEmployeeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeSearchByLookUp(Integer projectId, Integer clientEmployeeId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeSearchByLookUp");
		try {
			List<ProjectEmployeeDto> projectEmployeeSearchByLookUp = projectEmployeeDao.getProjectEmployeeSearchByLookUp(projectId, clientEmployeeId);
			return projectEmployeeSearchByLookUp;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeList");
		try {
			List<ProjectEmployeeExpenseDto> projectEmployeeExpenseList = projectEmployeeDao.getProjectEmployeeExpenseList(projectEmployeeId, contractUnionScheduleOccupationId);
			return projectEmployeeExpenseList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ProjectEmployeeExpenseDto saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpenseDto projectEmployeeExpenseDto) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> saveOrUpdateProjectEmployeeExpense");
		try {
			ProjectEmployeeExpense projectEmployeeExpense = new ProjectEmployeeExpense();
			// Concurrency Control
			if (projectEmployeeExpenseDto.getProjectEmployeeExpenseId() != null && projectEmployeeExpenseDto.getProjectEmployeeExpenseId() > 0) {
				projectEmployeeExpense = getEntityById(ProjectEmployeeExpense.class, projectEmployeeExpenseDto.getProjectEmployeeExpenseId());
				checkConcurrencyControl(projectEmployeeExpense.getUpdateCount(), projectEmployeeExpenseDto.getUpdateCount());
			}
			// Save/Update/Delete
			BeanUtils.copyProperties(projectEmployeeExpenseDto, projectEmployeeExpense);
			if (projectEmployeeExpenseDto.getProjectEmployeeExpenseId() == null || projectEmployeeExpenseDto.getProjectEmployeeExpenseId() < 1) {
				projectEmployeeExpense.setProjectEmployeeExpenseId(null);
				projectEmployeeExpense.setUpdateCount(0);
			} else {
				projectEmployeeExpense.setUpdateCount(projectEmployeeExpenseDto.getUpdateCount() + 1);
			}
			Integer duplicateExpenseId = projectEmployeeDao.checkExpenseExists(projectEmployeeExpenseDto.getProjectEmployeeId(), projectEmployeeExpenseDto.getExpenseDefinitionId(), projectEmployeeExpenseDto.getProjectEmployeeExpenseId());
			if(duplicateExpenseId != null && duplicateExpenseId > 0) {
				projectEmployeeExpenseDto.setUpdateCount(-2);
				projectEmployeeExpenseDto.setMessage("Cannot save expense - expense name has been used on another row");
				return projectEmployeeExpenseDto;
			}
			projectEmployeeExpense.setUpdateDatetime(new Date());
			projectEmployeeExpense = this.projectEmployeeDao.saveOrUpdateProjectEmployeeExpense(projectEmployeeExpense);
			BeanUtils.copyProperties(projectEmployeeExpense, projectEmployeeExpenseDto);
			return projectEmployeeExpenseDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeOccupationList");
		try {
			List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeDao.getProjectEmployeeOccupationList(projectEmployeeId);
			return projectEmployeeOccupationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ProjectEmployeeDto saveOrUpdateProjectEmployee(ProjectEmployeeDto projectEmployeeDto, Integer isExternalProjEmp) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> saveOrUpdateProjectEmployee"+projectEmployeeDto.getProjectEmployeeId()+" Client Id:"+projectEmployeeDto.getClientId()+" clientEmployeeId:"+projectEmployeeDto.getClientEmployeeId()+" Project Id:"+projectEmployeeDto.getProjectId()+" clientId"+projectEmployeeDto.getClientId());
		boolean isOccDeleted = false;
		int existingOcc = 0;
		String inUse = null;
		// Set true if already saved project employee do not have union and schedule details. This scenario occurs when copy batch from one project of one client
		// to another project of another client.
		boolean isEmptyProjEmpUnion = false;
		try {
			if (projectEmployeeDto.getDepartmentId() == null || projectEmployeeDto.getDepartmentId() < 1) {
				projectEmployeeDto.setDepartmentId(null);
			}
			ProjectEmployee projectEmployee = new ProjectEmployee();
			// Concurrency Control
			if (projectEmployeeDto.getProjectEmployeeId() != null && projectEmployeeDto.getProjectEmployeeId() > 0) {
				projectEmployee = getEntityById(ProjectEmployee.class, projectEmployeeDto.getProjectEmployeeId());
                projectEmployeeDto.setUpdateCount(CommonUtil.nullCheck(projectEmployeeDto.getUpdateCount()) == 0 ? projectEmployee.getUpdateCount() : projectEmployeeDto.getUpdateCount());
				if(projectEmployee.getUpdateCount() != null) {
					checkConcurrencyControl(projectEmployee.getUpdateCount(), projectEmployeeDto.getUpdateCount());
				}
			}
			
			if (projectEmployee != null && projectEmployee.getProjectEmployeeId() != null && projectEmployee.getProjectEmployeeId() > 0 
					&& projectEmployee.getContractUnionId() == null && projectEmployee.getContractUnionScheduleId() == null) {
				isEmptyProjEmpUnion = true;
			}
			if (CommonUtil.nullCheck(projectEmployeeDto.getDeleted()) == 1) {
				// To check employee in use or not
				 inUse = (String) this.projectEmployeeDao.checkEmployeeInUse(projectEmployeeDto.getProjectEmployeeId());
			}
			if (inUse != null && inUse.length() > 0) {
				if ((inUse.length() == 10) && (inUse.contains(ApplicationConstants.HYPHEN))) {
					if(isExternalProjEmp == 1){
						throw new Exception("Cannot delete employee - it has card-swipe punches on this date: " + inUse);
					}
					projectEmployeeDto.setUpdateCount(-6);
					projectEmployeeDto.setMessage("Cannot delete employee - it has card-swipe punches on this date: " + inUse);
					return projectEmployeeDto;
				} else {
					if(isExternalProjEmp == 1){
						throw new Exception("Cannot delete employee - it is in use in batch " + inUse);
					}
					projectEmployeeDto.setUpdateCount(-7);
					projectEmployeeDto.setMessage("Cannot delete employee - it is in use in batch " + inUse);
					return projectEmployeeDto;
				}
			} else {
				// Save/Update/Delete
				projectEmployeeDto.setHireLocationId((projectEmployeeDto.getHireLocationId() == null || projectEmployeeDto.getHireLocationId() == 0) ? null : projectEmployeeDto.getHireLocationId());
				projectEmployeeDto.setClientEmployeeId(CommonUtil.nullCheck(projectEmployeeDto.getClientEmployeeId()) > 0 ? projectEmployeeDto.getClientEmployeeId() : projectEmployee.getClientEmployeeId());
				BeanUtils.copyProperties(projectEmployeeDto, projectEmployee);

				Integer employeeId = null;
				ClientEmployeeDto clientEmployeeDto = new ClientEmployeeDto();
				if (projectEmployeeDto.getClientEmployeeId() != null) {
					employeeId = projectEmployeeDto.getClientEmployeeId();
				}
				/*----begin check for employee in different client----*/
				if (projectEmployeeDto.getProjectEmployeeId() == null || projectEmployeeDto.getProjectEmployeeId() < 1) {
					if (employeeId != null && employeeId > 0) {
						// if idEmployee is set, check that it is for the right client
						clientEmployeeDto = (ClientEmployeeDto) this.clientEmployeeDao.getOneEmEmployee(employeeId);
						
						if (clientEmployeeDto == null || clientEmployeeDto.getClientId() != projectEmployeeDto.getClientId()) {
							// emp not found, insert new em_employee
							employeeId = null;
						}
					}
				}
				// ----end check for employee in different client----

				if ((projectEmployeeDto.getProjectEmployeeId() == null || projectEmployeeDto.getProjectEmployeeId() < 1)) {
					// lookup client-emp key by name and SSN pass EorEmployeeId also
					ClientEmployeeDto existingClientEmployee =  
							clientEmployeeDao.getClientEmployeeByNameAndSsn(projectEmployeeDto.getClientId(), projectEmployeeDto.getSsn(), projectEmployeeDto.getFirstName(), projectEmployeeDto.getLastName(), 
									projectEmployeeDto.getProjectId(), projectEmployeeDto.getContractId(), projectEmployeeDto.getContractUnionId(), projectEmployeeDto.getContractUnionScheduleId(), projectEmployeeDto.getEorEmployeeId());
			
					if (existingClientEmployee != null && existingClientEmployee.getClientEmployeeId() > 0) {
						// if we found an employee-id, use it
						projectEmployee.setClientEmployeeId(existingClientEmployee.getClientEmployeeId());
						if (existingClientEmployee.getProjectEmployeeId() != null) {
							if(isExternalProjEmp == 1){
								throw new Exception("Error: This project employee already exists as: " + projectEmployeeDto.getLastName() + ApplicationConstants.EMPTY_STRING + projectEmployeeDto.getFirstName());
							}
							projectEmployeeDto.setProjectEmployeeId(existingClientEmployee.getProjectEmployeeId());
							projectEmployeeDto.setMessage("Error: That project employee already exists as: " + projectEmployeeDto.getFirstName() + ApplicationConstants.EMPTY_STRING + projectEmployeeDto.getLastName());
							projectEmployeeDto.setUpdateCount(-5);
							return projectEmployeeDto;
						}
						
						employeeId = existingClientEmployee.getClientEmployeeId();
						// check for eor employee
						if (existingClientEmployee.getEorEmployeeId() == null || existingClientEmployee.getEorEmployeeId() == 0) {
							// Find EOR Employee 
							List<Integer> eorEmployeeList = clientEmployeeDao.getEorEmployeeBySsn(existingClientEmployee.getEorId(), projectEmployeeDto.getFirstName(), projectEmployeeDto.getLastName(), projectEmployeeDto.getSsn());
							if (eorEmployeeList != null && eorEmployeeList.size() == 1) {
								// Not multiple EOR Employee
								clientEmployeeDto.setEorEmployeeId(eorEmployeeList.get(0));
								projectEmployeeDto.setEorEmployeeId(eorEmployeeList.get(0));
								
								clientEmployeeDao.updateClientEmployeeById(existingClientEmployee.getClientEmployeeId(), eorEmployeeList.get(0));
							}
						}
					} else {
						// try to insert using name & SSN
						employeeId = null;
						clientEmployeeDto.setLastName(projectEmployeeDto.getLastName());
						clientEmployeeDto.setFirstName(projectEmployeeDto.getFirstName());
						clientEmployeeDto.setSscn(CommonUtil.encryptData(projectEmployeeDto.getSsn()));
						if (projectEmployeeDto.getEorEmployeeId() != null && projectEmployeeDto.getEorEmployeeId() > 0) {
							clientEmployeeDto.setEorEmployeeId(projectEmployeeDto.getEorEmployeeId());
						}
						if (projectEmployeeDto.getEmployeeTypeId() != null && projectEmployeeDto.getEmployeeTypeId() == 2) {
							clientEmployeeDto.setIsCorpInd(1);
						} else {
							clientEmployeeDto.setIsCorpInd(0);
						}
						clientEmployeeDto.setSutaState("CA");
						clientEmployeeDto.setWorkersCompTypeCode(projectEmployeeDto.getWorkersCompensationType());
						clientEmployeeDto.setClientId(projectEmployeeDto.getClientId());
						clientEmployeeDto.setAmEmployeeNumber(CommonUtil.encryptData(projectEmployeeDto.getSsn()));
						clientEmployeeDto.setUpdateUser(projectEmployeeDto.getUpdateUser());
						clientEmployeeDto.setDeleted(0);
						
						ClientEmployeeDto duplicateClientEmployee = this.clientEmployeeDao.checkForExistingEmployee(projectEmployeeDto.getClientId(), projectEmployeeDto.getSsn(), projectEmployeeDto.getEorEmployeeId());
						
						if (duplicateClientEmployee == null || StringUtils.isBlank(duplicateClientEmployee.getFirstName()) 
								|| (duplicateClientEmployee.getFirstName().equalsIgnoreCase(clientEmployeeDto.getFirstName()))
										&& duplicateClientEmployee.getLastName().equalsIgnoreCase(clientEmployeeDto.getLastName())) {
							
							if (duplicateClientEmployee != null && (duplicateClientEmployee.getEorEmployeeId() == null || duplicateClientEmployee.getEorEmployeeId() <= 0)) {
								// Find EOR Employee 
								List<Integer> eorEmployeeList = clientEmployeeDao.getEorEmployeeBySsn(duplicateClientEmployee.getEorId(), clientEmployeeDto.getFirstName(), clientEmployeeDto.getLastName(), projectEmployeeDto.getSsn());
								
								if (eorEmployeeList != null && eorEmployeeList.size() == 1) {
									// Not multiple EOR Employee
									clientEmployeeDto.setEorEmployeeId(eorEmployeeList.get(0));
									projectEmployeeDto.setEorEmployeeId(eorEmployeeList.get(0));
									
									clientEmployeeDao.updateClientEmployeeById(duplicateClientEmployee.getClientEmployeeId(), eorEmployeeList.get(0));
								}
							}
							
							// Create client employee
							if (duplicateClientEmployee == null || duplicateClientEmployee.getClientEmployeeId() == null || duplicateClientEmployee.getClientEmployeeId() == 0) {
								
								// Check whether EOR employee Exists
								if (clientEmployeeDto.getEorEmployeeId() == null || clientEmployeeDto.getEorEmployeeId() <= 0) {
									List<Integer> eorEmployeeList = clientEmployeeDao.getEorEmployeeBySsn(projectEmployeeDto.getEorId(), clientEmployeeDto.getFirstName(), clientEmployeeDto.getLastName(), projectEmployeeDto.getSsn());
									
									if (eorEmployeeList != null && eorEmployeeList.size() == 1) {
										// Not multiple EOR Employee
										clientEmployeeDto.setEorEmployeeId(eorEmployeeList.get(0));
										projectEmployeeDto.setEorEmployeeId(eorEmployeeList.get(0));
									}
								}
								
								clientEmployeeDto = this.clientEmployeeService.saveOrUpdateClientEmployee(clientEmployeeDto);
								if (clientEmployeeDto.getClientEmployeeId() > 0) {
									employeeId = clientEmployeeDto.getClientEmployeeId();
									projectEmployee.setClientEmployeeId(employeeId);
									/*Map<String, Object> input = new HashMap<String, Object>();
									input.put("client_employee_id", clientEmployeeDto.getClientEmployeeId().longValue());
									input.put("userId", clientEmployeeDto.getUpdateUser());
									input.put("action", "Update");
									CompletableFuture.runAsync(() -> {
										try {
											payrollModificationsNotifierDao.payrollModificationsNotifier(input);
										} catch (Exception e) {
											logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
										}
									});*/
								}
							} else {
								projectEmployee.setClientEmployeeId(duplicateClientEmployee.getClientEmployeeId());
								employeeId = duplicateClientEmployee.getClientEmployeeId();
							}
							
						} else {
							if(isExternalProjEmp == 1){
								throw new Exception("Error: This SSN |" +projectEmployeeDto.getSsn().replace(projectEmployeeDto.getSsn().substring(0, 5), "XXX-XX-") + "| is already assigned to LastName : " + duplicateClientEmployee.getLastName() + "| and FirstName : " + duplicateClientEmployee.getFirstName());
							}
							projectEmployeeDto.setUpdateCount(-1);
							projectEmployeeDto.setMessage("Error: That SSN is already assigned to " + duplicateClientEmployee.getLastName() + " " + duplicateClientEmployee.getFirstName());
							employeeId = null;
							return projectEmployeeDto;
						}
					}
				}

				if (employeeId == null || employeeId <= 0) {
					// client Employee
					if(isExternalProjEmp == 1){
						throw new Exception("Employee not found");
					}
					projectEmployeeDto.setUpdateCount(-2);
					projectEmployeeDto.setMessage("Employee not found");
					return projectEmployeeDto;
				} else {
					projectEmployeeDto.setClientEmployeeId(employeeId);
					// save or update Project Employee
					if (projectEmployeeDto.getProjectEmployeeId() == null || projectEmployeeDto.getProjectEmployeeId() < 1) {
						String name = (String) this.projectEmployeeDao.checkProjectEmployeeExists(
								projectEmployeeDto.getProjectId(), projectEmployeeDto.getClientEmployeeId(),
								projectEmployeeDto.getContractId(), projectEmployeeDto.getContractUnionId(),
								projectEmployeeDto.getContractUnionScheduleId(),
								projectEmployeeDto.getWorkersCompensationType());
						if ((name == null) || (name.length() == 0)) {
							// insert row
							projectEmployee.setProjectEmployeeId(null);
							projectEmployee.setUpdateCount(0);
							projectEmployee.setDeleted(0);
							projectEmployee.setUpdateDatetime(new Date());
							
							if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
								projectEmployee.setHireLocationId(null);
							}
							/*if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
								projectEmployee.setDepartmentId(null);
							}*/
							projectEmployee.setSource(isExternalProjEmp == 0 ? ApplicationConstants.PROJEMP : projectEmployeeDto.getSource());
							projectEmployee = this.projectEmployeeDao.saveOrUpdateProjectEmployee(projectEmployee);
							/*if (projectEmployee.getProjectEmployeeId() > 0) {
								projectEmployeeDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
							}
							BeanUtils.copyProperties(projectEmployee, projectEmployeeDto);*/
						} else {
							if(isExternalProjEmp == 1){
								throw new Exception("Error: The project employee with SSN : "+projectEmployeeDto.getSsn().replace(projectEmployeeDto.getSsn().substring(0, 5), "XXX-XX-") +",already exists as: " + name);
							}
							projectEmployeeDto.setUpdateCount(-5);
							projectEmployeeDto.setMessage("Error: That project employee already exists as: " + name);
							return projectEmployeeDto;
						}
					} else {
						// update or delete row
						boolean okToUpdate = true;
						
						if (okToUpdate) {
							if (CommonUtil.nullCheck(projectEmployeeDto.getDeleted()) == 1) {
								this.projectEmployeeDao.deleteEmProjectEmployeeByPrimaryKey(projectEmployeeDto.getProjectEmployeeId(), projectEmployeeDto.getUpdateUser());
							} else {
								projectEmployee.setUpdateCount(CommonUtil.nullCheck(projectEmployeeDto.getUpdateCount()) + 1);
								projectEmployee.setUpdateDatetime(new Date());
								if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
									projectEmployee.setHireLocationId(null);
								}
								/*if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
									projectEmployee.setDepartmentId(null);
								}*/
								projectEmployee.setSource(isExternalProjEmp == 0 ? ApplicationConstants.PROJEMP : projectEmployeeDto.getSource());
								projectEmployee = this.projectEmployeeDao.saveOrUpdateProjectEmployee(projectEmployee);
							}
						}
					}
					BeanUtils.copyProperties(projectEmployee, projectEmployeeDto);

					if (projectEmployeeDto.getDeleted() != 1) {
						if (projectEmployeeDto.getProjectEmployeeOccupationDtoList() != null && !projectEmployeeDto.getProjectEmployeeOccupationDtoList().isEmpty()) {
							for (ProjectEmployeeOccupationDto occupationDto : projectEmployeeDto.getProjectEmployeeOccupationDtoList()) {
								ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
								if (CommonUtil.nullCheck(occupationDto.getDeleted()) == 1) {
									isOccDeleted = true;
								}
								BeanUtils.copyProperties(occupationDto, projectEmployeeOccupation);
								if ((occupationDto.getContractUnionScheduleOccupationId() != null || occupationDto.getContractUnionScheduleOccupationId() > 0) && !isOccDeleted) {
									projectEmployeeOccupation.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());
									existingOcc = (Integer) this.projectEmployeeDao.CheckIsExistingOccupation(projectEmployeeDto.getProjectEmployeeId(), occupationDto.getContractUnionScheduleOccupationId(), occupationDto.getOccupationId());
								}
								if (existingOcc > 0) {
									if(isExternalProjEmp == 1){
										throw new Exception("You cannot select a duplicate occupation");
									}
									projectEmployeeDto.setUpdateCount(-7);
									projectEmployeeDto.setMessage("You cannot select a duplicate occupation");
									return projectEmployeeDto;
								}

								if (CommonUtil.nullCheck(occupationDto.getOccupationId()) < 1 && existingOcc <= 0) {
									// insert occupation
									projectEmployeeOccupation.setOccupationId(null);
									projectEmployeeOccupation.setDeleted(0);
									projectEmployeeOccupation.setUpdateCount(0);
									projectEmployeeOccupation.setUpdateDatetime(new Date());
									projectEmployeeOccupation.setUpdateUser(projectEmployeeDto.getUpdateUser());
									projectEmployeeOccupation.setEffectiveDate(DateUtil.getCurrentDate());
									projectEmployeeOccupation = this.projectEmployeeDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);

									BeanUtils.copyProperties(projectEmployeeOccupation, occupationDto);
								} else {
									// update or delete occupation
									boolean okToUpdate = true;
									if (CommonUtil.nullCheck(occupationDto.getDeleted()) == 1) {
										String inOccupationUse = (String) this.projectEmployeeDao.checkOccupationInUse(projectEmployeeDto.getProjectEmployeeId(), occupationDto.getOccupationId());
										if ((inOccupationUse == null) || (inOccupationUse.length() == 0)) {
											okToUpdate = true;
										} else {
											if(isExternalProjEmp == 1){
												throw new Exception("Occupation not deleted - it is in use in batch " + inOccupationUse);
											}
											projectEmployeeDto.setUpdateCount(-8);
											projectEmployeeDto.setMessage("Occupation not deleted - it is in use in batch " + inOccupationUse);
											okToUpdate = false;
											return projectEmployeeDto;
										}
									}
									if (okToUpdate) {
										projectEmployeeOccupation.setUpdateCount(CommonUtil.nullCheck(occupationDto.getUpdateCount()) + 1);
										projectEmployeeOccupation.setUpdateDatetime(new Date());
										projectEmployeeOccupation.setUpdateUser(projectEmployeeDto.getUpdateUser());
										projectEmployeeOccupation.setEffectiveDate(DateUtil.getCurrentDate());
										projectEmployeeOccupation = this.projectEmployeeDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
										BeanUtils.copyProperties(projectEmployeeOccupation, occupationDto);
									}
								}
							}
						}
					}
				}
			}
			
			// Create new / Update timecard
			if (projectEmployeeDto.getBatchId() != null && projectEmployeeDto.getBatchId() > 0 && projectEmployeeDto.getDeleted() == 0 && isExternalProjEmp == 0) {
				List<TimecardExpenseDataDto> timecardDataList = new ArrayList<TimecardExpenseDataDto>();
				timecardDataList = projectEmployeeDao.getTimecardsWithProjectEmployeeId(projectEmployeeDto.getBatchId(), projectEmployeeDto.getProjectEmployeeId());
				
				if (timecardDataList != null && !timecardDataList.isEmpty()) {
//					projectEmployeeDto.setIsTimecardFound(1);
					for (TimecardExpenseDataDto timecardExpenseData : timecardDataList) {
						if ((isEmptyProjEmpUnion && timecardExpenseData.getOccupationId() == null)  // Update saved timecard with new occupation details.
								|| timecardExpenseData.getTimecardTypeId() == projectEmployeeDto.getTimecardTypeId()) {
							projectEmployeeDto.setTimecardHeaderId(timecardExpenseData.getTimecardHeaderId());
							projectEmployeeDto.setTotalGross(timecardExpenseData.getTotalGross());
							projectEmployeeDto.setTotalExpenses(timecardExpenseData.getTotalExpenses());
							saveOrUpdateExternalTimecardHeader(projectEmployeeDto);
						}else {
							projectEmployeeDto.setTimecardHeaderId(timecardExpenseData.getTimecardHeaderId());
							projectEmployeeDto.setTimecardTypeId(timecardExpenseData.getTimecardTypeId());
							projectEmployeeDto.setTotalGross(timecardExpenseData.getTotalGross());
							projectEmployeeDto.setTotalExpenses(timecardExpenseData.getTotalExpenses());
							saveOrUpdateExternalTimecardHeader(projectEmployeeDto);
						}
					}
					saveOrUpdateExternalTimecardHeader(projectEmployeeDto);
				} else {
					saveOrUpdateExternalTimecardHeader(projectEmployeeDto);
				}
				
			}
            projectEmployeeEventProducerFPSProxy.sendEvent(new ProjectEmployeeEventDto(projectEmployeeDto.getEorEmployeeId(), projectEmployeeDto.getProjectId()), ActionType.UPDATE);

            return projectEmployeeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Transactional (propagation = Propagation.REQUIRES_NEW)
	private void saveOrUpdateExternalTimecardHeader(ProjectEmployeeDto projectEmployeeDto) {
		logger.info("ProjectEmployeeServiceImpl -> saveOrUpdateExternalTimecardHeader");
		try {
			if (projectEmployeeDto.getBatchId() != null) {
				
				// Read Batch details
				Batch batch = getEntityById(Batch.class, projectEmployeeDto.getBatchId());
				
				if (batch != null && batch.getBatchStatus().equalsIgnoreCase("Open")) {
					
					List<ProjectEmployeeExpenseDto> projectEmployeeExpenseList = projectEmployeeDao.getProjectEmployeeExpenseList(projectEmployeeDto.getProjectEmployeeId(), projectEmployeeDto.getContractUnionScheduleOccupationId());
					//BigDecimal totalExpenses = BigDecimal.ZERO;
					
					if (projectEmployeeExpenseList != null && !projectEmployeeExpenseList.isEmpty()) {
						// get expense total
						for (ProjectEmployeeExpenseDto projectEmployeeExpenseDto : projectEmployeeExpenseList) {
							
							projectEmployeeDto.setTotalExpenses(projectEmployeeDto.getTotalExpenses().add(projectEmployeeExpenseDto.getExpenseTaxable()));
							//totalExpenses = totalExpenses.add(projectEmployeeExpenseDto.getExpenseTaxable());
						}
					}
					
					TimecardHeader timecardHeader = new TimecardHeader();
					timecardHeader.setBatchId(projectEmployeeDto.getBatchId());
					timecardHeader.setCreatedBy(projectEmployeeDto.getUpdateUser());
					ClientEmployee clientEmployee = getEntityById(ClientEmployee.class, projectEmployeeDto.getClientEmployeeId());
					timecardHeader.setEorEmployeeId(clientEmployee.getEorEmployeeId());
					timecardHeader.setHireLocationId(projectEmployeeDto.getHireLocationId() == null || projectEmployeeDto.getHireLocationId() == 0 ? null : projectEmployeeDto.getHireLocationId());
					timecardHeader.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());
					timecardHeader.setTimecardTypeId(projectEmployeeDto.getTimecardTypeId()); 
					timecardHeader.setLocationId(batch.getLocationId());
					timecardHeader.setProjectLocationId(batch.getProjectLocationId());
					timecardHeader.setClientProductionJobNumberId(batch.getClientProductionJobNumberId() == null || batch.getClientProductionJobNumberId() == 0 ? null : batch.getClientProductionJobNumberId());
					timecardHeader.setIsCfwtExempt(batch.getIsCfwtExempt());
					timecardHeader.setIsPayPremiumOT(projectEmployeeDto.getIsPayPremiumOT());
					timecardHeader.setStartOfWeek(batch.getWorkStartDate());
					timecardHeader.setContractId(projectEmployeeDto.getContractId());
					timecardHeader.setTotalExpenses(projectEmployeeDto.getTotalExpenses());
					timecardHeader.setIsSickTimeAccrual(projectEmployeeDto.getIsSickTimeAccrual());
					Integer isStandardTime = batchDao.getIsStandardTimeDataFromBatch(batch.getBatchId());
					timecardHeader.setIsStandardTime(isStandardTime);
					if (projectEmployeeDto.getTimecardHeaderId() != null) {
						timecardHeader.setTimecardHeaderId(projectEmployeeDto.getTimecardHeaderId());
					}
					
					if (projectEmployeeDto.getProjectEmployeeOccupationDtoList() != null && !projectEmployeeDto.getProjectEmployeeOccupationDtoList().isEmpty()) {
						
						for (ProjectEmployeeOccupationDto occupationDto : projectEmployeeDto.getProjectEmployeeOccupationDtoList()) {
							
							if (projectEmployeeDto.getContractUnionScheduleOccupationId() != null && occupationDto.getContractUnionScheduleOccupationId() != null
									&& occupationDto.getContractUnionScheduleOccupationId().equals(projectEmployeeDto.getContractUnionScheduleOccupationId())) {
								ContractUnion contractUnion = getEntityById(ContractUnion.class, projectEmployeeDto.getContractUnionId());
								timecardHeader.setGuaranteeDays(occupationDto.getGuaranteeDays());
								timecardHeader.setGuaranteeHours(occupationDto.getGuaranteeHours());
								timecardHeader.setHourlyPayRate(occupationDto.getHourlyPayRate());
								timecardHeader.setHourlyOTRate(occupationDto.getHourlyOTRate());
								timecardHeader.setOccupationId(occupationDto.getOccupationId());
								timecardHeader.setOtPremiumBasedOn(occupationDto.getPayPremiumOTBasedOn());
								timecardHeader.setUnionLocalId(contractUnion.getUnionLocalId());
								timecardHeader.setPayRate(occupationDto.getPayRate());
								timecardHeader.setRateUnit(occupationDto.getRateUnits());
							}
						}
					}
					
					timecardHeader.setUpdateDatetime(new Date());
					timecardHeader.setTotalGross(projectEmployeeDto.getTotalGross());
					timecardHeader.setUpdateUser(projectEmployeeDto.getUpdateUser());
					timecardHeader.setUpdateCount(0);
					timecardHeader.setDeleted(0);
					timecardHeader.setIsFlagged(0);

					if (projectEmployeeDto.getTimecardHeaderId() != null) {
						TimecardHeader tcHeader = getEntityById(TimecardHeader.class, projectEmployeeDto.getTimecardHeaderId());
						if (tcHeader.getPaidGross() != null) {
							timecardHeader.setPaidGross(tcHeader.getPaidGross());
						}
						if (tcHeader.getCalcError() != null) {
							timecardHeader.setCalcError(tcHeader.getCalcError());
						}
					}

					if (timecardHeader.getTimecardHeaderId() == null || timecardHeader.getTimecardHeaderId() == 0) {
						timecardHeader.setTimecardHeaderId(null);
					}
					if (timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0) {
						timecardHeader.setClientProductionJobNumberId(null);
					}
					if (timecardHeader.getContractId() == null || timecardHeader.getContractId() == 0) {
						timecardHeader.setContractId(null);
					}
					if (timecardHeader.getLocationId() == null || timecardHeader.getLocationId() == 0) {
						timecardHeader.setLocationId(null);
					}
					if (timecardHeader.getOccupationId() == null || timecardHeader.getOccupationId() == 0) {
						timecardHeader.setOccupationId(null);
					}
					if (timecardHeader.getProjectEmployeeId() == null || timecardHeader.getProjectEmployeeId() == 0) {
						timecardHeader.setProjectEmployeeId(null);
					}
					if (timecardHeader.getProjectLocationId() == null || timecardHeader.getProjectLocationId() == 0) {
						timecardHeader.setProjectLocationId(null);
					}
					if (timecardHeader.getUnionLocalId() == null || timecardHeader.getUnionLocalId() == 0) {
						timecardHeader.setUnionLocalId(null);
					}
					if (timecardHeader.getBatchId() == null || timecardHeader.getBatchId() == 0) {
						timecardHeader.setBatchId(null);
					}
					if (timecardHeader.getEorEmployeeId() == null || timecardHeader.getEorEmployeeId() == 0) {
						timecardHeader.setEorEmployeeId(null);
					}
					if (timecardHeader.getPrevTypeCardTypeId() == null || timecardHeader.getPrevTypeCardTypeId() == 0) {
						timecardHeader.setPrevTypeCardTypeId(null);
					}
					if (timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0) {
						timecardHeader.setTimecardHeaderAdjustedFromId(null);
					}
					if (timecardHeader.getTimecardTypeId() == null || timecardHeader.getTimecardTypeId() == 0) {
						timecardHeader.setTimecardTypeId(null);
					}
					timecardHeader.setSource("PROJEMP");
					timecardHeader.setCreateDatetime(new Date());
					List<BatchGrossDefaultHeaderDto> batchGrossDefaultHeaderList = batchDao.getBatchGrossDefaultList(projectEmployeeDto.getBatchId());
					TimeCardType timeCardType = getEntityById(TimeCardType.class, timecardHeader.getTimecardTypeId());
					if(timeCardType != null && "HRC".equals(timeCardType.getTimeCardType()) && batchGrossDefaultHeaderList != null && !batchGrossDefaultHeaderList.isEmpty()) {
						timecardHeader.setIsBatchDefault(1);
					}

					timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
					List<GrossDto> grossList = crewTimecardDao.getTimecardGrossList(timecardHeader.getTimecardHeaderId());

					if (grossList != null && !grossList.isEmpty()) {
						for (GrossDto grossDto : grossList) {
							TimecardGross timecardGross = new TimecardGross();
							timecardGross = getEntityById(TimecardGross.class, grossDto.getTimecardGrossId());
							List<ContractUnionComboDto> contractUnionComboListByContractId = contractUnionDao.getContractUnionComboListByContractId(timecardHeader.getContractId());
							for (ContractUnionComboDto contractUnionComboDto : contractUnionComboListByContractId) {
								if (contractUnionComboDto.getUnionLocalId().equals(timecardHeader.getUnionLocalId())) {
									contractUnionComboListByContractId.clear();
									contractUnionComboListByContractId.add(contractUnionComboDto);
									break;
								}
							}
							timecardGross.setUnionId(contractUnionComboListByContractId.get(0).getUnionId());
							timecardGross.setUnionLocalId(timecardHeader.getUnionLocalId());
							timecardGross.setOccupationId(timecardHeader.getOccupationId());
							timecardGross.setContractUnionScheduleOccupationId(projectEmployeeDto.getContractUnionScheduleOccupationId());
						}
					}
					Integer bDefaultHasWorkedHours = 0;
					if (batchGrossDefaultHeaderList != null && !batchGrossDefaultHeaderList.isEmpty()) {
						for (BatchGrossDefaultHeaderDto batchGrossDefaultHeaderDto : batchGrossDefaultHeaderList) {
							PaymentType paymentType = getEntityById(PaymentType.class, batchGrossDefaultHeaderDto.getPaymentTypeId());
							if (paymentType.getIsWorkedHours() == 1) {
								bDefaultHasWorkedHours = 1;
							}
						}
					}
					if (bDefaultHasWorkedHours != 1 && "HRC".equals(timeCardType.getTimeCardType()) && timecardHeader.getIsBatchDefault() == 1) {
						TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
						timecardPaidGrossHeaderDto.setBatchId(timecardHeader.getBatchId());
						timecardPaidGrossHeaderDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
						timecardPaidGrossHeaderDto.setPaidGross(BigDecimal.ZERO);
						timecardPaidGrossHeaderDto.setUpdateUser(projectEmployeeDto.getUpdateUser());
						timecardPaidGrossHeaderDto.setUpdateCount(0);
						timecardPaidGrossHeaderDto.setEorId(projectEmployeeDto.getEorId());
						hourTimecardController.updateTimeCardPaidGrosses(timecardPaidGrossHeaderDto, true);
					}
					HourTimecardDto hourTimecardDto = new HourTimecardDto();
					BeanUtils.copyProperties(timecardHeader, hourTimecardDto);

					// save TC expenses from project Employee
					if (timecardHeader.getTimecardHeaderId() != null && timecardHeader.getTimecardHeaderId() > 0) {
						projectEmployeeDao.deleteExistTimecardExpenses(timecardHeader.getTimecardHeaderId(), timecardHeader.getUpdateUser());
						if (projectEmployeeExpenseList != null && !projectEmployeeExpenseList.isEmpty()) {

							for (ProjectEmployeeExpenseDto projectEmployeeExpenseDto : projectEmployeeExpenseList) {
								
								ExpenseDto timecardExpenseDto = new ExpenseDto();
								BeanUtils.copyProperties(projectEmployeeExpenseDto, timecardExpenseDto);
								timecardExpenseDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
								timecardExpenseDto.setExpenseDate(timecardHeader.getStartOfWeek());
								timecardExpenseDto.setLocationId(timecardHeader.getLocationId());
								timecardExpenseDto.setUpdateCount(0);
								timecardExpenseDto.setUpdateUser(timecardHeader.getUpdateUser());
								timecardExpenseDto.setProjectLocationId(timecardHeader.getProjectLocationId());
								saveNewTimecardExpense(timecardExpenseDto);
							}
						}
					}
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	private void saveNewTimecardExpense(ExpenseDto timecardExpenseDto) {
		logger.info("ProjectEmployeeServiceImpl -> saveNewTimecardExpense");
		Expense timecardExpense = new Expense();
		BeanUtils.copyProperties(timecardExpenseDto, timecardExpense);
		timecardExpense.setUpdateDatetime(new Date());
		
		/*timecardExpense.setTk1Value(StringUtils.isBlank(timecardExpenseDto.getTk1Value()) ? null : timecardExpenseDto.getTk1Value());
		timecardExpense.setTk2Value(StringUtils.isBlank(timecardExpenseDto.getTk2Value()) ? null : timecardExpenseDto.getTk2Value());
		timecardExpense.setTk3Value(StringUtils.isBlank(timecardExpenseDto.getTk3Value()) ? null : timecardExpenseDto.getTk3Value());
		timecardExpense.setTk4Value(StringUtils.isBlank(timecardExpenseDto.getTk4Value()) ? null : timecardExpenseDto.getTk4Value());
		timecardExpense.setTk5Value(StringUtils.isBlank(timecardExpenseDto.getTk5Value()) ? null : timecardExpenseDto.getTk5Value());
		timecardExpense.setTk6Value(StringUtils.isBlank(timecardExpenseDto.getTk6Value()) ? null : timecardExpenseDto.getTk6Value());
		timecardExpense.setTk7Value(StringUtils.isBlank(timecardExpenseDto.getTk7Value()) ? null : timecardExpenseDto.getTk7Value());
		timecardExpense.setTk8Value(StringUtils.isBlank(timecardExpenseDto.getTk8Value()) ? null : timecardExpenseDto.getTk8Value());
		timecardExpense.setTk9Value(StringUtils.isBlank(timecardExpenseDto.getTk9Value()) ? null : timecardExpenseDto.getTk9Value());
		timecardExpense.setTk10Value(StringUtils.isBlank(timecardExpenseDto.getTk10Value()) ? null : timecardExpenseDto.getTk10Value());*/
		
		if (timecardExpense.getClientProdJobNumberId() == null || timecardExpense.getClientProdJobNumberId() == 0) {
			timecardExpense.setClientProdJobNumberId(null);
		}
		if (timecardExpense.getLocationId() == null || timecardExpense.getLocationId() == 0) {
			timecardExpense.setLocationId(null);
		}
		if (timecardExpense.getProjectLocationId() == null || timecardExpense.getProjectLocationId() == 0) {
			timecardExpense.setProjectLocationId(null);
		}
		if (timecardExpense.getPayTypeId() == null || timecardExpense.getProjectLocationId() == 0) {
			timecardExpense.setPayTypeId(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk1Value())) {
			timecardExpense.setTk1Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk2Value())) {
			timecardExpense.setTk2Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk3Value())) {
			timecardExpense.setTk3Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk4Value())) {
			timecardExpense.setTk4Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk5Value())) {
			timecardExpense.setTk5Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk6Value())) {
			timecardExpense.setTk6Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk7Value())) {
			timecardExpense.setTk7Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk8Value())) {
			timecardExpense.setTk8Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk9Value())) {
			timecardExpense.setTk9Value(null);
		}
		if (StringUtils.isBlank(timecardExpenseDto.getTk10Value())) {
			timecardExpense.setTk10Value(null);
		}
		expenseDao.saveOrUpdateExpense(timecardExpense);
	}
	
	@Override
	public List<ExpenseOccupationComboDto> getExpenseOccupationComboList(Integer projectEmployeeId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getExpenseOccupationComboList");
		try {
			return projectEmployeeDao.getExpenseOccupationComboList(projectEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ProjectEmployeeDto createOrUpdateTimeCardFromProjEmployee(ProjectEmployeeDto projectEmployee) {
		boolean isEmptyProjEmpUnion = false;

		if (projectEmployee != null && projectEmployee.getProjectEmployeeId() != null && projectEmployee.getProjectEmployeeId() > 0
				&& projectEmployee.getContractUnionId() == null && projectEmployee.getContractUnionScheduleId() == null) {
			isEmptyProjEmpUnion = true;
		}
		if (projectEmployee.getBatchId() != null && projectEmployee.getBatchId() > 0 && projectEmployee.getDeleted() == 0) {
			List<TimecardExpenseDataDto> timecardDataList = new ArrayList<TimecardExpenseDataDto>();
			timecardDataList = projectEmployeeDao.getTimecardsWithProjectEmployeeId(projectEmployee.getBatchId(), projectEmployee.getProjectEmployeeId());

			if (timecardDataList != null && !timecardDataList.isEmpty()) {
				projectEmployee.setIsTimecardFound(1);
				for (TimecardExpenseDataDto timecardExpenseData : timecardDataList) {
					if ((isEmptyProjEmpUnion && timecardExpenseData.getOccupationId() == null)  // Update saved timecard with new occupation details.
							|| timecardExpenseData.getTimecardTypeId() == projectEmployee.getTimecardTypeId()) {
						projectEmployee.setTimecardHeaderId(timecardExpenseData.getTimecardHeaderId());
						projectEmployee.setTotalGross(timecardExpenseData.getTotalGross());
						projectEmployee.setTotalExpenses(timecardExpenseData.getTotalExpenses());
						saveOrUpdateExternalTimecardHeader(projectEmployee);
					}
				}
			} else {
				saveOrUpdateExternalTimecardHeader(projectEmployee);
			}
		}
		return projectEmployee;
	}

	public void setProjectEmployeeDao(ProjectEmployeeDao projectEmployeeDao) {
		this.projectEmployeeDao = projectEmployeeDao;
	}

	public void setClientEmployeeDao(ClientEmployeeDao clientEmployeeDao) {
		this.clientEmployeeDao = clientEmployeeDao;
	}

	@Override
	public void validateProjectEmployeeDetails(ProjectEmployeeDto projectEmployeeDto) throws Exception {
		if (CommonUtil.nullCheck(projectEmployeeDto.getLastName()).isEmpty()) {
			throw new Exception("LastName is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getFirstName()).isEmpty()) {
			throw new Exception("firstName is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getClientId()) == 0) {
			throw new Exception("ClientId is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getProjectId()) == 0) {
			throw new Exception("ProjectId is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getEorId()) == 0) {
			throw new Exception("EorId is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getContractId()) == 0) {
			throw new Exception("ContractId is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getContractUnionId()) == 0) {
			throw new Exception("ContractUnionId is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getContractUnionScheduleId()) == 0) {
			throw new Exception("ContractUnionScheduleId is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getSource()).isEmpty()) {
			throw new Exception("Source is required");
		} else if (CommonUtil.nullCheck(projectEmployeeDto.getUpdateUser()) == 0) {
			throw new Exception("UpdateUser is required");
		}
		// Get project details
		Project project = getEntityById(Project.class, projectEmployeeDto.getProjectId());
		if (project == null) {
			throw new Exception("Project is not found for the given ProjectId - " + projectEmployeeDto.getProjectId());
		}
		// Validating contractId, contractUnionId and contractUnionScheduleId details
		ContractUnionScheduleComboDto contractUnionScheduleData = new ContractUnionScheduleComboDto();
		ContractComboDto contractDetailData = new ContractComboDto();
		List<ContractComboDto> contractList = contractDao.getContractComboListForClient(projectEmployeeDto.getClientId(), null, projectEmployeeDto.getProjectId());
		if (contractList != null && !contractList.isEmpty()) {
			Integer contractId = contractList.stream().anyMatch(e -> e.getContractId().equals(projectEmployeeDto.getContractId())) ? projectEmployeeDto.getContractId() : null;
			if (contractId == null) {
				throw new Exception("ContractId is not valid for the given ClientId - " + projectEmployeeDto.getClientId() +" | and ProjectId - " + projectEmployeeDto.getProjectId());
			} else {
				contractDetailData = contractList.stream().filter(e -> e.getContractId().equals(contractId)).findFirst().get();
				List<ContractUnionComboDto> contractUionList = contractUnionDao.getMissingContractUnionComboListByContractId(contractId);
				Integer contractUnionId = contractUionList.stream().anyMatch(e -> e.getContractUnionId().equals(projectEmployeeDto.getContractUnionId())) ? projectEmployeeDto.getContractUnionId() : null;
				if (contractUnionId == null) {
					throw new Exception("ContractUnionId is not valid for the given ContractId - " + projectEmployeeDto.getContractId());
				} else {
					List<ContractUnionScheduleComboDto> contractUnionScheduleList =	contractUnionScheduleDao.getContractUnionScheduleComboListByUnionId(contractUnionId);
					Integer contractUnionScheduleId = contractUnionScheduleList.stream().anyMatch(e -> e.getContractUnionScheduleId().equals(projectEmployeeDto.getContractUnionScheduleId())) ? projectEmployeeDto.getContractUnionScheduleId() : null;
					if (contractUnionScheduleId == null) {
						throw new Exception("ContractUnionScheduleId is not valid for the given ContractUnionId - " + projectEmployeeDto.getContractUnionId());
					} else {
						contractUnionScheduleData = contractUnionScheduleList.stream().filter(e -> e.getContractUnionScheduleId().equals(contractUnionScheduleId)).findFirst().get();
					}
				}
			}
		} else {
			throw new Exception("No contract found for the given ClientId - " + projectEmployeeDto.getClientId() +" | and ProjectId - " + projectEmployeeDto.getProjectId());
		}
		if (!CommonUtil.nullCheck(project.getStartOfProducersWeek()).isEmpty() && CommonUtil.nullCheck(contractDetailData.getIsApplyProducersWeek()) == 1) {
			projectEmployeeDto.setIsOnProducerWeek(1);
		} else {
			projectEmployeeDto.setIsOnProducerWeek(0);
		}
		// Validating ProjectEmployeeOccupation details
		if (projectEmployeeDto.getProjectEmployeeOccupationDtoList() != null && !projectEmployeeDto.getProjectEmployeeOccupationDtoList().isEmpty()) {
			if (projectEmployeeDto.getProjectEmployeeOccupationDtoList().size() > 8) {
				throw new Exception("Project employee creation can not allow to save more than 8 order of occupation details");
			}
			List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationComboListByScheduleId(projectEmployeeDto.getContractUnionScheduleId());
			if (contractUnionScheduleOccupationComboList != null && !contractUnionScheduleOccupationComboList.isEmpty()) {
				Set<Integer> scheduleOccupationIdSet = contractUnionScheduleOccupationComboList.stream().map(ContractUnionScheduleOccupationComboDto::getContractUnionScheduleOccupationId).collect(Collectors.toSet());
				for (ProjectEmployeeOccupationDto occupationDetailCheck : projectEmployeeDto.getProjectEmployeeOccupationDtoList()) {
					BigDecimal payPremiumOTBasedOn = occupationDetailCheck.getPayPremiumOTBasedOn() == null ? BigDecimal.ZERO : occupationDetailCheck.getPayPremiumOTBasedOn();
					BigDecimal guaranteeHours = occupationDetailCheck.getGuaranteeHours() == null ? BigDecimal.ZERO : occupationDetailCheck.getGuaranteeHours();
					BigDecimal payRate = occupationDetailCheck.getPayRate() == null ? BigDecimal.ZERO : occupationDetailCheck.getPayRate();
					if (CommonUtil.nullCheck(occupationDetailCheck.getContractUnionScheduleOccupationId())== 0) {
						throw new Exception("ContractUnionScheduleOccupationId is required");
					} else if (payRate.compareTo(BigDecimal.ZERO) <= 0) {
						throw new Exception("PayRate is required or should be greater than zero");
					} else if (CommonUtil.nullCheck(occupationDetailCheck.getRateUnits()).isEmpty()) {
						throw new Exception("Rate Unit is required");
					} else if (!Pattern.matches("H|D|W", occupationDetailCheck.getRateUnits())) {
						throw new Exception("Rate Unit should be either H, D or W");
					} else if (!scheduleOccupationIdSet.contains(occupationDetailCheck.getContractUnionScheduleOccupationId())) {
						throw new Exception("Occupation details are not valid for ContractUnionScheduleOccupationId : " + occupationDetailCheck.getContractUnionScheduleOccupationId());
					} else if (!(CommonUtil.nullCheck(occupationDetailCheck.getGuaranteeDays()) <= 7)) {
						throw new Exception("Guarantee Days should be less than or equal to 7, for the given ContractUnionScheduleId : " + occupationDetailCheck.getContractUnionScheduleOccupationId());
					}
					if (occupationDetailCheck.getRateUnits().equalsIgnoreCase("H")) {
						if (CommonUtil.nullCheck(contractUnionScheduleData.getIsDisallowPayHourlyOnTimeCard()) == 1) {
							throw new Exception("You cannot pay employees as Hourly under this schedule : " + occupationDetailCheck.getContractUnionScheduleOccupationId());
						} else if (CommonUtil.nullCheck(occupationDetailCheck.getGuaranteeDays()) > 0 && CommonUtil.nullCheck(contractUnionScheduleData.getIsDisallowPayHourlyGuaranteesOnTimeCard()) == 1) {
							throw new Exception("You cannot specify an hourly guarantee under this schedule : " + occupationDetailCheck.getContractUnionScheduleOccupationId());
						}
					}
					if (occupationDetailCheck.getRateUnits().equalsIgnoreCase("D") && CommonUtil.nullCheck(contractUnionScheduleData.getIsDisallowPayDailyOnTimeCard()) == 1 ) {
						throw new Exception("You cannot pay employees as Daily under this schedule : " + occupationDetailCheck.getContractUnionScheduleOccupationId());
					}
					if (occupationDetailCheck.getRateUnits().equalsIgnoreCase("W")) {
						if (CommonUtil.nullCheck(contractUnionScheduleData.getIsDisallowPayWeeklyOnTimeCard()) == 1) {
							throw new Exception("You cannot pay employees as Weekly under this schedule : " + occupationDetailCheck.getContractUnionScheduleOccupationId());
						} else if (CommonUtil.nullCheck(occupationDetailCheck.getGuaranteeDays()) < 1) {
							throw new Exception("For a weekly rate, you must provide the guaranteed days");
						}
					}
					if (CommonUtil.nullCheck(occupationDetailCheck.getIsPayPremiumOT()) == 1 && payPremiumOTBasedOn.compareTo(BigDecimal.ZERO) <= 0) {
						throw new Exception("You must provide PayPremiumOTBasedOn value when Pay Premium OT is 1");
					} else if (CommonUtil.nullCheck(occupationDetailCheck.getIsPayPremiumOT()) == 0 && payPremiumOTBasedOn.compareTo(BigDecimal.ZERO) > 0) {
						throw new Exception("You must not provide PayPremiumOTBasedOn value when Pay Premium OT is 0");
					} else if (guaranteeHours.compareTo(new BigDecimal(24)) > 0 && (occupationDetailCheck.getRateUnits().equalsIgnoreCase("H") || occupationDetailCheck.getRateUnits().equalsIgnoreCase("D"))) {
						throw new Exception("Rate units must be Weekly when Guaranteed hours are greater than 24");
					} else if (guaranteeHours.compareTo(new BigDecimal(1)) < 0 && !occupationDetailCheck.getRateUnits().equalsIgnoreCase("H")) {
						throw new Exception("Rate units must be Hourly when Guaranteed hours is less than 1");
					} else if (guaranteeHours.compareTo(new BigDecimal(24)) < 0 && occupationDetailCheck.getRateUnits().equalsIgnoreCase("W")) {
						throw new Exception("Rate units cannot be Weekly when Guaranteed hours are less than 24");
					}
				}
			} else {
				throw new Exception("No Occupation details found for the given ContractUnionScheduleId : "+projectEmployeeDto.getContractUnionScheduleId());
			}
		} else {
			throw new Exception("Atleast one occupation detail is needed to create a project employee");
		}

		Integer isPayToAgent = CommonUtil.nullCheck(projectEmployeeDto.getIsPayToAgent());
		Integer agentId = CommonUtil.nullCheck(projectEmployeeDto.getAgentId());
		Integer hireLocationId = CommonUtil.nullCheck(projectEmployeeDto.getHireLocationId());
		if (isPayToAgent.equals(1)) {
			if (agentId > 0) {
				String agentNum = agentMaintenanceDao.getAgentNumberById(projectEmployeeDto.getAgentId());
				projectEmployeeDto.setAgentNum(CommonUtil.nullCheck(agentNum));
				projectEmployeeDto.setAgentId(projectEmployeeDto.getAgentNum().isEmpty() ? null : projectEmployeeDto.getAgentId());
			} else {
				projectEmployeeDto.setAgentId(null);
				projectEmployeeDto.setAgentNum(null);
			}
		} else {
			projectEmployeeDto.setAgentId(null);
			projectEmployeeDto.setAgentNum(null);
		}
		if (hireLocationId > 1) {
			Integer checkHireLocationId = hireLocationDao.checkHireLocationById(hireLocationId);
			projectEmployeeDto.setHireLocationId(checkHireLocationId > 0 ? hireLocationId : null);
		} else {
			projectEmployeeDto.setHireLocationId(null);
		}
	}
}