package com.capspay.controller.client;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Client Benefit group controller
 * @author kshahu
 *
 */

@RestController
public class ClientBenefitGroupController {
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupController.class);
	
	/**
	 * get all Client Benefit Group list of clien section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/clientBenefitGroupController/getClientBenefitGroupList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getClientBenefitGroupList(@RequestParam Long clientId) {
		try {
			logger.info("ClientBenefitGroupController -> getClientBenefitGroupList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Client Benefit Group
	 * 
	 */
	@RequestMapping(value = "/clientBenefitGroupController/saveOrUpdateClientBenefitGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateClientBenefitGroup(@RequestBody Object object) {
		try {
			logger.info("GLAccountController -> saveOrUpdateGLAccount");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
