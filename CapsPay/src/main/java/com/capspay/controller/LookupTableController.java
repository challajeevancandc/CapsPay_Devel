package com.capspay.controller;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.LookupDto;
import com.capspay.service.LookupService;
import com.google.gson.Gson;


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
		logger.info("LookupTableController -> addLookupForm");
		this.lookupService.addLookupForm(lookupDto);
		ResponseMsg resMsg=new ResponseMsg();
		String res=resMsg.getJsonResponse(resMsg,"Saved successfully.");
		return res;
	}
		
	public void setLookupService(LookupService lookupService) {
		this.lookupService = lookupService;
	}
	
	
}

// Create Class to return the Json Response Object on Create/Update/Delete Operation
class ResponseMsg{
	ResponseMsg(){}
	private boolean success=true;
	private String msg="Saved successfully.";
	public boolean isSuccess() {
		return success;
	}
	public void setSuccess(boolean success) {
		this.success = success;
	}
	public String getMsg() {
		return msg;
	}
	public void setMsg(String msg) {
		this.msg = msg;
	}
	public String getJsonResponse(ResponseMsg resMsg,String msg){
		Gson json=new Gson();
		String res=json.toJson(resMsg);
		return res;
	}
	
}
