package com.capspay.controller.system;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.service.system.ExpenseDefinitionService;

/**
 * This controller is used to perform CRUD operation on
 * su_union_jurisdiction(hire location) table.
 * 
 * @author kshahu
 * 
 */

@RestController
public class ExpenseDefinitionController {
	
	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionController.class);

	@Autowired
	private ExpenseDefinitionService expenseDefinitionService;

	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionList", method = RequestMethod.GET)
	@ResponseBody
	public List<ExpenseDefinitionDto> getExpenseDefinitionList() {
		List<ExpenseDefinitionDto> expenseDefinitionDtoList = new ArrayList<ExpenseDefinitionDto>();
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionList");
		try {
			expenseDefinitionDtoList = expenseDefinitionService.getExpenseDefinitionList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinitionDtoList;
	}

	/**
	 * adding/Updating/Deleting(means just update deleted column) ExpenseDefinition
	 * @param hireLocationDto
	 * @return
	 */
	@RequestMapping(value = "/expenseDefinitionController/saveOrUpdateExpenseDefinition", method = RequestMethod.POST)
	public @ResponseBody
	ExpenseDefinitionDto saveOrUpdateExpenseDefinition(@RequestBody ExpenseDefinitionDto expenseDefinitionDto) {
		logger.info("ExpenseDefinitionController -> saveOrUpdateExpenseDefinition");
		try {
			expenseDefinitionDto = this.expenseDefinitionService.saveOrUpdateExpenseDefinition(expenseDefinitionDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinitionDto;
	}
	
	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() {
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionComboList");
		List<ExpenseDefinitionDto> expenseDefinitionDtoList = new ArrayList<ExpenseDefinitionDto>();
		try {
			expenseDefinitionDtoList = expenseDefinitionService.getExpenseDefinitionComboList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return expenseDefinitionDtoList;
	}

}
