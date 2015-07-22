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
public class HireLocationController {
	private static final Logger logger = LoggerFactory
			.getLogger(HireLocationController.class);

	@Autowired
	private HireLocationService hireLocationService;

	@RequestMapping(value = "/hireLocationController/getHireLocationsList", method = RequestMethod.GET)
	@ResponseBody
	public List<HireLocationDto> getHireLocationsList() {
		logger.info("HireLocationController -> getAllHireLocationsDetails");
		List<HireLocationDto> hireLocationDtos = hireLocationService
				.getAllHireLocationsDetails();
		return hireLocationDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column) LookUp
	// table data
	@RequestMapping(value = "/hireLocationController/saveOrUpdateHireLocation", method = RequestMethod.POST)
	public @ResponseBody
	HireLocationDto saveOrUpdateHireLocation(
			@RequestBody HireLocationDto hireLocationDto) {
		try {
			logger.info("HireLocationController -> saveOrUpdateHireLocation");
			hireLocationDto = this.hireLocationService
					.saveOrUpdateHireLocation(hireLocationDto);
			hireLocationDto.setSuccess(true);
			return hireLocationDto;
		} catch (Exception e) {
			return hireLocationDto;
		}
	}

	/**
	 * this return all hire Location combo list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/hireLocationController/getHireLocationComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<HireLocationComboDto> getHireLocationComboList(String filterParam) {
		List<HireLocationComboDto> hireLocationComboDtoList = null;
		try {
			logger.info("HireLocationController -> getHireLocationComboList");
			hireLocationComboDtoList = this.hireLocationService
					.getHireLocationComboList(filterParam);
		} catch (Exception e) {
		}

		return hireLocationComboDtoList;
	}

	public void setHireLocationService(HireLocationService hireLocationService) {
		this.hireLocationService = hireLocationService;
	}
}
