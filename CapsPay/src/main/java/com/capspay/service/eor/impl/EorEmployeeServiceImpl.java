package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeClientRehireDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.EorEmployeeService;

/**
 * This service class performs CRUD operation for the (eor employee)
 * table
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

    @Override
	public List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection, String filter)
			throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmpolyeeSearchList");
		try {
			return eorEmployeeDao.getEorEmpolyeeSearchList(eorId, searchType, ssn, lastName, employeeId, phone, corporation, corporationFedId, firstName, page, startIndex, pageSize, sortColumn, sortDirection, filter);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<EorEmployeeSearchDto> getEorEmployeeSearchByParams(Integer eorId,
			String searchType, String searchBy, Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeSearchByParams");
		try {
			if ((sortColumn == null) || (sortColumn.length() < 1)) {
				sortColumn = "Last_Name ";
			}
			if ((sortDirection == null) || (sortDirection.length() < 1)) {
				sortDirection = "ASC";
			}
			String sortParams = null;
			if ("lastName".equalsIgnoreCase(sortColumn)) {
				sortParams = "last_name " + sortDirection;
			} else if ("firstName".equalsIgnoreCase(sortColumn)) {
				sortParams = "first_name " + sortDirection;
			} else if ("ssn".equalsIgnoreCase(sortColumn)) {
				sortParams = "ssn " + sortDirection;
			}
			
			return eorEmployeeDao.getEorEmployeeSearchByParams(eorId, searchType, searchBy, startIndex, pageSize, sortParams.toString());
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}	
    
	@Override
	public List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeDataDetails");
		try {
			return eorEmployeeDao.getEorEmployeeDataDetails(eorId, eorEmployeeId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmployeeClientRehireList");
		try {
			return eorEmployeeDao.getEorEmployeeClientRehireList(eorId, clientId, eorEmployeeId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
    
    public void setEorEmployeeDao(EorEmployeeDao eorEmployeeDao) {
		this.eorEmployeeDao = eorEmployeeDao;
	}

}
