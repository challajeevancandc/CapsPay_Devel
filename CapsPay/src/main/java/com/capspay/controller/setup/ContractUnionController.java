package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.util.WebUtils;

import com.amazonaws.services.pinpoint.model.BadRequestException;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.service.setup.ContractUnionService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * 
 * 
 * @author svangara
 * 
 */

@RestController
public class ContractUnionController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionController.class);

	@Autowired
	ContractUnionService contractUnionService;

	@RequestMapping(value = "/contractUnionController/getContractUnionList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionDto> getContractUnionList(final Integer contractId, HttpServletRequest request, HttpServletResponse response) throws Exception {
		logger.info("ContractUnionController -> getContractUnionList");
		List<ContractUnionDto> contractUnionDtoList = new ArrayList<ContractUnionDto>();
		try {
			contractUnionDtoList = contractUnionService.getContractUnionList(contractId);
			String csrfId = UUID.randomUUID().toString();
			HttpSession session = request.getSession();
			session.setAttribute("XSRF-TOKEN", csrfId);
			
			Cookie xsrfCookie = new Cookie("XSRF-TOKEN", csrfId);
			response.addCookie(xsrfCookie);
			
			return contractUnionDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/contractUnionController/saveOrUpdateContractUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionDto saveOrUpdateContractUnion(@RequestBody ContractUnionDto contractUnionDto, HttpServletRequest request) throws Exception {
		logger.info("ContractUnionController -> saveOrUpdateContractUnion");
		try {
			contractUnionDto = encodeClass(ContractUnionDto.class, contractUnionDto);
			
			String sessionCsrfToken = (String) request.getSession().getAttribute("XSRF-TOKEN");
			Cookie cookie = WebUtils.getCookie(request, "XSRF-TOKEN");
			
			if(cookie.getValue() == null || !cookie.getValue().equals(sessionCsrfToken)) {
				throw new Exception();
			}
			contractUnionDto = contractUnionService.saveOrUpdateContractUnion(contractUnionDto);
			if (contractUnionDto.getUpdateCount() == -1) {
				// Message if record already exists
				contractUnionDto.setMessage("The union already exists in the contract - can not add.");
			} else if (contractUnionDto.getUpdateCount() == -2) {
				// Message if contract union is in use
				contractUnionDto.setMessage("Can not delete-union it is assigned to some employee.");
			} else if (contractUnionDto.getUpdateCount() == -3) {
				// Message for concurrency control
				contractUnionDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				contractUnionDto.setMessage(ApplicationConstants.EMPTY_STRING);
			}

		} catch (Exception e) {
			throw e;
		}
		return contractUnionDto;
	}

	@RequestMapping(value = "/contractUnionController/getMissingContractUnionComboListByContractId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionComboDto> getMissingContractUnionComboListByContractId(final Integer contractId) throws Exception {
		logger.info("ContractUnionController -> getMissingContractUnionComboListByContractId");
		List<ContractUnionComboDto> missingContractUnionComboList = new ArrayList<ContractUnionComboDto>();
		try {
			missingContractUnionComboList = contractUnionService.getMissingContractUnionComboListByContractId(contractId);
			return missingContractUnionComboList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/contractUnionController/copyUnion", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionDto copyUnion(Integer contractId, Integer unionLocalId, Integer contractIdTo, Integer unionLocalIdTo, Integer updateUser, HttpServletRequest request) throws Exception {
		logger.info("ContractUnionController -> copyUnion");
		String sessionCsrfToken = (String) request.getSession().getAttribute("XSRF-TOKEN");
		Cookie cookie = WebUtils.getCookie(request, "XSRF-TOKEN");
		if(contractId == null || unionLocalId == null) {
			return null;
		}
		ContractUnionDto contractUnionDto = new ContractUnionDto();
		if(cookie.getValue() == null || !cookie.getValue().equals(sessionCsrfToken)) {
			throw new Exception();
		} else {
			contractUnionDto = contractUnionService.copyUnion(contractId, unionLocalId, contractIdTo, unionLocalIdTo, updateUser);
		}
		
		return contractUnionDto;
	}

	@RequestMapping(value = "/contractUnionController/getContractUnionComboListByContractId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionComboDto> getContractUnionComboListByContractId(final Integer contractId) throws Exception {
		logger.info("contractUnionController -> getContractUnionComboListByContractId");
		List<ContractUnionComboDto> contractUnionComboListByContractId = new ArrayList<ContractUnionComboDto>();
		try {
			contractUnionComboListByContractId = this.contractUnionService.getContractUnionComboListByContractId(contractId);
			return contractUnionComboListByContractId;
		} catch (Exception e) {
			throw e;
		}

	}
	@RequestMapping(value = "contractUnionController/deleteContractUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteContractUnion(@RequestBody List<ContractUnionDto> contractUnionDto)throws Exception{
		logger.info("contractUnionController -> deleteConsecRuleAssignment");
		Integer  contractUnionId =0;
		for(ContractUnionDto i: contractUnionDto) {
			contractUnionId  = i.getContractUnionId();
		}
		contractUnionDto.get(0).getContractUnionId();
        if(contractUnionId != null && contractUnionId != 0 ) {
    	contractUnionService.checkContractInUse(contractUnionId);
        }		
		contractUnionDto = encodeClassList(new TypeReference<List<ContractUnionDto>>(){}, contractUnionDto);
		String deleteStatus=this.contractUnionService.deleteContractUnion(contractUnionDto);
		return deleteStatus;
		
	}

	public void setContractUnionService(ContractUnionService contractUnionService) {
		this.contractUnionService = contractUnionService;
	}

}
