package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.system.LookupDto;
import com.capspay.service.system.LookupService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseMsg;

/**
 * This controller is used to perform CRUD operation on look up table. 
 * @author bpatil
 *
 */

@RestController
public class LookupTableController {
	private static final Logger logger = LoggerFactory.getLogger(LookupTableController.class);
	
	@Autowired
	private LookupService lookupService;
	
	@RequestMapping(value = "/lookupController/getAllLookupValues", method = RequestMethod.GET)
	@ResponseBody
	public List<LookupDto> getAllLookupValues() {
		logger.info("LookupTableController -> getAllLookupValues");
		List<LookupDto> lookupDtos = lookupService.getAllLookupDetails();
		return lookupDtos;
	}

	
	//For adding/Updating/Deleting(means just update deleted column) LookUp table data
	@RequestMapping(value = "/lookupController/addLookupValue", method = RequestMethod.POST)
	public @ResponseBody String addLookupForm(@ModelAttribute LookupDto lookupDto)
	{	
		String res="";
		ResponseMsg resMsg=new ResponseMsg();
		try {
			logger.info("LookupTableController -> addLookupForm");
			this.lookupService.addLookupForm(lookupDto);
			res=resMsg.getJsonResponse(resMsg,ApplicationConstants.SUCCESS,ApplicationConstants.SAVE_MSG);
		} catch (Exception e) {
			res=resMsg.getJsonResponse(resMsg,ApplicationConstants.FAILURE,e.getMessage());
		}
		
		return res;
	}
		
	public void setLookupService(LookupService lookupService) {
		this.lookupService = lookupService;
	}
	
}


