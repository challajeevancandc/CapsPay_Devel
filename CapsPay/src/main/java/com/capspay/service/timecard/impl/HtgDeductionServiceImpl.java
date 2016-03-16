package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HtgDeductionDao;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.PaycardDataDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.service.timecard.HtgDeductionService;
import com.symmetry.ste.BenefitType;

@Service(value = "htgDeductionService")
@Transactional
public class HtgDeductionServiceImpl implements HtgDeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(HtgDeductionServiceImpl.class);
	
	@Autowired
	private HtgDeductionDao htgDeductionDao;
	
	BigDecimal decimalValue = new BigDecimal(0.00);

	@Override
	public void calculateHtgDeductions(HourTimecardDto hourTimecardDto) {
		logger.info("HtgDeductionServiceImpl -> calculateHtgDeductions");
		
		DeductionDto deductionDto = new DeductionDto();
		PaycardDataDto paycardDataDto = new PaycardDataDto();
		
		// Delete One time deductions
		this.htgDeductionDao.deleteOneTimeDeductions(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser());
		
		// Reading Deductions
 		List<HtgDeductionDto> deductionList = this.htgDeductionDao.getAllDedcutionsByBatch(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getDueDate());
		
		if (deductionList != null && !deductionList.isEmpty()) {
			for (HtgDeductionDto htgDeductionDto : deductionList) {
			
				Integer preTaxSequence = 1;
				Integer postTaxSequence = 1;
				
				if (htgDeductionDto.getCalcOn().equalsIgnoreCase("D") && htgDeductionDto.getIsDateRangeUsed() > 0) {
					hourTimecardDto.setMessage("Error: You cannot use a date range on this hourcard because a deduction is set to calculate based on Days.");
				}
				
				if (htgDeductionDto.getContractUnionId() != null && htgDeductionDto.getContractUnionId() > 0) {
					List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList = new ArrayList<EmployeeTotalsForPeriodDto>();
					
					// Get Employee totals For Period
					employeeTotalsForPeriodList = this.htgDeductionDao.getEmployeeTotalsForPeriod(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), 
							hourTimecardDto.getEorEmployeeId(), hourTimecardDto.getContractUnionId(), hourTimecardDto.getEmployeeTypeName(), hourTimecardDto.getUnionLocalId(), htgDeductionDto.getWorkPeriod()); 
					
					if (employeeTotalsForPeriodList != null && !employeeTotalsForPeriodList.isEmpty()) {
						
						for (EmployeeTotalsForPeriodDto employeeTotalsForPeriodDto : employeeTotalsForPeriodList) {
							// need to check with it 
							if (employeeTotalsForPeriodDto.getWageType().equals("Gross")) {
								paycardDataDto.setPeriodGross(employeeTotalsForPeriodDto.getPayAmount());
								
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
					}
				}
				BeanUtils.copyProperties(htgDeductionDto, deductionDto);
				
				switch (htgDeductionDto.getSymmetryTaxId()) {
				case 1:
					deductionDto.setDeductionType(BenefitType._125);
					break;
				case 2:
					deductionDto.setDeductionType(BenefitType._401K);
					break;
				case 3:
					deductionDto.setDeductionType(BenefitType._403B);
					break;
				case 4:
					deductionDto.setDeductionType(BenefitType._457);
					break;
				case 6:
					deductionDto.setDeductionType(BenefitType._Roth401K);
					break;
				case 7:
					deductionDto.setDeductionType(BenefitType._Roth403B);
					break;
				case 8:
					deductionDto.setDeductionType(BenefitType._FSA);
					break;
				case 9:
					deductionDto.setDeductionType(BenefitType._HSA);
					break;
				case 10:
					deductionDto.setDeductionType(BenefitType._SimpleIRA);
					break;
				case 100:
					deductionDto.setDeductionType(BenefitType._Custom);
					break;
				case 101:
					deductionDto.setDeductionType(BenefitType._Custom);
					break;
				default:
					deductionDto.setDeductionType(null);
				}
				
				calculateDeductions(deductionDto, paycardDataDto);
				
				if (deductionDto.getCalculatedDeductionAmount().compareTo(decimalValue) > 0 && htgDeductionDto.getIsActive() == 1) {
					
					// Current Period Limit
					if (htgDeductionDto.getCapWorkPeriodAmount().compareTo(decimalValue) > 0) {
						this.htgDeductionDao.getTotalDeductionLimitOfCurrentWorkPeriod(htgDeductionDto.getEorEmployeeDeductionId(), 
								htgDeductionDto.getContractUnionDeductionId(), htgDeductionDto.getBatchDeductionId(), hourTimecardDto.getEorEmployeeId(), 
								htgDeductionDto.getWorkPeriod());
					}
					
					// Month Limit
					if (htgDeductionDto.getCapMonthAmount().compareTo(decimalValue) > 0) {
						this.htgDeductionDao.getTotalDeductionMTDLimit(htgDeductionDto.getEorEmployeeDeductionId(), htgDeductionDto.getContractUnionDeductionId(), 
								htgDeductionDto.getBatchDeductionId(), htgDeductionDto.getEorEmployeeId());
					}
					// year To date Limit
					if(htgDeductionDto.getCapYtdAmount().compareTo(decimalValue) > 0) {
						this.htgDeductionDao.getTotalDeductionYTDLimit(htgDeductionDto.getEorEmployeeDeductionId(), htgDeductionDto.getContractUnionDeductionId(), 
								htgDeductionDto.getBatchDeductionId(), htgDeductionDto.getEorEmployeeId(), htgDeductionDto.getPayDate());
					}
					
					// LTD
					if (htgDeductionDto.getCapLifetimeAmount().compareTo(decimalValue) > 0) {
						this.htgDeductionDao.getTotalDeductionLTDLimit(htgDeductionDto.getEorEmployeeDeductionId(), htgDeductionDto.getContractUnionDeductionId(), 
								htgDeductionDto.getBatchDeductionId(), htgDeductionDto.getEorEmployeeId());
					}
				}
				
				if (htgDeductionDto.getIsPreTax() == 1) {
					//preTaxDeductions
				} else {
					//postTaxDeductions
				}
				
			}
			// Insert Deductions
			saveOrUpdateTimecardDeductions(deductionDto);
		}
	}

	private void saveOrUpdateTimecardDeductions(DeductionDto deductionDto) {
		logger.info("HtgDeductionServiceImpl -> saveOrUpdateTimecardDeductions");
		
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		BeanUtils.copyProperties(deductionDto, timecardDeduction);
		// Looping Should be happen
		this.htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
	}

	
	
	private void calculateDeductions(DeductionDto deductionDto, PaycardDataDto paycardDataDto) {
		logger.info("HtgDeductionServiceImpl -> calculateDeductions");
		
		if (deductionDto.getIsActive() != 1) {
			deductionDto.setAmountCalculatedOn(decimalValue);
			deductionDto.setCalculatedDeductionAmount(decimalValue);
			
			if (deductionDto.getDeductionType() != null && deductionDto.getDeductionType().toString().length() > 0) {
				// set PreTax deductions
			} else {
				// set Post tax deductions
			}
		}
		
		if (deductionDto.getCalculatedOn().equalsIgnoreCase("F") || deductionDto.getCalculatedOn().equalsIgnoreCase("G")) {		   
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodGross());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("TG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodTaxableGross());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("PG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodPensionableGross());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("SG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodScaleGross());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("STG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriod1XGross());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("H")) {   
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodHours());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("STH")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriod1xHours());
			
		} else if (deductionDto.getCalculatedOn().equalsIgnoreCase("D")) {   
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodDays());
		} 
		
		//Reduce CalculatedOnAmount by Employee Fringes
		if ((deductionDto.getIsExcludeVacation() == 1 && paycardDataDto.getPeriodVac().compareTo(new BigDecimal("0.00")) > 0) || (deductionDto.getIsExcludeHoliday() == 1 && paycardDataDto.getPeriodHol().compareTo(new BigDecimal("0.00")) > 0)) {
			
			if (paycardDataDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
				deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(paycardDataDto.getPeriodVac()));
			} else if (paycardDataDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
				deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(paycardDataDto.getPeriodHol()));
			} else {
				deductionDto.setAmountCalculatedOn(decimalValue);
			}
		}
		
		if (deductionDto.getCalculatedBy().equalsIgnoreCase("F")) {
			// Flat
			if (deductionDto.getCalculatedOn().equalsIgnoreCase("F")) {
				deductionDto.setCalculatedDeductionAmount(deductionDto.getCalculatedRate());
			} else {
				deductionDto.setCalculatedDeductionAmount(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculatedRate().setScale(2, RoundingMode.HALF_UP)));
			}
		} else if (deductionDto.getCalculatedBy().equalsIgnoreCase("P")) {
			// Percent
			deductionDto.setCalculatedDeductionAmount(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculatedRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
		}
		if (deductionDto.getDeductionType() != null) {
			// preTaxDeductions
		} else {
			//postTaxDeductions
		}
	}
}
