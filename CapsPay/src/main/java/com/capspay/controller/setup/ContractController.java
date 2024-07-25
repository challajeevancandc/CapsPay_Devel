package com.capspay.controller.setup;

import java.util.ArrayList;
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
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.service.setup.ContractService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.StringUtils;

/**
 * 
 * 
 * @author kshahu
 * 
 */

@RestController
public class ContractController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ContractController.class);

	@Autowired
	private ContractService contractService;

	@RequestMapping(value = "/contractController/getContractsList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ContractDto> getContractsList() throws Exception {
		logger.info("ContractController -> getContractsList");
		List<ContractDto> contractDtos = new ArrayList<ContractDto>();
		contractDtos = contractService.getContractsList();
		return contractDtos;
	}

	@RequestMapping(value = "/contractController/saveOrUpdateContract", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractDto saveOrUpdateContract(@RequestBody ContractDto contractDto) throws Exception {
		logger.info("ContractController -> saveOrUpdateContract contractId:"+contractDto.getContractId());
		try {
			contractDto = encodeClass(ContractDto.class, contractDto);
			contractDto = this.contractService.saveOrUpdateContract(contractDto);
			contractDto.setDescription(StringUtils.htmlspecialcharsDecode(contractDto.getDescription()));
			contractDto.setScaleNotes(StringUtils.htmlspecialcharsDecode(contractDto.getScaleNotes()));
			contractDto.setRuleNotes(StringUtils.htmlspecialcharsDecode(contractDto.getRuleNotes()));
			contractDto.setFringeNotes(StringUtils.htmlspecialcharsDecode(contractDto.getFringeNotes()));
			if (contractDto.getUpdateCount() == -1) {
				contractDto.setMessage("The contract already exists in the contract list - can not add.");
			} else if (contractDto.getUpdateCount() == -2) {
				contractDto.setMessage("Can not delete contract- it is assigned to some employee.");
			} else if (contractDto.getUpdateCount() == -3) {
				contractDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				contractDto.setMessage(ApplicationConstants.EMPTY_STRING);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return contractDto;
	}

	@RequestMapping(value = "/contractController/getContractComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractComboDto> getContractComboList() throws Exception {
		logger.info("ContractController -> getContractComboList");
		return this.contractService.getContractComboList();
	}

	
	@RequestMapping(value = "/contractController/getContractListByContractType", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractComboDto> getContractListByContractType(String contractType) throws Exception {
		logger.info("ContractController -> getContractListByContractType contractType:"+contractType);
		contractType = escapeHtml(contractType);
		return this.contractService.getContractListByContractType(contractType);
	}
	
	@RequestMapping(value = "/contractController/getContractComboListForClient", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractComboDto> getContractComboListForClient(Integer clientId, String contractType, Integer projectId) throws Exception {
		logger.info("ContractController -> getContractComboListForClient clientId:"+clientId+" contractType:"+contractType+" projectId:"+projectId);
		contractType = escapeHtml(contractType);
		List<ContractComboDto> contractComboDtoList = null;
		try {
			contractComboDtoList = this.contractService.getContractComboListForClient(clientId, contractType, projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return contractComboDtoList;
	}
	
	@RequestMapping(value = "/contractController/getContractComboListForHourcard", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractComboDto> getContractComboListForHourcard(Integer clientId, String contractType, Integer projectId) throws Exception {
		logger.info("ContractController -> getContractComboListForHourcard clientId:"+clientId+" contractType:"+contractType+" projectId:"+projectId);
		contractType = escapeHtml(contractType);
		List<ContractComboDto> contractComboDtoList = null;
		try {
			contractComboDtoList = this.contractService.getContractComboListForHourcard(clientId, contractType, projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return contractComboDtoList;
	}
	
	@RequestMapping(value = "/contractController/getContractTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractTypeComboDto> getContractTypeComboList(Integer clientId, Integer projectId) throws Exception {
		logger.info("ContractController -> getContractTypeComboList clientId:"+clientId+" projectId:"+projectId);
		List<ContractTypeComboDto> contractTypeComboDtoList = null;
		try {
			contractTypeComboDtoList = this.contractService.getContractTypeComboList(clientId, projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return contractTypeComboDtoList;
	}

	public void setContractService(ContractService contractService) {
		this.contractService = contractService;
	}

}
