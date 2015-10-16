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

import com.capspay.dao.setup.ProductLineDao;
import com.capspay.dto.combo.ProductLineComboDto;
import com.capspay.model.setup.ProductLine;

/**
 * DB layer for ax_product_line(Productline) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ProductLineDaoImpl implements ProductLineDao {
	private static final Logger logger = LoggerFactory.getLogger(ProductLineDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<ProductLine> getProductLineList() {
		logger.info("ProductLineDaoImpl -> getProductLineList");
		List<ProductLine> productLineList = new ArrayList<ProductLine>();
		Query resultQuery = entityManager.createNamedQuery(ProductLine.GET_PRODUCT_LINE_LIST);
		productLineList = resultQuery.getResultList();
		return productLineList;
	}

	/**
	 * saving or update Salesperson data to database .
	 */
	@Override
	public ProductLine saveOrUpdateProductLine(ProductLine productLine) {
		logger.info("ProductLineDaoImpl -> saveOrUpdateProductLine");
		productLine = entityManager.merge(productLine);
		return productLine;
	}
	
	@Override
	public List<ProductLineComboDto> getProductLineComboList() {
		logger.info("ProductLineDaoImpl -> getProductLineComboList");
		List<ProductLineComboDto> productLineComboList = new ArrayList<ProductLineComboDto>();
		try {
			productLineComboList = sessionTemplate.selectList("productLineComboSqlMap.getProductLineComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return productLineComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
