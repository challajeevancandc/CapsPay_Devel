package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeBankMappingDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.service.setup.OfficeBankMappingService;
import com.capspay.service.setup.OfficeService;

/**
 * @author kshahu
 * 
 */

@RestController
public class OfficeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(OfficeController.class);

	@Autowired
	private OfficeService officeService;
	
	
	@RequestMapping(value = "/officeController/getOfficesList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<OfficeDto> getOfficesList(Integer eorId) throws Exception {
		logger.info("OfficeController -> getOfficesList");
		List<OfficeDto> officeDtos = officeService.getOfficesList(eorId);
		return officeDtos;
	}

	@RequestMapping(value = "/officeController/saveOrUpdateOffice", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	OfficeDto saveOrUpdateOffice(@RequestBody OfficeDto officeDto) throws Exception {
		logger.info("OfficeController -> saveOrUpdateOffice");
		officeDto = encodeClass(OfficeDto.class, officeDto);
		officeDto = this.officeService.saveOrUpdateOffice(officeDto);
		officeDto.setSuccess(true);
		return officeDto;
	}
    
	@RequestMapping(value = "/officeController/saveOrUpdateOfficeBankMapping", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	OfficeDto saveOrUpdateOfficeBankMapping(@RequestBody OfficeDto officeDto) throws Exception {
		logger.info("OfficeController -> saveOrUpdateOfficeBankMapping");
		OfficeBankMappingDto officeBankMappingDto = new OfficeBankMappingDto();
		BeanUtils.copyProperties(officeDto, officeBankMappingDto);
		//officeBankMappingDto.setUpdateUser(officeDto.getUpdateUser());
		officeBankMappingDto = this.officeService.saveOrUpdateOfficeBankMapping(officeBankMappingDto);
		officeDto.setSuccess(true);
		return officeDto;
	}
	
	@RequestMapping(value = "/officeController/getOfficeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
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
