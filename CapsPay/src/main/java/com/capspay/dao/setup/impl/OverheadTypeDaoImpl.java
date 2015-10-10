package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.OverheadTypeDao;
import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.model.setup.OverheadType;

/**
 * DB layer for cc_overhead_type(Overhead Type) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class OverheadTypeDaoImpl implements OverheadTypeDao {
	private static final Logger logger = LoggerFactory.getLogger(OverheadTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<OverheadType> getOverheadTypeList(Long eorId) {
		logger.info("OverheadTypeDaoImpl -> getOverheadTypeList");
		List<OverheadType> overheadTypeList = new ArrayList<OverheadType>();
		try {
			Query resultQuery = entityManager.createNamedQuery(OverheadType.GET_OVERHEAD_TYPE_LIST);
			resultQuery.setParameter("eorId", eorId);
			overheadTypeList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return overheadTypeList;
	}

	/**
	 * saving or update OverheadType data to database .
	 */
	@Override
	public OverheadType saveOrUpdateOverheadType(OverheadType overheadType) {
		logger.info("OverheadTypeDaoImpl -> saveOrUpdateOverheadType");
		overheadType= entityManager.merge(overheadType);
		return overheadType;
	}

	/**
	 * to get the all OverheadType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	public List<OverheadTypeComboDto> getOverheadTypeComboList(Long eorId) {
		logger.info("OverheadTypeDaoImpl -> getOverheadTypeComboList");
		List<OverheadTypeComboDto> overheadTypeComboDtoList = new ArrayList<OverheadTypeComboDto>();
		try {
			overheadTypeComboDtoList = sessionTemplate.selectList("overheadTypeComboSqlMap.getOverheadTypeComboList", eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return overheadTypeComboDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
