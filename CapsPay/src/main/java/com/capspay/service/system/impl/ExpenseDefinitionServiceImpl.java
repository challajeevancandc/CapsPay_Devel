package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.ExpenseDefinitionDao;
import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.dto.system.ExpenseScaleRateDto;
import com.capspay.dto.timecard.TimecardExpenseComboDto;
import com.capspay.model.security.User;
import com.capspay.model.system.ExpenseDefinition;
import com.capspay.model.system.ExpenseScaleRate;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.ExpenseDefinitionService;

@Service(value = "expenseDefinitionService")
@Transactional
public class ExpenseDefinitionServiceImpl extends ConcurrencyControllServiceUtility implements ExpenseDefinitionService {

	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionServiceImpl.class);

	@Autowired
	ExpenseDefinitionDao expenseDefinitionDao;

	@Override
	@Transactional(readOnly = true)
	public List<ExpenseDefinitionDto> getExpenseDefinitionList() throws Exception {
		logger.info("ExpenseDefinitionServiceImpl -> getExpenseDefinitionList");
		try {
			List<ExpenseDefinition> expenseDefinitionList = expenseDefinitionDao.getExpenseDefinitionList();
			List<ExpenseDefinitionDto> result = new ArrayList<ExpenseDefinitionDto>();
			User user = new User();
			for (ExpenseDefinition expenseDefinition : expenseDefinitionList) {
				ExpenseDefinitionDto expenseDefinitionDto = new ExpenseDefinitionDto();
				BeanUtils.copyProperties(expenseDefinition, expenseDefinitionDto);

				List<ExpenseScaleRate> expenseScaleRatesList = expenseDefinition.getExpenseScaleRates();
				List<ExpenseScaleRateDto> expenseScaleRatesDtoList = new ArrayList<ExpenseScaleRateDto>();
				if (expenseScaleRatesList != null && !expenseScaleRatesList.isEmpty()) {
					for (ExpenseScaleRate expenseScaleRate : expenseScaleRatesList) {
						ExpenseScaleRateDto expenseScaleRateDto = new ExpenseScaleRateDto();
						BeanUtils.copyProperties(expenseScaleRate, expenseScaleRateDto);
						expenseScaleRatesDtoList.add(expenseScaleRateDto);
					}
				}
				
				if (expenseDefinition.getUpdateUser() != null) {
					user = getEntityById(User.class, expenseDefinition.getUpdateUser());
					if (user != null) {
						expenseDefinitionDto.setUserId(user.getUserId());
					}
				}
				
				expenseDefinitionDto.setExpenseScaleRateList(expenseScaleRatesDtoList);
				result.add(expenseDefinitionDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public ExpenseDefinitionDto saveOrUpdateExpenseDefinition(ExpenseDefinitionDto expenseDefinitionDto) throws Exception {
		logger.info("ExpenseDefinitionServiceImpl -> saveOrUpdateExpenseDefinition");
		try {
			ExpenseDefinition expenseDefinition = new ExpenseDefinition();
			if(expenseDefinitionDto.getDeleted() != null && expenseDefinitionDto.getDeleted() == 1) {
				boolean inUse = expenseDefinitionDao.checkExpenceDefinitionInUse(expenseDefinitionDto.getExpenseDefinitionId());
				if(inUse) {
					throw new Exception("Cannot delete expense definition '" + expenseDefinitionDto.getExpenseName() + "' as it is in use");
				}
			}
			// concurrency Control
			if (expenseDefinitionDto.getExpenseDefinitionId() != null && expenseDefinitionDto.getExpenseDefinitionId() > 0) {
				expenseDefinition = (ExpenseDefinition) getEntityById(ExpenseDefinition.class, expenseDefinitionDto.getExpenseDefinitionId());
				checkConcurrencyControl(expenseDefinition.getUpdateCount(), expenseDefinitionDto.getUpdateCount());
			}

			BeanUtils.copyProperties(expenseDefinitionDto, expenseDefinition);

			if (expenseDefinition.getExpenseDefinitionId() == null || expenseDefinition.getExpenseDefinitionId() <= 0) {
				expenseDefinition.setExpenseDefinitionId(0);
				expenseDefinition.setUpdateCount(0);
			} else {
				expenseDefinition.setUpdateCount(expenseDefinitionDto.getUpdateCount() + 1);
			}

			expenseDefinition.setUpdateDatetime(new Date());
			expenseDefinition = this.expenseDefinitionDao.saveOrUpdateExpenseDefinition(expenseDefinition);

			if (expenseDefinitionDto.getExpenseScaleRateList() != null && !expenseDefinitionDto.getExpenseScaleRateList().isEmpty()) {
				ExpenseScaleRate expenseScaleRate = new ExpenseScaleRate();
				BeanUtils.copyProperties(expenseDefinitionDto.getExpenseScaleRateList().get(0), expenseScaleRate);
				expenseScaleRate.setUpdateDatetime(new Date());
				expenseScaleRate.setExpenseDefinitionId(expenseDefinition.getExpenseDefinitionId());
				expenseDefinitionDao.saveOrUpdateExpenseScaleRate(expenseScaleRate);
			}

			BeanUtils.copyProperties(expenseDefinition, expenseDefinitionDto);

			List<ExpenseScaleRate> expenseScaleRatesList = expenseDefinition.getExpenseScaleRates();
			List<ExpenseScaleRateDto> expenseScaleRatesDtoList = new ArrayList<ExpenseScaleRateDto>();
			if (expenseScaleRatesList != null && !expenseScaleRatesList.isEmpty()) {
				for (ExpenseScaleRate expenseScaleRate : expenseScaleRatesList) {
					ExpenseScaleRateDto expenseScaleRateDto = new ExpenseScaleRateDto();
					BeanUtils.copyProperties(expenseScaleRate, expenseScaleRateDto);
					expenseScaleRatesDtoList.add(expenseScaleRateDto);
				}
			}
			expenseDefinitionDto.setExpenseScaleRateList(expenseScaleRatesDtoList);
			return expenseDefinitionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() throws Exception {
		logger.info("ExpenseDefinitionServiceImpl -> getExpenseDefinitionComboList");
		try {
			return expenseDefinitionDao.getExpenseDefinitionComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional(readOnly = true)
	public List<TimecardExpenseComboDto> getExpenseDefinitionComboListForTimecard(Integer isOtherExpenseOnly) throws Exception {
		logger.info("ExpenseDefinitionServiceImpl -> getExpenseDefinitionComboListForTimecard");
		try {
			return expenseDefinitionDao.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
