package com.capspay.service.inquiry.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.EmployeeInquiryDao;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;
import com.capspay.service.inquiry.EmployeeInquiryService;

@Transactional (timeout = 3600)
@Service(value = "employeeInquiryService")
public class EmployeeInquiryServiceImpl implements EmployeeInquiryService {
	
	private static final Logger logger = LoggerFactory.getLogger(EmployeeInquiryServiceImpl.class);
	
	@Autowired
	private EmployeeInquiryDao employeeInquiryDao;

	@Override
	public List<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer unionLocalId, String occupationCode, Integer payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates 
			, String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex 
			, String sortColumn, String sortOrder, Integer pageSize,String batchType,Integer isTaxable,Integer isWorkedHours) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getEmployeeInquiryList");
		try {
			return this.employeeInquiryDao.getEmployeeInquiryList(eorEmployeeId, clientId, projectId, unionLocalId, occupationCode, payType, batchId, voucherNumber, checkNumber, isAllWorkDates, workStartDateFrom, workStartDateTo, isAllCheckDates, checkDateFrom, checkDateTo, consolidatedBy, paymentStatus, startIndex, sortColumn, sortOrder, pageSize, batchType, isTaxable, isWorkedHours);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getClientListOfEmployee");
		try {
			return this.employeeInquiryDao.getClientListOfEmployee(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getProjectListOfEmployee");
		try {
			return this.employeeInquiryDao.getProjectListOfEmployee(eorEmployeeId, clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getBatchListOfEmployee");
		try {
			return this.employeeInquiryDao.getBatchListOfEmployee(eorEmployeeId, clientId, projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getUnionComboDetails");
		try {
			return this.employeeInquiryDao.getUnionComboDetails(contractType, eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getPerformanceTypeComboDetails");
		try {
			return this.employeeInquiryDao.getPerformanceTypeComboDetails(eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryServiceImpl -> getPayTypeComboDetails");
		try {
			return this.employeeInquiryDao.getPayTypeComboDetails(description, eorEmployeeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	/*@Override
	public List<EmployeeInquiryDto> getEmployeeInquiryListForCsv(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer unionLocalId, String occupationCode, Integer payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates 
			, String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex 
			, String sortColumn, String sortOrder, Integer pageSize) {
		logger.info("EmployeeInquiryServiceImpl -> getEmployeeInquiryListForCsv");
		return this.employeeInquiryDao.getEmployeeInquiryList(eorEmployeeId, clientId, projectId, unionLocalId, occupationCode, payType, batchId, voucherNumber, checkNumber, isAllWorkDates, workStartDateFrom, workStartDateTo, isAllCheckDates, checkDateFrom, checkDateTo, consolidatedBy, paymentStatus, startIndex, sortColumn, sortOrder, pageSize, 1);
	}*/
	
	public void setEmployeeInquiryDao(EmployeeInquiryDao employeeInquiryDao) {
		this.employeeInquiryDao = employeeInquiryDao;
	}

}
