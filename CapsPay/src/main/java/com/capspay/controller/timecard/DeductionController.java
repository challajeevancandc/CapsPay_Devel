package com.capspay.controller.timecard;

import java.util.ArrayList;
import java.util.List;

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
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.combo.W2CodeTypeDto;
import com.capspay.service.timecard.DeductionService;

@RestController
public class DeductionController extends ErrorHandlingController  {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionController.class);

	@Autowired
	DeductionService deductionService;

	@RequestMapping(value = "/deductionController/getTimecardDeductionList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimecardDeductionDto> getTimecardDeductionList( Long timecardHeaderId) throws Exception {
		logger.info("DeductionController -> getTimecardDeductionList");
		List<TimecardDeductionDto> deductionDtoList = new ArrayList<TimecardDeductionDto>();
		try {
			deductionDtoList = deductionService.getTimecardDeductionList(timecardHeaderId);
			return deductionDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/deductionController/getTimecardDeductionTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction) throws Exception {
		logger.info("DeductionController -> getTimecardDeductionTypeComboList");
		deductionTypeSearch = escapeHtml(deductionTypeSearch);
		List<DeductionTypeComboDto> deductionComboDtoList = new ArrayList<DeductionTypeComboDto>();
		try {
			deductionComboDtoList = deductionService.getTimecardDeductionTypeComboList(deductionTypeSearch, isBillableDeduction );
			return deductionComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/deductionController/saveOrUpdateTimecardDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDeductionDto saveOrUpdateTimecardDeduction(@RequestBody TimecardDeductionDto timecardDeductionDto) throws Exception {
		logger.info("DeductionController -> saveOrUpdateTimecardDeduction");
		timecardDeductionDto = encodeClass(TimecardDeductionDto.class, timecardDeductionDto);
		return this.deductionService.saveOrUpdateTimecardDeduction(timecardDeductionDto);
	}
	
	@RequestMapping(value = "/deductionController/getW2CodeTypeDtoList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<W2CodeTypeDto> getW2CodeTypeDtoList() throws Exception {
		logger.info("DeductionController -> getW2CodeTypeDtoList");
		return this.deductionService.getW2CodeTypeDtoList();
	}
	
	@RequestMapping(value = "/deductionController/saveModifiedTkValues", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	JSONObject saveModifiedTkValues(@RequestBody String params) throws Exception {
		logger.info("DeductionController -> saveModifiedTkValues");
		JSONObject jsonVo = new JSONObject();
		String result = "";
		try {
			result = deductionService.saveModifiedTkValues(params);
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
	
	public void setDeductionService(DeductionService deductionService) {
		this.deductionService = deductionService;
	}
}
