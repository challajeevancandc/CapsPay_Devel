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

import com.capspay.dao.setup.FeeTypeDao;
import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.model.setup.FeeType;
/**
 * DB layer for cf_fee_type(FeeType) table
 * 
 * @author svangara
 * 
 */
@Repository
public class FeeTypeDaoImpl implements FeeTypeDao {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	
	@Override
	@SuppressWarnings("unchecked")
	public List<FeeType> getFeeTypeList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeList");
		Query resultQuery = entityManager.createNamedQuery(FeeType.GET_FEE_TYPE_LIST);
		resultQuery.setFirstResult(startIndex);
		resultQuery.setMaxResults(pageSize);
		
		return (List<FeeType>) resultQuery.getResultList();
	}

	public Long getTotalFeeType(String filter) {
		Query resultQuery = entityManager.createNamedQuery(FeeType.GET_FEE_TYPE_COUNT);
		Long feeTypeCount = (Long) resultQuery.getSingleResult();
		return feeTypeCount;
	}

	/**
	 * saving or update FeeType data to database .
	 */
	@Override
	public FeeType saveOrUpdateFeeType(FeeType feeType) {
		feeType = entityManager.merge(feeType);
		return feeType;
	}

	/**
	 * to get the all FeeType combo list
	 * 
	 * @author svangara
	 */

//	@Override
//	@SuppressWarnings("unchecked")
//	public List<FeeType> getFeeTypeComboList(String filterParam) {
//		List<FeeType> feeTypeComboList = new ArrayList<FeeType>();
//		logger.info("FeeTypeDaoImpl -> getFeeTypeComboList");
//		try {
//			//return (List<FeeType>) entityManager.createNamedQuery(FeeType.GET_FEE_TYPE_COMBO_LIST).getResultList();
//		} catch (Exception e) {
//			e.printStackTrace();
//		}
//		return feeTypeComboList;
//	}

	/**
	 * to get the all FeeType combo list
	 * 
	 */

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeComboList");
		feeType = "";
		List<FeeTypeComboDto> feeTypeComboList = new ArrayList<FeeTypeComboDto>();
		feeTypeComboList = sessionTemplate.selectList("feeTypeComboSqlMap.getFeeTypeComboList",feeType);
		return feeTypeComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	
}
