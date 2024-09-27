package com.capspay.service.venueInterface.impl;

import com.capspay.utils.CommonUtil;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.eor.EorEmployeeData;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeUtilService;
import com.capspay.utils.VenueInterfaceStatusEnum;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
@Service(value = "VenueInterfaceEmployeeUtilService")
@Transactional
public class VenueInterfaceEmployeeUtilServiceImpl implements VenueInterfaceEmployeeUtilService {

	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceEmployeeUtilServiceImpl.class);
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	VenueInterfaceEmployeeDao venueInterfaceEmployeeDao;
	
	@Autowired
	EorEmployeeDao eorEmployeeDao;
	
	@Autowired
	ClientEmployeeDao clientEmployeeDao;
	
	public Map<String,EmployeeTypeComboDto> employeeType = new HashMap<String,EmployeeTypeComboDto>();
	

	public Map<VenueInterfaceEmployeeDto, String> validateEmployeeList(List<VenueInterfaceEmployeeDto> empList) {
		Map<VenueInterfaceEmployeeDto, String> nonValid = new HashMap<VenueInterfaceEmployeeDto, String>();
		for (VenueInterfaceEmployeeDto empRow : empList) {
			// Check SSN
			if (empRow.getSsn() == null || !Pattern.matches("\\d{9}", empRow.getSsn())) {
				nonValid.put(empRow, "SSN Invalid");
				continue;
			}
			// Check UnionId
			if (empRow.getUnionId() == null) {
				nonValid.put(empRow, "UnionId Invalid");
				continue;
			}
			// Check FirstName / LastName
			if (empRow.getFirstName() == null || empRow.getFirstName().isEmpty() || empRow.getLastName() == null || empRow.getLastName().isEmpty()) {
				nonValid.put(empRow, "Name Invalid");
				continue;
			}
			// Check Zip
			if (empRow.getZip() == null || !Pattern.matches("\\d{5}|\\d{9}", empRow.getZip())) {
				nonValid.put(empRow, "Zip Invalid");
			}
		}
		return nonValid;
	}
		
	public  boolean validateEorEmployeeData(VenueInterfaceEmployeeDto interfaceEmployee) {
		// Check Zip
		if (interfaceEmployee.getZip() == null || !Pattern.matches("\\d{5}|\\d{9}", interfaceEmployee.getZip())) {
			return false;
		}
		// Check the Address
		if (interfaceEmployee.getAddress1() == null || interfaceEmployee.getAddress1().isEmpty() || interfaceEmployee.getCity() == null
				|| interfaceEmployee.getCity().isEmpty()
				|| interfaceEmployee.getState() == null
				|| interfaceEmployee.getState().isEmpty()) {

			return false;
		}
		// Check a valid birthdate
		if (interfaceEmployee.getBirthDate() == null) {
			return false;
		}

		return true;
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processNewEmployees(List<VenueInterfaceEmployeeDto> newEmployeeList, VenueInterfaceJobDto job) {
		logger.info("VenueInterfaceEmployeeUtilServiceImpl -> processNewEmployees Interface Batch Id"+job.getVenueBatch().getInterfaceBatchId());
		// Get a list of existing SSNs for all EORs. If a SSN exists no new EorEmployee will be created.
		List<String> ssnList = new ArrayList<String>();
		for (VenueInterfaceEmployeeDto employee : newEmployeeList) {
			ssnList.add(employee.getSsn());
		}

		ssnList = venueInterfaceEmployeeDao.getExistingEorSsnList(ssnList);

		// An audit list of failed employees.
		List<Integer> failedEmp = new ArrayList<Integer>();

		// Go through each employee and create EmEmployee and EorEmployee if the SSN does not already exist.
		for (VenueInterfaceEmployeeDto interfaceEmployee : newEmployeeList) {

			try {
				// Check to see if an EorEmployee can be created
				List<EmployeeTypeComboDto> employeeTypes = commonDao.getEmployeeTypeComboList();
				for (EmployeeTypeComboDto row : employeeTypes) {
					employeeType.put(row.getEmployeeType(), row);
				}
				
				EorEmployeeDto eorEmployee = null;
				EorEmployeeData employeeData = new EorEmployeeData();
				if (!ssnList.contains(interfaceEmployee.getSsn()) && validateEorEmployeeData(interfaceEmployee)) {
					eorEmployee = new EorEmployeeDto();
					eorEmployee.setEorId(job.getClientRow().getEorId());
					eorEmployee.setSsn(interfaceEmployee.getSsn());
					eorEmployee.setFirstName(interfaceEmployee.getFirstName());
					eorEmployee.setLastName(interfaceEmployee.getLastName());
					eorEmployee.setMiddleInitial(interfaceEmployee.getMiddleInitial());
					eorEmployee.setBirthDate(interfaceEmployee.getBirthDate()==null?null:interfaceEmployee.getBirthDate().toString());
					eorEmployee.setHireDate(interfaceEmployee.getHireDate()==null?null:interfaceEmployee.getHireDate().toString());
					eorEmployee.setEthnicity(CommonUtil.nullCheck(interfaceEmployee.getEthnicity()).toUpperCase());
					eorEmployee.setGender(CommonUtil.nullCheck(interfaceEmployee.getGender()).toUpperCase());
					eorEmployee.setStatus("A");// default for a new employee is Active
					
					if (interfaceEmployee.getCorpName() == null || interfaceEmployee.getCorpName().isEmpty() || interfaceEmployee.getFedId() == null || interfaceEmployee.getFedId().isEmpty()) {
						// W2 employee is default if the employee cannot be a CORP
						eorEmployee.setEmployeeTypeId(employeeType.get("W2").getEmployeeTypeId());
					} else {
						// Corp employee
						String fedId = interfaceEmployee.getFedId();

						EorEmployeeCorporationDto loanOutCorp = eorEmployeeDao.getEorEmployeeCorpByTIN(fedId).get(0);
						// If the corp does not exist and we can't create one do
						// we proceed?
						if (loanOutCorp != null)
							eorEmployee.setEorLoanOutCorpId(loanOutCorp.getEorEmployeeCorporationId());
						eorEmployee.setEmployeeTypeId(employeeType.get("CORP").getEmployeeTypeId());
					}

					// eorEmployee.setUpdateUser(interfaceEmployee.getUpdateUser());
					BeanUtils.copyProperties(employeeData, eorEmployee);
					employeeData = eorEmployeeDao.saveOrUpdateEorEmployeeData(employeeData);
					BeanUtils.copyProperties(eorEmployee, employeeData);
				}

				// Create the EmEmployee
				ClientEmployeeDto newEmployee = new ClientEmployeeDto();
				
				if (eorEmployee != null) {
					newEmployee.setEorEmployeeId(eorEmployee.getEorEmployeeId());
				}
				
				newEmployee.setSscn(interfaceEmployee.getSsn());
				if (eorEmployee != null && eorEmployee.getEorEmployeeId() != 0)
				newEmployee.setEorEmployeeId(eorEmployee.getEorEmployeeId());
				newEmployee.setClientId(job.getClientRow().getClientId());
				newEmployee.setFirstName(interfaceEmployee.getFirstName());
				newEmployee.setEorEmployeeId(interfaceEmployee.getEorEmployeeId());
				newEmployee.setLastName(interfaceEmployee.getLastName());
				newEmployee.setSutaState(interfaceEmployee.getTaxState());
				commonDao.saveAPILog("VenueInterfaceEmployeeUtilServiceImpl", "processNewEmployees", "newEmployee.getEorEmployeeId() : "+newEmployee.getEorEmployeeId()+" job.getClientRow().getClientId() : "+job.getClientRow().getClientId()+" interfaceEmployee.getFirstName() : "+interfaceEmployee.getFirstName()+" interfaceEmployee.getLastName() : "+interfaceEmployee.getLastName(), interfaceEmployee.getUpdateUser()+"");
				if (interfaceEmployee.getCorpName() == null || interfaceEmployee.getCorpName().isEmpty() || interfaceEmployee.getFedId() == null || interfaceEmployee.getFedId().isEmpty()) {
					newEmployee.setIsCorpInd(0);
				} else {
					newEmployee.setIsCorpInd(1);
				}
				
				newEmployee.setUpdateUser(interfaceEmployee.getUpdateUser());
				ClientEmployee clientEmployee = new ClientEmployee();
				BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
				BeanUtils.copyProperties(clientEmployee, newEmployee);
				// Persist the employee
				clientEmployee.setSource("VENUE");
				logger.info("saveOrUpdateClientEmployee : "+clientEmployee.getClientId()+" Batch Id : "+job.getVenueBatch().getBatchId());
				clientEmployee = clientEmployeeDao.saveOrUpdateClientEmployee(clientEmployee);
				BeanUtils.copyProperties(newEmployee, clientEmployee);

			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+ ExceptionUtils.getStackTrace(e));
				failedEmp.add(interfaceEmployee.getInterfaceEmployeeId());
			}
		}

		if (failedEmp.size() > 0) {
			venueInterfaceEmployeeDao.updateEmployeeStatus(failedEmp, VenueInterfaceStatusEnum.ERRORED, "FAILED TO CREATE EM_EMPLOYEE", job.getVenueBatch().getUpdateUser());
			job.getVenueEmployeeList().removeAll(failedEmp);
		}
		if (job.getVenueEmployeeList()!=null && job.getVenueEmployeeList().size() > 0) {
			List<Integer> empIds = getInterfaceEmployeeIdList(job.getVenueEmployeeList());
			venueInterfaceEmployeeDao.updateEmployeeStatus(empIds, VenueInterfaceStatusEnum.PROCESSED, " ", job.getVenueBatch().getUpdateUser());
		}

	}
		
	private List<Integer> getInterfaceEmployeeIdList(List<VenueInterfaceEmployeeDto> emps) {
		List<Integer> empIds = new ArrayList<Integer>();
		for (VenueInterfaceEmployeeDto emp : emps) {
			empIds.add(emp.getInterfaceEmployeeId());
		}
		return empIds;
	}
	
	public Map<VenueInterfaceTimecardDto, String> validateViTcList(List<VenueInterfaceTimecardDto> tcList, Integer clientId) {
		Map<VenueInterfaceTimecardDto, String> nonValid = new HashMap<VenueInterfaceTimecardDto, String>();

		// Get a list of am_occ_code/performanceType
		Set<String> codes = new HashSet<String>();
		for (VenueInterfaceTimecardDto venueInterfaceTimecardDto : tcList) {
			codes.add(venueInterfaceTimecardDto.getPerformanceType());
		}

		for (VenueInterfaceTimecardDto tcRow : tcList) {
			// Check SSN
			if (tcRow.getSsn() == null || !Pattern.matches("\\d{9}", tcRow.getSsn())) {
				nonValid.put(tcRow, "SSN Invalid");
				continue;
			}
		}
		return nonValid;
	}
		
}
