package com.capspay.controller.system;

import java.util.ArrayList;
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
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.service.system.HireLocationService;

/**
 * This controller is used to perform CRUD operation on
 * su_union_jurisdiction(hire location) table.
 * 
 * @author kshahu
 * 
 */

@RestController
public class HireLocationController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(HireLocationController.class);

	@Autowired
	private HireLocationService hireLocationService;

	@RequestMapping(value = "/hireLocationController/getHireLocationsList", method = RequestMethod.GET)
	@ResponseBody
	public List<HireLocationDto> getHireLocationsList() throws Exception {
		List<HireLocationDto> hireLocationDtos = new ArrayList<HireLocationDto>();
		logger.info("HireLocationController -> getAllHireLocationsDetails");
		try {
			hireLocationDtos = hireLocationService.getAllHireLocationsDetails();
		} catch (Exception e) {
			throw e;
		}
		return hireLocationDtos;
	}

	
	/**
	 * adding/Updating/Deleting(means just update deleted column) LookUp
	 * @param hireLocationDto
	 * @return
	 */
	@RequestMapping(value = "/hireLocationController/saveOrUpdateHireLocation", method = RequestMethod.POST)
	public @ResponseBody
	HireLocationDto saveOrUpdateHireLocation(@RequestBody HireLocationDto hireLocationDto) throws Exception {
		logger.info("HireLocationController -> saveOrUpdateHireLocation");
		try {
			hireLocationDto = this.hireLocationService.saveOrUpdateHireLocation(hireLocationDto);
		} catch (Exception e) {
			throw e;
		}
		return hireLocationDto;
	}

	/**
	 * this return all hire Location combo list
	 * 
	 * @author kshahu
	 */

	@RequestMapping(value = "/hireLocationController/getHireLocationComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<HireLocationComboDto> getHireLocationComboList(String filterParam) throws Exception {
		List<HireLocationComboDto> hireLocationComboDtoList = new ArrayList<HireLocationComboDto>();
		logger.info("HireLocationController -> getHireLocationComboList");
		try {
			hireLocationComboDtoList = this.hireLocationService.getHireLocationComboList(filterParam);
		} catch (Exception e) {
			throw e;
		}

		return hireLocationComboDtoList;
	}

	public void setHireLocationService(HireLocationService hireLocationService) {
		this.hireLocationService = hireLocationService;
	}
}
