package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import org.apache.commons.lang.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HtgDeductionDao;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.model.projects.Batch;
import com.capspay.service.gtn.impl.DeductionHelperService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.utils.CommonUtil;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.HYPHEN;
import com.symmetry.ste.BenefitType;

@Service(value = "htgDeductionService")
@Transactional
public class HtgDeductionServiceImpl extends DeductionHelperService implements HtgDeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(HtgDeductionServiceImpl.class);
	
	@Autowired
	private HtgDeductionDao htgDeductionDao;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public String calculateHtgDeductions(HourTimecardDto hourTimecardDto,Map<String,TcHtgLog> htgLog) throws Exception {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		DeductionDto deductionDto = new DeductionDto();
		deductionDto.preTaxDeductions = new TreeMap<String, DeductionDto>();
		deductionDto.postTaxDeductions = new TreeMap<String, DeductionDto>();
		DeductionDto deductionDataDto = new DeductionDto();
		Batch batch = new Batch();
		String message = EMPTY_STRING; 
		try {
		if(htgLog!=null) {
		TcHtgLog logHtg=new TcHtgLog();

		String ssn=CommonUtil.nullCheck(hourTimecardDto.getSsn());
		if(!"".equals(ssn)) {
			logHtg.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
				}
		logHtg.setBatchId(hourTimecardDto.getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
		logHtg.setHeaderId(hourTimecardDto.getTimecardHeaderId());
		logHtg.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
		logHtg.setMessage("Dedudctions starts");
		logHtg.setCreatedBy(hourTimecardDto.getUpdateUser()!=null?Long.valueOf(hourTimecardDto.getUpdateUser()):null);
			logHtg.setStep(methodName+"-"+hourTimecardDto.getTimecardHeaderId());
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
	}
		
			
			if (hourTimecardDto.getDueDate() == null) {
				batch = getEntityById(Batch.class, hourTimecardDto.getBatchId());
				if (batch.getDueDate() != null) {
					hourTimecardDto.setDueDate(batch.getDueDate());
				}
			}
			
			// Delete One time deductions
			htgDeductionDao.deleteOneTimeDeductions(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser());
			
			// Reading Deductions
			List<HtgDeductionDto> deductionList = htgDeductionDao.getAllDedcutionsByBatch(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getDueDate());
			
			if (deductionList != null && !deductionList.isEmpty()) {
				
				if (deductionList.get(0).getErrorMessage() != null) {
					message = deductionList.get(0).getErrorMessage();
				} else {
					HtgDeductionDto htgDeductionDto = new HtgDeductionDto();
					
					Iterator<HtgDeductionDto> listIterator = deductionList.iterator();
					
					if (listIterator.hasNext()) {
						htgDeductionDto = listIterator.next();
					} else {
						htgDeductionDto = null;
					}
					
					htgDeductionDto.setPayDate(hourTimecardDto.getDueDate());
					
					while (htgDeductionDto != null) {

						Integer preTaxSequence = 1;
						Integer postTaxSequence = 1;
						Integer previousContractUnionId = -1;
						Integer previousEorEmployeeId = htgDeductionDto.getEorEmployeeId();
						
						BeanUtils.copyProperties(htgDeductionDto, deductionDto);
						deductionDto.setUpdateUser(hourTimecardDto.getUpdateUser());
						deductionDto.setDeductionTypes(htgDeductionDto.getDeductionType());
						
						deductionDto.setAmountCalculatedOn(htgDeductionDto.getCalculateOn());
						if (htgDeductionDto.getCalcOn().equalsIgnoreCase("D") && htgDeductionDto.getIsDateRangeUsed() > 0) {
							hourTimecardDto.setMessage("Error: You cannot use a date range on this hourcard because a deduction is set to calculate based on Days.");
						}
						
						while (htgDeductionDto != null && htgDeductionDto.getEorEmployeeId() != null && htgDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)) {
							
							BeanUtils.copyProperties(htgDeductionDto, deductionDto);
							
							//change Of contract
							if (!htgDeductionDto.getContractUnionId().equals(previousContractUnionId)) {
								
								getEmployeeTotalsForPeriod(deductionDto);
								if (deductionDto.getContractUnionDeductionId() == null || deductionDto.getContractUnionDeductionId() <= 0) {
									previousContractUnionId = htgDeductionDto.getContractUnionId();
								}
							}
							
							deductionDto.setDeductionTypes(htgDeductionDto.getDeductionType());
							deductionDto.setUpdateUser(hourTimecardDto.getUpdateUser());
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
							deductionDto.setAmountCalculatedOn(hourTimecardDto.getTotalGross());							
							deductionDto.setDeductionDate(hourTimecardDto.getDueDate());														
							calculateDeductions(deductionDto, hourTimecardDto,htgLog);			
							
							if (deductionDto.getCalculatedDeduction().compareTo(BigDecimal.ZERO) > 0 && htgDeductionDto.getIsActive() == 1) {
								
								// Current Period Limit
								if (htgDeductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) > 0) {
									checkWorkPeriodLimit(deductionDto);
								}
								
								// Month Limit
								if (htgDeductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) > 0) {
									checkMonthLimit(deductionDto);
								}
								// YTD Limit
								if(htgDeductionDto.getCapYtdAmount().compareTo(BigDecimal.ZERO) > 0) {
									checkYTDLimit(deductionDto);
								}
								
								// LTD
								if (htgDeductionDto.getCapLifetimeAmount().compareTo(BigDecimal.ZERO) > 0) {
									checkLTDLimit(deductionDto);
								}
							}
							deductionDataDto = new DeductionDto();
							if (htgDeductionDto.getIsPreTax() == 1) {
								//preTaxDeductions
								BeanUtils.copyProperties(deductionDto, deductionDataDto);
								deductionDto.preTaxDeductions.put(EMPTY_STRING + htgDeductionDto.getEorEmployeeId() + HYPHEN + preTaxSequence, deductionDataDto);
				    			preTaxSequence++;
				    			
							} else {
								//postTaxDeductions
								BeanUtils.copyProperties(deductionDto, deductionDataDto);
								deductionDto.postTaxDeductions.put(EMPTY_STRING + htgDeductionDto.getEorEmployeeId() + HYPHEN + postTaxSequence, deductionDataDto);
				    			postTaxSequence++;
							}
							
							if (listIterator.hasNext()) {
								htgDeductionDto  = listIterator.next();
							} else {
								htgDeductionDto = null;
							}
						}
						if (htgDeductionDto == null) {
							// Insert Deductions
							deductionDto.setUpdateUser(hourTimecardDto.getUpdateUser());
							deductionDto.setUpdateCount(hourTimecardDto.getUpdateCount());
							deductionDto.setDeleted(0);
							deductionDto.setAmountCalculatedOn(hourTimecardDto.getTotalGross());
							deductionDto.setDeductionDate(hourTimecardDto.getDueDate());
							deductionDto.setAmount(deductionDto.getCalculateRate());
							deductionDto.setIsGTN(false);
							saveOrUpdateTimecardDeductions(deductionDto);
						}
					}
				}
			}
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			if(htgLog!=null) {
			TcHtgLog logs=new TcHtgLog();
			TcHtgLog logsE=new TcHtgLog();
			String ssnE=CommonUtil.nullCheck(hourTimecardDto.getSsn());
			if(!"".equals(ssnE)) {
			logs.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
			}
			logs.setBatchId(hourTimecardDto.getBatchId());
			logs.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
			logs.setHeaderId(hourTimecardDto.getTimecardHeaderId());
			logs.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
			logs.setMessage("Deductions Ends With Exception - "+ ExceptionUtils.getStackTrace(e));
			logs.setCreatedBy(Long.valueOf(hourTimecardDto.getUpdateUser()));
			logs.setStep(methodName+"-ends");
			logs.setCreatedOn(new Date());
			htgLog.put(logs.getStep(),logs);
			
			}
			throw e;
		} catch (Exception ex) {
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			if(htgLog!=null) {
			TcHtgLog logs=new TcHtgLog();
			TcHtgLog logsE=new TcHtgLog();
			logs.setBatchId(hourTimecardDto.getBatchId());
			logs.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
			logs.setHeaderId(hourTimecardDto.getTimecardHeaderId());
			logs.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
			logs.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
			logs.setMessage("Deductions Ends With Exception - "+ExceptionUtils.getStackTrace(ex));
			logs.setCreatedBy(Long.valueOf(hourTimecardDto.getUpdateUser()));
			logs.setStep(methodName+"-ends");
			logs.setCreatedOn(new Date());
			htgLog.put(logs.getStep(),logs);
			}
		throw ex;
		}
		return message;
	}

	private void checkLTDLimit(DeductionDto deductionDto) {
		
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		
		// get previous Deduction 
		htgCurrentPeriodDeductionDto = htgDeductionDao.getTotalDeductionLTDLimit(deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), 
				deductionDto.getBatchDeductionId(), deductionDto.getEorEmployeeId());
		
		if (htgCurrentPeriodDeductionDto != null) {
			
			BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
			
			if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
				if (periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) < 0) {
					if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
						deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount().subtract(periodDeduction));
					}
				} else {
					deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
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

	private void checkYTDLimit(DeductionDto deductionDto) {
		
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		
		BigDecimal capYtdLimit = deductionDto.getCapYtdAmount().add(deductionDto.getTopUpLimit());
		
		// getprevious Deduction
		htgCurrentPeriodDeductionDto = htgDeductionDao.getTotalDeductionYTDLimit(deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), 
				deductionDto.getBatchDeductionId(), deductionDto.getEorEmployeeId(), deductionDto.getPayDate());
		
		
		if (htgCurrentPeriodDeductionDto != null) {
			
			BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
			
			if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
				if (periodDeduction.compareTo(capYtdLimit) < 0) {
					if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(capYtdLimit) > 0) {
						deductionDto.setCalculatedDeduction(capYtdLimit.subtract(periodDeduction));
					}
					
				} else {
					deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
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

	private void checkMonthLimit(DeductionDto deductionDto) {
		
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		
		// getprevious Deduction
		htgCurrentPeriodDeductionDto = htgDeductionDao.getTotalDeductionMTDLimit(deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), 
				deductionDto.getBatchDeductionId(), deductionDto.getEorEmployeeId(), deductionDto.getPayDate());
		
		if (htgCurrentPeriodDeductionDto != null) {
			
			BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
			
			if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
				if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) < 0) {
					if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapMonthAmount()) > 0) {
						//Adjust Deduction for Month Limit
						deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount().subtract(periodDeduction));
					}
					
				} else {
					deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
				}
			} else {
				if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapMonthAmount()) > 0) {
					//Adjust Deduction for Month Limit
					deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount());
				}
			}
		} else {
			if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapMonthAmount()) > 0) {
				//Adjust Deduction for Month Limit
				deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount());
			}
		}
		
	}

	private void checkWorkPeriodLimit(DeductionDto deductionDto) {
		
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		
		htgCurrentPeriodDeductionDto = htgDeductionDao.getTotalDeductionLimitOfCurrentWorkPeriod(deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), deductionDto.getBatchDeductionId(), deductionDto.getEorEmployeeId(), 
				deductionDto.getWorkPeriod());
		
		if (htgCurrentPeriodDeductionDto != null) {
			
			BigDecimal periodDeduction = htgCurrentPeriodDeductionDto.getDeductionAmount();
			
			if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
				if (periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
					if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
						//Adjust Deduction for Period Limit
						deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount().subtract(periodDeduction));
					}
					
				} else {
					//Already at Period Limit
					deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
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

	private void calculateDeductions(DeductionDto deductionDto, HourTimecardDto hourTimecardDto,Map<String,TcHtgLog> htgLog) {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		try {
		if(htgLog!=null) {
		TcHtgLog logHtg=new TcHtgLog();
		String ssn=CommonUtil.nullCheck(hourTimecardDto.getSsn());
		if(!"".equals(ssn)) {
		logHtg.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
		}
		logHtg.setBatchId(hourTimecardDto.getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
		logHtg.setHeaderId(hourTimecardDto.getTimecardHeaderId());
		logHtg.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
		logHtg.setMessage("Calculate Dedudctions starts");
		logHtg.setCreatedBy(hourTimecardDto.getUpdateUser()!=null?Long.valueOf(hourTimecardDto.getUpdateUser()):null);
		logHtg.setStep(methodName);
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
		}
		
		if (deductionDto.getIsActive() != 1) {
			deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
			deductionDto.setCalculateRate(BigDecimal.ZERO);
			
			if (deductionDto.getDeductionTypes() != null && deductionDto.getDeductionTypes().toString().length() > 0) {
				// set PreTax deductions
				deductionDto.preTaxDeductions.put(EMPTY_STRING + deductionDto.getEorEmployeeDeductionId() + HYPHEN , deductionDto);
			} else {
				// set Post tax deductions
				deductionDto.postTaxDeductions.put(EMPTY_STRING + deductionDto.getEorEmployeeDeductionId() + HYPHEN , deductionDto);
			}
		}		
		
		if (deductionDto.getCalcOn().equalsIgnoreCase("F") || deductionDto.getCalcOn().equalsIgnoreCase("G")) {		   
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriodGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("TG")) { 
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriodTaxableGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("PG")) { 
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriodPensionableGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG")) { 
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriodScaleGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("STG")) { 
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriod1XGross());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("H")) {   
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriodHours());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("STH")) { 
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriod1xHours());
			
		} else if (deductionDto.getCalcOn().equalsIgnoreCase("D")) {   
			deductionDto.setAmountCalculatedOn(deductionDto.getPeriodDays());
		} 
	  
		//Reduce CalculatedOnAmount by Employee Fringes vacation / Holiday
		if (deductionDto.getIsExcludeVacation() == 1 && deductionDto.getPeriodVac().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {
			
			if (deductionDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
				deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(deductionDto.getPeriodVac()));
			} else {
				deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
			}
		}
		
		if (deductionDto.getIsExcludeHoliday() == 1 && deductionDto.getPeriodHol().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {
			if (deductionDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
				deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(deductionDto.getPeriodHol()));
			} else {
				deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
			}
		}
		
		if (deductionDto.getAmountCalculatedOn() == null) {
			deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
		}
		if (deductionDto.getCalculateBy().equalsIgnoreCase("F")) {
			// Flat
			if (deductionDto.getCalcOn().equalsIgnoreCase("F")) {
				// Simple flat Amount
				deductionDto.setCalculatedDeduction(deductionDto.getCalculateRate());
			} else {
				deductionDto.setCalculatedDeduction(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate().setScale(2, RoundingMode.HALF_UP)));
			}
		} else if (deductionDto.getCalculateBy().equalsIgnoreCase("P")) {
			// Percent
			deductionDto.setCalculatedDeduction(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
		}
		
		if (deductionDto.getDeductionTypes() != null && deductionDto.getDeductionTypes().toString().length() > 0) {
			// set PreTax deductions
			deductionDto.preTaxDeductions.put(EMPTY_STRING + deductionDto.getEorEmployeeDeductionId() + HYPHEN , deductionDto);
		} else {
			// set Post tax deductions
			deductionDto.postTaxDeductions.put(EMPTY_STRING + deductionDto.getEorEmployeeDeductionId() + HYPHEN , deductionDto);
		}
	
	}catch(Exception e) {
		if(htgLog!=null) {
		TcHtgLog logHtgE=new TcHtgLog();
		String ssnE=CommonUtil.nullCheck(hourTimecardDto.getSsn());
		if(!"".equals(ssnE)) {
		logHtgE.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
				}
		logHtgE.setBatchId(hourTimecardDto.getBatchId());
		logHtgE.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
		logHtgE.setHeaderId(hourTimecardDto.getTimecardHeaderId());
		logHtgE.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
		logHtgE.setMessage("Calculate Dedudctions ends with exception in "+ExceptionUtils.getStackTrace(e));
		logHtgE.setCreatedBy(Long.valueOf(hourTimecardDto.getUpdateUser()));
		logHtgE.setStep(methodName+"-ends");
		logHtgE.setCreatedOn(new Date());
		htgLog.put(logHtgE.getStep(),logHtgE);
	}
		
		throw e;
	}
	}
}
