package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.UnionDao;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.Union;

/**
 * DB layer for ax_union_local(Unions) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class UnionDaoImpl implements UnionDao {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<UnionDto> getUnionList() {
		logger.info("UnionDaoImpl -> getUnionList");
		return sessionTemplate.selectList("unionSqlMap.getUnionList");
	}

	/**
	 * saving or update Unions data to database .
	 */
	@Override
	public Union saveOrUpdateUnion(Union union) {
		System.out.println("UnionDaoImpl -> saveOrUpdateUnion");
		logger.info("UnionDaoImpl -> saveOrUpdateUnion");
		return entityManager.merge(union);
	}
	
	/**
	 * Method to check union is in use or not before delete
	 * @param unionLocalId
	 * @return
	 */
	
	public Integer checkUnionIsInUseOrNot(final Long unionLocalId) {
		logger.info("UnionDaoImpl -> checkUnionIsInUseOrNot");
		return sessionTemplate.selectOne("unionSqlMap.checkUnionIsInUseOrNot", unionLocalId);
	}

	/**
	 * to get the all Union combo list 
	 * 
	 * @author pdevi
	 */

	@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) {
		logger.info("UnionDaoImpl -> getUnionComboList");
		List<UnionComboDto> unionComboList = new ArrayList<UnionComboDto>();
		unionComboList = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboList");
		return unionComboList;
	}
	
	/**
	 * to get the all Union combo list by Contract Type 
	 * 
	 * @author pdevi
	 */

	@Override
	public List<UnionComboDto> getUnionComboListByContractType(String contractType) {
		logger.info("UnionDaoImpl -> getUnionComboListByContractType");
		List<UnionComboDto> unionComboListByContractType = new ArrayList<UnionComboDto>();
		unionComboListByContractType = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboListByContractType",contractType);
		return unionComboListByContractType;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}	
}
