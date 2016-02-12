package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.EorEmployeeDao;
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
    
/*    private StringBuilder getFilterParams(String filterParam) {
	StringBuilder filterParams = new StringBuilder();
	
	if (filterParam != null && !filterParam.isEmpty()) {
		
		List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
		
		for (Filter filter : filterList) {
			if ("glAccount".equals(filter.getProperty())) {
				filterParams.append(" AND t1.gl_acct LIKE '%" + filter.getValue() + "%'");	
			} else if ("description".equals(filter.getProperty())) {
				filterParams.append(" AND t1.description LIKE '%" + filter.getValue() + "%'");	
			}
		}
	} else {
		filterParams.append(" AND 1 = 1 ");	
	}
	
	return filterParams;
}*/
    
    public void setEorEmployeeDao(EorEmployeeDao eorEmployeeDao) {
		this.eorEmployeeDao = eorEmployeeDao;
	}

}
