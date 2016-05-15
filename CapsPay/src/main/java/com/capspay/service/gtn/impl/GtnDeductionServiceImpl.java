package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnDeductionDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.PaycardDataDto;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.utils.ApplicationConstants;
import com.symmetry.ste.BenefitType;

@Service(value = "gtnDeductionService")
@Transactional
public class GtnDeductionServiceImpl implements GtnDeductionService {

	private static final Logger logger = LoggerFactory.getLogger(GtnDeductionServiceImpl.class);
	
	@Autowired
	GtnDeductionDao gtnDeductionDao;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public Map<Integer, List<GtnDeductionDto>> calculateGtnDeductions(Long invoiceGroupId, String payDate, Integer updateUser) {
		
		logger.info("GtnDeductionServiceImpl -> calculateGtnDeductions");

		DeductionDto deductionDto = new DeductionDto();
		PaycardDataDto paycardDataDto = new PaycardDataDto();
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		paycardDataDto.preTaxDeductions = new TreeMap<String, DeductionDto>();
		paycardDataDto.postTaxDeductions = new TreeMap<String, DeductionDto>();
		InvoiceMessage invoiceMessage = new InvoiceMessage();
		
		Map<Integer, List<GtnDeductionDto>> gtnDeductions = new HashMap<Integer, List<GtnDeductionDto>>();
		List<GtnDeductionDto> gtnSavedDeduction = new ArrayList<GtnDeductionDto>();
		 
		GtnDeductionDto gtnDeduction = new GtnDeductionDto();
		List<HtgDeductionDto> gtnDeductionList = this.gtnDeductionDao.getGtnDeductionList(invoiceGroupId, payDate);

		if (gtnDeductionList != null && !gtnDeductionList.isEmpty()) {

			for (HtgDeductionDto gtnDeductionDto : gtnDeductionList) {

				Integer previousEorEmployeeId = -1;
				Long previousTimecardHeaderId = -1L;
				Integer previousWorkPeriod = -1;
				String previousUnionId = ApplicationConstants.EMPTY_STRING;

				Integer preTaxSequence = 1;
				Integer postTaxSequence = 1;

				if (gtnDeductionDto.getEorEmployeeId() != previousEorEmployeeId) {
					preTaxSequence = 1;
					postTaxSequence = 1;
				}
				Integer previousContractUnionId = -1;

				BeanUtils.copyProperties(gtnDeductionDto, deductionDto);

				previousEorEmployeeId = gtnDeductionDto.getEorEmployeeId();
				previousTimecardHeaderId = gtnDeductionDto.getTimecardHeaderId();
				previousUnionId = gtnDeductionDto.getUnionId();
				previousWorkPeriod = gtnDeductionDto.getWorkPeriod();

				if (gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId) && gtnDeductionDto.getTimecardHeaderId().equals(previousTimecardHeaderId) && gtnDeductionDto.getWorkPeriod().equals(previousWorkPeriod) && gtnDeductionDto.getUnionId().equalsIgnoreCase(previousUnionId)) {

					if (gtnDeductionDto.getContractUnionId() != previousContractUnionId) {
						List<EmployeeTotalsForPeriodDto> employeeTotalsForPeriodList = new ArrayList<EmployeeTotalsForPeriodDto>();

						// Employee totals For Period - updated Details
						employeeTotalsForPeriodList = this.gtnDeductionDao.getEmployeeTotalsForPeriod(invoiceGroupId, gtnDeductionDto.getTimecardHeaderId(), gtnDeductionDto.getEorEmployeeId(), gtnDeductionDto.getContractUnionId(), gtnDeductionDto.getEmployeeTypeId(), gtnDeductionDto.getUnionLocalId(), gtnDeductionDto.getWorkPeriod());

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
						previousContractUnionId = gtnDeductionDto.getContractUnionId();
					}

					BeanUtils.copyProperties(gtnDeductionDto, deductionDto);
					
					/*deductionDto.setEorEmployeeId(gtnDeductionDto.getEorEmployeeId());
					deductionDto.setTimecardDeductionId(gtnDeductionDto.getTimecardDeductionId());
					deductionDto.setDeductionTypeId(gtnDeductionDto.getDeductionTypeId());
					deductionDto.setPriority(gtnDeductionDto.getPriority());
					deductionDto.setWorkPeriod(gtnDeductionDto.getWorkPeriod());
					deductionDto.setWorkMonth(gtnDeductionDto.getWorkMonth());
					deductionDto.setIsOneTimeDeduction(gtnDeductionDto.getIsOneTimeDeduction());
					deductionDto.setIsBillableDeduction(gtnDeductionDto.getIsBillableDeduction());
					deductionDto.setIsActive(gtnDeductionDto.getIsActive());
					deductionDto.setInActiveReason(gtnDeductionDto.getInActiveReason());
					deductionDto.setIsPreTax(gtnDeductionDto.getIsPreTax());
					deductionDto.setSymmetryTaxId(gtnDeductionDto.getSymmetryTaxId());*/

					switch (gtnDeductionDto.getSymmetryTaxId()) {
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

					paycardDataDto.setAmountCalculatedOn(new BigDecimal("0.00"));
					deductionDto.setAmountCalculatedOn(new BigDecimal("0.00"));
					deductionDto.setCalculatedDeductionAmount(gtnDeductionDto.getCalculateRate());
					// deductionDto.setDeductionDate(hourTimecardDto.getDueDate());

					if (gtnDeductionDto.getIsNotTaken() == 0) {

						// Calculating Deductions
						calculateDeductions(deductionDto, paycardDataDto);

						if (deductionDto.getIsActive() == 1) {

							// Work Period Limit
							if (deductionDto.getPayCycle().equals("AP") && deductionDto.getAmountCalculatedOn().compareTo(new BigDecimal("0.00")) > 0) {

								if (deductionDto.getCapWorkPeriodAmount().compareTo(new BigDecimal("0.00")) > 0 || (deductionDto.getCalcOn().equals("F") && deductionDto.getCalculateRate().compareTo(new BigDecimal("0.00")) > 0)) {

									if (deductionDto.getCapWorkPeriodAmount().compareTo(new BigDecimal("0.00")) == 0 || deductionDto.getCalculateRate().compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
										deductionDto.setCapWorkPeriodAmount(deductionDto.getCalculateRate());
									}

									BigDecimal periodDeduction = getPreviousDeductionAmount(paycardDataDto, deductionDto, "PERIOD");

									if (periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) >= 0) {
										deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
									} else {
										// Get Curreent period Deduction Amount
										htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionForCurrentPeriod(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), deductionDto.getWorkPeriod(), deductionDto.getPayDate());

										if (htgCurrentPeriodDeductionDto != null) {
											periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());
										}

										if (periodDeduction.compareTo(new BigDecimal("0.00")) > 0) {

											if (periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {

												if (periodDeduction.add(deductionDto.getAmountCalculatedOn()).compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
													// Adjust Deduction for
													// Period Limit
													deductionDto.setCalculatedDeductionAmount(deductionDto.getCapWorkPeriodAmount().subtract(periodDeduction));
													invoiceMessage.setSeverity(ApplicationConstants.WARNING);
													invoiceMessage.setMessage("Deduction " + deductionDto.getDescription() + " Capped for Work Period for Employee " + deductionDto.getEmployeeNumber());
													invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
													invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
													this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
												}
											} else {
												deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
												// Change to Invoice message
												// Insert
												invoiceMessage.setSeverity(ApplicationConstants.WARNING);
												invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for Work Period");
												invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
												invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
												this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
											}

										} else if (deductionDto.getAmountCalculatedOn().compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
											// Adjust Deduction for Period Limit
											deductionDto.setCalculatedDeductionAmount(deductionDto.getCapWorkPeriodAmount());
											invoiceMessage.setSeverity(ApplicationConstants.WARNING);
											invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Work Period");
											invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
											invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
											this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
										}
									}
								}
							}
							
					///========================================================================================================================///
							if ((deductionDto.getPayCycle().equals("AP") || deductionDto.getPayCycle().equals("PC") || deductionDto.getPayCycle().equals("OT") || deductionDto.getPayCycle().equals("BD")) && (deductionDto.getAmountCalculatedOn().compareTo(new BigDecimal("0.00")) > 0)) {

								if ((deductionDto.getCapMonthAmount().compareTo(new BigDecimal("0.00")) > 0)) {
									
									// -------------------MTD Limit---------------------//

									BigDecimal periodDeduction = getPreviousDeductionAmount(paycardDataDto, deductionDto, "MTD");

									if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) >= 0) {
										// Nothing to do deduction already processed for this Work Period
										deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
									} else {
										// get MTD sum deduction amount
										htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionMtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(),deductionDto.getContractUnionDeductionId(),deductionDto.getPayDate());

										if (htgCurrentPeriodDeductionDto != null) {
											periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());
											if (periodDeduction.compareTo(new BigDecimal("0.00")) > 0) {
												if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) < 0) {
													if (periodDeduction.add(deductionDto.getAmountCalculatedOn()).compareTo(deductionDto.getCapMonthAmount()) > 0) {
														// Adjust Deduction for Month Limit
														deductionDto.setCalculatedDeductionAmount(deductionDto.getCapMonthAmount().subtract(periodDeduction));
														invoiceMessage.setSeverity(ApplicationConstants.WARNING);
														invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for MTD");
														invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
														invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
														this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
													}
												} else {
													deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
													invoiceMessage.setSeverity(ApplicationConstants.WARNING);
													invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for MTD");
													invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
													invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
													this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
												}
											} else if (deductionDto.getAmountCalculatedOn().compareTo(deductionDto.getCapMonthAmount()) > 0) {
												deductionDto.setCalculatedDeductionAmount(deductionDto.getCapMonthAmount());
												invoiceMessage.setSeverity(ApplicationConstants.WARNING);
												invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for MTD");
												invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
												invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
												this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
											}
										}
									}
								}
								// -------------------YTD Limit---------------------//
								if ((deductionDto.getCapYtdAmount().compareTo(new BigDecimal("0.00")) > 0)) {

									BigDecimal capYTD = deductionDto.getCapYtdAmount().add(deductionDto.getTopUpLimit());

									if (deductionDto.getTopUpLimit().compareTo(deductionDto.getCapYtdAmount()) > 0) {
										// Top up includes original YTD Cap
										capYTD = deductionDto.getTopUpLimit();
									}

									BigDecimal periodDeduction = getPreviousDeductionAmount(paycardDataDto, deductionDto, "YTD");

									if (periodDeduction.compareTo(capYTD) >= 0) {
										// Nothing to do deduction already
										// processed for this Work Period
										deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
									} else {
										if ((deductionDto.getDeductionType() != null) && ((deductionDto.getDeductionType().equals(BenefitType._401K)) || (deductionDto.getDeductionType().equals(BenefitType._Roth401K)))) {
											// For 401 k
											htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOf401KDeductionYtd( deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getSymmetryTaxId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId());
										} else {
											htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionYtd( deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId(), deductionDto.getContractUnionDeductionId());
										}
										if (htgCurrentPeriodDeductionDto != null) {
											periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());

											if (periodDeduction.compareTo(new BigDecimal("0.00")) > 0) {

												if (periodDeduction.compareTo(capYTD) < 0) {
													if (periodDeduction.add(deductionDto.getAmountCalculatedOn()).compareTo(capYTD) > 0) {
														// Adjust Deduction for
														// Month Limit
														deductionDto.setCalculatedDeductionAmount(capYTD.subtract(periodDeduction));
														invoiceMessage.setSeverity(ApplicationConstants.WARNING);
														invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for YTD in Batch " + deductionDto.getBatchId());
														invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
														invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
														this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
													}
												} else {
													deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
													invoiceMessage.setSeverity(ApplicationConstants.WARNING);
													invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for YTD in Batch " + deductionDto.getBatchId());
													invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
													invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
													this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
												}
											} else if (deductionDto.getAmountCalculatedOn().compareTo(capYTD) > 0) {
												deductionDto.setCalculatedDeductionAmount(capYTD);
												invoiceMessage.setSeverity(ApplicationConstants.WARNING);
												invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for YTD in Batch " + deductionDto.getBatchId());
												invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
												invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
												this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
											}
										}
									}
								}
								// -------------------LTD Limit---------------------//

								if (deductionDto.getCapLifetimeAmount().compareTo(new BigDecimal("0.00")) > 0) {

									BigDecimal periodDeduction = getPreviousDeductionAmount(paycardDataDto, deductionDto, "LTD");

									if (periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) >= 0) {
										deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
									} else {
										htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId(), deductionDto.getContractUnionDeductionId());
										if (htgCurrentPeriodDeductionDto != null) {
											periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());

											if (periodDeduction.compareTo(new BigDecimal("0.00")) > 0) {
												if (periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) < 0) {
													if (periodDeduction.add(deductionDto.getAmountCalculatedOn()).compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
														deductionDto.setCalculatedDeductionAmount(deductionDto.getCapLifetimeAmount().subtract(periodDeduction));
														invoiceMessage.setSeverity(ApplicationConstants.WARNING);
														invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
														invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
														invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
														this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
													} else {
														deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
														invoiceMessage.setSeverity(ApplicationConstants.WARNING);
														invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " already Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
														invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
														invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
														this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
													}
												} else if (deductionDto.getAmountCalculatedOn().compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
													deductionDto.setCalculatedDeductionAmount(deductionDto.getCapLifetimeAmount());
													invoiceMessage.setSeverity(ApplicationConstants.WARNING);
													invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + " - " + deductionDto.getLastName() + ", " + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
													invoiceMessage.setCreatedUser(deductionDto.getUpdateUser()); 
													invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
													this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
												}
											}
										}
									}
								}
							}
						} 

					} else {
						deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
						deductionDto.setAmountCalculatedOn(new BigDecimal("0.00"));
					}
					if (gtnDeductionDto.getIsPreTax() == 1) {
						deductionDto.setSequence(preTaxSequence);
						paycardDataDto.preTaxDeductions.put(gtnDeductionDto.getEorEmployeeId() + "-" + preTaxSequence , deductionDto);
						preTaxSequence++;

					} else {
						deductionDto.setSequence(postTaxSequence);
						paycardDataDto.postTaxDeductions.put(gtnDeductionDto.getEorEmployeeId() + "-" + postTaxSequence , deductionDto);
						postTaxSequence++;
						
					}
				}
				if (previousEorEmployeeId > 0 || gtnDeductionDto.getEorEmployeeId() != previousEorEmployeeId) {
					paycardDataDto.setGTN(true);
					deductionDto.setDeductionDate(payDate);
					deductionDto.setUpdateUser(updateUser);
					gtnDeduction = this.htgDeductionService.saveOrUpdateTimecardDeductions(paycardDataDto, deductionDto);
				} 
				if (gtnDeduction.getDeductionTypeId() != null && gtnDeductionDto.getIsPreTax() == 1) {
					gtnSavedDeduction.add(gtnDeduction);
					gtnDeductions.put(gtnDeductionDto.getEorEmployeeId(), gtnSavedDeduction);
				}
			}
		}
		return gtnDeductions;
	}
	
	private void calculateDeductions(DeductionDto deductionDto, PaycardDataDto paycardDataDto) {
		logger.info("GtnDeductionServiceImpl -> calculateDeductions");
		
		if (deductionDto.getIsActive() != 1) {
			
			deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
			deductionDto.setCalculateRate(BigDecimal.ZERO);
		} else {
			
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
			} else {
				// TODO: Insert Message
			}
			
			BigDecimal actualGross = paycardDataDto.getPeriodPensionableGross().subtract(paycardDataDto.getPeriodVac()).subtract(paycardDataDto.getPeriodHol());
			
			//Reduce CalculatedOnAmount by Employee Fringes (vacation)
			if (!deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 1 && paycardDataDto.getPeriodVac().compareTo(new BigDecimal("0.00")) > 0) {
				
				if (paycardDataDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(paycardDataDto.getPeriodVac()));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 0 && paycardDataDto.getPeriodVac().compareTo(new BigDecimal("0.00")) > 0) {
				BigDecimal actualHolidayAmount = paycardDataDto.getPeriodScaleGross().multiply(paycardDataDto.getPeriodVac().divide(actualGross, 6, BigDecimal.ROUND_HALF_UP)).setScale(2, BigDecimal.ROUND_HALF_UP);
				if (paycardDataDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().add(actualHolidayAmount));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			}
			
			if (!deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 1 && paycardDataDto.getPeriodHol().compareTo(new BigDecimal("0.00")) > 0) {
				
				if (paycardDataDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(paycardDataDto.getPeriodHol()));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeHoliday() == 0 && paycardDataDto.getPeriodHol().compareTo(new BigDecimal("0.00")) > 0) {
				BigDecimal actualHolidayAmount = paycardDataDto.getPeriodScaleGross().multiply(paycardDataDto.getPeriodHol().divide(actualGross, 6, BigDecimal.ROUND_HALF_UP)).setScale(2, BigDecimal.ROUND_HALF_UP);
				if (paycardDataDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().add(actualHolidayAmount));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			}
			
			if (deductionDto.getCalculateBy().equalsIgnoreCase("F")) {
				// Flat
				if (deductionDto.getCalcOn().equalsIgnoreCase("F")) {
					deductionDto.setCalculatedDeductionAmount(deductionDto.getCalculateRate());
				} else {
					//Flat Amount per Hour or Day
					deductionDto.setCalculatedDeductionAmount(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate().setScale(2, RoundingMode.HALF_UP)));
				}
			} else if (deductionDto.getCalculateBy().equalsIgnoreCase("P")) {
				// Percent
				deductionDto.setCalculatedDeductionAmount(deductionDto.getAmountCalculatedOn().multiply(deductionDto.getCalculateRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
			}
		}
	}

	@Override
	public void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) {
		gtnDeductionDao.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
	}
	
	private BigDecimal getPreviousDeductionAmount(PaycardDataDto pcd, DeductionDto deductionDto, String interval) {
		
		BigDecimal periodDeduction = new BigDecimal("0.00");
		int j = 1;
		DeductionDto deduction;
		
		if (deductionDto.getIsPreTax() == 1) {
			deduction = pcd.preTaxDeductions.get("" + deductionDto.getEorEmployeeId() + "-" + j);
		} else {
			deduction = pcd.postTaxDeductions.get("" + deductionDto.getEorEmployeeId() + "-" + j);
		}

		while (deduction != null) {
			if (((deductionDto.getDeductionTypeId() == deduction.getDeductionTypeId() && deductionDto.getDescription().equals(deduction.getDescription())) && ((deductionDto.getSymmetryTaxId() == deduction.getSymmetryTaxId())
					|| ((deductionDto.getSymmetryTaxId() == 2) && (deduction.getSymmetryTaxId() == 6)) || ((deductionDto.getSymmetryTaxId() == 6) && (deduction.getSymmetryTaxId() == 6)))) && ((interval.equals("LTD"))
							|| ((interval.equals("YTD")) && ((deduction.getWorkPeriod() / 100) == (deduction.getWorkPeriod() / 100)))
							|| ((interval.equals("MTD")) && (deduction.getWorkMonth() == deduction.getWorkMonth())) || ((interval.equals("PERIOD")) && (deduction.getWorkPeriod() == deduction.getWorkPeriod())))) {
				
				periodDeduction = periodDeduction.add(deduction.getAmountCalculatedOn());
			}
			j++;

			if (deductionDto.getIsPreTax() == 1) {
				deduction = pcd.preTaxDeductions.get("" + deductionDto.getEorEmployeeId() + "-" + j);
			} else {
				deduction = pcd.postTaxDeductions.get("" + deductionDto.getEorEmployeeId() + "-" + j);
			}
		}
		return periodDeduction;
	}
}
