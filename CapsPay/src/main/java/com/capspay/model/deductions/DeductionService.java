package com.capspay.model.deductions;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dao.timecard.HtgDeductionDao;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.PaycardDataDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.utils.ApplicationConstants;

public class DeductionService {
	
	@Autowired
	private HtgDeductionDao htgDeductionDao;
	
	@Autowired
	private AdjustBillingDao adjustBillingDao;
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnDeductionDto saveOrUpdateTimecardDeductions(PaycardDataDto paycardDataDto, DeductionDto deductionDto) {
		
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		Integer j =1;
		Integer eorEmployeeId = deductionDto.getEorEmployeeId();
		
		GtnDeductionDto gtnDeductionDto = new GtnDeductionDto();
		GtnDeductionDto resultDeductionDto = new GtnDeductionDto();
		
		// Pre Tax deductions
		deductionDto = paycardDataDto.preTaxDeductions.get("" + eorEmployeeId+ "-" + j);
		while (deductionDto != null) {
			
			if (deductionDto.getIsActive() == 0 || (deductionDto.getNote() != null && deductionDto.getNote().toString().length() > 0)) {
				deductionDto.setIsNotTaken(1);
			} else {
				deductionDto.setIsNotTaken(0);
			}
			
			deductionDto.setTk1Value(deductionDto.getTk1Value() == null || deductionDto.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk1Value());
			deductionDto.setTk2Value(deductionDto.getTk2Value() == null || deductionDto.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk2Value());
			deductionDto.setTk3Value(deductionDto.getTk3Value() == null || deductionDto.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk3Value());
			deductionDto.setTk4Value(deductionDto.getTk4Value() == null || deductionDto.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk4Value());
			deductionDto.setTk5Value(deductionDto.getTk5Value() == null || deductionDto.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk5Value());
			deductionDto.setTk6Value(deductionDto.getTk6Value() == null || deductionDto.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk6Value());
			deductionDto.setTk7Value(deductionDto.getTk7Value() == null || deductionDto.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk7Value());
			deductionDto.setTk8Value(deductionDto.getTk8Value() == null || deductionDto.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk8Value());
			deductionDto.setTk9Value(deductionDto.getTk9Value() == null || deductionDto.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk9Value());
			deductionDto.setTk10Value(deductionDto.getTk10Value() == null || deductionDto.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk10Value());
			
			deductionDto.setAmount(deductionDto.getCalculateRate());
			BeanUtils.copyProperties(deductionDto, timecardDeduction);
			timecardDeduction.setDeleted(0);
			if (timecardDeduction.getTimecardDeductionId() == null || timecardDeduction.getTimecardDeductionId() < 1) {
				timecardDeduction.setTimecardDeductionId(null);
				timecardDeduction.setCreateDatetime(new Date());
				timecardDeduction.setUpdateCount(0);
			} else {
				timecardDeduction.setUpdateCount(deductionDto.getUpdateCount() + 1);
			}
			timecardDeduction.setUpdateDatetime(new Date());
			timecardDeduction.setCalculateRate(deductionDto.getCalculatedDeductionAmount());
			timecardDeduction = this.htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
			
			if(paycardDataDto.isGTN) {
				
				gtnDeductionDto.setEorEmployeeDeductionId(timecardDeduction.getEorEmployeeDeductionId());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setCalcBy(timecardDeduction.getCalculateBy());
				gtnDeductionDto.setCalcOn(deductionDto.getCalcOn());
				gtnDeductionDto.setCalcRate(timecardDeduction.getCalculateRate());
				gtnDeductionDto.setCalculatedDeduction(deductionDto.getCalculatedDeductionAmount());
				gtnDeductionDto.setDeductionType(deductionDto.getDeductionType());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setDescription(deductionDto.getDescription());
				gtnDeductionDto.setIsNotTaken(timecardDeduction.getIsNotTaken());
				gtnDeductionDto.setPayCycle(deductionDto.getPayCycle());
				
				// Insert Billable Deductions
				if (deductionDto.getIsBillableDeduction() == 1 && deductionDto.getIsNotTaken() == 0 && deductionDto.getIsZeroNet() == 0) {
					saveBillableDeductions(timecardDeduction);
				}
				BeanUtils.copyProperties(gtnDeductionDto, resultDeductionDto);
			}
			
			j++;
			deductionDto = paycardDataDto.preTaxDeductions.get("" + eorEmployeeId + "-" + j);
		}
		
		//Post Tax DEductions
//		j = 1;
		deductionDto = paycardDataDto.postTaxDeductions.get("" + eorEmployeeId + "-" + j);
		while (deductionDto != null) {
			if (deductionDto.getIsActive() == 0 || (deductionDto.getNote() != null && deductionDto.getNote().toString().length() > 0 )) {
				deductionDto.setIsNotTaken(1);
			} else {
				deductionDto.setIsNotTaken(0);
			}
			deductionDto.setTk1Value(deductionDto.getTk1Value() == null || deductionDto.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk1Value());
			deductionDto.setTk2Value(deductionDto.getTk2Value() == null || deductionDto.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk2Value());
			deductionDto.setTk3Value(deductionDto.getTk3Value() == null || deductionDto.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk3Value());
			deductionDto.setTk4Value(deductionDto.getTk4Value() == null || deductionDto.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk4Value());
			deductionDto.setTk5Value(deductionDto.getTk5Value() == null || deductionDto.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk5Value());
			deductionDto.setTk6Value(deductionDto.getTk6Value() == null || deductionDto.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk6Value());
			deductionDto.setTk7Value(deductionDto.getTk7Value() == null || deductionDto.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk7Value());
			deductionDto.setTk8Value(deductionDto.getTk8Value() == null || deductionDto.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk8Value());
			deductionDto.setTk9Value(deductionDto.getTk9Value() == null || deductionDto.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk9Value());
			deductionDto.setTk10Value(deductionDto.getTk10Value() == null || deductionDto.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : deductionDto.getTk10Value());
			deductionDto.setDeleted(0);
			
			BeanUtils.copyProperties(deductionDto, timecardDeduction);
			
			if (timecardDeduction.getTimecardDeductionId() == null || timecardDeduction.getTimecardDeductionId() < 1) {
				timecardDeduction.setTimecardDeductionId(null);
				timecardDeduction.setCreateDatetime(new Date());
				timecardDeduction.setUpdateCount(0);
			} 
			else {
				timecardDeduction.setUpdateCount(deductionDto.getUpdateCount() + 1);
			}
			timecardDeduction.setUpdateDatetime(new Date());
			timecardDeduction.setDeleted(0);
			// Add updateUser
			timecardDeduction.setCalculateRate(deductionDto.getCalculatedDeductionAmount());
			timecardDeduction = this.htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
			
			if(paycardDataDto.isGTN) {
				// Insert Billable Deductions
				if (deductionDto.getIsBillableDeduction() == 1 && deductionDto.getIsNotTaken() == 0 && deductionDto.getIsZeroNet() == 0) {
					saveBillableDeductions(timecardDeduction);
				}
			}
			j++;
			deductionDto = paycardDataDto.postTaxDeductions.get("" + eorEmployeeId + "-" + j);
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
		this.adjustBillingDao.saveOrUpdateBillingDeduction(billingDeduction);
	}
	
	public void employeeTotalForPeriod(DeductionDto deductionDto) {
		
		List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList = deductionDto.getEmployeeTotalsForPeriodList();
		
		PaycardDataDto paycardDataDto = new PaycardDataDto();
		
		if (employeeTotalsForPeriodList != null && !employeeTotalsForPeriodList.isEmpty()) {
			
			for (EmployeeTotalsForPeriodDto employeeTotalsForPeriodDto : employeeTotalsForPeriodList) {
				
				if (employeeTotalsForPeriodDto.getWageType().equals("Gross")) {
					paycardDataDto.setPeriodGross(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Gross 1X")) {
					paycardDataDto.setPeriod1XGross(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Hours")) {
					paycardDataDto.setPeriodHours(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Hours 1X")) {
					paycardDataDto.setPeriod1xHours(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Taxable Gross")) {
					paycardDataDto.setPeriodTaxableGross(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Pensionable Gross")) {
					paycardDataDto.setPeriodPensionableGross(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Scale Gross")) {
					paycardDataDto.setPeriodScaleGross(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Days")) {
					paycardDataDto.setPeriodDays(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Vac")) {
					paycardDataDto.setPeriodVac(employeeTotalsForPeriodDto.getPayAmount());
					
				} else if (employeeTotalsForPeriodDto.getWageType().equals("Hol")) {
					paycardDataDto.setPeriodHol(employeeTotalsForPeriodDto.getPayAmount());
				} 
			}
		} else {
			paycardDataDto.setPeriodGross(BigDecimal.ZERO);
			paycardDataDto.setPeriod1xHours(BigDecimal.ZERO);
			paycardDataDto.setPeriodTaxableGross(BigDecimal.ZERO);
			paycardDataDto.setPeriodTaxableGross(BigDecimal.ZERO);
			paycardDataDto.setPeriodPensionableGross(BigDecimal.ZERO);
			paycardDataDto.setPeriodScaleGross(BigDecimal.ZERO);
			paycardDataDto.setPeriodDays(BigDecimal.ZERO);
			paycardDataDto.setPeriodVac(BigDecimal.ZERO);
			paycardDataDto.setPeriodHol(BigDecimal.ZERO);
		}
	}

}
