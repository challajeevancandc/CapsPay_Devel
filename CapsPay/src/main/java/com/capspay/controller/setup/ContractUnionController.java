package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Contract Union Controller
 * @author svangara
 *
 */

@RestController
public class ContractUnionController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionController.class);
	
	/**
	 * get all Contract Union list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/contractUnionController/getContractUnionList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getContractUnionList(Long contractId) {
		try {
			logger.info("ContractUnionController -> getContractUnionList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Contract Union
	 * 
	 */
	@RequestMapping(value = "/contractUnionController/saveOrUpdateContractUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateContractUnion(@RequestBody Object object) {
		try {
			logger.info("ContractUnionController -> saveOrUpdateContractUnion");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
