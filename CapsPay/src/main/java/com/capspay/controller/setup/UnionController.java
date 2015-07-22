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
	private static final Logger logger = LoggerFactory
			.getLogger(UnionController.class);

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
		List<UnionDto> unionDtos = unionService.getUnionList();
		return unionDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_union_local(Unions) table data
	@RequestMapping(value = "/unionController/saveOrUpdateUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	UnionDto saveOrUpdateUnion(@RequestBody UnionDto unionDto) {
		try {
			logger.info("UnionController -> saveOrUpdateUnion");
			unionDto = this.unionService.saveOrUpdateUnion(unionDto);
			unionDto.setSuccess(true);
			return unionDto;
		} catch (Exception e) {
			e.printStackTrace();
			return unionDto;
		}
	}

	/**
	 * this return all Union combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/unionController/getUnionComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<UnionComboDto> getUnionComboList(String filterParam) {
		logger.info("UnionController -> getUnionComboList");
		List<UnionComboDto> unionComboDtoList = this.unionService
				.getUnionComboList(filterParam);
		return unionComboDtoList;
	}

	public void setUnionService(UnionService unionService) {
		this.unionService = unionService;
	}

}
