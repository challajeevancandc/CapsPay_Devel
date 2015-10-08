package com.capspay.controller.common;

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
	 * load all comboboxes like contract type/time rounding day mins/time
	 * rounding punch mins/ot rounding times
	 * 
	 * @author kshahu
	 * @return
	 */

	// @RequestMapping(value = "/commonController/getLookupComboList", method =
	// RequestMethod.GET)
	// public @ResponseBody ResponseList getLookupComboList() {
	// ResponseList resultList = new ResponseList();
	// try {
	// logger.info("CommonController -> getLookupComboList");
	//
	// List<LookupComboDto> contractTypeList = this.commonService
	// .getLookupComboList("CONTRACT-TYPE");
	// List<LookupComboDto> timeRoundingDayMinsList, timeRoundingPunchMinsList;
	// timeRoundingDayMinsList = timeRoundingPunchMinsList = this.commonService
	// .getLookupComboList("TIME-ROUNDING-NUMBER");
	// List<LookupComboDto> otRoundingMinsList = this.commonService
	// .getLookupComboList("OT-ROUNDING-NUMBER");
	//
	// // Modifying the description value of OT Rounding Times
	// for (LookupComboDto lookupDto : otRoundingMinsList) {
	// lookupDto.setDescription(lookupDto.getValue() + " - "
	// + lookupDto.getDescription());
	// }
	//
	// // Modifying the description value of Time Rounding Day Mins List
	// for (LookupComboDto lookupDto : timeRoundingDayMinsList) {
	// lookupDto.setDescription(lookupDto.getValue() + " - "
	// + lookupDto.getDescription());
	// }
	//
	// // Modifying the description value of Time Rounding Punch Mins List
	// for (LookupComboDto lookupDto : timeRoundingPunchMinsList) {
	// lookupDto.setDescription(lookupDto.getValue() + " - "
	// + lookupDto.getDescription());
	// }
	//
	// resultList.setContractTypeList(contractTypeList);
	// resultList.setTimeRoundingDayMinsList(timeRoundingDayMinsList);
	// resultList.setTimeRoundingPunchMinsList(timeRoundingPunchMinsList);
	// resultList.setOtRoundingMinsList(otRoundingMinsList);
	// } catch (Exception e) {
	// }
	//
	// return resultList;
	// }

	/**
	 * this return all country list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getCountryList", method = RequestMethod.GET)
	public @ResponseBody
	List<CountryDto> getCountryList(String filterParam) {
		List<CountryDto> countryDtoList = null;
		try {
			logger.info("CommonController -> getCountryList");
			countryDtoList = this.commonService.getCountryList(filterParam);
		} catch (Exception e) {
		}

		return countryDtoList;
	}

	/**
	 * this return all State list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getStateList", method = RequestMethod.GET)
	public @ResponseBody
	List<StateDto> getStateList(String filterParam) {
		List<StateDto> stateDtoList = null;
		try {
			logger.info("CommonController -> getStateList");
			stateDtoList = this.commonService.getStateList(filterParam);
		} catch (Exception e) {
		}

		return stateDtoList;
	}

	/**
	 * this return all DeductionClass
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getDeductionClassComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<DeductionClassComboDto> getDeductionClassComboList(String filterParam) {
		
		List<DeductionClassComboDto> deductionClassComboDtoList = null;
		try {
			logger.info("CommonController -> getDeductionClassComboList");
			deductionClassComboDtoList = this.commonService.getDeductionClassComboList(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionClassComboDtoList;
	}
	
	/**
	 * this return all EmployeeType
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getEmployeeTypeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<EmployeeTypeComboDto> getEmployeeTypeComboList(String filterParam) {
		logger.info("CommonController -> getEmployeeTypeComboList");
		List<EmployeeTypeComboDto> employeeTypeComboDtoList = this.commonService
				.getEmployeeTypeComboList(filterParam);
		return employeeTypeComboDtoList;
	}

	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}
}
