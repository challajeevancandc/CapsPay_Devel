package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;



/**
 * Contract Union Schedule Occupation Scale Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionScheduleOccupationScaleController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleController.class);
	
	@Autowired
	private ContractUnionScheduleOccupationScaleService occupationScaleService;
	
	/**
	 * get all Contract Union Schedule Occupation Scale list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/getContractUnionScheduleOccupationScaleList", method = RequestMethod.GET)
	public @ResponseBody
	List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(
			Long contractUnionScheduleOccupationId) {
		List<ContractUnionScheduleOccupationScaleDto> occupationScaleDtoList = null;
		try {
			logger.info("ContractUnionScheduleOccupationScaleController -> getContractUnionScheduleOccupationScaleList");
			occupationScaleDtoList = occupationScaleService
					.getContractUnionScheduleOccupationScaleList(contractUnionScheduleOccupationId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return occupationScaleDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union Schedule Occupation Scale
	 * 
	 */
	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/saveOrUpdateContractUnionScheduleOccupationScale", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(
			@RequestBody ContractUnionScheduleOccupationScaleDto occupationScaleDto) {
		try {
			logger.info("ContractUnionScheduleOccupationScaleController -> saveOrUpdateContractUnionScheduleOccupationScale");
			occupationScaleDto = this.occupationScaleService
					.saveOrUpdateContractUnionScheduleOccupationScale(occupationScaleDto);
			return occupationScaleDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return occupationScaleDto;
	}

	public void setOccupationScaleService(ContractUnionScheduleOccupationScaleService occupationScaleService) {
		this.occupationScaleService = occupationScaleService;
	}
	
}
