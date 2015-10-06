package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.ExpenseDefinitionDao;
import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.dto.system.ExpenseScaleRateDto;
import com.capspay.model.system.ExpenseDefinition;
import com.capspay.model.system.ExpenseScaleRate;
import com.capspay.service.system.ExpenseDefinitionService;

@Service(value = "expenseDefinitionService")
@Transactional
public class ExpenseDefinitionServiceImpl implements ExpenseDefinitionService {

	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionServiceImpl.class);
	
	@Autowired
	ExpenseDefinitionDao expenseDefinitionDao;
	
	@Override
	public List<ExpenseDefinitionDto> getExpenseDefinitionList() {
		List<ExpenseDefinition> expenseDefinitionList = expenseDefinitionDao.getExpenseDefinitionList();
		logger.info("ExpenseDefinitionServiceImpl -> getExpenseDefinitionList");
		
		List<ExpenseDefinitionDto> result = new ArrayList<ExpenseDefinitionDto>();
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
			expenseDefinitionDto.setExpenseScaleRateList(expenseScaleRatesDtoList);
			
			result.add(expenseDefinitionDto);
		}
		return result;
	}

	@Override
	public ExpenseDefinitionDto saveOrUpdateExpenseDefinition(ExpenseDefinitionDto expenseDefinitionDto) {
		return null;
	}

	@Override
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() {
		logger.info("ExpenseDefinitionServiceImpl -> getExpenseDefinitionComboList");
		List<ExpenseDefinitionDto> expenseDefinitionDtoList = new ArrayList<ExpenseDefinitionDto>();
		try {
			expenseDefinitionDtoList = expenseDefinitionDao.getExpenseDefinitionComboList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinitionDtoList;
	}

}
