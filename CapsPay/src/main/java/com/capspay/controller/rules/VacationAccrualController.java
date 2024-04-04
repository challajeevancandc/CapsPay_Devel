package com.capspay.controller.rules;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.eor.InvoiceBalanceDto;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.service.rules.VacationAccrualService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@RestController
public class VacationAccrualController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(VacationAccrualController.class);

	@Autowired
	private VacationAccrualService vacationAccrualService;
	@Autowired
	private CommonDao commonDao;

	@RequestMapping(value = "/vacationAccrualController/saveVacationAccrual", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody List<VacationAccrual> saveVacationAccrual(@RequestBody List<VacationAccrual> vacationAccrual) {
		logger.info("VacationAccrualController -> saveVacationAccrual"+vacationAccrual.stream().map(VacationAccrual::getVacationAccuralId).map(String::valueOf).collect(Collectors.joining("")));
		List<VacationAccrual> result=Collections.checkedList(new ArrayList<>(), VacationAccrual.class);
		try {
			result= vacationAccrualService.saveVacationAccrual(vacationAccrual);
		} catch (Exception e) {
			commonDao.saveAPILog("saveVacationAccrual", "In Exception Block", e.getMessage()+result.stream().map(VacationAccrual::getVacationAccuralId).map(String::valueOf).collect(Collectors.joining("")), vacationAccrual.get(0).getUpdatedBy()+"");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return result;
	}

	@RequestMapping(value = "/vacationAccrualController/fetchVacationAccrual", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<VacationAccrual> fetchVacationAccrual(@RequestParam Integer clientId) {
		List<VacationAccrual> result=Collections.checkedList(new ArrayList<>(), VacationAccrual.class);
		logger.info("VacationAccrualController -> getInvoiceBalance");
		try {
			result =  vacationAccrualService.fetchVacationAccrual(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return result;
	}
	

}