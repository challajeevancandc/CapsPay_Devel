package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.NonSymmetryTaxDao;
import com.capspay.dto.system.NonSymmetryTaxDto;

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
	public List<NonSymmetryTaxDto> getNonSymmetryTaxComboList() {
		logger.info("NonSymmetryTaxDaoImpl -> getNonSymmetryTaxComboList");
		List<NonSymmetryTaxDto> nonSymmetryTaxDtoList = new ArrayList<NonSymmetryTaxDto>();
		try {
			nonSymmetryTaxDtoList = sessionTemplate.selectList("nonSymmetryTaxSqlMap.getNonSymmetryTaxList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
