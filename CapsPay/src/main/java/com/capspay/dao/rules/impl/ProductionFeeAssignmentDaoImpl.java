package com.capspay.dao.rules.impl;
import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ProductionFeeAssignmentDao;
import com.capspay.dto.rules.ProductionFeeAssignmentDto;
import com.capspay.model.rules.ProductionFeeAssignment;

@Repository
public class ProductionFeeAssignmentDaoImpl implements ProductionFeeAssignmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProductionFeeAssignmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	/**
	 * Get Production Fee Assignment List
	 */
	@Override
	public List<ProductionFeeAssignmentDto> getProductionFeeAssignmentList(Integer contractId) {
		logger.info("ProductionFeeAssignmentDaoImpl -> getProductionFeeAssignmentList");
		List<ProductionFeeAssignmentDto> productionFeeAssignmentList = new ArrayList<ProductionFeeAssignmentDto>();
		try {
			productionFeeAssignmentList = sessionTemplate.selectList("productionFeeAssignmentSqlMap.getProductionFeeAssignmentList", contractId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return productionFeeAssignmentList;
	}

	/**
	 * saving or update Production Fee Assignment data to database .
	 */
	@Override
	public ProductionFeeAssignment saveOrUpdateProductionFeeAssignment(ProductionFeeAssignment productionFeeAssignment) {
		logger.info("ProductionFeeAssignmentDaoImpl -> saveOrUpdateProductionFeeAssignment");
		try {
			productionFeeAssignment = entityManager.merge(productionFeeAssignment);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return productionFeeAssignment;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
