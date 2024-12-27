package com.capspay.service.client.impl;

import com.capspay.utils.CommonUtil;
import java.util.Date;
import java.util.List;

import com.capspay.dto.eor.EorEmployeeDataDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.EorClientEmployeeDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

@Service(value = "clientEmployeeService")
@Transactional
public class ClientEmployeeServiceImpl extends ConcurrencyControllServiceUtility implements ClientEmployeeService {

	private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeServiceImpl.class);

	@Autowired
	private ClientEmployeeDao clientEmployeeDao;

	@Override
	public List<ClientEmployeeDto> getClientEmployeeList(final Integer clientId, final String lastName, final Integer page, final Integer startIndex, final Integer pageSize, final String sortColumn, final String sortOrder, String filterParam) throws Exception {
		logger.info("ClientEmployeeServiceImpl -> getClientEmployeeList");
		List<ClientEmployeeDto> clientEmployeeDtoList = null;
		try {
			clientEmployeeDtoList= this.clientEmployeeDao.getClientEmployeeList(clientId, lastName, page, startIndex, pageSize, sortColumn, sortOrder, filterParam);
			for(ClientEmployeeDto clientEmployeeDto : clientEmployeeDtoList) {
				clientEmployeeDto.setSscn(CommonUtil.encryptData(clientEmployeeDto.getSscn()));
				if(clientEmployeeDto.getAmEmployeeNumber()!=null && !clientEmployeeDto.getAmEmployeeNumber().isEmpty()) {
					clientEmployeeDto.setMaskedAmEmployeeNumber("XXX-XX-"+clientEmployeeDto.getAmEmployeeNumber().substring(5));
					clientEmployeeDto.setAmEmployeeNumber(CommonUtil.encryptData(clientEmployeeDto.getAmEmployeeNumber()));
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientEmployeeDtoList;
	}

	@Override
	public Integer getTotalClientEmployees(Integer clientId, String lastName, String filter) throws Exception {
		logger.info("ClientEmployeeServiceImpl -> getTotalClientEmployees");
		try {
			return this.clientEmployeeDao.getTotalClientEmployees(clientId, lastName, filter);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientEmployeeDto saveOrUpdateClientEmployee(ClientEmployeeDto clientEmployeeDto) throws Exception {
		logger.info("ClientEmployeeServiceImpl -> saveOrUpdateClientEmployee clientId:"+clientEmployeeDto.getClientId());
		try {
			ClientEmployee clientEmployee = new ClientEmployee();
			Long inUseBatchId = 0L;
			clientEmployeeDto.setSscn(CommonUtil.Decrypt(clientEmployeeDto.getSscn()));
			if(clientEmployeeDto.getAmEmployeeNumber()!=null && !clientEmployeeDto.getAmEmployeeNumber().isEmpty()) {
				clientEmployeeDto.setAmEmployeeNumber(CommonUtil.Decrypt(clientEmployeeDto.getAmEmployeeNumber()));
			}
			// Concurrency Control
			if (clientEmployeeDto.getClientEmployeeId() != null && clientEmployeeDto.getClientEmployeeId() > 0) {
				clientEmployee = getEntityById(ClientEmployee.class, clientEmployeeDto.getClientEmployeeId());
				checkConcurrencyControl(clientEmployee.getUpdateCount(), clientEmployeeDto.getUpdateCount());
			}
			
			// check Employee is in use or not
			if (clientEmployeeDto.getClientEmployeeId() != null && clientEmployeeDto.getDeleted() == 1) {
				inUseBatchId = clientEmployeeDao.checkClientEmployeeToDelete(clientEmployeeDto.getClientEmployeeId());
			}
			
			if (inUseBatchId != null && inUseBatchId > 0) {
				clientEmployeeDto.setMessage("Cannot delete Employee - it is in use in batch " + inUseBatchId);
				clientEmployeeDto.setUpdateCount(-1);
			} else {
				// Save/Update/Delete
				BeanUtils.copyProperties(clientEmployeeDto, clientEmployee);
				if (clientEmployeeDto.getClientEmployeeId() == null || clientEmployeeDto.getClientEmployeeId() < 1) {
					clientEmployee.setClientEmployeeId(null);
					clientEmployee.setUpdateCount(0);
				} else {
					clientEmployee.setUpdateCount(clientEmployeeDto.getUpdateCount() + 1);
				}
				
				if (clientEmployeeDto.getEorEmployeeId() == null || clientEmployeeDto.getEorEmployeeId() == 0) {
					clientEmployee.setEorEmployeeId(null);
				}
				
				clientEmployee.setUpdateDatetime(new Date());
				if (clientEmployee.getDeleted() == 1) {
					// Also delete Project Employees
					clientEmployeeDao.deleteProjectEmployeeByClientEmployee(clientEmployee.getClientEmployeeId(), clientEmployee.getUpdateUser());
				}
				clientEmployee.setSource(ApplicationConstants.CLEMP);
				clientEmployee = this.clientEmployeeDao.saveOrUpdateClientEmployee(clientEmployee);
				BeanUtils.copyProperties(clientEmployee, clientEmployeeDto);
			}
			clientEmployeeDto.setMaskedSsn("XXX-XX-"+clientEmployeeDto.getSscn().substring(5));
			if(clientEmployeeDto.getAmEmployeeNumber()!=null && !clientEmployeeDto.getAmEmployeeNumber().isEmpty()){
				clientEmployeeDto.setMaskedAmEmployeeNumber("XXX-XX-"+clientEmployeeDto.getAmEmployeeNumber().substring(5));
				clientEmployeeDto.setMaskedAmEmployeeNumber("XXX-XX-"+clientEmployeeDto.getAmEmployeeNumber().substring(5));
			}
			if(clientEmployeeDto.getClientEmployeeId()!=null && clientEmployeeDto.getClientEmployeeId()>0) {
				clientEmployeeDto.setSscn(CommonUtil.encryptData(clientEmployeeDto.getSscn()));
				clientEmployeeDto.setAmEmployeeNumber(CommonUtil.encryptData(clientEmployeeDto.getAmEmployeeNumber()));
			}
			return clientEmployeeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<EorClientEmployeeDto> getClientEmployeeSearchList(Integer clientId, Integer projectId, String lastName, String firstName, String sscn, Integer eorId) throws Exception {
		logger.info("ClientEmployeeServiceImpl -> getClientEmployeeSearchList");
		try {
			return this.clientEmployeeDao.getClientEmployeeSearchList(clientId, projectId, lastName, firstName, sscn, eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientEmployee createDraftClientEmployeeFromEorEmployeeData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		ClientEmployee clientEmployee = new ClientEmployee();
		clientEmployee.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
		clientEmployee.setSscn(eorEmployeeDataDto.getSsn());
		clientEmployee.setFirstName(eorEmployeeDataDto.getFirstName());
		clientEmployee.setLastName(eorEmployeeDataDto.getLastName());
		clientEmployee.setUpdateDatetime(new Date());
		clientEmployee.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
		clientEmployee.setSource(eorEmployeeDataDto.getSource());
		clientEmployee.setAmEmployeeNumber(eorEmployeeDataDto.getSsn());
		clientEmployee.setIsCEDraft(1);
		clientEmployee.setUpdateCount(0);
		clientEmployee = clientEmployeeDao.saveOrUpdateClientEmployee(clientEmployee);
		return clientEmployee;
	}

	public void setClientEmployeeDao(ClientEmployeeDao clientEmployeeDao) {
		this.clientEmployeeDao = clientEmployeeDao;
	}

	@Override
	public EorClientEmployeeDto getEorEmployeeTypeDetails(Integer eorEmployeeId, Integer clientId) throws Exception {
		EorClientEmployeeDto empTypeDetails = new EorClientEmployeeDto();
		try {
			empTypeDetails = this.clientEmployeeDao.getEorEmployeeTypeDetails(eorEmployeeId, clientId);
			return empTypeDetails;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
