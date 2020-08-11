package com.capspay.controller.fms;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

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
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDirectDepositDto;
import com.capspay.service.eor.EorEmployeeService;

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
			
			String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
			
			String ddMsg = eorEmployeeService.directDepositValidations(ssn);
			String errorMessage = null;
			
			if (ddMsg != null) {
				return ddMsg;
			}
			
			List<EorEmployeeDirectDepositDto> eorEmployeeDDDetails = eorEmployeeService.getEorEmployeeDDDetailsBySSN(ssn);
			
			if (!eorEmployeeDDDetails.isEmpty()) {
				Map<Integer, List<Integer>> eorEmployeePaymentMap = new HashMap<Integer, List<Integer>>();
				List<Integer> payId = null;
				for (EorEmployeeDirectDepositDto directDepositDto : eorEmployeeDDDetails) {
					if (eorEmployeePaymentMap.containsKey(directDepositDto.getEorEmployeeId())) {
						payId = eorEmployeePaymentMap.get(directDepositDto.getEorEmployeeId());
					} else {
						payId = new ArrayList<Integer>();
					}				
					payId.add(directDepositDto.getEorEmployeePaymentId());
					eorEmployeePaymentMap.put(directDepositDto.getEorEmployeeId(), payId);
				}
				
				List<EorEmployeeDirectDepositDto> fmsEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
				
		        Iterator<Map.Entry<Integer, List<Integer>>> itr = eorEmployeePaymentMap.entrySet().iterator();
				while (itr.hasNext()) {
		            Map.Entry<Integer, List<Integer>> entry = itr.next();
					List<Integer> eorEmployeePaymentIds = entry.getValue();
					for (int i = 0; i < eorEmployeeDirectDepositDto.size(); i++) {
						EorEmployeeDirectDepositDto eorEmployeeDirectDeposit = new EorEmployeeDirectDepositDto();
						BeanUtils.copyProperties(eorEmployeeDirectDepositDto.get(i), eorEmployeeDirectDeposit);
						eorEmployeeDirectDeposit.setEorEmployeeId(entry.getKey());
						if (eorEmployeePaymentIds.size() == i+1) {
							eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
						} else {
							eorEmployeeDirectDeposit.setEorEmployeePaymentId(null);
						}
						eorEmployeeDirectDeposit.setIsFMSRequest(1);
						fmsEorEmployeeDirectDepositList.add(eorEmployeeDirectDeposit);
					}
				}
				eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(fmsEorEmployeeDirectDepositList);
				errorMessage = "Success";
			} else {
				errorMessage = "Fail, Employee with SSN "+ssn+" not found";
			}
			return errorMessage;
		} catch (Exception e) {
			throw e;
		}
	}
}