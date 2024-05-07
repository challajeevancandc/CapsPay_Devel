
package com.capspay.service.projects.impl;

import java.math.BigDecimal;
import java.util.*;
import java.util.concurrent.CompletableFuture;

import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.projects.*;
import com.capspay.model.system.TimeCardType;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.ExpenseOccupationComboDto;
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
	
	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeList");
		try {
			StringBuilder filterParams = CommonUtil.getFilterParams(filter);
			List<ProjectEmployeeDto> projectEmployeeList = projectEmployeeDao.getProjectEmployeeList(projectId, page, startIndex, pageSize, sortColumn, sortDirection, filterParams.toString());
			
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
	public ProjectEmployeeDto saveOrUpdateProjectEmployee(ProjectEmployeeDto projectEmployeeDto) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> saveOrUpdateProjectEmployee");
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
				if(projectEmployee.getUpdateCount() != null) {
					checkConcurrencyControl(projectEmployee.getUpdateCount(), projectEmployeeDto.getUpdateCount());
				}
			}
			
			if (projectEmployee != null && projectEmployee.getProjectEmployeeId() != null && projectEmployee.getProjectEmployeeId() > 0 
					&& projectEmployee.getContractUnionId() == null && projectEmployee.getContractUnionScheduleId() == null) {
				isEmptyProjEmpUnion = true;
			}
			if (projectEmployeeDto.getDeleted() == 1) {
				// To check employee in use or not
				 inUse = (String) this.projectEmployeeDao.checkEmployeeInUse(projectEmployeeDto.getProjectEmployeeId());
			}
			if (inUse != null && inUse.length() > 0) {
				if ((inUse.length() == 10) && (inUse.contains(ApplicationConstants.HYPHEN))) {
					projectEmployeeDto.setUpdateCount(-6);
					projectEmployeeDto.setMessage("Cannot delete employee - it has card-swipe punches on this date: " + inUse);
					return projectEmployeeDto;
				} else {
					projectEmployeeDto.setUpdateCount(-7);
					projectEmployeeDto.setMessage("Cannot delete employee - it is in use in batch " + inUse);
					return projectEmployeeDto;
				}
			} else {
				// Save/Update/Delete
				projectEmployeeDto.setHireLocationId((projectEmployeeDto.getHireLocationId() == null || projectEmployeeDto.getHireLocationId() == 0) ? null : projectEmployeeDto.getHireLocationId());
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
						clientEmployeeDto.setSsn(projectEmployeeDto.getSsn());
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
						clientEmployeeDto.setAmEmployeeNumber(projectEmployeeDto.getSsn());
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
									Map<String, Object> input = new HashMap<String, Object>();
									input.put("client_employee_id", clientEmployeeDto.getClientEmployeeId().longValue());
									input.put("userId", clientEmployeeDto.getUpdateUser());
									input.put("action", "Add");
									CompletableFuture.runAsync(() -> {
										try {
											payrollModificationsNotifierDao.payrollModificationsNotifier(input);
										} catch (Exception e) {
											logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
										}
									});
								}
							} else {
								projectEmployee.setClientEmployeeId(duplicateClientEmployee.getClientEmployeeId());
								employeeId = duplicateClientEmployee.getClientEmployeeId();
							}
							
						} else {
							projectEmployeeDto.setUpdateCount(-1);
							projectEmployeeDto.setMessage("Error: That SSN is already assigned to " + duplicateClientEmployee.getLastName() + " " + duplicateClientEmployee.getFirstName());
							employeeId = null;
							return projectEmployeeDto;
						}
					}
				}

				if (employeeId == null || employeeId <= 0) {
					// client Employee
					projectEmployeeDto.setUpdateCount(-2);
					projectEmployeeDto.setMessage("Employee not found");
					return projectEmployeeDto;
				} else {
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
							projectEmployee.setSource(ApplicationConstants.PROJEMP);
							projectEmployee = this.projectEmployeeDao.saveOrUpdateProjectEmployee(projectEmployee);
							/*if (projectEmployee.getProjectEmployeeId() > 0) {
								projectEmployeeDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
							}
							BeanUtils.copyProperties(projectEmployee, projectEmployeeDto);*/
						} else {
							projectEmployeeDto.setUpdateCount(-5);
							projectEmployeeDto.setMessage("Error: That project employee already exists as: " + name);
							return projectEmployeeDto;
						}
					} else {
						// update or delete row
						boolean okToUpdate = true;
						
						if (okToUpdate) {
							if (projectEmployeeDto.getDeleted() == 1) {
								this.projectEmployeeDao.deleteEmProjectEmployeeByPrimaryKey(projectEmployeeDto.getProjectEmployeeId(), projectEmployeeDto.getUpdateUser());
							} else {
								projectEmployee.setUpdateCount(projectEmployeeDto.getUpdateCount() + 1);
								projectEmployee.setUpdateDatetime(new Date());
								if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
									projectEmployee.setHireLocationId(null);
								}
								/*if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
									projectEmployee.setDepartmentId(null);
								}*/
								projectEmployee.setSource(ApplicationConstants.PROJEMP);
								projectEmployee = this.projectEmployeeDao.saveOrUpdateProjectEmployee(projectEmployee);
							}
						}
					}
					BeanUtils.copyProperties(projectEmployee, projectEmployeeDto);

					if (projectEmployeeDto.getDeleted() != 1) {
						if (projectEmployeeDto.getProjectEmployeeOccupationDtoList() != null && !projectEmployeeDto.getProjectEmployeeOccupationDtoList().isEmpty()) {
							for (ProjectEmployeeOccupationDto occupationDto : projectEmployeeDto.getProjectEmployeeOccupationDtoList()) {
								ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();

								if (occupationDto.getDeleted() == 1) {
									isOccDeleted = true;
								}
								BeanUtils.copyProperties(occupationDto, projectEmployeeOccupation);
								if ((occupationDto.getContractUnionScheduleOccupationId() != null || occupationDto.getContractUnionScheduleOccupationId() > 0) && !isOccDeleted) {
									projectEmployeeOccupation.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());
									existingOcc = (Integer) this.projectEmployeeDao.CheckIsExistingOccupation(projectEmployeeDto.getProjectEmployeeId(), occupationDto.getContractUnionScheduleOccupationId(), occupationDto.getOccupationId());
								}
								if (existingOcc > 0) {
									projectEmployeeDto.setUpdateCount(-7);
									projectEmployeeDto.setMessage("You cannot select a duplicate occupation");
									return projectEmployeeDto;
								}

								if (occupationDto.getOccupationId() < 1 && existingOcc <= 0) {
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
									if (occupationDto.getDeleted() == 1) {
										String inOccupationUse = (String) this.projectEmployeeDao.checkOccupationInUse(projectEmployeeDto.getProjectEmployeeId(), occupationDto.getOccupationId());
										if ((inOccupationUse == null) || (inOccupationUse.length() == 0)) {
											okToUpdate = true;
										} else {
											projectEmployeeDto.setUpdateCount(-8);
											projectEmployeeDto.setMessage("Occupation not deleted - it is in use in batch " + inOccupationUse);
											okToUpdate = false;
											return projectEmployeeDto;
										}
									}
									if (okToUpdate) {
										projectEmployeeOccupation.setUpdateCount(occupationDto.getUpdateCount() + 1);
										projectEmployeeOccupation.setUpdateDatetime(new Date());
										projectEmployeeOccupation.setUpdateUser(projectEmployeeDto.getUpdateUser());
										projectEmployeeOccupation.setEffectiveDate(DateUtil.getCurrentDate());
										projectEmployeeOccupation = this.projectEmployeeDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
										BeanUtils.copyProperties(projectEmployeeOccupation, occupationDto);
									}
								}
							} // for loop ends
						}
					}
					// To do batch status
				}
			}
			
			// Create new / Update timecard
			if (projectEmployeeDto.getBatchId() != null && projectEmployeeDto.getBatchId() > 0 && projectEmployeeDto.getDeleted() == 0) {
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
					timecardHeader.setCreateDatetime(new Date());
					List<BatchGrossDefaultHeaderDto> batchGrossDefaultHeaderList = batchDao.getBatchGrossDefaultList(projectEmployeeDto.getBatchId());
					TimeCardType timeCardType = getEntityById(TimeCardType.class, timecardHeader.getTimecardTypeId());
					if(batchGrossDefaultHeaderList.size() > 0 && timeCardType.getTimeCardType().equals("HRC"))
						timecardHeader.setIsBatchDefault(1);
					else
						timecardHeader.setIsBatchDefault(0);
					timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
					HourTimecardDto hourTimecardDto = new HourTimecardDto();
					BeanUtils.copyProperties(timecardHeader, hourTimecardDto);


//					List<HourTimecardGrossDto> hourTimecardGrossList = new ArrayList<>();
//
//					if (batchGrossDefaultHeaderList != null && !batchGrossDefaultHeaderList.isEmpty()) {
//						for (BatchGrossDefaultHeaderDto batchGrossDefaultHeaderDto : batchGrossDefaultHeaderList) {
//							HourTimecardGrossDto hourTimecardGrossDto = new HourTimecardGrossDto();
//							hourTimecardGrossDto.setWorkStartDate(batchGrossDefaultHeaderDto.getBatchWorkStartDate());
//							hourTimecardGrossDto.setWorkEndDate(batchGrossDefaultHeaderDto.getBatchWorkEndDate());
//							hourTimecardGrossDto.setUnionId(projectEmployeeDto.getUnionId());
//							hourTimecardGrossDto.setUnionLocalId(timecardHeader.getUnionLocalId());
//							hourTimecardGrossDto.setActualWorkHours(BigDecimal.valueOf(8));
//							hourTimecardGrossDto.setCalculateRate(timecardHeader.getPayRate());
//							hourTimecardGrossDto.setClientProductionJobNumberId(null);
//							hourTimecardGrossDto.setContractId(timecardHeader.getContractId());
//							hourTimecardGrossDto.setContractName(projectEmployeeDto.getContractName());
//							// hourTimecardGrossDto.setContractType(timecardHeader.getContractType());
//							hourTimecardGrossDto.setContractUnionId(projectEmployeeDto.getContractUnionId());
//							hourTimecardGrossDto.setContractUnionScheduleId(projectEmployeeDto.getContractUnionScheduleId());
//							hourTimecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeDto.getContractUnionScheduleOccupationId());
//							hourTimecardGrossDto.setDay(0);
//							hourTimecardGrossDto.setDeleted(0);
//							// hourTimecardGrossDto.setExpMask(timecardHeader.getExpMask());
//							hourTimecardGrossDto.setExpMaskCorp("");
//							hourTimecardGrossDto.setExpenseLocation("");
//							hourTimecardGrossDto.setGeoCode("");
//							hourTimecardGrossDto.setGuaranteeHours(timecardHeader.getGuaranteeHours());
//							hourTimecardGrossDto.setHourlyOTRate(timecardHeader.getHourlyOTRate());
//							hourTimecardGrossDto.setHourlyPayRate(timecardHeader.getHourlyPayRate());
//							hourTimecardGrossDto.setIsActualWork(0);
//							hourTimecardGrossDto.setIsBillable(0);
//							hourTimecardGrossDto.setIsCommissionable(1);
//							hourTimecardGrossDto.setIsCompable(1);
//							hourTimecardGrossDto.setIsCwftExempt(1);
//							hourTimecardGrossDto.setIsExpense(1);
//							hourTimecardGrossDto.setIsFeesable(1);
//							// hourTimecardGrossDto.setisFringeable(1);
//							hourTimecardGrossDto.setIsHideRate(0);
//							hourTimecardGrossDto.setIsHoliday(0);
//							hourTimecardGrossDto.setIsMealCon("");
//							hourTimecardGrossDto.setIsMisc(0);
//							hourTimecardGrossDto.setIsMultiple(0);
//							hourTimecardGrossDto.setIsOverridePayAmount(0);
//							hourTimecardGrossDto.setIsOverrideSickTimeHours(0);
//							hourTimecardGrossDto.setIsProduction(0);
//							hourTimecardGrossDto.setIsSession(0);
//							hourTimecardGrossDto.setIsSickTimeAccrual(1);
//							hourTimecardGrossDto.setIsSupplementalPay(0);
//							hourTimecardGrossDto.setIsTaxable(1);
//							hourTimecardGrossDto.setIsUsage(0);
//							hourTimecardGrossDto.setIsVacation(0);
//							hourTimecardGrossDto.setLocationCode("");
//							hourTimecardGrossDto.setLocationId(timecardHeader.getLocationId());
//							hourTimecardGrossDto.setMp1Units(1);
//							hourTimecardGrossDto.setMp2Units(1);
//							hourTimecardGrossDto.setMultiplier(BigDecimal.ZERO);
//							hourTimecardGrossDto.setOccupationCode(projectEmployeeDto.getOccupationCode());
//							// hourTimecardGrossDto.setOccupationDescription(projectEmployeeDto.getOccupationDescription());
//							hourTimecardGrossDto.setPayAmount(batchGrossDefaultHeaderDto.getAmount());
//							hourTimecardGrossDto.setPayRate(timecardHeader.getPayRate());
//							// hourTimecardGrossDto.setPayType(batchGrossDefaultHeaderDto.getPayType());
//							hourTimecardGrossDto.setPayTypeCode("");
//							hourTimecardGrossDto.setPayTypeCodeDescription("");
//							hourTimecardGrossDto.setPayTypeDescription("");
//							hourTimecardGrossDto.setPayTypeId(batchGrossDefaultHeaderDto.getPaymentTypeId());
//							hourTimecardGrossDto.setPayUnits(batchGrossDefaultHeaderDto.getUnits());
//							hourTimecardGrossDto.setPensionHours(BigDecimal.ZERO);
//							hourTimecardGrossDto.setPensionGross(BigDecimal.ZERO);
//							hourTimecardGrossDto.setPensionUnits(BigDecimal.ZERO);
//							hourTimecardGrossDto.setProductionJobNumber(0);
//							hourTimecardGrossDto.setProjectLocationId(timecardHeader.getProjectLocationId());
//							hourTimecardGrossDto.setRevMask("");
//							hourTimecardGrossDto.setRevMaskCorp("");
//							hourTimecardGrossDto.setScale(BigDecimal.ZERO);
//							hourTimecardGrossDto.setSickTimeHours(BigDecimal.TEN);
//							hourTimecardGrossDto.setSortOrder(10);
//							hourTimecardGrossDto.setStartOfWeek(batch.getWorkStartDate());
//							hourTimecardGrossDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
//							hourTimecardGrossDto.setTimecardDayId(0L);
//							hourTimecardGrossDto.setTimecardGrossId(0L);
//							hourTimecardGrossDto.setTk1Value(projectEmployeeExpenseList.get(0).getTk1Value());
//							hourTimecardGrossDto.setTk2Value(projectEmployeeExpenseList.get(0).getTk2Value());
//							hourTimecardGrossDto.setTk3Value(projectEmployeeExpenseList.get(0).getTk3Value());
//							hourTimecardGrossDto.setTk4Value(projectEmployeeExpenseList.get(0).getTk4Value());
//							hourTimecardGrossDto.setTk5Value(projectEmployeeExpenseList.get(0).getTk5Value());
//							hourTimecardGrossDto.setTk6Value(projectEmployeeExpenseList.get(0).getTk6Value());
//							hourTimecardGrossDto.setTk7Value(projectEmployeeExpenseList.get(0).getTk7Value());
//							hourTimecardGrossDto.setTk8Value(projectEmployeeExpenseList.get(0).getTk8Value());
//							hourTimecardGrossDto.setTk9Value(projectEmployeeExpenseList.get(0).getTk9Value());
//							hourTimecardGrossDto.setTk10Value(projectEmployeeExpenseList.get(0).getTk10Value());
//							// hourTimecardGrossDto.setWorkCountry("");
//							hourTimecardGrossDto.setWorkEndDate(batchGrossDefaultHeaderDto.getBatchWorkEndDate());
//							hourTimecardGrossDto.setWorkLocation("");
//							hourTimecardGrossDto.setWorkCountry("");
//							hourTimecardGrossDto.setWorkState("");
//							hourTimecardGrossDto.setWorkStatus("");
//
//							hourTimecardGrossList.add(hourTimecardGrossDto);
//						}
//					}
//					hourTimecardDto.setHourTimecardGrossList(hourTimecardGrossList);
//					hourTimecardController.saveOrUpdateHourTimecard(hourTimecardDto);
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

}
