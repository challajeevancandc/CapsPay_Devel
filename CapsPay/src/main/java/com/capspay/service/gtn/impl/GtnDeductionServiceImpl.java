package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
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
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.VacationHolidayGross;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.symmetry.ste.BenefitType;

@Service(value = "gtnDeductionService")
@Transactional
public class GtnDeductionServiceImpl extends DeductionHelperService implements GtnDeductionService {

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
		deductionDto.preTaxDeductions = new TreeMap<String, DeductionDto>();
		deductionDto.postTaxDeductions = new TreeMap<String, DeductionDto>();

		Map<Integer, List<GtnDeductionDto>> employeeDeductions = new HashMap<Integer, List<GtnDeductionDto>>();
		BenefitType nqdc = new BenefitType("NQDC", 101);
		// get All deductions for the Invoice
		List<HtgDeductionDto> gtnDeductionList = gtnDeductionDao.getGtnDeductionList(invoiceGroupId, payDate);
		HtgDeductionDto gtnDeductionDto = new HtgDeductionDto();
		DeductionDto detailDeduction = new DeductionDto();

		if (gtnDeductionList != null && !gtnDeductionList.isEmpty()) {

			if (gtnDeductionList.get(0).getErrorMessage() != null) {
				List <GtnDeductionDto> erroredList = new ArrayList<GtnDeductionDto>();
				GtnDeductionDto errorDto = new GtnDeductionDto();
				errorDto.setErrorMessage(gtnDeductionList.get(0).getErrorMessage());
				erroredList.add(errorDto);
				employeeDeductions.put(-1, erroredList);
			} else {
				Integer previousEorEmployeeId = -1;
				Long previousTimecardHeaderId = -1L;
				Integer previousWorkPeriod = -1;
				String previousUnionId = ApplicationConstants.EMPTY_STRING;
				BigDecimal priorRecordDedAmt = BigDecimal.ZERO;

				Integer preTaxSequence = 1;
				Integer postTaxSequence = 1;

				Iterator<HtgDeductionDto> listIterator = gtnDeductionList.iterator();

				if (listIterator.hasNext()) {
					gtnDeductionDto = listIterator.next();
				} else {
					gtnDeductionDto = null;
				}

				while (gtnDeductionDto != null) {

					if (!gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)) {
						preTaxSequence = 1;
						postTaxSequence = 1;
						//gtnSavedDeduction = new ArrayList<GtnDeductionDto>();
					}
					Integer previousContractUnionId = -1;
					previousEorEmployeeId = gtnDeductionDto.getEorEmployeeId();
					previousTimecardHeaderId = gtnDeductionDto.getTimecardHeaderId();
					previousUnionId = gtnDeductionDto.getUnionId();
					previousWorkPeriod = gtnDeductionDto.getWorkPeriod();

					BeanUtils.copyProperties(gtnDeductionDto, deductionDto);
					deductionDto.setDeductionTypes(gtnDeductionDto.getDeductionType());
					deductionDto.setInvoiceGroupId(invoiceGroupId);
					deductionDto.setPayDate(payDate);
					deductionDto.setUpdateUser(updateUser);

					while (gtnDeductionDto != null && gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)
							&& gtnDeductionDto.getTimecardHeaderId().equals(previousTimecardHeaderId)
							&& gtnDeductionDto.getWorkPeriod().equals(previousWorkPeriod)
							&& gtnDeductionDto.getUnionId().equalsIgnoreCase(previousUnionId)) {

						//logger.info("SSN:" + gtnDeductionDto.getSsn() + ", Work period: " + gtnDeductionDto.getWorkPeriod() + ", Union : " + gtnDeductionDto.getUnionId() + ",  Deduction: " + gtnDeductionDto.getDescription());

						BeanUtils.copyProperties(gtnDeductionDto, deductionDto);

						deductionDto.setPayDate(payDate);
						deductionDto.setDeductionTypes(gtnDeductionDto.getDeductionType());

						if (!gtnDeductionDto.getContractUnionId().equals(previousContractUnionId)) {

							//Change of Contract - get updated totals
							getEmployeeTotalsForPeriod(deductionDto);		// sp in loop
							if (deductionDto.getContractUnionDeductionId() == null || deductionDto.getContractUnionDeductionId() <= 0) {
								previousContractUnionId = gtnDeductionDto.getContractUnionId();
							}
						}

						logger.info("gtnDeductionDto.getTimecardDeductionId() === " + gtnDeductionDto.getTimecardDeductionId());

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
							case 0:
								if("Roth 401K".equalsIgnoreCase(gtnDeductionDto.getDeductionClass())) {
									deductionDto.setDeductionType(BenefitType._Roth401K);
								} else {
									deductionDto.setDeductionType(null);
								}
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
								deductionDto.setDeductionType(nqdc);
								break;
							default:
								deductionDto.setDeductionType(null);
						}

						deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
						deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
						//deductionDto.setCalculatedDeduction(gtnDeductionDto.getCalculateRate());

						if (gtnDeductionDto.getIsNotTaken() == 0) {

							// Calculating Deductions
							calculateDeductions(deductionDto);

							if (deductionDto.getIsActive() == 1) {

								if (deductionDto.getPayCycle().equals("AP") && deductionDto.getAmountCalculatedOn().compareTo(BigDecimal.ZERO) > 0) {

									//Current Period Limit or Flat
									if (deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) > 0 || (deductionDto.getCalcOn().equals("F") && deductionDto.getCalculateRate().compareTo(BigDecimal.ZERO) > 0)) {
										if (!(
												BenefitType._401K.equals(deductionDto.getDeductionType()) ||
												BenefitType._Roth401K.equals(deductionDto.getDeductionType()) ||
												BenefitType._403B.equals(deductionDto.getDeductionType()) ||
												BenefitType._Roth403B.equals(deductionDto.getDeductionType())
										)) {
											if (deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) == 0 || deductionDto.getCalculateRate().compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
												deductionDto.setCapWorkPeriodAmount(deductionDto.getCalculateRate());
											}
										}
										checkWorkPeriodLimit(deductionDto);
									}
								}

								if ((deductionDto.getPayCycle().equals("AP") || deductionDto.getPayCycle().equals("PC") || deductionDto.getPayCycle().equals("OT") || deductionDto.getPayCycle().equals("BD"))
										&& (deductionDto.getCalculatedDeduction().compareTo(BigDecimal.ZERO) > 0)) {

									// if CAP Monthly limit Amount is specified check MTD
									if ((deductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) > 0)) {
										checkMonthLimit(deductionDto);
									}

									//if CAP Annual limit Amount is specified check YTD
									if ((deductionDto.getCapYtdAmount().compareTo(BigDecimal.ZERO) > 0)) {
										checkYtdLimit(deductionDto, priorRecordDedAmt);
									}

									//if CAP Life time limit Amount is specified check LTD
									if (deductionDto.getCapLifetimeAmount().compareTo(BigDecimal.ZERO) > 0) {
										checkLtdLimit(deductionDto);
									}
								}
							}

						} else {
							deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
							deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
						}

						detailDeduction = new DeductionDto();
						BeanUtils.copyProperties(deductionDto, detailDeduction);
						if (gtnDeductionDto.getIsPreTax() == 1) {
							// Pre Tax Deductions
							detailDeduction.setSequence(preTaxSequence);
							deductionDto.preTaxDeductions.put(gtnDeductionDto.getEorEmployeeId() + "-" + preTaxSequence , detailDeduction);
							preTaxSequence++;

						} else {
							//Post Tax deductions
							detailDeduction.setSequence(postTaxSequence);
							deductionDto.postTaxDeductions.put(gtnDeductionDto.getEorEmployeeId() + "-" + postTaxSequence , detailDeduction);
							postTaxSequence++;
						}

						if (listIterator.hasNext()) {
							gtnDeductionDto  = listIterator.next();
							if (gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId) && (deductionDto.getDeductionType() != null) && (BenefitType._401K.equals(deductionDto.getDeductionType()) ||
									BenefitType._Roth401K.equals(deductionDto.getDeductionType()) ||
									BenefitType._403B.equals(deductionDto.getDeductionType()) ||
									BenefitType._Roth403B.equals(deductionDto.getDeductionType()))) {
								priorRecordDedAmt = priorRecordDedAmt.add(deductionDto.getCalculatedDeduction());
							}else {
								priorRecordDedAmt = BigDecimal.ZERO;
							}
						} else {
							gtnDeductionDto = null;
							priorRecordDedAmt = BigDecimal.ZERO;
						}
					}

					if ((gtnDeductionDto == null && previousEorEmployeeId > 0) || !gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)) {
						// Save calculated Deductions
						deductionDto.setIsGTN(true);
						deductionDto.setDeductionDate(payDate);
						deductionDto.setUpdateUser(updateUser);
						List <GtnDeductionDto> deductionList = saveOrUpdateTimecardDeductions(deductionDto);	//sp

						if (deductionList != null && !deductionList.isEmpty()) {
							employeeDeductions.put(deductionDto.getEorEmployeeId(), deductionList);
						}
					}
				}

			}
		}
		return employeeDeductions;
	}

	private void checkLtdLimit(DeductionDto deductionDto) {

		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		InvoiceMessage invoiceMessage = new InvoiceMessage();

		// get Previous Deduction amount if it has LTD
		BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "LTD");

		htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId(), deductionDto.getContractUnionDeductionId());

		if (htgCurrentPeriodDeductionDto != null) {
			periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());
			if (!(deductionDto.getCapLifetimeAmount().compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) >= 0) {
				deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
				invoiceMessage.setSeverity(ApplicationConstants.WARNING);
				invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " already Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
				invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
				invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
				if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
					invoiceMessage.setInvoiceGroupId(null);
				}
				if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
					invoiceMessage.setInvoiceSheetId(null);
				}
				invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
			} else {
				if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
					if (periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) < 0) {
						if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
							deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount().subtract(periodDeduction));
							invoiceMessage.setSeverity(ApplicationConstants.WARNING);
							invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
							invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
							invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());

							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
						}
					} else if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
						deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount());
						invoiceMessage.setSeverity(ApplicationConstants.WARNING);
						invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
						invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
						invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
						if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
							invoiceMessage.setInvoiceGroupId(null);
						}
						if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
							invoiceMessage.setInvoiceSheetId(null);
						}
						invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
					}
				}
			}
		}
	}

	private void checkYtdLimit(DeductionDto deductionDto, BigDecimal priorRecordDedAmt) {

		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();

		InvoiceMessage invoiceMessage = new InvoiceMessage();

		BigDecimal capYtd = deductionDto.getCapYtdAmount().add(deductionDto.getTopUpLimit());

		if (deductionDto.getTopUpLimit().compareTo(deductionDto.getCapYtdAmount()) > 0) {
			// Top up includes original YTD Cap
			capYtd = deductionDto.getTopUpLimit();
		}
		// get Previous Deduction amount if it has YTD
		BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "YTD");


		if ((deductionDto.getDeductionType() != null) && (BenefitType._401K.equals(deductionDto.getDeductionType()) ||
				BenefitType._Roth401K.equals(deductionDto.getDeductionType()) ||
				BenefitType._403B.equals(deductionDto.getDeductionType()) ||
				BenefitType._Roth403B.equals(deductionDto.getDeductionType()))) {
			// For 401K
			htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOf401KDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getSymmetryTaxId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId());
		} else {
			htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId(), deductionDto.getContractUnionDeductionId());
		}
		if (htgCurrentPeriodDeductionDto != null) {
			periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount().add(priorRecordDedAmt));

			if (!(capYtd.compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(capYtd) >= 0) {
				// Nothing to do deduction already processed for this Work Period
				deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
				invoiceMessage.setSeverity(ApplicationConstants.WARNING);
				invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for YTD in Batch " + deductionDto.getBatchId());
				invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
				invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
				if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
					invoiceMessage.setInvoiceGroupId(null);
				}
				if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
					invoiceMessage.setInvoiceSheetId(null);
				}
				invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
			} else {
				if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {

					if (periodDeduction.compareTo(capYtd) < 0) {
						if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(capYtd) > 0) {
							// Adjust Deduction for
							// Month Limit
							deductionDto.setCalculatedDeduction(capYtd.subtract(periodDeduction));
							invoiceMessage.setSeverity(ApplicationConstants.WARNING);
							invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for YTD in Batch " + deductionDto.getBatchId());
							invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
							invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							invoiceMessageDao.saveInvoiceMessage(invoiceMessage);

							BigDecimal totalAfterCurrentPeriod =
									periodDeduction.add(deductionDto.getCalculatedDeduction());

							if (Integer.valueOf(1).equals(deductionDto.getIsHighlyCompensated())
									&& Integer.valueOf(1).equals(deductionDto.getIsAllow401KCatchUp())
									&& (BenefitType._401K.equals(deductionDto.getDeductionType())
									|| BenefitType._403B.equals(deductionDto.getDeductionType()))
									&& BigDecimal.ZERO.compareTo(deductionDto.getTopUpLimit()) == 0
									&& totalAfterCurrentPeriod.compareTo(deductionDto.getCapYtdAmount()) >= 0) {

								invoiceMessage.setMessageType("GTN Deductions");
								invoiceMessage.setSeverity(ApplicationConstants.WARNING);

								invoiceMessage.setMessage(
										"For Highly Compensated employees "
												+ deductionDto.getFirstName() + " "
												+ deductionDto.getLastName()
												+ ", catch-up and super catch-up contributions must be Roth."
								);

								invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
								invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
								invoiceMessage.setDeleted(0);
								invoiceMessage.setCreatedDatetime(new Date());

								if (invoiceMessage.getInvoiceGroupId() == null
										|| invoiceMessage.getInvoiceGroupId() == 0) {
									invoiceMessage.setInvoiceGroupId(null);
								}

								invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							}
						}
					}
				} else if (deductionDto.getCalculatedDeduction().compareTo(capYtd) > 0 && capYtd.compareTo(BigDecimal.ZERO) > 0) {
					deductionDto.setCalculatedDeduction(capYtd);
					invoiceMessage.setSeverity(ApplicationConstants.WARNING);
					invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for YTD in Batch " + deductionDto.getBatchId());
					invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
					invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
					if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
						invoiceMessage.setInvoiceGroupId(null);
					}
					if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
						invoiceMessage.setInvoiceSheetId(null);
					}
					invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
					if (Integer.valueOf(1).equals(deductionDto.getIsHighlyCompensated())
							&& Integer.valueOf(1).equals(deductionDto.getIsAllow401KCatchUp())
							&& (BenefitType._401K.equals(deductionDto.getDeductionType())
							|| BenefitType._403B.equals(deductionDto.getDeductionType()))
							&& BigDecimal.ZERO.compareTo(deductionDto.getTopUpLimit()) == 0
							&& capYtd.compareTo(deductionDto.getCapYtdAmount()) >= 0) {

						invoiceMessage.setMessageType("GTN Deductions");
						invoiceMessage.setSeverity(ApplicationConstants.WARNING);

						invoiceMessage.setMessage(
								"For Highly Compensated employees "
										+ deductionDto.getFirstName() + " "
										+ deductionDto.getLastName()
										+ ", catch-up and super catch-up contributions must be Roth."
						);

						invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
						invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
						invoiceMessage.setDeleted(0);
						invoiceMessage.setCreatedDatetime(new Date());

						if (invoiceMessage.getInvoiceGroupId() == null
								|| invoiceMessage.getInvoiceGroupId() == 0) {
							invoiceMessage.setInvoiceGroupId(null);
						}

						invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
					}
				}
			}
		}
	}

	private void checkMonthLimit(DeductionDto deductionDto) {

		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		InvoiceMessage invoiceMessage = new InvoiceMessage();

		// get Previous Deduction amount if it has MTD
		BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "MTD");

		// get MTD sum deduction amount
		htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionMtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), deductionDto.getPayDate());

		if (htgCurrentPeriodDeductionDto != null) {
			periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());

			if (!(deductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(deductionDto.getCapMonthAmount()) >= 0) {
				// Nothing to do deduction already processed for this Work Period
				deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
				invoiceMessage.setSeverity(ApplicationConstants.WARNING);
				invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for MTD");
				invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
				invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
				if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
					invoiceMessage.setInvoiceGroupId(null);
				}
				if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
					invoiceMessage.setInvoiceSheetId(null);
				}
				invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
			} else {
				if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
					if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) < 0) {
						if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapMonthAmount()) > 0) {
							// Adjust Deduction for Month Limit
							deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount().subtract(periodDeduction));
							invoiceMessage.setSeverity(ApplicationConstants.WARNING);
							invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for MTD");
							invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
							invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
						}
					}
				} else if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapMonthAmount()) > 0 && deductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) > 0) {
					deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount());
					invoiceMessage.setSeverity(ApplicationConstants.WARNING);
					invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for MTD");
					invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
					invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
					if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
						invoiceMessage.setInvoiceGroupId(null);
					}
					if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
						invoiceMessage.setInvoiceSheetId(null);
					}
					invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
				}
			}
		}
	}

	private void checkWorkPeriodLimit(DeductionDto deductionDto) {

		HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
		InvoiceMessage invoiceMessage = new InvoiceMessage();

		// get Previous Deduction amount
		BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "PERIOD");

		// Get Curreent period Deduction Amount
		htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionForCurrentPeriod(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), deductionDto.getWorkPeriod(), deductionDto.getPayDate());

		if (htgCurrentPeriodDeductionDto != null) {

			periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());

			if (!(deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) >= 0) {
				deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
				//Already at Period Limit
				invoiceMessage.setSeverity(ApplicationConstants.WARNING);
				invoiceMessage.setMessage("Employee - " + deductionDto.getSsn().substring(deductionDto.getSsn().length() - 4) + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for Work Period");
				invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
				invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
				invoiceMessage.setDeleted(0);
				invoiceMessage.setMessageType("GTN Deductions");
				invoiceMessage.setCreatedDatetime(new Date());
				if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
					invoiceMessage.setInvoiceGroupId(null);
				}
				if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
					invoiceMessage.setInvoiceSheetId(null);
				}
				invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
			} else {
				if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
					if (periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
						if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
							// Adjust Deduction for Period Limit
							deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount().subtract(periodDeduction));
							invoiceMessage.setSeverity(ApplicationConstants.WARNING);
							invoiceMessage.setMessage("Employee - " + deductionDto.getSsn().substring(deductionDto.getSsn().length() - 4) + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Work Period");
							invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
							invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
						}
					}
				} else if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapWorkPeriodAmount()) > 0 && deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) > 0) {
					// Adjust Deduction for Period Limit
					deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount());
					invoiceMessage.setSeverity(ApplicationConstants.WARNING);
					invoiceMessage.setMessage("Employee - " + deductionDto.getSsn().substring(deductionDto.getSsn().length() - 4) + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Work Period");
					invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
					invoiceMessage.setDeleted(0);
					invoiceMessage.setMessageType("GTN Deductions");
					invoiceMessage.setCreatedDatetime(new Date());
					invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
					if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
						invoiceMessage.setInvoiceGroupId(null);
					}
					if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
						invoiceMessage.setInvoiceSheetId(null);
					}
					invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
				}
			}
		}
	}

	private void calculateDeductions(DeductionDto deductionDto) {
		logger.info("GtnDeductionServiceImpl -> calculateDeductions");

		InvoiceMessage invoiceMessage = new InvoiceMessage();

		if (deductionDto.getTimecardHeaderId() != null && deductionDto.getTimecardHeaderId() > 0) {
			// if it is Vacation or Holiday get Vacation Holiday Gross
			VacationHolidayGross vacationHolidayGross = gtnDeductionDao.getVacationHolidayGross(deductionDto.getTimecardHeaderId());

			if (vacationHolidayGross != null) {
				deductionDto.setPeriodVac(vacationHolidayGross.getVacationGross());
				deductionDto.setPeriodHol(vacationHolidayGross.getHolidayGross());
			}
		}

		if (deductionDto.getIsActive() == null || deductionDto.getIsActive() != 1) {
			deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
			deductionDto.setCalculateRate(BigDecimal.ZERO);
		} else {
			if (deductionDto.getCalcOn().equalsIgnoreCase("F") || deductionDto.getCalcOn().equalsIgnoreCase("G")) {	// FLAT or Gross
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriodGross());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("TG")) {  // Taxable Gross
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriodTaxableGross());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("PG")) { // Pensionable Gross
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriodPensionableGross());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG")) {  // Scale Gross
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriodScaleGross());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("STG") && deductionDto.getPeriod1XGross() != null) { // 1X gross
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriod1XGross());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("H")) {   //Hours
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriodHours());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("STH")) {
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriod1xHours());

			} else if (deductionDto.getCalcOn().equalsIgnoreCase("D")) {
				deductionDto.setAmountCalculatedOn(deductionDto.getPeriodDays());
			} else {
				invoiceMessage.setSeverity(ApplicationConstants.ERROR);
				invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Unknown Deduction Calc By " + deductionDto.getCalculateBy() + " in Batch " + deductionDto.getBatchId());
				invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
				invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
				if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
					invoiceMessage.setInvoiceGroupId(null);
				}
				if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
					invoiceMessage.setInvoiceSheetId(null);
				}
				invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
			}

			BigDecimal actualGross = deductionDto.getPeriodPensionableGross().subtract(deductionDto.getPeriodVac()).subtract(deductionDto.getPeriodHol());

			//Reduce CalculatedOnAmount by Employee Fringes (vacation)
			if (!deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 1 && deductionDto.getPeriodVac().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {

				if (deductionDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(deductionDto.getPeriodVac()));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 0 && deductionDto.getPeriodVac().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {
				BigDecimal actualHolidayAmount = deductionDto.getPeriodScaleGross().multiply(deductionDto.getPeriodVac().divide(actualGross, 6, BigDecimal.ROUND_HALF_UP)).setScale(2, BigDecimal.ROUND_HALF_UP);
				if (deductionDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().add(actualHolidayAmount));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			}

			if (!deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeHoliday() == 1 && deductionDto.getPeriodHol().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {

				if (deductionDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
					deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(deductionDto.getPeriodHol()));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			} else if (deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeHoliday() == 0 && deductionDto.getPeriodHol().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {
				BigDecimal actualHolidayAmount = deductionDto.getPeriodScaleGross().multiply(deductionDto.getPeriodHol().divide(actualGross, 6, BigDecimal.ROUND_HALF_UP)).setScale(2, BigDecimal.ROUND_HALF_UP);
				if (deductionDto.getPeriodHol().compareTo(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn())) <= 0) {
					deductionDto.setAmountCalculatedOn(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn().add(actualHolidayAmount)));
				} else {
					deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
				}
			}

			//Calculate By 

			if (deductionDto.getCalculateBy().equalsIgnoreCase("F")) {
				// Flat
				if (deductionDto.getCalcOn().equalsIgnoreCase("F")) {
					deductionDto.setCalculatedDeduction(deductionDto.getCalculateRate());
				} else {
					//Flat Amount per Hour or Day
					deductionDto.setCalculatedDeduction(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn()).multiply(deductionDto.getCalculateRate().setScale(2, RoundingMode.HALF_UP)));
				}
			} else if (deductionDto.getCalculateBy().equalsIgnoreCase("P")) {
				// Percent
				deductionDto.setCalculatedDeduction(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn()).multiply(deductionDto.getCalculateRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
			}
			//apply limit
			if(deductionDto.getCapYtdAmount().compareTo(BigDecimal.ZERO) > 0 && BigDecimal.ZERO.compareTo(deductionDto.getTopUpLimit()) == 0 && deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapYtdAmount()) >= 0) {
				deductionDto.setCalculatedDeduction(deductionDto.getCapYtdAmount());
			}
		}
	}

	@Override
	public void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) {
		gtnDeductionDao.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
	}

	private BigDecimal getPreviousDeductionAmount(DeductionDto deductionDto, String interval) {

		BigDecimal periodDeduction = BigDecimal.ZERO;
		int j = 1;
		DeductionDto deduction;
		// Check whether deducted already based on Limits in previous Timecards
		if (deductionDto.getIsPreTax() == 1) {
			deduction = deductionDto.preTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
		} else {
			deduction = deductionDto.postTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
		}

		while (deduction != null) {
			if (((deductionDto.getDeductionTypeId().equals(deduction.getDeductionTypeId()) && deductionDto.getDescription().equals(deduction.getDescription()))
					&& (deductionDto.getSymmetryTaxId().equals(deduction.getSymmetryTaxId())
					|| (deductionDto.getSymmetryTaxId() == 2 && deduction.getSymmetryTaxId() == 6)
					|| (deductionDto.getSymmetryTaxId() == 6 && deduction.getSymmetryTaxId() == 6)))
					&& (interval.equals("LTD")
					|| (interval.equals("YTD") && ((deductionDto.getWorkPeriod() / 100) == (deduction.getWorkPeriod() / 100)))
					|| (interval.equals("MTD") && (deduction.getWorkMonth().equals(deductionDto.getWorkMonth())))
					|| ((interval.equals("PERIOD")) && (deductionDto.getWorkPeriod().equals(deduction.getWorkPeriod()))))) {

				periodDeduction = periodDeduction.add(deduction.getCalculatedDeduction());
			}
			j++;

			if (deductionDto.getIsPreTax() == 1) {
				deduction = deductionDto.preTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
			} else {
				deduction = deductionDto.postTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
			}
		}
		return periodDeduction;
	}
}
