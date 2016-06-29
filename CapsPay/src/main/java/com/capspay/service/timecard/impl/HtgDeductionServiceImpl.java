package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.TreeMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dao.timecard.HtgDeductionDao;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.PaycardDataDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.utils.ApplicationConstants;
import com.symmetry.ste.BenefitType;

@Service(value = "htgDeductionService")
@Transactional
public class HtgDeductionServiceImpl extends ConcurrencyControllServiceUtility implements HtgDeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(HtgDeductionServiceImpl.class);
	
	@Autowired
	private HtgDeductionDao htgDeductionDao;
	
	@Autowired
	private AdjustBillingDao adjustBillingDao;
	
	BigDecimal decimalValue = new BigDecimal(0.00);

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public void calculateHtgDeductions(HourTimecardDto hourTimecardDto) {
		logger.info("HtgDeductionServiceImpl -> calculateHtgDeductions");
		
		DeductionDto deductionDto = new DeductionDto();
		PaycardDataDto paycardDataDto = new PaycardDataDto();
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		paycardDataDto.preTaxDeductions = new TreeMap<String, DeductionDto>();
		paycardDataDto.postTaxDeductions = new TreeMap<String, DeductionDto>();
		Batch batch = new Batch();
		
		try {
			
			if (hourTimecardDto.getDueDate() == null) {
				batch = getEntityById(Batch.class, hourTimecardDto.getBatchId());
				hourTimecardDto.setDueDate(batch.getDueDate());
			}
			
			// Delete One time deductions
			htgDeductionDao.deleteOneTimeDeductions(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser());
			
			// Reading Deductions
			List<HtgDeductionDto> deductionList = htgDeductionDao.getAllDedcutionsByBatch(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getDueDate());
			
			if (deductionList != null && !deductionList.isEmpty()) {
				for (HtgDeductionDto htgDeductionDto : deductionList) {
					//BigDecimal CalcRate = htgDeductionDto.getCalculateRate();
				
					Integer preTaxSequence = 1;
					Integer postTaxSequence = 1;
					Integer previousUnionContractId = -1;
					Integer previousEmployeeId = htgDeductionDto.getEorEmployeeId();
					BeanUtils.copyProperties(htgDeductionDto, deductionDto);
					
					if (htgDeductionDto.getCalcOn().equalsIgnoreCase("D") && htgDeductionDto.getIsDateRangeUsed() > 0) {
						hourTimecardDto.setMessage("Error: You cannot use a date range on this hourcard because a deduction is set to calculate based on Days.");
					}
					
					if (htgDeductionDto != null && (htgDeductionDto.getEorEmployeeId() != null && htgDeductionDto.getEorEmployeeId() > 0) && htgDeductionDto.getEorEmployeeId() == previousEmployeeId) {
						
						//change Of contract
						if (htgDeductionDto.getContractUnionId() != previousUnionContractId) {
							
							List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList = new ArrayList<EmployeeTotalsForPeriodDto>();
							
							// Employee totals For Period - updated Details
							employeeTotalsForPeriodList = htgDeductionDao.getEmployeeTotalsForPeriod(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), 
									hourTimecardDto.getEorEmployeeId(), htgDeductionDto.getContractUnionId(), htgDeductionDto.getEmployeeTypeId(), htgDeductionDto.getUnionLocalId(), htgDeductionDto.getWorkPeriod()); 
							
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
								paycardDataDto.setPeriodGross(decimalValue);
								paycardDataDto.setPeriod1xHours(decimalValue);
								paycardDataDto.setPeriodTaxableGross(decimalValue);
								paycardDataDto.setPeriodTaxableGross(decimalValue);
								paycardDataDto.setPeriodPensionableGross(decimalValue);
								paycardDataDto.setPeriodScaleGross(decimalValue);
								paycardDataDto.setPeriodDays(decimalValue);
								paycardDataDto.setPeriodVac(decimalValue);
								paycardDataDto.setPeriodHol(decimalValue);
							}
							previousUnionContractId = htgDeductionDto.getContractUnionId();
						}
						
						BeanUtils.copyProperties(htgDeductionDto, deductionDto);
						
						switch (htgDeductionDto.getSymmetryTaxId()) { // preTaxType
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
						
						paycardDataDto.setAmountCalculatedOn(hourTimecardDto.getTotalGross());
						deductionDto.setAmountCalculatedOn(hourTimecardDto.getTotalGross());
						deductionDto.setDeductionDate(hourTimecardDto.getDueDate());
						
						calculateDeductions(deductionDto, paycardDataDto);
						
						if (deductionDto.getCalculatedDeduction().compareTo(decimalValue) > 0 && htgDeductionDto.getIsActive() == 1) {
							
							// Current Period Limit
							if (htgDeductionDto.getCapWorkPeriodAmount().compareTo(decimalValue) > 0) {
								htgCurrentPeriodDeductionDto = this.htgDeductionDao.getTotalDeductionLimitOfCurrentWorkPeriod(htgDeductionDto.getEorEmployeeDeductionId(), 
										htgDeductionDto.getContractUnionDeductionId(), htgDeductionDto.getBatchDeductionId(), hourTimecardDto.getEorEmployeeId(), 
										htgDeductionDto.getWorkPeriod());
								
								if (htgCurrentPeriodDeductionDto != null) {
									BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
									
									if (periodDeduction.compareTo(decimalValue) > 0) {
										if (periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
											if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
												//Adjust Deduction for Period Limit
												deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount().subtract(periodDeduction));
											}
											
										} else {
											//Already at Period Limit
											deductionDto.setCalculatedDeduction(decimalValue);
										}
									} else {
										if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
											//Adjust Deduction for Period Limit
											deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount());
										}
									}
								} else {
									if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
										deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount());
									}
								}
							}
							
							// Month Limit
							if (htgDeductionDto.getCapMonthAmount().compareTo(decimalValue) > 0) {
								
								htgCurrentPeriodDeductionDto = this.htgDeductionDao.getTotalDeductionMTDLimit(htgDeductionDto.getEorEmployeeDeductionId(), htgDeductionDto.getContractUnionDeductionId(), 
										htgDeductionDto.getBatchDeductionId(), htgDeductionDto.getEorEmployeeId(), hourTimecardDto.getDueDate());
								
								if (htgCurrentPeriodDeductionDto != null) {
									
									BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
									
									if (periodDeduction.compareTo(decimalValue) > 0) {
										if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) < 0) {
											if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapMonthAmount()) > 0) {
												deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount().subtract(periodDeduction));
											}
											
										} else {
											deductionDto.setCalculatedDeduction(decimalValue);
										}
									} else {
										if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapMonthAmount()) > 0) {
											deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount());
										}
									}
								} else {
									if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapMonthAmount()) > 0) {
										deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount());
									}
								}
							}
							// year To date Limit
							if(htgDeductionDto.getCapYtdAmount().compareTo(decimalValue) > 0) {
								
								BigDecimal capYtdLimit = deductionDto.getCapYtdAmount().add(deductionDto.getTopUpLimit());
								
								htgCurrentPeriodDeductionDto = this.htgDeductionDao.getTotalDeductionYTDLimit(htgDeductionDto.getEorEmployeeDeductionId(), htgDeductionDto.getContractUnionDeductionId(), 
										htgDeductionDto.getBatchDeductionId(), htgDeductionDto.getEorEmployeeId(), hourTimecardDto.getDueDate());
								
								
								if (htgCurrentPeriodDeductionDto != null) {
									
									BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
									
									if (periodDeduction.compareTo(decimalValue) > 0) {
										if (periodDeduction.compareTo(capYtdLimit) < 0) {
											if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(capYtdLimit) > 0) {
												deductionDto.setCalculatedDeduction(capYtdLimit.subtract(periodDeduction));
											}
											
										} else {
											deductionDto.setCalculatedDeduction(decimalValue);
										}
									} else {
										if (deductionDto.getCalculatedDeduction().compareTo(capYtdLimit) > 0) {
											deductionDto.setCalculatedDeduction(capYtdLimit);
										}
									}
								} else {
									if (deductionDto.getCalculatedDeduction().compareTo(capYtdLimit) > 0) {
										deductionDto.setCalculatedDeduction(capYtdLimit);
									}
								}
							}
							
							// LTD
							if (htgDeductionDto.getCapLifetimeAmount().compareTo(decimalValue) > 0) {
								
								htgCurrentPeriodDeductionDto = this.htgDeductionDao.getTotalDeductionLTDLimit(htgDeductionDto.getEorEmployeeDeductionId(), htgDeductionDto.getContractUnionDeductionId(), 
										htgDeductionDto.getBatchDeductionId(), htgDeductionDto.getEorEmployeeId());
								
								if (htgCurrentPeriodDeductionDto != null) {
									
									BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
									
									if (periodDeduction.compareTo(decimalValue) > 0) {
										if (periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) < 0) {
											if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
												deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount().subtract(periodDeduction));
											}
											
										} else {
											deductionDto.setCalculatedDeduction(decimalValue);
										}
									} else {
										if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
											deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount());
										}
									}
								} else {
									if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
										deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount());
									}
								}
							}
						}
						//deductionDto.setCalculatedDeductionAmount(CalcRate);
						
						if (htgDeductionDto.getIsPreTax() == 1) {
							//preTaxDeductions
							paycardDataDto.preTaxDeductions.put("" + htgDeductionDto.getEorEmployeeId() + "-" + preTaxSequence, deductionDto);
			    			preTaxSequence++;
			    			
						} else {
							//postTaxDeductions
							paycardDataDto.postTaxDeductions.put("" + htgDeductionDto.getEorEmployeeId() + "-" + postTaxSequence, deductionDto);
			    			postTaxSequence++;
						}
					}
					// Insert Deductions
					deductionDto.setUpdateUser(hourTimecardDto.getUpdateUser());
					deductionDto.setUpdateCount(hourTimecardDto.getUpdateCount());
					deductionDto.setDeleted(0);
					paycardDataDto.setAmountCalculatedOn(hourTimecardDto.getTotalGross());
					deductionDto.setDeductionDate(hourTimecardDto.getDueDate());
					deductionDto.setAmount(deductionDto.getCalculateRate());
					paycardDataDto.setGTN(false);
					saveOrUpdateTimecardDeductions(paycardDataDto, deductionDto);
				}
			}
		} catch (BeansException e) {
			e.printStackTrace();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnDeductionDto saveOrUpdateTimecardDeductions(PaycardDataDto paycardDataDto, DeductionDto deductionDto) {
		logger.info("HtgDeductionServiceImpl -> saveOrUpdateTimecardDeductions");
		
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		Integer j =1;
		Integer eorEmployeeId = deductionDto.getEorEmployeeId();
		
		GtnDeductionDto gtnDeductionDto = new GtnDeductionDto();
		GtnDeductionDto resultDeductionDto = new GtnDeductionDto();
		//paycardDataDto.setEorEmployeeId(deductionDto.getEorEmployeeId());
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
			timecardDeduction.setIsOneTimeDeduction(deductionDto.getIsOneTimeDeduction() == 1 ? 1 : 0);
			timecardDeduction.setDeleted(0);
			if (timecardDeduction.getTimecardDeductionId() == null || timecardDeduction.getTimecardDeductionId() < 1) {
				timecardDeduction.setTimecardDeductionId(null);
				timecardDeduction.setCreateDatetime(new Date());
				timecardDeduction.setUpdateCount(0);
			} else {
				timecardDeduction.setUpdateCount(deductionDto.getUpdateCount() + 1);
			}
			timecardDeduction.setUpdateDatetime(new Date());
//			timecardDeduction.setCalculateRate(deductionDto.getCalculatedDeductionAmount());
			timecardDeduction.setAmount(deductionDto.getCalculatedDeduction());
			timecardDeduction = this.htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
			
			if(paycardDataDto.isGTN) {
				gtnDeductionDto.setEorEmployeeDeductionId(timecardDeduction.getEorEmployeeDeductionId());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setCalcBy(timecardDeduction.getCalculateBy());
				gtnDeductionDto.setCalcOn(deductionDto.getCalcOn());
				gtnDeductionDto.setCalcRate(timecardDeduction.getCalculateRate());
				gtnDeductionDto.setCalculatedDeduction(timecardDeduction.getAmount());
				gtnDeductionDto.setDeductionType(deductionDto.getDeductionType());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setDescription(deductionDto.getDescription());
				gtnDeductionDto.setIsNotTaken(timecardDeduction.getIsNotTaken());
				gtnDeductionDto.setPayCycle(deductionDto.getPayCycle());
				gtnDeductionDto.setDeductionClass(deductionDto.getDeductionClass());
				gtnDeductionDto.setStrdeductionType(deductionDto.getStrdeductionType());
				
				// Insert Billable Deductions 
				if (deductionDto.getIsBillableDeduction() == 1 && deductionDto.getIsNotTaken() == 0 && deductionDto.getIsZeroNet() == 0) {
					saveBillableDeductions(timecardDeduction);
				}
				
				BeanUtils.copyProperties(gtnDeductionDto, resultDeductionDto);
				resultDeductionDto.setTimecardHeaderId(deductionDto.getTimecardHeaderId());
				resultDeductionDto.setIsPreTax(1);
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
			//timecardDeduction.setCalculateRate(deductionDto.getCalculatedDeductionAmount());
			timecardDeduction.setAmount(deductionDto.getCalculatedDeduction());
			timecardDeduction.setIsOneTimeDeduction(deductionDto.getIsOneTimeDeduction() == 1 ? 1 : 0);
			timecardDeduction = this.htgDeductionDao.saveOrUpdateTimecardDeduction(timecardDeduction);
			
			if(paycardDataDto.isGTN) {
				// Insert Billable Deductions
				if (deductionDto.getIsBillableDeduction() == 1 && deductionDto.getIsNotTaken() == 0 && deductionDto.getIsZeroNet() == 0) {
					saveBillableDeductions(timecardDeduction);
				}

				gtnDeductionDto.setEorEmployeeDeductionId(timecardDeduction.getEorEmployeeDeductionId());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setCalcBy(timecardDeduction.getCalculateBy());
				gtnDeductionDto.setCalcOn(deductionDto.getCalcOn());
				gtnDeductionDto.setCalcRate(timecardDeduction.getCalculateRate());
				gtnDeductionDto.setCalculatedDeduction(timecardDeduction.getAmount());
				gtnDeductionDto.setDeductionType(deductionDto.getDeductionType());
				gtnDeductionDto.setDeductionTypeId(timecardDeduction.getDeductionTypeId());
				gtnDeductionDto.setDescription(deductionDto.getDescription());
				gtnDeductionDto.setIsNotTaken(timecardDeduction.getIsNotTaken());
				gtnDeductionDto.setPayCycle(deductionDto.getPayCycle());
				gtnDeductionDto.setDeductionClass(deductionDto.getDeductionClass());
				gtnDeductionDto.setStrdeductionType(deductionDto.getStrdeductionType());
				
				BeanUtils.copyProperties(gtnDeductionDto, resultDeductionDto);
				resultDeductionDto.setTimecardHeaderId(deductionDto.getTimecardHeaderId());
				resultDeductionDto.setIsPreTax(0);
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
		billingDeduction.setAmount(billingDeduction.getAmount() != null ? billingDeduction.getAmount().negate() : BigDecimal.ZERO);
		this.adjustBillingDao.saveOrUpdateBillingDeduction(billingDeduction);
	}
	
	@Override
	public void calculateDeductions(DeductionDto deductionDto, PaycardDataDto paycardDataDto) {
		logger.info("HtgDeductionServiceImpl -> calculateDeductions");
		
		if (deductionDto.getIsActive() != 1) {
			deductionDto.setAmountCalculatedOn(decimalValue);
			deductionDto.setCalculateRate(decimalValue);
			
			if (deductionDto.getDeductionType() != null && deductionDto.getDeductionType().toString().length() > 0) {
				// set PreTax deductions
				paycardDataDto.preTaxDeductions.put("" + deductionDto.getEorEmployeeDeductionId() + "-" , deductionDto);
			} else {
				// set Post tax deductions
				paycardDataDto.postTaxDeductions.put("" + deductionDto.getEorEmployeeDeductionId() + "-" , deductionDto);
			}
		}
			
		if (deductionDto.getCalcOn().equalsIgnoreCase("F") || deductionDto.getCalcOn().equalsIgnoreCase("G")) {		   
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("TG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodTaxableGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("PG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodPensionableGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodScaleGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("STG")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriod1XGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("H")) {   
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodHours());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("STH")) { 
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriod1xHours());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("D")) {   
			deductionDto.setAmountCalculatedOn(paycardDataDto.getPeriodDays());
		} 
		
		//Reduce CalculatedOnAmount by Employee Fringes
		if ((deductionDto.getIsExcludeVacation() == 1 && paycardDataDto.getPeriodVac().compareTo(BigDecimal.ZERO) > 0) || (deductionDto.getIsExcludeHoliday() == 1 && paycardDataDto.getPeriodHol().compareTo(BigDecimal.ZERO) > 0)) {
			
			if (paycardDataDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
				deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(paycardDataDto.getPeriodVac()));
			} else if (paycardDataDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
				deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(paycardDataDto.getPeriodHol()));
			} else {
				deductionDto.setAmountCalculatedOn(decimalValue);
			}
		}
		if (deductionDto.getAmountCalculatedOn() == null) {
			deductionDto.setAmountCalculatedOn(decimalValue);
		}
		if (deductionDto.getCalculateBy().equalsIgnoreCase("F")) {
			// Flat
			if (deductionDto.getCalcOn().equalsIgnoreCase("F")) {
				// Simple flatAmount
				deductionDto.setCalculatedDeduction(deductionDto.getCalculateRate());
				//deductionDto.setCalculateRate(deductionDto.getCalculateRate());
			} else {
				deductionDto.setCalculatedDeduction(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate().setScale(2, RoundingMode.HALF_UP)));
//				deductionDto.setCalculateRate(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate().setScale(2, RoundingMode.HALF_UP)));
			}
		} else if (deductionDto.getCalculateBy().equalsIgnoreCase("P")) {
			// Percent
			deductionDto.setCalculatedDeduction(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
			//deductionDto.setCalculateRate(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
		}
		
		if (deductionDto.getDeductionType() != null && deductionDto.getDeductionType().toString().length() > 0) {
			// set PreTax deductions
			paycardDataDto.preTaxDeductions.put("" + deductionDto.getEorEmployeeDeductionId() + "-" , deductionDto);
		} else {
			// set Post tax deductions
			paycardDataDto.postTaxDeductions.put("" + deductionDto.getEorEmployeeDeductionId() + "-" , deductionDto);
		}
	}
}
