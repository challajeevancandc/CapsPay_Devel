package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.BillingSuiDao;
import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.model.eor.BillingSui;

/**
 * DB layer for cl_client_sui(BillingSui) table
 * 
 * @author bpatil
 * 
 */
@Repository
public class BillingSuiDaoImpl implements BillingSuiDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BillingSuiDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessiontemplate;
	
	public List<BillingSuiDto> getBillingSuiList(Integer eorId, Integer year) {
		logger.info("BillingSuiDaoImpl -> getBillingSuiList");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorId", eorId);
		parameter.put("year", year);
		return sessiontemplate.selectList("billingSuiSqlMap.getBillingSuiList", parameter);
	}

	/**
	 * saving or update BillingSui data to database .
	 */
	@Override
	public BillingSui saveOrUpdateBillingSui(BillingSui billingSui) {
		logger.info("BillingSuiDaoImpl -> saveOrUpdateBillingSui");
		billingSui = entityManager.merge(billingSui);
		return billingSui;
	}

	/**
	 * to get the all Year combo list from BillingSui
	 * 
	 * @author apuppala
	 */
	@Override
	public List<BillingSuiDto> getYearBillingSuiComboList(final Integer eorId, final String filterParam) {

		logger.info("BillingSuiDaoImpl -> getYearBillingSuiComboList");
		return sessiontemplate.selectList("billingSuiSqlMap.getYearBillingSuiComboList", eorId);
	}
		
	public void setSessiontemplate(SqlSessionTemplate sessiontemplate) {
		this.sessiontemplate = sessiontemplate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


}
