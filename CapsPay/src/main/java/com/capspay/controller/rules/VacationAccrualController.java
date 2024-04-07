package com.capspay.controller.rules;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.common.CommonDao;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.service.rules.VacationAccrualService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

@RestController
public class VacationAccrualController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(VacationAccrualController.class);

	@Autowired
	private VacationAccrualService vacationAccrualService;
	@Autowired
	private CommonDao commonDao;

	@RequestMapping(value = "/vacationAccrualController/saveVacationAccrual", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody VacationAccrual saveVacationAccrual(@RequestBody VacationAccrual vacationAccrual) {
		logger.info("VacationAccrualController -> saveVacationAccrual"+vacationAccrual.getClientId());
		VacationAccrual accrual = new VacationAccrual();
		try {
			accrual= vacationAccrualService.saveVacationAccrual(vacationAccrual);
		} catch (Exception e) {
			commonDao.saveAPILog("saveVacationAccrual", "In Exception Block", e.getMessage()+accrual.getVacationAccrualId(), vacationAccrual.getUpdatedBy()+"");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return accrual;
	}

	@RequestMapping(value = "/vacationAccrualController/fetchVacationAccrual", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody VacationAccrual fetchVacationAccrual(@RequestParam Integer clientId) {
		VacationAccrual accrual = new VacationAccrual();
		logger.info("VacationAccrualController -> getInvoiceBalance");
		try {
			accrual =  vacationAccrualService.fetchVacationAccrual(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return accrual;
	}
	

}