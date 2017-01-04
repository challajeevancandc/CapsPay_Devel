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

import com.capspay.dao.eor.DirectDepositDao;
import com.capspay.dto.eor.DirectDepositDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class DirectDepositDaoImpl implements DirectDepositDao {
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@PersistenceContext
	private EntityManager entityManager;

	private static final Logger logger = LoggerFactory.getLogger(DirectDepositDaoImpl.class);

	@Override
	public List<DirectDepositDto> getDirectDepositList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit) {
		logger.info("DirectDepositDaoImpl -> getDirectDepositList");
		String orderCols = ApplicationConstants.EMPTY_STRING;
		Map<String, Object> parameters = new HashMap<String, Object>();
		
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "employeeName";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = "ASC";
		}		
		if ("checkNumber".equalsIgnoreCase(sortColumn)) {
			orderCols = "checkNumber "+ sortOrder; 
		}
		if ("employeeName".equalsIgnoreCase(sortColumn)) {
			orderCols = "employeeName "+ sortOrder; 
		}
		if ("ssn".equalsIgnoreCase(sortColumn)) {
			orderCols = "ssn "+ sortOrder; 
		}
		if ("customerNumber".equalsIgnoreCase(sortColumn)) {
			orderCols = "customerNumber "+ sortOrder; 
		}
		if ("invoiceGroupId".equalsIgnoreCase(sortColumn)) {
			orderCols = "invoiceGroupId "+ sortOrder; 
		}
		if ("invoiceId".equalsIgnoreCase(sortColumn)) {
			orderCols = "invoiceId "+ sortOrder; 
		}
		if ("batchId".equalsIgnoreCase(sortColumn)) {
			orderCols = "batchId "+ sortOrder; 
		}
		if ("checkAmount".equalsIgnoreCase(sortColumn)) {
			orderCols = "checkAmount "+ sortOrder; 
		}
		if ("employeeName".equalsIgnoreCase(sortColumn)) {
			orderCols = "employeeName "+ sortOrder; 
		}
		
		parameters.put("bankId", bankId);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		parameters.put("orderCols", orderCols);
		List<DirectDepositDto> directDepositList = sessionTemplate.selectList("directDepositSqlMap.getDirectDepositList", parameters);
		return directDepositList;
	}
		
}
