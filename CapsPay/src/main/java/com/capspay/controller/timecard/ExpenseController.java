package com.capspay.controller.timecard;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.batch.TimecardEventDto;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.dto.timecard.TimecardTrackingKeysDto;
import com.capspay.service.timecard.ExpenseService;

@RestController
public class ExpenseController extends ErrorHandlingController  {
	
	private static final Logger logger = LoggerFactory.getLogger(ExpenseController.class);

	@Autowired
	ExpenseService expenseService;

	@Autowired
	TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@RequestMapping(value = "/expenseController/getTimecardExpenseList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ExpenseDto> getTimecardExpenseList( Long timecardHeaderId, Integer isOtherExpenseOnly) throws Exception {
		logger.info("ExpenseController -> getTimecardExpenseList");
		List<ExpenseDto> expenseDtoList = new ArrayList<ExpenseDto>();
		try {
			expenseDtoList = expenseService.getTimecardExpenseList(timecardHeaderId, isOtherExpenseOnly);
			return expenseDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/expenseController/getContractExpenseScaleRate", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	BigDecimal getContractExpenseScaleRate( Integer contractId, Integer expenseDefinitionId) throws Exception {
		logger.info("ExpenseController -> getContractExpenseScaleRate");
		try {
			return expenseService.getContractExpenseScaleRate(contractId, expenseDefinitionId);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/expenseController/saveOrUpdateExpense", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	ExpenseDto saveOrUpdateExpense(@RequestBody ExpenseDto expenseDto) throws Exception {
		logger.info("ExpenseController -> saveOrUpdateExpense");
		try {
			expenseDto = encodeClass(ExpenseDto.class, expenseDto);
			if(expenseDto.getExpenseDefinitionId() != null && expenseDto.getDeleted() == 0) {
				String expenceDefString = expenseService.checkExpenseDefinitionInUse(expenseDto.getExpenseDefinitionId());
				if(expenceDefString != null) {
					throw new Exception("You can not update this expense, because it is inactive");
				}
			}
			expenseDto = expenseService.saveOrUpdateExpense(expenseDto);
			expenseDto = expenseService.updateTimecardHeaderExpenseTotals(expenseDto);
			TimecardEventDto timecardEventDto = new TimecardEventDto(expenseDto.getTimecardHeaderId());
			timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
			BatchEventDto batchEventDto = new BatchEventDto(expenseDto.getBatchId());
			batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
			return expenseDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/expenseController/getTotalGross", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	BigDecimal getTotalGross(Long timecardHeaderId) throws Exception {
		logger.info("ExpenseController -> getTotalGross");
		try {
			BigDecimal totalGross = expenseService.getTotalGross(timecardHeaderId);
			return totalGross;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setExpenseService(ExpenseService expenseService) {
		this.expenseService = expenseService;
	}
	
	@RequestMapping(value = "/expenseController/saveModifiedTkValues", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	JSONObject saveModifiedTkValues(@RequestBody String params) throws Exception {
		logger.info("ExpenseController -> saveModifiedTkValues");
		JSONObject jsonVo = new JSONObject();
		String result = "";
		try {
			result = expenseService.saveModifiedTkValues(params);
			if(result.equalsIgnoreCase("Success")) {
				jsonVo.put("status", "Success" );
				jsonVo.put("msg", "Cost Codes tracking keys updated Successfully");
			}else {
				jsonVo.put("status", "Fail" );
				jsonVo.put("msg", "Cost Codes tracking keys failed to updated");
			}
			
		}catch (Exception e) {
			jsonVo.put("status", "Fail" );
			jsonVo.put("msg", "Failed to update Cost codes tracking keys");
		}
		
		return jsonVo;
	}

	@RequestMapping(value = "/expenseController/getPaidDatesForEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<String> getPaidDatesForEmployee(Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("ExpenseController -> getPaidDatesForEmployee");
		try {
			List<String> paidDates = expenseService.getPaidDatesForEmployee(clientId,eorEmployeeId);
			return paidDates;
		} catch (Exception e) {
			throw e;
		}
    }

	@RequestMapping(value = "/expenseController/getKitRentalDatesForEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<String> getKitRentalDatesForEmployee(Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("ExpenseController -> getKitRentalDatesForEmployee");
		try {
			List<String> rentalDates = expenseService.getKitRentalDatesForEmployee(clientId, eorEmployeeId);
			return rentalDates;
		} catch (Exception e) {
			throw e;
		}
	}
}

