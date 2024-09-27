package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.List;

import org.apache.commons.lang3.StringUtils;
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
		BigDecimal employeeCalculatedOn = BigDecimal.ZERO;
		BillingDto billingDto = new BillingDto();
		EorTaxDto eorTaxDto = new EorTaxDto();
		compableGrossList = gtnCalculationService.getCompableGrossList(invoiceGroupId); 		//sp
		Integer currentEmployeeId = 0;
		int currentWorkWeek = 0;
		String currentWorkState = ApplicationConstants.EMPTY_STRING;
		int isEmployeeWC = 0;

		for (CompableGrossDto compableGrossDto : compableGrossList) {

			if (!(compableGrossDto.getEmployeeType().equals("CORP") && compableGrossDto.getIsExcludeCorpGroup() == 1) || compableGrossDto.getIsExcludeCorp() != 1) {

				// getIsEmployeeWorkersComp();
				if (currentEmployeeId.compareTo(compableGrossDto.getEorEmployeeId()) != 0) {
					currentEmployeeId = compableGrossDto.getEorEmployeeId();
					employeeCalculatedOn = BigDecimal.ZERO;
				}
				if (currentWorkWeek != compableGrossDto.getWorkWeek()) {
					// New Work Week - reset total calculated on for employee
					employeeCalculatedOn = BigDecimal.ZERO;
					currentWorkWeek = compableGrossDto.getWorkWeek();
				}
				if (!currentWorkState.equals(compableGrossDto.getState())) {
					// New State - reset total calculated on for employee
					employeeCalculatedOn = BigDecimal.ZERO;
					currentWorkState = compableGrossDto.getState();
				}
				if (isEmployeeWC != compableGrossDto.getIsEmployeeWorkersCompensation()) {
					employeeCalculatedOn = BigDecimal.ZERO;
					isEmployeeWC = compableGrossDto.getIsEmployeeWorkersCompensation();
				}

				BigDecimal compable = BigDecimal.ZERO;
				BigDecimal calculatedOn = BigDecimal.ZERO;
				String calcBy = ApplicationConstants.EMPTY_STRING;

				BigDecimal wcRate = compableGrossDto.getWcRate();
				if (compableGrossDto.getIsBasedOnHours() == 1) {
					// Use Hours
					calculatedOn = compableGrossDto.getSumCompableHours();
					compable = calculatedOn.multiply(wcRate);
					calcBy = "FLATH";
				} else {
					BigDecimal wcLimit = compableGrossDto.getWcLimit();
					if (wcLimit.compareTo(BigDecimal.ZERO) <= 0 || employeeCalculatedOn.compareTo(wcLimit) < 0) {
						// Use Gross - SQL handles OT Premium option
						calculatedOn = compableGrossDto.getSumCompableAmount();
						compable = calculatedOn.multiply(wcRate);
						compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);

						calcBy = "%";
						// Cap if necessary
						if (wcLimit.compareTo(BigDecimal.ZERO) > 0) {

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

				if (compable.compareTo(BigDecimal.ZERO) > 0) {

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
						
						billingDto.setTk1Value(StringUtils.isBlank(compableGrossDto.getTk1Value()) ? null : compableGrossDto.getTk1Value());
						billingDto.setTk2Value(StringUtils.isBlank(compableGrossDto.getTk2Value()) ? null : compableGrossDto.getTk2Value());
						billingDto.setTk3Value(StringUtils.isBlank(compableGrossDto.getTk3Value()) ? null : compableGrossDto.getTk3Value());
						billingDto.setTk4Value(StringUtils.isBlank(compableGrossDto.getTk4Value()) ? null : compableGrossDto.getTk4Value());
						billingDto.setTk5Value(StringUtils.isBlank(compableGrossDto.getTk5Value()) ? null : compableGrossDto.getTk5Value());
						billingDto.setTk6Value(StringUtils.isBlank(compableGrossDto.getTk6Value()) ? null : compableGrossDto.getTk6Value());
						billingDto.setTk7Value(StringUtils.isBlank(compableGrossDto.getTk7Value()) ? null : compableGrossDto.getTk7Value());
						billingDto.setTk8Value(StringUtils.isBlank(compableGrossDto.getTk8Value()) ? null : compableGrossDto.getTk8Value());
						billingDto.setTk9Value(StringUtils.isBlank(compableGrossDto.getTk9Value()) ? null : compableGrossDto.getTk9Value());
						billingDto.setTk10Value(StringUtils.isBlank(compableGrossDto.getTk10Value()) ? null : compableGrossDto.getTk10Value());
						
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
						
						if (billingWorkersComp.getClientProductionJobNumberId() == null || billingWorkersComp.getClientProductionJobNumberId() == 0) {
							billingWorkersComp.setClientProductionJobNumberId(null);
						}
						if (billingWorkersComp.getContractUnionScheduleOccupationId() == null || billingWorkersComp.getContractUnionScheduleOccupationId() == 0) {
							billingWorkersComp.setContractUnionScheduleOccupationId(null);
						}
						if (billingWorkersComp.getWcCodeId() == null || billingWorkersComp.getWcCodeId() == 0) {
							billingWorkersComp.setWcCodeId(null);
						}
						if (billingWorkersComp.getTimecardHeaderId() == null || billingWorkersComp.getTimecardHeaderId() == 0) {
							billingWorkersComp.setTimecardHeaderId(null);
						}
						if (billingWorkersComp.getWcStateId() == null || billingWorkersComp.getWcStateId() == 0) {
							billingWorkersComp.setWcStateId(null);
						}
						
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
						if (eorTax.getTaxTypeId() == null || eorTax.getTaxTypeId() == 0) {
							eorTax.setTaxTypeId(null);
						}
						if (eorTax.getTimecardHeaderVoidId() == null || eorTax.getTimecardHeaderVoidId() == 0) {
							eorTax.setTimecardHeaderVoidId(null);
						}
						workersCompensationBillingDao.saveEorTax(eorTax);
					}
				}
			}
		}
		logger.debug("WorkersCompensationBillingServiceImpl -> processEmployees - Completed");
		return result;
	}
}
