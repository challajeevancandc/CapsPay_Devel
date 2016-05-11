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
import com.capspay.model.timecard.Expense;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.ExpenseService;

@Service(value = "expenseService")
@Transactional
public class ExpenseServiceImpl extends ConcurrencyControllServiceUtility implements ExpenseService {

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
		try {
			Expense expense = new Expense();
			//Concurrency Control
			if (expenseDto.getTimecardExpenseId()  != null && expenseDto.getTimecardExpenseId() > 0) {
				expense = getEntityById(Expense.class, expenseDto.getTimecardExpenseId());
				checkConcurrencyControl(expense.getUpdateCount(), expenseDto.getUpdateCount());
			}
			//Save/Update/Delete
			expenseDto = this.expenseDao.saveOrUpdateExpense(expenseDto);
			/*//Save/Update/Delete
			BeanUtils.copyProperties(expenseDto, expense);
			if (expense.getTimecardExpenseId() == null || expense.getTimecardExpenseId() <= 0) {
				expense.setTimecardExpenseId(null);
				expense.setUpdateCount(0);
			} else {
				expense.setUpdateCount(expenseDto.getUpdateCount() + 1);
			}
			expense.setUpdateDatetime(new Date());
			expense = this.expenseDao.saveOrUpdateExpense(expense);
			BeanUtils.copyProperties(expense, expenseDto);*/
			return expenseDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto) throws Exception {
		logger.info("ExpenseServiceImpl -> updateTimecardHeaderExpenseTotals");
		try {
			expenseDto = this.expenseDao.updateTimecardHeaderExpenseTotals(expenseDto);
			return expenseDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public BigDecimal getTotalGross(Long timecardHeaderId) throws Exception {
		logger.info("ExpenseServiceImpl -> getTotalGross");
		try {
			return expenseDao.getTotalGross(timecardHeaderId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setExpenseDao(ExpenseDao expenseDao) {
		this.expenseDao = expenseDao;
	}

		

}
