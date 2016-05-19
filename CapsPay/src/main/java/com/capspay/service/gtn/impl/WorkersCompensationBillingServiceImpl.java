package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.WorkersCompensationBillingDao;
import com.capspay.dto.eor.BillingDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.gtn.CompableGrossDto;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.model.eor.EorTax;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.WorkersCompensationBillingService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "workersCompensationBillingService")
@Transactional
public class WorkersCompensationBillingServiceImpl implements WorkersCompensationBillingService {

	private static final Logger logger = LoggerFactory.getLogger(WorkersCompensationBillingServiceImpl.class);

	@Autowired
	private WorkersCompensationBillingDao workersCompensationBillingDao;
	
	@Autowired
	private GtnCalculationService gtnCalculationService;

	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processEmployees(Long invoiceGroupId, String payDate, Integer eorId, Integer updateUser) {
		logger.info("WorkersCompensationBillingServiceImpl -> processEmployees - Started");
		Boolean result = true;
		List<CompableGrossDto> compableGrossList = null;
		BigDecimal employeeCalculatedOn = new BigDecimal("0.00");
		BillingDto billingDto = new BillingDto();
		EorTaxDto eorTaxDto = new EorTaxDto();
		compableGrossList = gtnCalculationService.getCompableGrossList(invoiceGroupId);
		Integer currentEmployeeId = 0;
		int currentWorkWeek = 0;
		String currentWorkState = ApplicationConstants.EMPTY_STRING;
		int isEmployeeWC = 0;

		for (CompableGrossDto compableGrossDto : compableGrossList) {

			if (!(compableGrossDto.getEmployeeType().equals("CORP") && (compableGrossDto.getIsExcludeCorpGroup() == 1)) 
					|| (compableGrossDto.getIsExcludeCorp() != 1)) {

				// getIsEmployeeWorkersComp();
				if (currentEmployeeId.compareTo(compableGrossDto.getEorEmployeeId()) != 0) {
					currentEmployeeId = compableGrossDto.getEorEmployeeId();
					employeeCalculatedOn = BigDecimal.ZERO;
				}
				if (currentWorkWeek != compableGrossDto.getWorkWeek()) {
					// New Work Week - reset total calculated on for employee
					employeeCalculatedOn = new BigDecimal("0.00");
					currentWorkWeek = compableGrossDto.getWorkWeek();
				}

				if (!currentWorkState.equals(compableGrossDto.getState())) {
					// New State - reset total calculated on for employee
					employeeCalculatedOn = new BigDecimal("0.00");
					currentWorkState = compableGrossDto.getState();
				}

				if (isEmployeeWC != compableGrossDto.getIsEmployeeWorkersCompensation()) {
					employeeCalculatedOn = new BigDecimal("0.00");
					isEmployeeWC = compableGrossDto.getIsEmployeeWorkersCompensation();
				}

				BigDecimal compable = new BigDecimal("0");
				BigDecimal calculatedOn = new BigDecimal("0");
				String calcBy = ApplicationConstants.EMPTY_STRING;

				BigDecimal wcRate = compableGrossDto.getWcRate();
				if (compableGrossDto.getIsBasedOnHours() == 1) {
					// Use Hours
					calculatedOn = compableGrossDto.getSumCompableHours();
					compable = calculatedOn.multiply(wcRate);
					calcBy = "FLATH";
				} else {

					BigDecimal wcLimit = compableGrossDto.getWcLimit();
					if ((wcLimit.compareTo(new BigDecimal("0.00")) <= 0) || (employeeCalculatedOn.compareTo(wcLimit)) < 0) {
						// Use Gross - SQL handles OT Premium option
						calculatedOn = compableGrossDto.getSumCompableAmount();
						compable = calculatedOn.multiply(wcRate);
						compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);

						calcBy = "%";
						// Cap if necessary
						if (wcLimit.compareTo(new BigDecimal("0.00")) > 0) {

							if ((employeeCalculatedOn.add(calculatedOn)).compareTo(wcLimit) > 0) {
								calculatedOn = wcLimit.subtract(employeeCalculatedOn);
								compable = calculatedOn.multiply(wcRate);
								compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);

							} else {
								if (calculatedOn.compareTo(wcLimit) > 0) { // happens
																			// for
																			// adjustments
									calculatedOn = compableGrossDto.getLimit();
									compable = calculatedOn.multiply(wcRate);
									compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);
								}
							}
						}
						employeeCalculatedOn = employeeCalculatedOn.add(calculatedOn);
					}
				}

				if (compable.compareTo(new BigDecimal("0.00")) > 0) {

					if (isEmployeeWC == 0) {

						billingDto.setTimecardHeaderId(compableGrossDto.getTimecardHeaderId());
						billingDto.setWcCodeId(compableGrossDto.getWcCodeId());
						billingDto.setWcStateId(compableGrossDto.getWcStateId());
						billingDto.setContractUnionScheduleOccupationId(compableGrossDto.getScheduleOccupationId());
						billingDto.setCountry("US");
						billingDto.setIsFlat(0);
						billingDto.setDescription("Workers Comp");
						billingDto.setWorkDate(compableGrossDto.getWorkStartDate());
						billingDto.setState(compableGrossDto.getState());
						billingDto.setWorkState(compableGrossDto.getState());
						billingDto.setClientProductionJobNumberId(compableGrossDto.getClientProductionJobNumberId());
						billingDto.setTk1Value(compableGrossDto.getTk1Value());
						billingDto.setTk2Value(compableGrossDto.getTk2Value());
						billingDto.setTk3Value(compableGrossDto.getTk3Value());
						billingDto.setTk4Value(compableGrossDto.getTk4Value());
						billingDto.setTk5Value(compableGrossDto.getTk5Value());
						billingDto.setTk6Value(compableGrossDto.getTk6Value());
						billingDto.setTk7Value(compableGrossDto.getTk7Value());
						billingDto.setTk8Value(compableGrossDto.getTk8Value());
						billingDto.setTk9Value(compableGrossDto.getTk9Value());
						billingDto.setTk10Value(compableGrossDto.getTk10Value());
						billingDto.setAmount(compable);
						billingDto.setAmountBilledOn(calculatedOn);
						billingDto.setAmountBilledOn(calculatedOn);
						billingDto.setCalculateBy(calcBy);
						billingDto.setUpdateUser(updateUser);
						billingDto.setDeleted(0);
						billingDto.setCreateDatetime(new Date());
						billingDto.setUpdateDatetime(new Date());
						billingDto.setTaxRate(compableGrossDto.getRate());
						BillingWorkersComp billingWorkersComp = new BillingWorkersComp();
						BeanUtils.copyProperties(billingDto, billingWorkersComp);
						billingWorkersComp.setUpdateCount(0);
						workersCompensationBillingDao.saveBillingWorkersCompensation(billingWorkersComp);
					} else {
						eorTaxDto.setPaySheetId(compableGrossDto.getPaySheetId());
						eorTaxDto.setTimecardHeaderId(compableGrossDto.getTimecardHeaderId());
						eorTaxDto.setTaxTypeId(13191);
						eorTaxDto.setIsEmployeeTax(1);
						eorTaxDto.setCountry("US");
						eorTaxDto.setState(compableGrossDto.getState());
						eorTaxDto.setAmount(compable);
						eorTaxDto.setAmountCalculatedOn(calculatedOn);
						eorTaxDto.setTaxableAmount(calculatedOn);
						eorTaxDto.setTaxRate(wcRate);
						eorTaxDto.setGeoCode(compableGrossDto.getWorkGeocode());
						// Change it
						eorTaxDto.setPayYearMonth(Integer.parseInt(payDate.replaceAll("-", "").substring(0, 6)));

						eorTaxDto.setTaxType("00-000-0000-EWC-000");
						eorTaxDto.setDeleted(0);
						eorTaxDto.setUpdateCount(0);
						eorTaxDto.setCreateDatetime(new Date());
						eorTaxDto.setUpdateDatetime(new Date());
						eorTaxDto.setUpdateUser((int) updateUser);
						EorTax eorTax = new EorTax();
						BeanUtils.copyProperties(eorTaxDto, eorTax);
						workersCompensationBillingDao.saveEorTax(eorTax);
					}

				}

			}

		}
		logger.info("WorkersCompensationBillingServiceImpl -> processEmployees - Completed");
		return result;
	}
}
