package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.GLAccountDao;
import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.eor.GLAccountDto;
import com.capspay.model.eor.GLAccount;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.GLAccountService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

/**
 * This service class performs CRUD operation for the pr_gl_acct(eor GLAccount)
 * table
 * 
 * @author svangara
 * 
 */
@Service(value = "glAccountService")
@Transactional
public class GLAccountServiceImpl extends ConcurrencyControllServiceUtility
	implements GLAccountService {

    private static final Logger logger = LoggerFactory.getLogger(GLAccountServiceImpl.class);

    @Autowired
    GLAccountDao glAccountDao;

    @Override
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
	    return glAccountDao.getGLAccountList(page, startIndex, pageSize, sortParams, filterParams.toString());
	} catch (Exception e) {
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
    }
    
    private StringBuilder getFilterParams(String filterParam) {
	StringBuilder filterParams = new StringBuilder();
	
	if (filterParam != null && !filterParam.isEmpty()) {
		
		List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
		
		for (Filter filter : filterList) {
			if ("glAccount".equals(filter.getProperty())) {
				filterParams.append(" AND t1.gl_acct LIKE '%").append(filter.getValue()).append("%'");
			} else if ("description".equals(filter.getProperty())) {
				filterParams.append(" AND t1.description LIKE '%").append(filter.getValue()).append("%'");
			}
		}
	} else {
		filterParams.append(" AND 1 = 1 ");	
	}
	
	return filterParams;
}

    @Override
    public Integer getTotalGLAccount(String filterParam) throws Exception {
	logger.info("GLAccountServiceImpl -> getTotalGLAccount");
	try {
	    StringBuilder filterParams = getFilterParams(filterParam);
	    
	    return glAccountDao.getTotalGLAccount(filterParams.toString());
	} catch (Exception e) {
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
    }

    @Override
    public GLAccountDto saveOrUpdateGLAccount(GLAccountDto glAccountDto) throws Exception {
	logger.info("GLAccountServiceImpl -> saveOrUpdateGLAccount");
	try {
	    GLAccount glAccount = new GLAccount();

	    // Concurrency Control
	    if (glAccountDto.getGlAccountId() != null && glAccountDto.getGlAccountId() > 0) {
	    	glAccount = getEntityById(GLAccount.class, glAccountDto.getGlAccountId());
	    	checkConcurrencyControl(glAccount.getUpdateCount(), glAccountDto.getUpdateCount());
	    }

	    // Save/Update/Delete
	    BeanUtils.copyProperties(glAccountDto, glAccount);
	    if (glAccount.getGlAccountId() == null || glAccount.getGlAccountId() <= 0) {
	    	glAccount.setGlAccountId(null);
	    	glAccount.setUpdateCount(0);
	    } else {
	    	glAccount.setUpdateCount(glAccountDto.getUpdateCount() + 1);
	    }
	    if (glAccount.getEorId() == null || glAccount.getEorId() == 0) {
	    	glAccount.setEorId(null);
	    }
	    if (glAccount.getOverheadTypeId() == null || glAccount.getOverheadTypeId() == 0) {
	    	glAccount.setOverheadTypeId(null);
	    }
	    glAccount.setUpdateDatetime(new Date());
	    glAccount = this.glAccountDao.saveOrUpdateGLAccount(glAccount);

	    BeanUtils.copyProperties(glAccount, glAccountDto);
	    return glAccountDto;
	} catch (Exception e) {
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
    }

    @Override
    public List<GLAccountComboDto> getGLAccountComboList(String filterParam) throws Exception {
	logger.info("GLAccountServiceImpl -> getGLAccountComboList");
	try {
	    // Reading GL Account List for Combo
	    List<GLAccount> glAccountList = glAccountDao.getGLAccountComboList(filterParam);
	    List<GLAccountComboDto> glAccountComboDtoList = new ArrayList<GLAccountComboDto>();
	    for (GLAccount glAccount : glAccountList) {
		GLAccountComboDto glAccountComboDto = new GLAccountComboDto();
		glAccountComboDto.setGlAccountId(glAccount.getGlAccountId());
		glAccountComboDto.setGlAccount(glAccount.getGlAccount());
		glAccountComboDto.setDescription(glAccount.getDescription());
		glAccountComboDtoList.add(glAccountComboDto);
	    }
	    return glAccountComboDtoList;
	} catch (Exception e) {
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
    }

    public void setGlAccountDao(GLAccountDao glAccountDao) {
	this.glAccountDao = glAccountDao;
    }

}
