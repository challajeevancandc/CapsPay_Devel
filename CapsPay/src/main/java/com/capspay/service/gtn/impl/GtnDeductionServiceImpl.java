package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnDeductionDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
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
	public void calculateGtnDeductions(Long invoiceGroupId, String payDate) {
		logger.info("GtnDeductionServiceImpl -> calculateGtnDeductions");

		DeductionDto deductionDto = new DeductionDto();
		PaycardDataDto paycardDataDto = new PaycardDataDto();
		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		paycardDataDto.preTaxDeductions = new TreeMap<String, DeductionDto>();
		paycardDataDto.postTaxDeductions = new TreeMap<String, DeductionDto>();
		InvoiceMessage invoiceMessage = new InvoiceMessage();

		// Delete BillingDeduction
		this.gtnDeductionDao.deleteBillingFeesForBillableDeduction(invoiceGroupId);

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

				/*
				 * deductionDto.setEmployeeTypeId(gtnDeductionDto.getEmployeeTypeId
				 * ());
				 * deductionDto.setEorEmployeeId(gtnDeductionDto.getEorEmployeeId
				 * ()); deductionDto.setTimecardHeaderId(gtnDeductionDto.
				 * getTimecardHeaderId());
				 * deductionDto.setStartOfWeek(gtnDeductionDto
				 * .getStartOfWeek());
				 * deductionDto.setWorkStartDate(gtnDeductionDto
				 * .getWorkStartDate());
				 * deductionDto.setWorkEndDate(gtnDeductionDto
				 * .getWorkEndDate());
				 * deductionDto.setWorkPeriod(gtnDeductionDto.getWorkPeriod());
				 * deductionDto.setEmployeeNumber(gtnDeductionDto.getSsn());
				 * deductionDto.setSsn(gtnDeductionDto.getSsn());
				 * deductionDto.setLastName(gtnDeductionDto.getLastName());
				 * deductionDto.setFirstName(gtnDeductionDto.getFirstName());
				 */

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
					// Copy from sqlRow to deduction 1854-1876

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
					// deductionDto.setDeductionDate(hourTimecardDto.getDueDate());

					if (gtnDeductionDto.getIsNotTaken() == 0) {

						// Calculating Deductions
						this.htgDeductionService.calculateDeductions(deductionDto, paycardDataDto);

						if (deductionDto.getIsActive() == 1) {

							// Work Period Limit
							if (deductionDto.getPayCycle().equals("AP")&& deductionDto.getAmountCalculatedOn().compareTo(new BigDecimal("0.00")) > 0) {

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

							if ((deductionDto.getPayCycle().equals("AP") || deductionDto.getPayCycle().equals("PC") || deductionDto.getPayCycle().equals("OT") || deductionDto.getPayCycle().equals("BD")) && (deductionDto.getAmountCalculatedOn().compareTo(new BigDecimal("0.00")) > 0)) {

								if ((deductionDto.getCapMonthAmount().compareTo(new BigDecimal("0.00")) > 0)) {
									
									// -------------------MTD Limit---------------------//

									BigDecimal periodDeduction = getPreviousDeductionAmount(paycardDataDto, deductionDto, "MTD");

									if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) >= 0) {
										// Nothing to do deduction already processed for this Work Period
										deductionDto.setCalculatedDeductionAmount(new BigDecimal("0.00"));
									} else {
										// get MTD sum deduction amount
										htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionMTD(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(),deductionDto.getContractUnionDeductionId(),deductionDto.getPayDate());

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
											htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOf401KDeductionYTD( deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getSymmetryTaxId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId());
										} else {
											htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionYTD( deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId());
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
										htgCurrentPeriodDeductionDto = this.gtnDeductionDao.getSumOfDeductionYTD(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId());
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
					if (gtnDeductionDto.getSymmetryTaxId() == 1) {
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
					this.htgDeductionService.saveOrUpdateTimecardDeductions(paycardDataDto, deductionDto);
				}
			}

		}
	}
	
	private BigDecimal getPreviousDeductionAmount(PaycardDataDto pcd, DeductionDto deductionDto, String interval) {
		
		BigDecimal periodDeduction = new BigDecimal("0.00");
		int j = 1;
		DeductionDto deduction;
		
		if (deductionDto.getPreTax() == 1) {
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

			if (deductionDto.getPreTax() == 1) {
				deduction = pcd.preTaxDeductions.get("" + deductionDto.getEorEmployeeId() + "-" + j);
			} else {
				deduction = pcd.postTaxDeductions.get("" + deductionDto.getEorEmployeeId() + "-" + j);
			}
		}
		return periodDeduction;
	}
	
}
