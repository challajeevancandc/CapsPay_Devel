package com.capspay.controller.system;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import com.capspay.utils.ApplicationConstants;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.HeadTaxComboDto;
import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.service.system.NonSymmetryTaxService;

/**
 * Non-Symmetry Tax Controller
 * 
 * @author svangara
 * 
 */

@RestController
public class NonSymmetryTaxController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxController.class);

	@Autowired
	NonSymmetryTaxService nonSymmetryTaxService;

	@RequestMapping(value = "/nonSymmetryTaxController/getNonSymmetryTaxList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<NonSymmetryTaxDto> getNonSymmetryTaxList() throws Exception {
		logger.info("NonSymmetryTaxController -> getNonSymmetryTaxList");
		List<NonSymmetryTaxDto> nonSymmetryTaxDtoList = new ArrayList<NonSymmetryTaxDto>();
		try {
			nonSymmetryTaxDtoList = this.nonSymmetryTaxService.getNonSymmetryTaxList();
			for (NonSymmetryTaxDto nonSymmetryTaxDto : nonSymmetryTaxDtoList) {
				if(nonSymmetryTaxDto.getCitizenStatusList() != null && nonSymmetryTaxDto.getCitizenStatusList().length() > 0) {
					List<String> citizenStatusList = Arrays.asList(nonSymmetryTaxDto.getCitizenStatusList().split(ApplicationConstants.STR_COMMA));
					StringBuilder citizenStatusDesc = new StringBuilder();
					for (String citizenStatus : citizenStatusList) {
						if (citizenStatus.equals("C")) {
							if (citizenStatusDesc != null && citizenStatusDesc.length() > 0) {
								citizenStatusDesc.append(", ");
							}
							citizenStatusDesc.append("Citizen");
						}
						if (citizenStatus.equals("A")) {
							if (citizenStatusDesc != null && citizenStatusDesc.length() > 0) {
								citizenStatusDesc.append(", ");
							}
							citizenStatusDesc.append("Non-res alien");
						}
						if (citizenStatus.equals("N")) {
							if (citizenStatusDesc != null && citizenStatusDesc.length() > 0) {
								citizenStatusDesc.append(", ");
							}
							citizenStatusDesc.append("Non-citizen");
						}
						if (citizenStatus.equals("G")) {
							if (citizenStatusDesc != null && citizenStatusDesc.length() > 0) {
								citizenStatusDesc.append(", ");
							}
							citizenStatusDesc.append("Green Card");
						}
					}
					nonSymmetryTaxDto.setCitizenStatusDescList(citizenStatusDesc.toString());
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nonSymmetryTaxDtoList;
	}

	@RequestMapping(value = "/nonSymmetryTaxController/getNonSymmetryTaxClientListForTax", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Integer nonSymmetryTaxId) throws Exception {
		logger.info("NonSymmetryTaxController -> getNonSymmetryTaxClientListForTax");
		List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList = new ArrayList<NonSymmetryTaxClientDto>();
		try {
			nonSymmetryTaxClientDtoList = this.nonSymmetryTaxService.getNonSymmetryTaxClientListForTax(nonSymmetryTaxId);

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nonSymmetryTaxClientDtoList;
	}

	@RequestMapping(value = "/nonSymmetryTaxController/saveOrUpdateNonSymmetryTax", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NonSymmetryTaxDto saveOrUpdateNonSymmetryTax(@RequestBody NonSymmetryTaxDto nonSymmetryTaxDto) throws Exception {
		try {
			logger.info("NonSymmetryTaxController -> saveOrUpdateNonSymmetryTax");
			nonSymmetryTaxDto = encodeClass(NonSymmetryTaxDto.class, nonSymmetryTaxDto);
			nonSymmetryTaxDto = this.nonSymmetryTaxService.saveOrUpdateNonSymmetryTax(nonSymmetryTaxDto);
			return nonSymmetryTaxDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/nonSymmetryTaxController/getHeadTaxComboList", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<HeadTaxComboDto> getHeadTaxComboList() throws Exception {
		logger.info("NonSymmetryTaxController -> getHeadTaxComboList");
		try {
			List<HeadTaxComboDto> nonSymmetryTaxComboDto = nonSymmetryTaxService.getHeadTaxComboList();
			return nonSymmetryTaxComboDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setNonSymmetryTaxService(NonSymmetryTaxService nonSymmetryTaxService) {
		this.nonSymmetryTaxService = nonSymmetryTaxService;
	}

}
