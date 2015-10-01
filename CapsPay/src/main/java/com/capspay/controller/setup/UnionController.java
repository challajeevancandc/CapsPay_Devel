package com.capspay.controller.setup;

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

import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.service.setup.UnionService;

/**
 * This controller is used to perform CRUD operation on ax_union_local(setup
 * Unions) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class UnionController {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionController.class);

	@Autowired
	private UnionService unionService;

	/**
	 * get all Unions list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/unionController/getUnionList", method = RequestMethod.GET)
	@ResponseBody
	public List<UnionDto> getUnionList() {
		logger.info("UnionController -> getUnionList");
		List<UnionDto> unionDtos = new ArrayList<UnionDto>();
		try {
			unionDtos = unionService.getUnionList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_union_local(Unions) table data
	@RequestMapping(value = "/unionController/saveOrUpdateUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	UnionDto saveOrUpdateUnion(@RequestBody UnionDto unionDto) {
		logger.info("UnionController -> saveOrUpdateUnion");
		try {
			unionDto = this.unionService.saveOrUpdateUnion(unionDto);
			if (unionDto.getUpdateCount() == -1) {
				unionDto.setMessage("The union already exists in the union list - can not add.");
			} else if (unionDto.getUpdateCount() == -2) {
				unionDto.setMessage("Can not delete Union- it is assigned to some employee");
			} else if (unionDto.getUpdateCount() == -3) {
				unionDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				unionDto.setMessage("");
			}
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionDto;
	}

	/**
	 * this return all Union combo list
	 * 
	 * @author svangara
	 * @return
	 */

	/*@RequestMapping(value = "/unionController/getUnionComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<UnionComboDto> getUnionComboList(final String filterParam) {
		logger.info("UnionController -> getUnionComboList");
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoList = this.unionService.getUnionComboList(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionComboDtoList;
	}*/
	
	@RequestMapping(value = "/unionController/getUnionComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<UnionComboDto> getUnionComboList(final String filterParam) {
		logger.info("UnionController -> getUnionComboList");
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoList = this.unionService.getUnionComboList(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionComboDtoList;
	}
	
	@RequestMapping(value = "/unionController/getUnionComboListByContractType", method = RequestMethod.GET)
	public @ResponseBody
	List<UnionComboDto> getUnionComboListByContractType(final String contractType) {
		logger.info("UnionController -> getUnionComboList");
		List<UnionComboDto> unionComboDtoListByContractType = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoListByContractType = this.unionService.getUnionComboListByContractType(contractType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionComboDtoListByContractType;
	}

	public void setUnionService(UnionService unionService) {
		this.unionService = unionService;
	}

}
