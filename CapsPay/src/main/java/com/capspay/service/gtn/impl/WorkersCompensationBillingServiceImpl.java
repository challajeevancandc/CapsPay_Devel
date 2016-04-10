package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.WorkersCompensationBillingDao;
import com.capspay.dto.eor.BillingDto;
import com.capspay.dto.gtn.CompableGrossDto;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.service.gtn.WorkersCompensationBillingService;
import com.capspay.utils.ApplicationConstants;

@Transactional
public class WorkersCompensationBillingServiceImpl implements WorkersCompensationBillingService {
	private static final Logger logger = LoggerFactory.getLogger(WorkersCompensationBillingServiceImpl.class);

	@Autowired
	private WorkersCompensationBillingDao workersCompensationBillingDao;
	
	public boolean processEmployees(Long invoiceGroupId, String payDate, Integer eorId , Integer updateUser) {
		logger.info("WorkersCompensationBillingServiceImpl -> getCompableGrossList");
		Boolean result = true;
		List<CompableGrossDto> compableGrossList = null;
		//Integer previousEorEmployeeId = -1;

		BigDecimal employeeCalculatedOn = new BigDecimal("0.00");

		BillingDto billingDto = new BillingDto();
		compableGrossList = workersCompensationBillingDao.getCompableGrossList(invoiceGroupId);
		
		for (CompableGrossDto compableGrossDto : compableGrossList) {
			billingDto.setSsn(compableGrossDto.getSsn());

			if (!(compableGrossDto.getEmployeeType().equals("CORP")) && ((compableGrossDto.getIsExcludeCorpGroup() != 1) || (compableGrossDto.getIsExcludeCorp() != 1))) {
        		
				//previousEorEmployeeId = compableGrossDto.getEorEmployeeId();

				billingDto.setTimecardHeaderId(compableGrossDto.getTimecardHeaderId());

            	//SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-mm-dd");								
                //Date convertedPayDate = (Date) dateFormat.parse(compableGrossDto.getWorkStartDate()); 									

       /* 		if (!loadYTDsForEmployee(invoiceGroupId, previousEorEmployeeId, eorId, compableGrossDto.getWorkYear(), payDate)) {
        			result = false;
        		}
*/
				int prevWorkWeek = compableGrossDto.getWorkWeek();
				String prevState = compableGrossDto.getState();

				if (prevWorkWeek != compableGrossDto.getWorkWeek()) {

					// New Work Week - reset total calculated on for employee
					employeeCalculatedOn = new BigDecimal("0.00");
					prevWorkWeek = compableGrossDto.getWorkWeek();

				}

				if (!prevState.equals(compableGrossDto.getState())) {

					// New State - reset total calculated on for employee
					employeeCalculatedOn = new BigDecimal("0.00");
					prevState = compableGrossDto.getState();

				}

				billingDto.setTimecardHeaderId(compableGrossDto.getTimecardHeaderId());

				BigDecimal compable = new BigDecimal("0");
				BigDecimal calculatedOn = new BigDecimal("0");
				String calcBy = ApplicationConstants.EMPTY_STRING;

				if (compableGrossDto.getIsBasedOnHours() == 1) {

					// Use Hours
					compable = compableGrossDto.getSumCompableHours().multiply(compableGrossDto.getRate());
					calculatedOn = compableGrossDto.getSumCompableHours();
					calcBy = "FLATH";

				} else {

					if ((compableGrossDto.getLimit().compareTo(new BigDecimal("0.00")) <= 0) && (employeeCalculatedOn.compareTo(compableGrossDto.getLimit())) < 0) {

						// Use Gross - SQL handles OT Premium option
						compable = compableGrossDto.getSumCompableAmount().multiply(compableGrossDto.getRate());
						compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);
						calculatedOn = compableGrossDto.getSumCompableAmount();
						calcBy = "%";
		            		
						// Cap if necessary
						if (compableGrossDto.getLimit().compareTo(new BigDecimal("0.00")) > 0) {

							if ((employeeCalculatedOn.add(calculatedOn)).compareTo(compableGrossDto.getLimit()) > 0) {

								calculatedOn = compableGrossDto.getLimit().subtract(employeeCalculatedOn);
								compable = calculatedOn.multiply(compableGrossDto.getRate());
								compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);

							} else {

								if (calculatedOn.compareTo(compableGrossDto.getLimit()) > 0) {

									calculatedOn = compableGrossDto.getLimit();
									compable = calculatedOn.multiply(compableGrossDto.getRate());
									compable = compable.divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);

								}

							}

						}

						employeeCalculatedOn = employeeCalculatedOn.add(calculatedOn);

					}

				}
        			
				if (compable.compareTo(new BigDecimal("0.00")) > 0) {
					billingDto.setTimecardHeaderId(compableGrossDto.getTimecardHeaderId());
					billingDto.setWcCodeId(compableGrossDto.getWorkersCompensationCodeId());
					billingDto.setContractUnionScheduleOccupationId(compableGrossDto.getScheduleOccupationId());
					billingDto.setCountry("US");
					billingDto.setIsFlat(0);
					billingDto.setDescription("Workers Comp");
					billingDto.setWorkDate(compableGrossDto.getWorkStartDate());
					billingDto.setState(compableGrossDto.getState());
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
					billingDto.setCalculateBy(calcBy);
					billingDto.setUpdateUser(updateUser);
					billingDto.setDeleted(0);
					billingDto.setCreateDatetime(new Date());
					billingDto.setUpdateDatetime(new Date());
					BillingWorkersComp billingWorkersComp = new BillingWorkersComp();
					BeanUtils.copyProperties(billingDto, billingWorkersComp);
					workersCompensationBillingDao.saveBillingWorkersCompensation(billingWorkersComp);

				}

			}

		}

		return result;

	}

	@Override
	public boolean processEmployees(Long invoiceGroup) {
		// TODO Auto-generated method stub
		return false;
	}
}
