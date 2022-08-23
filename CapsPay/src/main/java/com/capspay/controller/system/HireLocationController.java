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
 * 
 * @author kshahu
 * 
 */

@RestController
public class HireLocationController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(HireLocationController.class);

	@Autowired
	private HireLocationService hireLocationService;

	@RequestMapping(value = "/hireLocationController/getHireLocationsList", method = RequestMethod.GET,headers = "Accept=application/json")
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

	@RequestMapping(value = "/hireLocationController/saveOrUpdateHireLocation", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	HireLocationDto saveOrUpdateHireLocation(@RequestBody HireLocationDto hireLocationDto) throws Exception {
		logger.info("HireLocationController -> saveOrUpdateHireLocation");
		try {
			hireLocationDto = encodeClass(HireLocationDto.class, hireLocationDto);
			hireLocationDto = this.hireLocationService.saveOrUpdateHireLocation(hireLocationDto);
		} catch (Exception e) {
			throw e;
		}
		return hireLocationDto;
	}

	@RequestMapping(value = "/hireLocationController/getHireLocationComboList", method = RequestMethod.GET,headers = "Accept=application/json")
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
	
	@RequestMapping(value = "/hireLocationController/getHireLocationComboListForTimecard", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<HireLocationComboDto> getHireLocationComboListForTimecard(Integer clientId, Integer projectId, Integer locationId, String unionId) throws Exception {
		unionId = escapeHtml(unionId);
		List<HireLocationComboDto> hireLocationComboDtoList = new ArrayList<HireLocationComboDto>();
		logger.info("HireLocationController -> getHireLocationComboListForTimecard");
		try {
			hireLocationComboDtoList = this.hireLocationService.getHireLocationComboListForTimecard(clientId, projectId, locationId, unionId);
		} catch (Exception e) {
			throw e;
		}

		return hireLocationComboDtoList;
	}

	public void setHireLocationService(HireLocationService hireLocationService) {
		this.hireLocationService = hireLocationService;
	}
}
