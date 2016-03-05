package com.capspay.dao.timecard.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.timecard.ExpenseAsignmentDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.model.timecard.Expense;
import com.capspay.utils.ApplicationConstants;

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

	/*@Override
	public Expense saveOrUpdateExpense(Expense expense) {
		logger.info("ExpenseDaoImpl -> saveOrUpdateExpense");
		expense = entityManager.merge(expense);
		return expense;
	}*/
	
	@Override
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto) {
		//Get Latest Total
		BigDecimal toalExpenses = sessionTemplate.selectOne("expenseSqlMap.getTotalExpenses", expenseDto.getTimecardHeaderId());
		if(toalExpenses == null) {
			expenseDto.setTotalExpenses(ApplicationConstants.ZERO);
		} else {
			expenseDto.setTotalExpenses(toalExpenses);
		}
		
		BigDecimal totalGross = sessionTemplate.selectOne("expenseSqlMap.getTotalExpenses", expenseDto.getTimecardHeaderId());
		
		if(totalGross == null) {
			expenseDto.setTotalGross(ApplicationConstants.ZERO);
		} else {
			expenseDto.setTotalGross(totalGross);
		}
		
		BigDecimal gross = expenseDto.getTotalGross().add(expenseDto.getTotalExpenses()).setScale(2, RoundingMode.HALF_UP);
		expenseDto.setTotalGross(gross);
		//Update Total Expenses on TCH
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("totalExpenses", expenseDto.getTotalExpenses());
		params.put("timecardHeaderId", expenseDto.getTimecardHeaderId());
		sessionTemplate.update("expenseSqlMap.updateTotalExpensesInTimeCardHeaderByTimecardHeaderId", params);
		return expenseDto;
	}

	/*@Override
	public ExpenseDto getExpenseTotals(ExpenseDto expenseDto) {
		BigDecimal toalExpenses = sessionTemplate.selectOne("expenseSqlMap.getTotalExpenses", expenseDto.getTimecardHeaderId());
		if(toalExpenses == null) {
			expenseDto.setTotalExpenses(ApplicationConstants.ZERO);
		} else {
			expenseDto.setTotalExpenses(toalExpenses);
		}
		
		BigDecimal totalGross = sessionTemplate.selectOne("expenseSqlMap.getTotalExpenses", expenseDto.getTimecardHeaderId());
		
		if(totalGross == null) {
			expenseDto.setTotalGross(ApplicationConstants.ZERO);
		} else {
			expenseDto.setTotalGross(totalGross);
		}
		
		BigDecimal gross = expenseDto.getTotalGross().add(expenseDto.getTotalExpenses()).setScale(2, RoundingMode.HALF_UP);
		expenseDto.setTotalGross(gross);
		return expenseDto;
	}*/

	/*@Override
	public void updateExpensesOnTimeCardHeaderByTimecardHeaderId(
			Long timecardHeaderId, Integer updateCount, BigDecimal totalExpenses) {
		// TODO Auto-generated method stub
		
	}*/

	@Override
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto) {
		ExpenseAsignmentDto expenseAsignmentDto = new ExpenseAsignmentDto();
		expenseAsignmentDto.setExpenseCode(expenseDto.getExpenseCode());
		expenseAsignmentDto.setWorkZone(ApplicationConstants.EMPTY_STRING);
		expenseAsignmentDto.setProd("On");
		expenseAsignmentDto.setBudget("");
		expenseAsignmentDto.setTimecardHeaderId(expenseDto.getTimecardHeaderId());
		//first, get the expense definition and tracking key mapping
		if((new Integer(0)).equals(expenseDto.getTk1Allow())) {
			expenseAsignmentDto = getExpenseAssignmentInfo(expenseAsignmentDto);
			if(expenseAsignmentDto != null) {
				expenseDto.setTk1Value(expenseAsignmentDto.getTk1Value());
				expenseDto.setTk2Value(expenseAsignmentDto.getTk2Value());
				expenseDto.setTk3Value(expenseAsignmentDto.getTk3Value());
				expenseDto.setTk4Value(expenseAsignmentDto.getTk4Value());
				expenseDto.setTk5Value(expenseAsignmentDto.getTk5Value());
				expenseDto.setTk6Value(expenseAsignmentDto.getTk6Value());
				expenseDto.setTk7Value(expenseAsignmentDto.getTk7Value());
				expenseDto.setTk8Value(expenseAsignmentDto.getTk8Value());
				expenseDto.setTk9Value(expenseAsignmentDto.getTk9Value());
				expenseDto.setTk10Value(expenseAsignmentDto.getTk10Value());
			}
		}
		/*if(expenseDto.getProjectLocationId() != null && ((new Integer(0)).equals(expenseDto.getProjectLocationId()))) {
			expenseDto.setProjectLocationId(null);
			expenseDto.setLocationId(null);
		}*/
		
		Long timecardExpenseIdExists = null;
		if(expenseDto.getDeleted().equals(0)) {
			Map<String, Object> params  = new HashMap<String, Object>();
			params.put("timecardHeaderId", expenseDto.getTimecardHeaderId());
			params.put("expenseDefinitionId", expenseDto.getExpenseDefinitionId());
			params.put("timecardExpenseId", expenseDto.getTimecardExpenseId());
			timecardExpenseIdExists = sessionTemplate.selectOne("expenseSqlMap.checkForDuplicateTimecardExpense", params);
			if(timecardExpenseIdExists != null) {
				expenseDto.setMessage("Expense name has been used on another row.");
			}
		}
		
		if(expenseDto.getProjectLocationId() != null)  {
			Integer locationId = sessionTemplate.selectOne("expenseSqlMap.getLocationId", expenseDto.getProjectLocationId());
			expenseDto.setLocationId(locationId);
		}
		
		Expense expense = new Expense();
		//Save/Update/Delete
		BeanUtils.copyProperties(expenseDto, expense);
		if (expense.getTimecardExpenseId() == null || expense.getTimecardExpenseId() <= 0) {
			expense.setTimecardExpenseId(null);
			expense.setUpdateCount(0);
		} else {
			expense.setUpdateCount(expenseDto.getUpdateCount() + 1);
		}
		expense.setUpdateDatetime(new Date());
		expense = entityManager.merge(expense);
		BeanUtils.copyProperties(expense, expenseDto);
		
		/*if(expense != null) {
			insertTimecardGross(expenseDto.getBatchId(), expenseDto.getTimecardHeaderId(), expenseDto.getUpdateUser());
		}*/
		// update total expense
		expenseDto = updateTimecardHeaderExpenseTotals(expenseDto);
		return expenseDto;
	}
	
	@Override
	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId) {
		logger.info("ExpenseDaoImpl -> getContractExpenseScaleRate");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("expenseDefinitionId", expenseDefinitionId);
		return sessionTemplate.selectOne("expenseSqlMap.getExpenseContractScaleRate", params);
	}
	
	@Override
	public void insertTimecardGross(Long batchId, Long timecardHeaderId, Integer updateUser) {
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		sessionTemplate.insert("expenseSqlMap.usp_accept_batch", params);
	}

	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public ExpenseAsignmentDto getExpenseAssignmentInfo(ExpenseAsignmentDto expenseAsignmentDto) {
		if(expenseAsignmentDto.getTimecardHeaderId() != null && expenseAsignmentDto.getTimecardHeaderId() > 0) {
			expenseAsignmentDto = sessionTemplate.selectOne("expenseSqlMap.getExpenseAssignmentParamsFromTimecard", expenseAsignmentDto.getTimecardHeaderId());
		}
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", expenseAsignmentDto.getContractId());
		params.put("batchId", expenseAsignmentDto.getBatchId());
		params.put("contractUnionId", expenseAsignmentDto.getContractUnionId());
		params.put("scheduleId", expenseAsignmentDto.getScheduleId());
		params.put("scheduleOccupationId", expenseAsignmentDto.getScheduleOccupationId());
		params.put("contractType", expenseAsignmentDto.getContractType());
		params.put("budget", expenseAsignmentDto.getBudget());
		params.put("hireLocationId", expenseAsignmentDto.getHireLocationId());
		params.put("workZone", expenseAsignmentDto.getWorkZone());
		params.put("prod", expenseAsignmentDto.getProd());
		params.put("expenseCode", expenseAsignmentDto.getExpenseCode());
		
		//check for batch-level assignments
		expenseAsignmentDto = sessionTemplate.selectOne("expenseSqlMap.getBatchExpenseDefAndAssignmentList", params);
		if(expenseAsignmentDto == null ) {
			expenseAsignmentDto = sessionTemplate.selectOne("expenseSqlMap.getExpenseDefAndAssignmentList", params);
		}
		return expenseAsignmentDto;
	}

	

	
	

}
