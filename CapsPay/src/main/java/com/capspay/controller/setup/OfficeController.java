package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.model.setup.Office;
import com.capspay.service.setup.OfficeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseMsg;

/**
 * office controller for set up
 * @author kshahu
 *
 */

@RestController
public class OfficeController {
	private static final Logger logger = LoggerFactory.getLogger(OfficeController.class);
	
	@Autowired
	private OfficeService officeService;

	/**
	 * get all office list of setup section
	 * @return
	 */
	@RequestMapping(value = "/officeController/getOfficesList", method = RequestMethod.GET)
	@ResponseBody
	public List<Office> getOfficesList() {
		logger.info("officeController -> getOfficesList");
		List<Office> officeList = officeService.getOfficesList();
		return officeList;
	}

	
	//For adding/Updating/Deleting(means just update deleted column) ax_office(office) table data
	@RequestMapping(value = "/officeController/saveOrUpdateOffice", method = RequestMethod.POST)
	public @ResponseBody String saveOrUpdateOffice(@ModelAttribute Office office)
	{	
		String res="";
		ResponseMsg resMsg=new ResponseMsg();
		try {
			logger.info("officeController -> saveOrUpdateOffice");
			this.officeService.saveOrUpdateOffice(office);
			res=resMsg.getJsonResponse(resMsg,ApplicationConstants.SUCCESS,ApplicationConstants.SAVE_MSG);
		} catch (Exception e) {
			res=resMsg.getJsonResponse(resMsg,ApplicationConstants.FAILURE,e.getMessage());
		}
		
		return res;
	}
	
	public void setOfficeService(OfficeService officeService) {
		this.officeService = officeService;
	}
}
