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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.service.setup.OfficeService;

/**
 * office controller for set up
 * 
 * @author kshahu
 * 
 */

@RestController
public class OfficeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(OfficeController.class);

	@Autowired
	private OfficeService officeService;

	/**
	 * get all office list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/officeController/getOfficesList", method = RequestMethod.GET)
	@ResponseBody
	public List<OfficeDto> getOfficesList() throws Exception {
		logger.info("OfficeController -> getOfficesList");
		List<OfficeDto> officeDtos = officeService.getOfficesList();
		return officeDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column) ax_office(office) table data
	 * 
	 * @return OfficeDto
	 */
	@RequestMapping(value = "/officeController/saveOrUpdateOffice", method = RequestMethod.POST)
	public @ResponseBody
	OfficeDto saveOrUpdateOffice(@RequestBody OfficeDto officeDto) throws Exception {
		logger.info("OfficeController -> saveOrUpdateOffice");
		officeDto = this.officeService.saveOrUpdateOffice(officeDto);
		officeDto.setSuccess(true);
		return officeDto;
	}

	/**
	 * this return all Office Combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/officeController/getOfficeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice) throws Exception {
		logger.info("OfficeController -> getOfficeComboList");
		List<OfficeComboDto> officeComboDtoList = this.officeService.getOfficeComboList(isVirtualOffice);
		return officeComboDtoList;
	}

	public void setOfficeService(OfficeService officeService) {
		this.officeService = officeService;
	}
}
