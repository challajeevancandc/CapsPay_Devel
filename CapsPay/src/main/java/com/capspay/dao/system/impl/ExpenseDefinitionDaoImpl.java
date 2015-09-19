package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.ExpenseDefinitionDao;
import com.capspay.model.system.ExpenseDefinition;

@Repository
public class ExpenseDefinitionDaoImpl implements ExpenseDefinitionDao {

	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionDaoImpl.class);
	
	
	@PersistenceContext
	private EntityManager entityManager;

	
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

}
