package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.EorEmployeeDao;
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
	public List<EorEmployeeSearchDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String searchBy, Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection) throws Exception {
		logger.info("EorEmployeeServiceImpl -> getEorEmpolyeeSearchList");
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
			
			return eorEmployeeDao.getEorEmpolyeeSearchList(eorId, searchType, searchBy, startIndex, pageSize, sortParams.toString());
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
    
    
    /*@Override
    public List<GLAccountDto> getGLAccountList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("GLAccountServiceImpl -> getGLAccountList");
		try {
		    // Reading GL Account List
		    if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "t1.GL_ACCT ";
		    }
		    if ((sortDirection == null) || (sortDirection.length() < 1)) {
			sortDirection = "ASC";
		    }
		    String sortParams = null;
		    if ("Description".equalsIgnoreCase(sortColumn)) {
			sortParams = "t1.description " + sortDirection;
		    } else {
			sortParams = "t1.gl_acct " + sortDirection;
		    }
		    StringBuilder filterParams = getFilterParams(filter);
		    return glAccountDao.getGLAccountList(page, startIndex, pageSize, sortParams.toString(), filterParams.toString());
		} catch (Exception e) {
		    e.printStackTrace();
		    throw e;
		}
    }*/

	
    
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
