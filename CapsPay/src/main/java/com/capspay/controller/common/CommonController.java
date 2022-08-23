package com.capspay.controller.common;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
import com.capspay.service.common.CommonService;

/**
 * common controller is used to pupulate the combos
 * 
 * @author kshahu
 * 
 */

@RestController
public class CommonController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(CommonController.class);

	@Autowired
	private CommonService commonService;

	/**
	 * this return all country list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getCountryList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CountryDto> getCountryList(String filterParam) {
		logger.info("CommonController -> getCountryList");
		List<CountryDto> countryDtoList = null;
		try {
			countryDtoList = this.commonService.getCountryList(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return countryDtoList;
	}

	/**
	 * this return all State list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getStateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<StateDto> getStateList(String filterParam) {
		List<StateDto> stateDtoList = null;
		logger.info("CommonController -> getStateList");
		try {
			
			stateDtoList = this.commonService.getStateList(0);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return stateDtoList;
	}

	/**
	 * this return all DeductionClass
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getDeductionClassComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<DeductionClassComboDto> getDeductionClassComboList(String filterParam) {
		
		List<DeductionClassComboDto> deductionClassComboDtoList = null;
		logger.info("CommonController -> getDeductionClassComboList");
		try {
			
			deductionClassComboDtoList = this.commonService.getDeductionClassComboList(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return deductionClassComboDtoList;
	}
	
	/**
	 * this return all EmployeeType
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getEmployeeTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception {
		logger.info("CommonController -> getEmployeeTypeComboList");
		List<EmployeeTypeComboDto> employeeTypeComboList = new ArrayList<EmployeeTypeComboDto>();
		try {
			employeeTypeComboList = this.commonService.getEmployeeTypeComboList();
			return employeeTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/commonController/eorGarnishmentStateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<StateDto> getEorGarnishmentStateList() {
		logger.info("CommonController -> getEorGarnishmentStateList");
		List<StateDto> stateDtoList = null;
		try {
			stateDtoList = this.commonService.getStateList(1);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return stateDtoList;
	}

	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}
}
