package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.GLAccountDao;
import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.eor.GLAccountDto;
import com.capspay.model.eor.GLAccount;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.GLAccountService;

/**
 * This service class performs CRUD operation for the pr_gl_acct(eor GLAccount)
 * table
 * 
 * @author svangara
 * 
 */
@Service(value = "glAccountService")
@Transactional
public class GLAccountServiceImpl extends ConcurrencyControllServiceUtility implements GLAccountService {
	
	private static final Logger logger = LoggerFactory.getLogger(GLAccountServiceImpl.class);

	@Autowired
	GLAccountDao glAccountDao;

	/**
	 * get all GLAccount values from database and assign it to list of GLAccount
	 * dtos.
	 */
	@Override
	public List<GLAccountDto> getGLAccountList(Integer page,Integer startIndex, Integer pageSize, String sortColumn,String sortDirection, String filter) throws Exception {
		logger.info("GLAccountServiceImpl -> getGLAccountList");
		try {
			return glAccountDao.getGLAccountList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * method to get total count of GLAccount
	 */
	@Override
	public Long getTotalGLAccount() throws Exception {
		logger.info("GLAccountServiceImpl -> getTotalGLAccount");
		try {
			return glAccountDao.getTotalGLAccount();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding/updating setup GLAccount values to database.
	 */

	@Override
	public GLAccountDto saveOrUpdateGLAccount(GLAccountDto glAccountDto) throws Exception {
		logger.info("GLAccountServiceImpl -> saveOrUpdateGLAccount");
		try {
			GLAccount glAccount = new GLAccount();
			if (glAccountDto.getGlAccountId() != null && glAccountDto.getGlAccountId() > 0) {
				glAccount = getEntityById(GLAccount.class,glAccountDto.getGlAccountId());
				checkConcurrencyControl(glAccount.getUpdateCount(),glAccountDto.getUpdateCount());
			}
			BeanUtils.copyProperties(glAccountDto, glAccount);
			if (glAccount.getGlAccountId() == null || glAccount.getGlAccountId() <= 0) {
				glAccount.setGlAccountId(null);
				glAccount.setUpdateCount(0);
			} else {
				glAccount.setUpdateCount(glAccountDto.getUpdateCount() + 1);
			}
			glAccount.setUpdateDatetime(new Date());
			glAccount = this.glAccountDao.saveOrUpdateGLAccount(glAccount);
			BeanUtils.copyProperties(glAccount, glAccountDto);
			return glAccountDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * to get the all GLAccount Combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<GLAccountComboDto> getGLAccountComboList(String filterParam) throws Exception {
		logger.info("GLAccountServiceImpl -> getGLAccountComboList");
		try {
			List<GLAccount> glAccountList = glAccountDao.getGLAccountComboList(filterParam);
			List<GLAccountComboDto> glAccountComboDtoList = new ArrayList<GLAccountComboDto>();
			for (GLAccount glAccount : glAccountList) {
				GLAccountComboDto glAccountComboDto = new GLAccountComboDto();
				glAccountComboDto.setGlAccount(glAccount.getGlAccount());
				glAccountComboDto.setDescription(glAccount.getDescription());
				glAccountComboDtoList.add(glAccountComboDto);
			}
			return glAccountComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setGlAccountDao(GLAccountDao glAccountDao) {
		this.glAccountDao = glAccountDao;
	}

}
