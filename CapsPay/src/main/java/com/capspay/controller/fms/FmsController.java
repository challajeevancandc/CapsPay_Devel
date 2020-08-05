package com.capspay.controller.fms;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.service.eor.EorEmployeeService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.capspay.dto.eor.EorEmployeeDirectDepositDto;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;

import java.util.ArrayList;
import java.util.List;

@RestController
public class FmsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FmsController.class);
	
	@Autowired
    private EorEmployeeService eorEmployeeService;
	
	@RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		try {
			logger.info("FmsController -> saveEorEmployeeDraftData");
//			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeDraftData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDirectDeposit", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	String saveOrUpdateEorEmployeeDirectDeposit(@RequestBody List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
		try {
			logger.info("FmsController -> saveOrUpdateEorEmployeeDirectDeposit");
			eorEmployeeDirectDepositDto = encodeClassList(new TypeReference<List<EorEmployeeDirectDepositDto>>(){}, eorEmployeeDirectDepositDto);
			
			String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
			
			String ddMsg = eorEmployeeService.directDepositValidations(ssn);
			
			if (ddMsg!=null) {
				return ddMsg;
			}
			
			List<Long> eorEmployeeId = eorEmployeeService.getEorEmployeeIdBySSN(ssn);
			List<EorEmployeeDirectDepositDto> fmsEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
			
			for (Long eoEorEmployeeId : eorEmployeeId) {
				for (EorEmployeeDirectDepositDto eorEmployeeDirectDeposit : eorEmployeeDirectDepositDto) {
						eorEmployeeDirectDeposit.setEorEmployeeId(eoEorEmployeeId.intValue());
						fmsEorEmployeeDirectDepositList.add(eorEmployeeDirectDeposit);					
				}
				eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(fmsEorEmployeeDirectDepositList);
			}
			return "Success";
		} catch (Exception e) {
			throw e;
		}
	}
	
}

