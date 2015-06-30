package com.capspay.controller.common;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.ResponseList;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.system.HireLocation;
import com.capspay.service.common.CommonService;

/**
 * common controller is used to pupulate the combos
 * 
 * @author kshahu
 *
 */

@RestController
public class CommonController {

	private static final Logger logger = LoggerFactory
			.getLogger(CommonController.class);

	@Autowired
	private CommonService commonService;

	/**
	 * load all comboboxes like contract type/time rounding day mins/time
	 * rounding punch mins/ot rounding times
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getLookupComboList", method = RequestMethod.GET)
	public @ResponseBody ResponseList getLookupComboList() {
		ResponseList resultList = new ResponseList();
		try {
			logger.info("CommonController -> getLookupComboList");

			List<LookupDto> contractTypeList = this.commonService
					.getLookupComboList("CONTRACT-TYPE");
			List<LookupDto> timeRoundingDayMinsList, timeRoundingPunchMinsList;
			timeRoundingDayMinsList = timeRoundingPunchMinsList = this.commonService
					.getLookupComboList("TIME-ROUNDING-NUMBER");
			List<LookupDto> otRoundingMinsList = this.commonService
					.getLookupComboList("OT-ROUNDING-NUMBER");

			// Modifying the description value of OT Rounding Times
			for (LookupDto lookupDto : otRoundingMinsList) {
				lookupDto.setDescription(lookupDto.getValue() + " - "
						+ lookupDto.getDescription());
			}

			// Modifying the description value of Time Rounding Day Mins List
			for (LookupDto lookupDto : timeRoundingDayMinsList) {
				lookupDto.setDescription(lookupDto.getValue() + " - "
						+ lookupDto.getDescription());
			}

			// Modifying the description value of Time Rounding Punch Mins List
			for (LookupDto lookupDto : timeRoundingPunchMinsList) {
				lookupDto.setDescription(lookupDto.getValue() + " - "
						+ lookupDto.getDescription());
			}

			resultList.setContractTypeList(contractTypeList);
			resultList.setTimeRoundingDayMinsList(timeRoundingDayMinsList);
			resultList.setTimeRoundingPunchMinsList(timeRoundingPunchMinsList);
			resultList.setOtRoundingMinsList(otRoundingMinsList);
		} catch (Exception e) {
		}

		return resultList;
	}

	/**
	 * this return all contract type list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getContractTypeList", method = RequestMethod.GET)
	public @ResponseBody List<LookupDto> getContractTypeList(
			String filterByParam) {
		List<LookupDto> contractTypeList = null;
		try {
			logger.info("CommonController -> getContractTypeList");
			contractTypeList = this.commonService
					.getLookupComboList(filterByParam);
		} catch (Exception e) {
		}

		return contractTypeList;
	}

	/**
	 * this return all contracts list
	 * 
	 * @author kshahu
	 * @return
	 */

	/*
	 * @RequestMapping(value="/commonController/getContractsList",method=
	 * RequestMethod.GET) public @ResponseBody List<ContractDto>
	 * getContractsList(String filterParam) { List<ContractDto>
	 * contractList=null; try {
	 * logger.info("CommonController -> getContractsList"); contractList =
	 * this.commonService.getContractsList(filterParam); } catch (Exception e) {
	 * }
	 * 
	 * return contractList; }
	 */

	/**
	 * this return all Contract names list
	 * 
	 * @author kshahu
	 * @return
	 */
	@RequestMapping(value = "/commonController/getContractsList", method = RequestMethod.GET)
	public @ResponseBody List<ContractDto> getContractsList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		List<ContractDto> contractDtoList = null;
		try {
			logger.info("CommonController -> getContractsList");
			contractDtoList = this.commonService.getContractsList(filterByParam,
					orderByParam1, orderByParam2);
		} catch (Exception e) {
		}

		return contractDtoList;
	}

	/**
	 * this return all country list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getCountryList", method = RequestMethod.GET)
	public @ResponseBody List<CountryDto> getCountryList(String filterParam) {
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
	public @ResponseBody List<StateDto> getStateList(String filterParam) {
		List<StateDto> stateDtoList = null;
		try {
			logger.info("CommonController -> getStateList");
			stateDtoList = this.commonService.getStateList(filterParam);
		} catch (Exception e) {
		}

		return stateDtoList;
	}

	/**
	 * this return all hire Location list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getHireLocationList", method = RequestMethod.GET)
	public @ResponseBody List<HireLocationDto> getHireLocationList(
			String filterParam) {
		List<HireLocationDto> hireLocationDtoList = null;
		try {
			logger.info("CommonController -> getHireLocationList");
			hireLocationDtoList = this.commonService
					.getHireLocationList(filterParam);
		} catch (Exception e) {
		}

		return hireLocationDtoList;
	}

	/**
	 * this return all Location list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getLocationList", method = RequestMethod.GET)
	public @ResponseBody List<LocationDto> getLocationList(String filterParam) {	
		List<LocationDto> locationDtoList = null;
		try {
			logger.info("CommonController -> getLocationList");
			locationDtoList = this.commonService
					.getLocationList(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return locationDtoList;
	}
	
	/**
	 * this return all Office list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getOfficeList", method = RequestMethod.GET)
	public @ResponseBody List<OfficeDto> getOfficeList(String filterParam) {
		logger.info("CommonController -> getOfficeList");
		List<OfficeDto> officeDtoList = this.commonService
				.getOfficeList(filterParam);
		return officeDtoList;
	}

	/**
	 * this return all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getWorkStatusListByDistinctStatus", method = RequestMethod.GET)
	public @ResponseBody List<WorkStatusDto> getWorkStatusListByDistinctStatus(String filterParam) {
		logger.info("CommonController -> getWorkStatusListByDistinctStatus");
		List<WorkStatusDto> workStatusDtoList = this.commonService
				.getWorkStatusListByDistinctStatus(filterParam);
		return workStatusDtoList;
	}

	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}
}
