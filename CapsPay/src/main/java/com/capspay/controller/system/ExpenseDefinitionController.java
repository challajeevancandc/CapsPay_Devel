package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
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
public class ExpenseDefinitionController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionController.class);

	@Autowired
	private ExpenseDefinitionService expenseDefinitionService;

	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionList", method = RequestMethod.GET)
	@ResponseBody
	public List<ExpenseDefinitionDto> getExpenseDefinitionList()  throws Exception {
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionList");
		return expenseDefinitionService.getExpenseDefinitionList();
	}

	/**
	 * adding/Updating/Deleting(means just update deleted column) ExpenseDefinition
	 * @param hireLocationDto
	 * @return
	 */
	@RequestMapping(value = "/expenseDefinitionController/saveOrUpdateExpenseDefinition", method = RequestMethod.POST)
	public @ResponseBody
	ExpenseDefinitionDto saveOrUpdateExpenseDefinition(@RequestBody ExpenseDefinitionDto expenseDefinitionDto) throws Exception {
		logger.info("ExpenseDefinitionController -> saveOrUpdateExpenseDefinition");
		return this.expenseDefinitionService.saveOrUpdateExpenseDefinition(expenseDefinitionDto);
	}
	
	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() throws Exception {
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionComboList");
		return expenseDefinitionService.getExpenseDefinitionComboList();
	}

}
