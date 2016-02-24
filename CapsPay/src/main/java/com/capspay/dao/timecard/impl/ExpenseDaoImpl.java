package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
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

import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.timecard.ExpenseDto;

@Repository
public class ExpenseDaoImpl implements ExpenseDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ExpenseDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly) {
		logger.info("ExpenseDaoImpl -> getTimecardExpenseList");
		List<ExpenseDto> expenseList = new ArrayList<ExpenseDto>();
		if(isOtherExpenseOnly == 1) {
			expenseList = sessionTemplate.selectList("expenseSqlMap.getTimecardOtherExpenseList", timecardHeaderId);
		} else {
			expenseList = sessionTemplate.selectList("expenseSqlMap.getTimecardExpenseList", timecardHeaderId);
		}
		return expenseList;
	}

	@Override
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto) {
		logger.info("ExpenseDaoImpl -> saveOrUpdateExpense");
		expenseDto = entityManager.merge(expenseDto);
		return expenseDto;
	}
	
	@Override
	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId) {
		logger.info("ExpenseDaoImpl -> getContractExpenseScaleRate");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("expenseDefinitionId", expenseDefinitionId);
		sessionTemplate.selectOne("expenseSqlMap.getExpenseContractScaleRate", params);
		return sessionTemplate.selectOne("expenseSqlMap.getExpenseContractScaleRate", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	

}
