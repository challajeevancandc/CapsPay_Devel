package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dao.gtn.GtnDeductionDao;
import com.capspay.dao.timecard.HtgDeductionDao;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.impl.HtgDeductionServiceImpl;
import com.capspay.utils.ApplicationConstants;


public class DeductionHelperService extends ConcurrencyControllServiceUtility {
	
	private static final Logger logger = LoggerFactory.getLogger(HtgDeductionServiceImpl.class);
	
	@Autowired
	GtnDeductionDao gtnDeductionDao;
	
	@Autowired
	private HtgDeductionDao htgDeductionDao;
	
	@Autowired
	private AdjustBillingDao adjustBillingDao;
	
	public void getEmployeeTotalsForPeriod(DeductionDto deductionDto) {
		
		List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList = new ArrayList<EmployeeTotalsForPeriodDto>();
		
		deductionDto.setPeriodGross(BigDecimal.ZERO);
		deductionDto.setPeriod1xHours(BigDecimal.ZERO);
		deductionDto.setPeriodTaxableGross(BigDecimal.ZERO);
		deductionDto.setPeriodTaxableGross(BigDecimal.ZERO);
		deductionDto.setPeriodPensionableGross(BigDecimal.ZERO);
		deductionDto.setPeriodScaleGross(BigDecimal.ZERO);
		deductionDto.setPeriodDays(BigDecimal.ZERO);
		deductionDto.setPeriodVac(BigDecimal.ZERO);
		deductionDto.setPeriodHol(BigDecimal.ZERO);

		// Employee totals For Period - updated Details
		if (deductionDto.getInvoiceGroupId() != null && deductionDto.getInvoiceGroupId() > 0) {
			employeeTotalsForPeriodList = gtnDeductionDao.getEmployeeTotalsForPeriod(deductionDto.getInvoiceGroupId(), deductionDto.getTimecardHeaderId(), deductionDto.getEorEmployeeId(), deductionDto.getContractUnionId(), deductionDto.getEmployeeTypeId(), deductionDto.getUnionLocalId(), deductionDto.getWorkPeriod());
		} else {
			employeeTotalsForPeriodList = htgDeductionDao.getEmployeeTotalsForPeriod(deductionDto.getBatchId(), deductionDto.getTimecardHeaderId(), 
					deductionDto.getEorEmployeeId(), deductionDto.getContractUnionId(), deductionDto.getEmployeeTypeId(), deductionDto.getUnionLocalId(), deductionDto.getWorkPeriod());
		}

		if (employeeTotalsForPeriodList != null && !employeeTotalsForPeriodList.isEmpty()) {
			
			for (EmployeeTotalsForPeriodDto employeeTotalsForPeriodDto : employeeTotalsForPeriodList) {

				if (employeeTotalsForPeriodDto.getWageType().equals("Gross")) {
					deductionDto.setPeriodGross(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Gross 1X")) {
					deductionDto.setPeriod1XGross(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Hours")) {
					deductionDto.setPeriodHours(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Hours 1X")) {
					deductionDto.setPeriod1xHours(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Taxable Gross")) {
					deductionDto.setPeriodTaxableGross(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Pensionable Gross")) {
					deductionDto.setPeriodPensionableGross(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Scale Gross")) {
					deductionDto.setPeriodScaleGross(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Days")) {
					deductionDto.setPeriodDays(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Vac")) {
					deductionDto.setPeriodVac(employeeTotalsForPeriodDto.getPayAmount());

				} else if (employeeTotalsForPeriodDto.getWageType().equals("Hol")) {
					deductionDto.setPeriodHol(employeeTotalsForPeriodDto.getPayAmount());
				}
			}
		} 
	}

	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnDeductionDto saveOrUpdateTimecardDeductions(DeductionDto deductionDto) {
		logger.info("HtgDeductionServiceImpl -> saveOrUpdateTimecardDeductions");
		
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		Integer j =1;
		Integer eorEmployeeId = deductionDto.getEorEmployeeId();
		
		GtnDeductionDto gtnDeductionDto = new GtnDeductionDto();
		GtnDeductionDto resultDeductionDto = new GtnDeductionDto();
		DeductionDto deductionDetailDto = new DeductionDto();

		// Pre Tax deductions
		deductionDetailDto = deductionDto.preTaxDeductions.get("" + eorEmployeeId+ "-" + j);
		
		while (deductionDetailDto != null) {
			
			timecardDeduction = new TimecardDeduction();
			
			if (deductionDetailDto.getIsActive() == 0 || (deductionDetailDto.getNote() != null && deductionDetailDto.getNote().toString().length() > 0)) {
				deductionDetailDto.setIsNotTaken(1);
			} else {
				deductionDetailDto.setIsNotTaken(0);
			}
			
			deductionDetailDto.setTk1Value(deductionDetailDto.getTk1Value() == null || deductionDetailDto.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk1Value());
			deductionDetailDto.setTk2Value(deductionDetailDto.getTk2Value() == null || deductionDetailDto.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk2Value());
			deductionDetailDto.setTk3Value(deductionDetailDto.getTk3Value() == null || deductionDetailDto.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk3Value());
			deductionDetailDto.setTk4Value(deductionDetailDto.getTk4Value() == null || deductionDetailDto.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk4Value());
			deductionDetailDto.setTk5Value(deductionDetailDto.getTk5Value() == null || deductionDetailDto.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk5Value());
			deductionDetailDto.setTk6Value(deductionDetailDto.getTk6Value() == null || deductionDetailDto.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk6Value());
			deductionDetailDto.setTk7Value(deductionDetailDto.getTk7Value() == null || deductionDetailDto.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk7Value());
			deductionDetailDto.setTk8Value(deductionDetailDto.getTk8Value() == null || deductionDetailDto.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk8Value());
			deductionDetailDto.setTk9Value(deductionDetailDto.getTk9Value() == null || deductionDetailDto.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk9Value());
			deductionDetailDto.setTk10Value(deductionDetailDto.getTk10Value() == null || deductionDetailDto.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk10Value());
			
			//deductionDetailDto.setAmount(deductionDetailDto.getCalculateRate());
			BeanUtils.copyProperties(deductionDetailDto, timecardDeduction);
			
			if (timecardDeduction.getTimecardDeductionId() == null || timecardDeduction.getTimecardDeductionId() < 1) {
				timecardDeduction.setTimecardDeductionId(null);
				timecardDeduction.setCreateDatetime(new Date());
				timecardDeduction.setUpdateCount(0);
			} else {
				timecardDeduction.setUpdateCount(deductionDetailDto.getUpdateCount() + 1);
			}
			
			timecardDeduction.setDeleted(0);
			timecardDeduction.setUpdateDatetime(new Date());
			timecardDeduction.setIsOneTimeDeduction(deductionDetailDto.getIsOneTimeDeduction() == 1 ? 1 : 0);
			timecardDeduction.setAmount(deductionDetailDto.getCalculatedDeduction());
			timecardDeduction = htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
			
			if(deductionDetailDto.getIsGTN()) {
				
				gtnDeductionDto.setEorEmployeeDeductionId(timecardDeduction.getEorEmployeeDeductionId());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setCalcBy(timecardDeduction.getCalculateBy());
				gtnDeductionDto.setCalcOn(deductionDetailDto.getCalcOn());
				gtnDeductionDto.setCalcRate(timecardDeduction.getCalculateRate());
				gtnDeductionDto.setCalculatedDeduction(timecardDeduction.getAmount());
				gtnDeductionDto.setDeductionType(deductionDetailDto.getDeductionType());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setDescription(deductionDetailDto.getDescription());
				gtnDeductionDto.setIsNotTaken(timecardDeduction.getIsNotTaken());
				gtnDeductionDto.setPayCycle(deductionDetailDto.getPayCycle());
				gtnDeductionDto.setDeductionClass(deductionDetailDto.getDeductionClass());
				gtnDeductionDto.setStrdeductionType(deductionDetailDto.getStrdeductionType());
				
				// Insert Billable Deductions 
				if (deductionDetailDto.getIsBillableDeduction() == 1 && deductionDetailDto.getIsNotTaken() == 0 && deductionDetailDto.getIsZeroNet() == 0) {
					saveBillableDeductions(timecardDeduction);
				}
				
				BeanUtils.copyProperties(gtnDeductionDto, resultDeductionDto);
				resultDeductionDto.setTimecardHeaderId(deductionDetailDto.getTimecardHeaderId());
				resultDeductionDto.setIsPreTax(1);
			}
			
			j++;
			deductionDetailDto = deductionDto.preTaxDeductions.get("" + eorEmployeeId + "-" + j);
		}
		
		//Post Tax DEductions
//		j = 1;
		deductionDetailDto = deductionDto.postTaxDeductions.get("" + eorEmployeeId + "-" + j);
		while (deductionDetailDto != null) {
			
			timecardDeduction = new TimecardDeduction();
			if (deductionDetailDto.getIsActive() == 0 || (deductionDetailDto.getNote() != null && deductionDetailDto.getNote().toString().length() > 0 )) {
				deductionDetailDto.setIsNotTaken(1);
			} else {
				deductionDetailDto.setIsNotTaken(0);
			}
			deductionDetailDto.setTk1Value(deductionDetailDto.getTk1Value() == null || deductionDetailDto.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk1Value());
			deductionDetailDto.setTk2Value(deductionDetailDto.getTk2Value() == null || deductionDetailDto.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk2Value());
			deductionDetailDto.setTk3Value(deductionDetailDto.getTk3Value() == null || deductionDetailDto.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk3Value());
			deductionDetailDto.setTk4Value(deductionDetailDto.getTk4Value() == null || deductionDetailDto.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk4Value());
			deductionDetailDto.setTk5Value(deductionDetailDto.getTk5Value() == null || deductionDetailDto.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk5Value());
			deductionDetailDto.setTk6Value(deductionDetailDto.getTk6Value() == null || deductionDetailDto.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk6Value());
			deductionDetailDto.setTk7Value(deductionDetailDto.getTk7Value() == null || deductionDetailDto.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk7Value());
			deductionDetailDto.setTk8Value(deductionDetailDto.getTk8Value() == null || deductionDetailDto.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk8Value());
			deductionDetailDto.setTk9Value(deductionDetailDto.getTk9Value() == null || deductionDetailDto.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk9Value());
			deductionDetailDto.setTk10Value(deductionDetailDto.getTk10Value() == null || deductionDetailDto.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDetailDto.getTk10Value());
			deductionDetailDto.setDeleted(0);
			
			BeanUtils.copyProperties(deductionDetailDto, timecardDeduction);
			
			if (timecardDeduction.getTimecardDeductionId() == null || timecardDeduction.getTimecardDeductionId() < 1) {
				timecardDeduction.setTimecardDeductionId(null);
				timecardDeduction.setCreateDatetime(new Date());
				timecardDeduction.setUpdateCount(0);
			} 
			else {
				timecardDeduction.setUpdateCount(deductionDetailDto.getUpdateCount() + 1);
			}
			timecardDeduction.setUpdateDatetime(new Date());
			timecardDeduction.setDeleted(0);
			// Add updateUser
			//timecardDeduction.setCalculateRate(deductionDetailDto.getCalculatedDeductionAmount());
			timecardDeduction.setAmount(deductionDetailDto.getCalculatedDeduction());
			timecardDeduction.setIsOneTimeDeduction(deductionDetailDto.getIsOneTimeDeduction() == 1 ? 1 : 0);
			timecardDeduction = htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
			
			if(deductionDetailDto.getIsGTN()) {
				// Insert Billable Deductions
				if (deductionDetailDto.getIsBillableDeduction() == 1 && deductionDetailDto.getIsNotTaken() == 0 && deductionDetailDto.getIsZeroNet() == 0) {
					saveBillableDeductions(timecardDeduction);
				}

				gtnDeductionDto.setEorEmployeeDeductionId(timecardDeduction.getEorEmployeeDeductionId());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setCalcBy(timecardDeduction.getCalculateBy());
				gtnDeductionDto.setCalcOn(deductionDetailDto.getCalcOn());
				gtnDeductionDto.setCalcRate(timecardDeduction.getCalculateRate());
				gtnDeductionDto.setCalculatedDeduction(timecardDeduction.getAmount());
				gtnDeductionDto.setDeductionType(deductionDetailDto.getDeductionType());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setDescription(deductionDetailDto.getDescription());
				gtnDeductionDto.setIsNotTaken(timecardDeduction.getIsNotTaken());
				gtnDeductionDto.setPayCycle(deductionDetailDto.getPayCycle());
				gtnDeductionDto.setDeductionClass(deductionDetailDto.getDeductionClass());
				gtnDeductionDto.setStrdeductionType(deductionDetailDto.getStrdeductionType());
				
				BeanUtils.copyProperties(gtnDeductionDto, resultDeductionDto);
				resultDeductionDto.setTimecardHeaderId(deductionDetailDto.getTimecardHeaderId());
				resultDeductionDto.setIsPreTax(0);
			}
			j++;
			deductionDetailDto = deductionDto.postTaxDeductions.get("" + eorEmployeeId + "-" + j);
		}
		return resultDeductionDto;
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	private void saveBillableDeductions(TimecardDeduction timecardDeduction) {
		
		BillingDeduction billingDeduction = new BillingDeduction();
		
		BeanUtils.copyProperties(timecardDeduction, billingDeduction);
		billingDeduction.setContractUnionScheduleOccupationId(null);
		billingDeduction.setDeleted(0);
		billingDeduction.setUpdateCount(0);
		billingDeduction.setUpdateDatetime(new Date());
		billingDeduction.setCreateDatetime(new Date());
		billingDeduction.setIsFlat(0);
		billingDeduction.setCountry("US");
		if (timecardDeduction.getCalculateBy().equalsIgnoreCase("P")) {
			billingDeduction.setCalculateBy("%");
		} else if (timecardDeduction.getCalculateBy().equalsIgnoreCase("F")) {
			billingDeduction.setCalculateBy("FLAT");
		} else {
			billingDeduction.setCalculateBy("?");
		}
		billingDeduction.setAmount(billingDeduction.getAmount() != null ? billingDeduction.getAmount().negate() : BigDecimal.ZERO);
		adjustBillingDao.saveOrUpdateBillingDeduction(billingDeduction);
	}

}

	