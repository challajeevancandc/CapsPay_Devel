package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.NonSymmetryTaxDao;
import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.model.system.NonSymmetryTax;
import com.capspay.model.system.NonSymmetryTaxClient;

/**
 * @author apuppala
 *
 */
@Repository
public class NonSymmetryTaxDaoImpl implements NonSymmetryTaxDao {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * get all Non-Symmetry Tax list of System Module
	 * 
	 * @return NonSymmetryTaxDtoList
	 */
	@Override
	public List<NonSymmetryTaxDto> getNonSymmetryTaxList() {
		logger.info("NonSymmetryTaxDaoImpl -> getNonSymmetryTaxList");
		List<NonSymmetryTaxDto> nonSymmetryTaxDtoList = new ArrayList<NonSymmetryTaxDto>();
		nonSymmetryTaxDtoList = sessionTemplate.selectList("nonSymmetryTaxSqlMap.getNonSymmetryTaxList");
		return nonSymmetryTaxDtoList;
	}
	
	@Override
	public List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Long nonSymmetryTaxId) {
		logger.info("NonSymmetryTaxDaoImpl -> getNonSymmetryTaxClientListForTax");
		List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList = new ArrayList<NonSymmetryTaxClientDto>();
		nonSymmetryTaxClientDtoList = sessionTemplate.selectList("nonSymmetryTaxSqlMap.getNonSymmetryTaxClientListForTax", nonSymmetryTaxId);
		return nonSymmetryTaxClientDtoList;
	}
	
	@Override
	public NonSymmetryTax saveOrUpdateNonSymmetryTax(NonSymmetryTax nonSymmetryTax) {
		nonSymmetryTax = entityManager.merge(nonSymmetryTax);
		return nonSymmetryTax;
	}

	@Override
	public void deleteNonSymmetryTaxClientListForTax(final Long nonSymmetryTaxId, Integer updateUser) {
		Map<String, Object> param = new HashMap<String, Object>();		
		param.put("nonSymmetryTaxId", nonSymmetryTaxId);
		param.put("updateUser", updateUser);
		sessionTemplate.update("nonSymmetryTaxSqlMap.deleteNonSymmetryTaxClientListForTax", param);
	}

	@Override
	public NonSymmetryTaxClient saveNonSymmetryTaxClient(NonSymmetryTaxClient nonSymmetryTaxClient) {
		nonSymmetryTaxClient = entityManager.merge(nonSymmetryTaxClient);
		return nonSymmetryTaxClient;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
