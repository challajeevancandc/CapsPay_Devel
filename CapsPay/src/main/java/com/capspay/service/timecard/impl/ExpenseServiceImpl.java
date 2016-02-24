package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.service.timecard.ExpenseService;

@Service(value = "expenseService")
@Transactional
public class ExpenseServiceImpl implements ExpenseService {

	private static final Logger logger = LoggerFactory.getLogger(ExpenseServiceImpl.class);

	@Autowired
	private ExpenseDao expenseDao;
	
	@Override
	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly) throws Exception {
		logger.info("ExpenseServiceImpl -> getTimecardExpenseList");
		List<ExpenseDto> expenseDtoList = new ArrayList<ExpenseDto>();
		try {
			expenseDtoList = expenseDao.getTimecardExpenseList(timecardHeaderId, isOtherExpenseOnly);		
			return expenseDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId) throws Exception {
		logger.info("ExpenseServiceImpl -> getContractExpenseScaleRate");
		try {
			return expenseDao.getContractExpenseScaleRate(contractId, expenseDefinitionId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		
	}

	@Override
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto) throws Exception {
		logger.info("ExpenseServiceImpl -> saveOrUpdateExpense");
		expenseDto = expenseDao.saveOrUpdateExpense(expenseDto);
		return null;
	}
	
	public void setExpenseDao(ExpenseDao expenseDao) {
		this.expenseDao = expenseDao;
	}

	

}
