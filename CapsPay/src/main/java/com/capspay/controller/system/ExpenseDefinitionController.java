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
import com.capspay.dto.timecard.TimecardExpenseComboDto;
import com.capspay.service.system.ExpenseDefinitionService;

/**
 * 
 * @author kshahu
 * 
 */

@RestController
public class ExpenseDefinitionController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ExpenseDefinitionController.class);

	@Autowired
	private ExpenseDefinitionService expenseDefinitionService;

	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ExpenseDefinitionDto> getExpenseDefinitionList()  throws Exception {
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionList");
		return expenseDefinitionService.getExpenseDefinitionList();
	}

	@RequestMapping(value = "/expenseDefinitionController/saveOrUpdateExpenseDefinition", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ExpenseDefinitionDto saveOrUpdateExpenseDefinition(@RequestBody ExpenseDefinitionDto expenseDefinitionDto) throws Exception {
		logger.info("ExpenseDefinitionController -> saveOrUpdateExpenseDefinition");
		expenseDefinitionDto = encodeClass(ExpenseDefinitionDto.class, expenseDefinitionDto);
		return this.expenseDefinitionService.saveOrUpdateExpenseDefinition(expenseDefinitionDto);
	}
	
	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ExpenseDefinitionDto> getExpenseDefinitionComboList() throws Exception {
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionComboList");
		return expenseDefinitionService.getExpenseDefinitionComboList();
	}
	
	@RequestMapping(value = "/expenseDefinitionController/getExpenseDefinitionComboListForTimecard", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TimecardExpenseComboDto> getExpenseDefinitionComboListForTimecard(Integer isOtherExpenseOnly) throws Exception {
		logger.info("ExpenseDefinitionController -> getExpenseDefinitionComboListForTimecard");
		return expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);
	}

	public void setExpenseDefinitionService(ExpenseDefinitionService expenseDefinitionService) {
		this.expenseDefinitionService = expenseDefinitionService;
	}

}
