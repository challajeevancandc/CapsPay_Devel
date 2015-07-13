package com.capspay.controller.common;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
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
	 * this return all contract type list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getContractTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<LookupComboDto> getContractTypeList(String filterByParam) {
		List<LookupComboDto> contractTypeComboList = null;
		try {
			logger.info("CommonController -> getContractTypeList");
			contractTypeComboList = this.commonService
					.getLookupComboList(filterByParam);
		} catch (Exception e) {
		}

		return contractTypeComboList;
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
	public @ResponseBody
	List<ContractComboDto> getContractsList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		List<ContractComboDto> contractComboDtoList = null;
		try {
			logger.info("CommonController -> getContractsList");
			contractComboDtoList = this.commonService.getContractsList(
					filterByParam, orderByParam1, orderByParam2);
		} catch (Exception e) {
		}

		return contractComboDtoList;
	}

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
	 * this return all hire Location list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getHireLocationList", method = RequestMethod.GET)
	public @ResponseBody
	List<HireLocationComboDto> getHireLocationList(String filterParam) {
		List<HireLocationComboDto> hireLocationComboDtoList = null;
		try {
			logger.info("CommonController -> getHireLocationList");
			hireLocationComboDtoList = this.commonService
					.getHireLocationList(filterParam);
		} catch (Exception e) {
		}

		return hireLocationComboDtoList;
	}

	/**
	 * this return all Location list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getLocationList", method = RequestMethod.GET)
	public @ResponseBody
	List<LocationComboDto> getLocationList(String filterParam) {
		List<LocationComboDto> locationComboDtoList = null;
		try {
			logger.info("CommonController -> getLocationList");
			locationComboDtoList = this.commonService
					.getLocationList(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return locationComboDtoList;
	}

	/**
	 * this return all Office list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getOfficeList", method = RequestMethod.GET)
	public @ResponseBody
	List<OfficeComboDto> getOfficeList(String filterParam) {
		logger.info("CommonController -> getOfficeList");
		List<OfficeComboDto> officeComboDtoList = this.commonService
				.getOfficeList(filterParam);
		return officeComboDtoList;
	}

	/**
	 * this return all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getWorkStatusListByDistinctStatus", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusListByDistinctStatus(
			String filterParam) {
		logger.info("CommonController -> getWorkStatusListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoList = this.commonService
				.getWorkStatusListByDistinctStatus(filterParam);
		return workStatusComboDtoList;
	}

	/**
	 * this return all BenefitGroup list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getBenefitGroupList", method = RequestMethod.GET)
	public @ResponseBody
	List<BenefitGroupComboDto> getBenefitGroupList(String filterParam) {
		logger.info("CommonController -> getOfficeList");
		List<BenefitGroupComboDto> benefitGroupComboDtoList = this.commonService
				.getBenefitGroupList(filterParam);
		return benefitGroupComboDtoList;
	}

	/**
	 * this return all HolidayDefinition list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getHolidayList", method = RequestMethod.GET)
	public @ResponseBody
	List<HolidayDefinitionComboDto> getHolidayList(String filterParam) {
		logger.info("CommonController -> getHolidayList");
		List<HolidayDefinitionComboDto> holidayDefinitionComboDtos = this.commonService
				.getHolidayList(filterParam);
		return holidayDefinitionComboDtos;
	}

	/**
	 * this return all glAccount
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getGLAccountList", method = RequestMethod.GET)
	public @ResponseBody
	List<GLAccountComboDto> getGLAccountList(String filterParam) {
		logger.info("CommonController -> getGLAccountList");
		List<GLAccountComboDto> glAccountComboDtoList = this.commonService
				.getGLAccountList(filterParam);
		return glAccountComboDtoList;
	}

	/**
	 * this return all CostGroup based on eor id
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getCostGroupList", method = RequestMethod.GET)
	public @ResponseBody
	List<CostGroupComboDto> getCostGroupList(Long id, String filterParam) {
		logger.info("CommonController -> getCostGroupList");
		List<CostGroupComboDto> costGroupComboDtoList = this.commonService
				.getCostGroupList(id, filterParam);
		return costGroupComboDtoList;
	}

	/**
	 * this return all CategoryType based on eor id
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getCategoryTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<CategoryTypeComboDto> getCategoryTypeList(Long id, String filterParam) {
		logger.info("CommonController -> getCategoryTypeList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = this.commonService
				.getCategoryTypeList(id, filterParam);
		return categoryTypeComboDtoList;
	}

	/**
	 * this return all OverheadType based on eor id
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getOverheadTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<OverheadTypeComboDto> getOverheadTypeList(Long id, String filterParam) {
		logger.info("CommonController -> getOverheadTypeList");
		List<OverheadTypeComboDto> overheadTypeComboDtoList = this.commonService
				.getOverheadTypeList(id, filterParam);
		return overheadTypeComboDtoList;
	}

	/**
	 * this return all WcGroup
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getWcGroupList", method = RequestMethod.GET)
	public @ResponseBody
	List<WcGroupComboDto> getWcGroupList(String filterParam) {
		logger.info("CommonController -> getWcGroupList");
		List<WcGroupComboDto> wcGroupComboDtoList = this.commonService
				.getWcGroupList(filterParam);
		return wcGroupComboDtoList;
	}

	/**
	 * this return all WcCode
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getWcCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<WcCodeComboDto> getWcCodeList(String filterParam) {
		logger.info("CommonController -> getWcCodeList");
		List<WcCodeComboDto> wcCodeComboDtoList = this.commonService
				.getWcCodeList(filterParam);
		return wcCodeComboDtoList;
	}

	/**
	 * this return all Union
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getUnionList", method = RequestMethod.GET)
	public @ResponseBody
	List<UnionComboDto> getUnionList(String filterParam) {
		logger.info("CommonController -> getUnionList");
		List<UnionComboDto> unionComboDtoList = this.commonService
				.getUnionList(filterParam);
		return unionComboDtoList;
	}

	/**
	 * this return all DeductionClass
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getDeductionClassList", method = RequestMethod.GET)
	public @ResponseBody
	List<DeductionClassComboDto> getDeductionClassList(String filterParam) {
		logger.info("CommonController -> getDeductionClassList");
		List<DeductionClassComboDto> deductionClassComboDtoList = this.commonService
				.getDeductionClassList(filterParam);
		return deductionClassComboDtoList;
	}

	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}
}
