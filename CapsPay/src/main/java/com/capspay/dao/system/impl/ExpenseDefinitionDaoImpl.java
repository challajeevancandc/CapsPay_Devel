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
import com.capspay.model.system.ExpenseDefinition;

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
		List<ExpenseDefinition> expenseDefinitionList = new ArrayList<ExpenseDefinition>();
		logger.info("ExpenseDefinitionDaoImpl -> getExpenseDefinitionList");
		try {
			expenseDefinitionList = entityManager.createNamedQuery(ExpenseDefinition.GET_EXPENSE_DEFINITION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinitionList;
	}

	/**
	 * saving or update ExpenseDefinition data to database .
	 */
	@Override
	public ExpenseDefinition saveOrUpdateExpenseDefinition(ExpenseDefinition expenseDefinition) {

		logger.info("ExpenseDefinitionDaoImpl -> saveOrUpdateExpenseDefinition");
		try {
			expenseDefinition = entityManager.merge(expenseDefinition);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinition;
	}

	@Override
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() {
		logger.info("ExpenseDefinitionDaoImpl -> getExpenseDefinitionComboList");
		List<ExpenseDefinitionDto> expenseDefinitionDtoList = new ArrayList<ExpenseDefinitionDto>();
		try {
			expenseDefinitionDtoList = sessionTemplate.selectList("expenseDefinitionComboSqlMap.getexpenseDefinitionComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinitionDtoList;
	}

}
