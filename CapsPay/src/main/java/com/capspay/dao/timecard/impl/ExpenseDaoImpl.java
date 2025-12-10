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
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.timecard.ExpenseAsignmentDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.model.timecard.Expense;
import com.capspay.utils.CommonUtil;

@Repository
public class ExpenseDaoImpl implements ExpenseDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ExpenseDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;


	@Override
	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly) {
		logger.info("ExpenseDaoImpl -> getTimecardExpenseList");
		List<ExpenseDto> expenseList = new ArrayList<ExpenseDto>();
		if (isOtherExpenseOnly != null && isOtherExpenseOnly == 1) {
			expenseList = sessionTemplate.selectList("expenseSqlMap.getTimecardOtherExpenseList", timecardHeaderId);
		} else {
			expenseList = sessionTemplate.selectList("expenseSqlMap.getTimecardExpenseList", timecardHeaderId);
		}
		return expenseList;
	}

		
	@Override
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto) {
		//Get Latest Total
		BigDecimal toalExpenses = sessionTemplate.selectOne("expenseSqlMap.getTotalExpenses", expenseDto.getTimecardHeaderId());
		if(toalExpenses == null) {
			expenseDto.setTotalExpenses(BigDecimal.ZERO);
		} else {
			expenseDto.setTotalExpenses(toalExpenses);
		}
		
		sessionTemplate.update("timecardSqlMap.updateTimecardHeaderTotals", expenseDto.getTimecardHeaderId());
		sessionTemplate.update("timecardSqlMap.updateExpensePayTypeFlags",expenseDto.getTimecardHeaderId());
		return expenseDto;
	}
	
	@Override
	public ExpenseDto checkForDuplicateTimecardExpense(ExpenseDto expenseDto) {
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", expenseDto.getTimecardHeaderId());
		params.put("expenseDefinitionId", expenseDto.getExpenseDefinitionId());
		params.put("timecardExpenseId", expenseDto.getTimecardExpenseId() == null ? 0 : expenseDto.getTimecardExpenseId());
		Long timecardExpenseIdExists = sessionTemplate.selectOne("expenseSqlMap.checkForDuplicateTimecardExpense", params);
		if(timecardExpenseIdExists != null) {
			expenseDto.setMessage("Expense name has been used on another row.");
		}
		return expenseDto; 
	}
	
	@Override
	public void htgUpdateExpenseLinePayTypeByTiemcard(final Long timecardHeaderId) {
		sessionTemplate.update("expenseSqlMap.htgUpdateExpenseLinePayTypeByTiemcard", timecardHeaderId);
	}

	
	@Override
	public Expense saveOrUpdateExpense(Expense expense) {
		expense = entityManager.merge(expense);
		entityManager.flush();
		return expense;
	}
	
	@Override
	public BigDecimal getTotalGross(Long timecardHeaderId) {
		logger.info("ExpenseDaoImpl -> getContractExpenseScaleRate");
		return sessionTemplate.selectOne("timecardSqlMap.getTotalGross", timecardHeaderId);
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
	
	@Override
	public Integer getLocationId(final Integer projectLocationId) {
		return sessionTemplate.selectOne("expenseSqlMap.getLocationId",  projectLocationId);
		
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}


	@Override
	public void deleteAllExpenseForTimecard(Long timecardHeaderId, Integer updateUser, String expCode) {
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		params.put("expCode", expCode);
		sessionTemplate.update("expenseSqlMap.deleteAllExpenseForTimecard", params);
		
	}

	@Override
	public List<ProjectEmployeeExpenseDto> getExpenseListByProjEmp( Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId) {
		logger.info("ExpenseDaoImpl -> getExpenseListByProjEmp");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("occupationId", occupationId);
		params.put("timecardHeaderId", timecardHeaderId);
		
		return sessionTemplate.selectList("expenseSqlMap.getExpenseListByProjEmp", params);
	}	
	@Override
	public String gettimecardWorkendDateDetails(Long timecardHeaderId) {
		List<String> result   = sessionTemplate.selectList("expenseSqlMap.getMaxWorkEndDateByTimecardId", timecardHeaderId);
		if(result != null && !result.isEmpty()) {
			return result.get(0);
		}
		return null;
	}
	@Override
	public List<Integer> getExpenseDefIds(Long timecardHeaderId) {
		logger.info("ExpenseDaoImpl -> getExpenseDefIds");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		return sessionTemplate.selectList("expenseSqlMap.getExpenseDefIds", params);
	}
	
	@Override
	public Boolean getMileageDetails(Long timecardHeaderId) {
		Integer exist =  sessionTemplate.selectOne("expenseSqlMap.getMileageDetails", timecardHeaderId);
		return CommonUtil.nullCheck(exist)==0 ? false : true; 
	}


	@Override
	public Integer isValidContract(Integer contractId, Integer projectId){
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("projectId", projectId);
		return sessionTemplate.selectOne("expenseSqlMap.isValidContract", params);
	}

	@Override
	public List<Map<String, Object>> getReimbursementsList(String searchParam) {
		return externalRSessionTemplate.selectList("expenseSqlMap.getReimbursementsList", searchParam);
		}

	@Override
	public List<String> getPaidDatesForEmployee(Integer clientId, Integer eorEmployeeId) {
		logger.info("ExpenseDaoImpl -> getPaidDatesForEmployee");
		List<String> paidDates = new ArrayList<>();
        Map<String, Object> params  = new HashMap<String, Object>();
        params.put("clientId", clientId);
        params.put("eorEmployeeId", eorEmployeeId);
		paidDates = sessionTemplate.selectList("expenseSqlMap.getPaidDatesForEmployee", params);
		return paidDates == null || paidDates.isEmpty() ? null : paidDates;
	}

	@Override
	public List<String> getKitRentalDatesForEmployee(Integer clientId, Integer eorEmployeeId) {
		logger.info("ExpenseDaoImpl -> getKitRentalDatesForEmployee");
		List<String> rentalDates = new ArrayList<>();
        Map<String, Object> params  = new HashMap<String, Object>();
        params.put("clientId", clientId);
        params.put("eorEmployeeId", eorEmployeeId);
		rentalDates = sessionTemplate.selectList("expenseSqlMap.getKitRentalDatesForEmployee", params);
		return rentalDates == null || rentalDates.isEmpty() ? null : rentalDates;
	}

    @Override
    public Integer checkingDeletedDatesForKitRental (Integer clientId, Integer eorEmployeeId, String deletedDates) {
        Map<String, Object> params  = new HashMap<String, Object>();
        params.put("clientId", clientId);
        params.put("eorEmployeeId", eorEmployeeId);
        params.put("deletedDates", deletedDates);
        Integer checkingDeletedDatesForKitRental = sessionTemplate.selectOne("expenseSqlMap.checkingDeletedDatesForKitRental", params);
        return checkingDeletedDatesForKitRental;
    }
}
