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

import com.capspay.dao.system.ExpenseDefinitionDao;
import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.dto.timecard.TimecardExpenseComboDto;
import com.capspay.model.system.ExpenseDefinition;
import com.capspay.model.system.ExpenseScaleRate;

@Repository
public class ExpenseDefinitionDaoImpl implements ExpenseDefinitionDao {

	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@SuppressWarnings("unchecked")
	@Override
	public List<ExpenseDefinition> getExpenseDefinitionList() {
		logger.info("ExpenseDefinitionDaoImpl -> getExpenseDefinitionList");
		return entityManager.createNamedQuery(ExpenseDefinition.GET_EXPENSE_DEFINITION_LIST).getResultList();
	}

	@Override
	public ExpenseDefinition saveOrUpdateExpenseDefinition(ExpenseDefinition expenseDefinition) {
		logger.info("ExpenseDefinitionDaoImpl -> saveOrUpdateExpenseDefinition");
		expenseDefinition = entityManager.merge(expenseDefinition);
		return expenseDefinition;
	}

	@Override
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() {
		logger.info("ExpenseDefinitionDaoImpl -> getExpenseDefinitionComboList");
		return sessionTemplate.selectList("expenseDefinitionComboSqlMap.getexpenseDefinitionComboList");
	}
	
	@Override
	public List<TimecardExpenseComboDto> getExpenseDefinitionComboListForTimecard(Integer isOtherExpenseOnly) {
		logger.info("ExpenseDefinitionDaoImpl -> getExpenseDefinitionComboListForTimecard");
		List<TimecardExpenseComboDto> expenseDefinitionList = new ArrayList<TimecardExpenseComboDto>();
		if(isOtherExpenseOnly == 1) {
			expenseDefinitionList = sessionTemplate.selectList("expenseDefinitionComboSqlMap.getOtherExpenseDefinitionComboListForTimecard");
		} else {
			expenseDefinitionList = sessionTemplate.selectList("expenseDefinitionComboSqlMap.getExpenseDefinitionComboListForTimecard");
		}
		return expenseDefinitionList;
	}

	@Override
	public ExpenseScaleRate saveOrUpdateExpenseScaleRate(ExpenseScaleRate expenseScaleRate) {
		logger.info("ExpenseDefinitionDaoImpl -> saveOrUpdateExpenseScaleRate");
		expenseScaleRate = entityManager.merge(expenseScaleRate);
		return expenseScaleRate;
	}
	
	@Override
	public boolean checkExpenceDefinitionInUse(Integer expenceDefinitionId) {
		logger.info("ExpenseDefinitionDaoImpl -> checkExpenceDefinitionInUse");
		boolean status = false;
		Long timecardHeaderId = sessionTemplate.selectOne("expenseDefinitionComboSqlMap.checkExpenceDefinitionInUse", expenceDefinitionId);
		if (timecardHeaderId != null) {
			status = true;
		} 
		return status;
	}
	
	

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
