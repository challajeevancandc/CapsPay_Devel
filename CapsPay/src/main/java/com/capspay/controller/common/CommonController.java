package com.capspay.controller.common;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.common.ResponseList;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.system.HireLocation;
import com.capspay.service.common.CommonService;

/**
 * common controller is used to pupulate the  combos
 * @author kshahu
 *
 */

@RestController
public class CommonController {
	
	private static final Logger logger = LoggerFactory.getLogger(CommonController.class);
	
	@Autowired
	private CommonService commonService;

	/**
	 * load all comboboxes like contract type/time rounding day mins/time rounding punch mins/ot rounding times
	 * @author kshahu
	 * @return
	 */
		
	@RequestMapping(value="/commonController/getLookupComboList",method=RequestMethod.GET)
	public @ResponseBody ResponseList getLookupComboList()
	{
		ResponseList resultList=new ResponseList();
		try {
			logger.info("CommonController -> getLookupComboList");
			
				List<LookupDto> contractTypeList = this.commonService.getLookupComboList("CONTRACT-TYPE");
				List<LookupDto> timeRoundingDayMinsList,timeRoundingPunchMinsList;
				timeRoundingDayMinsList=timeRoundingPunchMinsList= this.commonService.getLookupComboList("TIME-ROUNDING-NUMBER");
				List<LookupDto> otRoundingMinsList = this.commonService.getLookupComboList("OT-ROUNDING-NUMBER");
				
				//Modifying the description value of OT Rounding Times
				for (LookupDto lookupDto : otRoundingMinsList) {
					lookupDto.setDescription(lookupDto.getValue()+" - "+lookupDto.getDescription());
				}
				
				//Modifying the description value of Time Rounding Day Mins List
				for (LookupDto lookupDto : timeRoundingDayMinsList) {
					lookupDto.setDescription(lookupDto.getValue()+" - "+lookupDto.getDescription());
				}
				
				//Modifying the description value of Time Rounding Punch Mins List
				for (LookupDto lookupDto : timeRoundingPunchMinsList) {
					lookupDto.setDescription(lookupDto.getValue()+" - "+lookupDto.getDescription());
				}
				
				resultList.setContractTypeList(contractTypeList);
				resultList.setTimeRoundingDayMinsList(timeRoundingDayMinsList);
				resultList.setTimeRoundingPunchMinsList(timeRoundingPunchMinsList);
				resultList.setOtRoundingMinsList(otRoundingMinsList);
		} 
		catch (Exception e) {
		}
		
		return resultList;
	}
	
	/**
	 * this return all contract type list
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getContractTypeList",method=RequestMethod.GET)
	public @ResponseBody List<LookupDto> getContractTypeList()
	{
		List<LookupDto> contractTypeList=null;
		try {
			logger.info("CommonController -> getContractTypeList");
			contractTypeList = this.commonService.getLookupComboList("CONTRACT-TYPE");
		} 
		catch (Exception e) {
		}
		
		return contractTypeList;
	}
	
	/**
	 * this return all time rounding day min list 
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getTimeRoundingDayMinsList",method=RequestMethod.GET)
	public @ResponseBody List<LookupDto> getTimeRoundingDayMinsList()
	{
		List<LookupDto> timeRoundingDayMinsList=null;
		try {
			logger.info("CommonController -> getTimeRoundingDayMinsList");
			timeRoundingDayMinsList = this.commonService.getLookupComboList("TIME-ROUNDING-NUMBER");
			//Modifying the description value of Time Rounding Day Mins List
			for (LookupDto lookupDto : timeRoundingDayMinsList) {
				lookupDto.setDescription(lookupDto.getValue()+" - "+lookupDto.getDescription());
			}
		} 
		catch (Exception e) {
		}
		
		return timeRoundingDayMinsList;
	}
	
	/**
	 * this return all time rounding punch min list 
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getTimeRoundingPunchMinsList",method=RequestMethod.GET)
	public @ResponseBody List<LookupDto> getTimeRoundingPunchMinsList()
	{
		List<LookupDto> timeRoundingPunchMinsList=null;
		try {
			logger.info("CommonController -> getTimeRoundingPunchMinsList");
			timeRoundingPunchMinsList = this.commonService.getLookupComboList("TIME-ROUNDING-NUMBER");
			//Modifying the description value of Time Rounding Punch Mins List
			for (LookupDto lookupDto : timeRoundingPunchMinsList) {
				lookupDto.setDescription(lookupDto.getValue()+" - "+lookupDto.getDescription());
			}
		} 
		catch (Exception e) {
		}
		
		return timeRoundingPunchMinsList;
	}
	
	/**
	 * this return all ot rounding min list 
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getOtRoundingMinsList",method=RequestMethod.GET)
	public @ResponseBody List<LookupDto> getOtRoundingMinsList()
	{
		List<LookupDto> otRoundingMinsList=null;
		try {
			logger.info("CommonController -> getOtRoundingMinsList");
			otRoundingMinsList = this.commonService.getLookupComboList("OT-ROUNDING-NUMBER");
			//Modifying the description value of OT Rounding Times
			for (LookupDto lookupDto : otRoundingMinsList) {
				lookupDto.setDescription(lookupDto.getValue()+" - "+lookupDto.getDescription());
			}
		} 
		catch (Exception e) {
		}
		
		return otRoundingMinsList;
	}
	
	/**
	 * this return all contracts list 
	 * @author kshahu
	 * @return
	 */
	
	/*@RequestMapping(value="/commonController/getContractsList",method=RequestMethod.GET)
	public @ResponseBody List<ContractDto> getContractsList(String filterParam)
	{
		List<ContractDto> contractList=null;
		try {
			logger.info("CommonController -> getContractsList");
			contractList = this.commonService.getContractsList(filterParam);
		} 
		catch (Exception e) {
		}
		
		return contractList;
	}*/
	
	@RequestMapping(value="/commonController/getContractsList",method=RequestMethod.GET)
	public @ResponseBody List<Contract> getContractsList(String filterByParam,String orderByParam1,String orderByParam2)
	{
		List<Contract> contractList=null;
		try {
			logger.info("CommonController -> getContractsList");
			contractList = this.commonService.getContractsList(filterByParam,orderByParam1,orderByParam2);
		} 
		catch (Exception e) {
		}
		
		return contractList;
	}
	
	/**
	 * this return all country list 
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getCountryList",method=RequestMethod.GET)
	public @ResponseBody List<Country> getCountryList(String filterParam)
	{
		List<Country> countryList=null;
		try {
			logger.info("CommonController -> getCountryList");
			countryList = this.commonService.getCountryList(filterParam);
		} 
		catch (Exception e) {
		}
		
		return countryList;
	}
	
	/**
	 * this return all State list 
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getStateList",method=RequestMethod.GET)
	public @ResponseBody List<State> getStateList(String filterParam)
	{
		List<State> stateList = null;
		try {
			logger.info("CommonController -> getStateList");
			stateList = this.commonService.getStateList(filterParam);
		} 
		catch (Exception e) {
		}
		
		return stateList;
	}
	
	/**
	 * this return all hire Location list 
	 * @author kshahu
	 * @return
	 */
	
	@RequestMapping(value="/commonController/getHireLocationList",method=RequestMethod.GET)
	public @ResponseBody List<HireLocation> getHireLocationList(String filterParam)
	{
		List<HireLocation> hireLocationList=null;
		try {
			logger.info("CommonController -> getHireLocationList");
			hireLocationList = this.commonService.getHireLocationList(filterParam);
		} 
		catch (Exception e) {
		}
		
		return hireLocationList;
	}
	
	/**
	 * this return all Location list 
	 * @author svangara
	 * @return
	 */
	
	@RequestMapping(value="/CommonController/getLocationList", method=RequestMethod.GET)
	public @ResponseBody List<LocationDto> getLocationList(String filterParam) {
		logger.info("CommonController -> getLocationList");
		List<LocationDto> locationDtoList = this.commonService.getLocationList(filterParam);
		return locationDtoList;
		
	}
		
	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}
}

