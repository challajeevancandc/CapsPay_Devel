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

import com.capspay.dto.system.HireLocationDto;
import com.capspay.service.system.HireLocationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.ResponseMsg;

/**
 * This controller is used to perform CRUD operation on su_union_jurisdiction(hire location) table. 
 * @author kshahu
 *
 */

@RestController
public class HireLocationController {
	private static final Logger logger = LoggerFactory.getLogger(HireLocationController.class);
		
		@Autowired
		private HireLocationService hireLocationService;
		
		@RequestMapping(value = "/hireLocationController/getHireLocationsList", method = RequestMethod.GET)
		@ResponseBody
		public List<HireLocationDto> getHireLocationsList() {
			logger.info("HireLocationController -> getAllHireLocationsDetails");
			List<HireLocationDto> hireLocationDtos = hireLocationService.getAllHireLocationsDetails();
			return hireLocationDtos;
		}
	
		
		//For adding/Updating/Deleting(means just update deleted column) LookUp table data
		@RequestMapping(value = "/hireLocationController/saveOrUpdateHireLocation", method = RequestMethod.POST)
		public @ResponseBody String saveOrUpdateHireLocation(@ModelAttribute HireLocationDto hireLocationDto)
		{	
			String res="";
			ResponseMsg resMsg=new ResponseMsg();
			try {
				logger.info("HireLocationController -> saveOrUpdateHireLocation");
				this.hireLocationService.saveOrUpdateHireLocation(hireLocationDto);
				res=resMsg.getJsonResponse(resMsg,ApplicationConstants.SUCCESS,ApplicationConstants.SAVE_MSG);
			} catch (Exception e) {
				res=resMsg.getJsonResponse(resMsg,ApplicationConstants.FAILURE,e.getMessage());
			}
			
			return res;
		}
			
		public void setHireLocationService(HireLocationService hireLocationService) {
			this.hireLocationService = hireLocationService;
		}
}
