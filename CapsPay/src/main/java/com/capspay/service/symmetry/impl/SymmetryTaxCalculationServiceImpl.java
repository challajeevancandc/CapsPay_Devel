package com.capspay.service.symmetry.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.HYPHEN;
import static com.capspay.utils.GtnConstants.DEFAULT_TAX_CODE;
import static com.capspay.utils.GtnConstants.FLAT_CALCULATION;
import static com.capspay.utils.GtnConstants.HOURLY_CALCULATION;
import static com.capspay.utils.GtnConstants.PERCENTAGE_CALCULATION;
import static com.capspay.utils.GtnConstants.TAX_CODE_FEDERAL;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE2;
import static com.capspay.utils.GtnConstants.TAX_CODE_SIT;

import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import com.capspay.dto.gtn.*;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.symmetry.ste.JurisdictionSubAcct;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;
import com.capspay.service.gtn.impl.GtnServiceHelper;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.service.eor.InvoiceService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.CalcMethod;
import com.symmetry.ste.CountyTax;
import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.Hours;
import com.symmetry.ste.JurisdictionCalculation;
import com.symmetry.ste.JurisdictionRounding;
import com.symmetry.ste.Money;
import com.symmetry.ste.PercentOfPayrollTax;
import com.symmetry.ste.Rate;
import com.symmetry.ste.SDITaxType;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.StateRounding;
import com.symmetry.ste.SurchargeTaxType;
import com.symmetry.ste.TaxCalculation;
import com.symmetry.ste.TaxItem;
import com.symmetry.ste.TransitTaxType;
import com.symmetry.ste.WageType;
import com.capspay.dao.common.CommonDao;

@Service (value = "symmetryTaxCalculationService")
@SuppressWarnings({"deprecation"})
public class SymmetryTaxCalculationServiceImpl implements SymmetryTaxCalculationService {

	private static final Logger logger = LoggerFactory.getLogger(SymmetryTaxCalculationServiceImpl.class);

	@Autowired
	STEObjectPool steObjectPool;

	@Autowired
	EorEmployeeDao eorEmployeeDao;

	@Autowired
	InvoiceService invoiceService;

	@Autowired
	CommonDao commonDao;

	@Override
	public List<GtnCalculatedTaxData> calculateTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		//to do
		// implement try catch
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Integer eorEmpId = gtnData.getEorEmployeeId(), updateUser = gtnData.getUpdateUser();
		Long invoiceGroupId = gtnData.getInvoiceGroupId();
		String step = gtnData.getIsBilling() == 1 ? "BillingTax" : "EORTax";
		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		try {
			commonDao.saveAPILog(methodName, step, "calculateTaxes started for Emp : " + eorEmpId + " and invoiceGroup :" + invoiceGroupId, updateUser + "");
			BigDecimal totalWages = BigDecimal.ZERO;
			try {
				ste.clearPayrollCalculations();                            //Clear employee level fields

				gtnData.setIsNoWorkInResidentState(1);
				gtnData.setIsNoWorkInResidentLocality(1);

				//reseting NJ & PA wages
				gtnData.setTotalPaWages(BigDecimal.ZERO);
				gtnData.setTotalNjWages(BigDecimal.ZERO);

				//reseting CA SDI Wages
				gtnData.setCaSDIExemptWages(BigDecimal.ZERO);

				Date convertedPayDate = null;

				if (gtnData.getIsFLIwages() == 1) {
					gtnData.setIsFLIProcess(2);
				}

				int period = 0;
				try {
					if (StringUtils.isNotBlank(gtnData.getOrigW4PayDate())) {
						convertedPayDate = DateUtil.parseDate(gtnData.getOrigW4PayDate());
					} else if (StringUtils.isNotBlank(gtnData.getOrigAddressPayDate())) {
						convertedPayDate = DateUtil.parseDate(gtnData.getOrigAddressPayDate());
					} else {
						convertedPayDate = DateUtil.parseDate(gtnData.getPayDate());
					}

					period = Integer.parseInt((EMPTY_STRING + gtnData.getWorkPeriod()).substring(4, 6));
				} catch (Exception e) {
					// should not happen
					try {
						period = Integer.parseInt((EMPTY_STRING + gtnData.getWorkPeriod()).substring((EMPTY_STRING + gtnData.getWorkPeriod()).length() - 1));
					} catch (Exception ex) {
						commonDao.saveAPILog(methodName, step, "Exception occurred for Emp :" + eorEmpId + " and invoiceGroup :" + invoiceGroupId + "-" + ExceptionUtils.getStackTrace(e), updateUser + "");
						logger.error("Exception in Class : " + ex.getStackTrace()[1].getClassName() + " and Method : " + ex.getStackTrace()[1].getMethodName() + " : " + ex.getMessage());
						logger.error(ex.getMessage());
					}
				}

				ste.setPayrollRunParameters(convertedPayDate, getAnnualPeriods(gtnData.getPayFrequncey()), period);

				// Load federal wages
				loadFederalWagesAndParms(ste, gtnData);

				// Set all applicable tax types from each location
				List<GtnGrossDataDetail> locationGrossDetails = gtnData.getLocationGrossDetails();
				for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {

					// Pennsylvania wages
					if ("42".equals(locationGrossDetail.getLocationCode().substring(0, 2))) {
						gtnData.setTotalPaWages(gtnData.getTotalPaWages().add(locationGrossDetail.getWages()));
					} else if ("34".equals(locationGrossDetail.getLocationCode().substring(0, 2))) {
						// New Jersey wages
						gtnData.setTotalNjWages(gtnData.getTotalNjWages().add(locationGrossDetail.getWages()));
					}
					if (Long.valueOf(12542179).equals(gtnData.getTimecardHeaderId())) {
						logger.info("Debug for TimecardHeaderId 12542179: LocationCode: {}, Wages: {}, NonTaxableSDIValue: {}, NonTaxableSDISuppValue: {}",
								locationGrossDetail.getLocationCode(), locationGrossDetail.getWages(), locationGrossDetail.getNonTaxableSDIValue(), locationGrossDetail.getNonTaxableSDISuppValue());
					}

					if (!GtnServiceHelper.stateHasSwt(locationGrossDetail.getLocationCode().substring(0, 2))) {
						gtnData.setNumberOfNonWhStates(gtnData.getNumberOfNonWhStates() + 1);
						gtnData.setTotalNonTaxableStateWages(gtnData.getTotalNonTaxableStateWages().add(locationGrossDetail.getWages()));
					} else {
						gtnData.setTotalTaxableStateWages(gtnData.getTotalTaxableStateWages().add(locationGrossDetail.getWages()));
					}
					ste.setTaxList(locationGrossDetail.getLocationCode(), gtnData.getResLocationCode().equals(locationGrossDetail.getLocationCode()), locationGrossDetail.getMunicipalityCode(), locationGrossDetail.getSchoolDistrictCode());
				}

				// Finally add resident location to handle resident working in other states
				ste.setTaxList(gtnData.getResLocationCode(), true, gtnData.getResMunicipalityCode(), gtnData.getResSchoolDistrictCode());


				//Add entry for State Resident Location
				ste.setNexus(gtnData.getResStateCode(), true);

				//Add entry for Local Resident Location
				ste.setNexus(gtnData.getResLocationCode(), true);

				// to calculate CA SDI for on CA wages in case of non-resident
				boolean isNonResCAReg = false;
				boolean isNonResCASup = false;
				//for regular
				WageType excludeSDI = new WageType("Exclude SDI", 110);
				//for supplement
				WageType excludeSDIBonus = new WageType("Exclude SDI Bonus", 111);
				if (!gtnData.getResStateCode().equals("06")) {
					String[] excludeSDITaxIDs = {"06-000-0000-SDI-000", "%-ER_SUTA-%", "%-ER_FUTA-%", "34-000-0000-SUI-000", "34-000-0000-FLI-000", "34-000-0000-SDI-000", "34-000-0000-ER_SDI-001"};
					for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
						String locationStateCode = locationGrossDetail.getLocationCode().substring(0, 2);
						if (locationStateCode.equals("06") && locationGrossDetail.getIsSupplementalPay() == 0) {
							isNonResCAReg = true;
							ste.setCustomWageType(excludeSDI, excludeSDITaxIDs);
						} else if (locationStateCode.equals("06") && locationGrossDetail.getIsSupplementalPay() == 1) {
							isNonResCASup = true;
							ste.setCustomSupplementalWageType(excludeSDIBonus, excludeSDITaxIDs);
						}
					}
				}

				for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {

					String locationStateCode = locationGrossDetail.getLocationCode().substring(0, 2);
					boolean isResState = locationStateCode.equals(gtnData.getResStateCode());
					boolean isResLocal = false;

					if (isResState) {
						gtnData.setIsNoWorkInResidentState(0);

						if (locationGrossDetail.getLocationCode().equals(gtnData.getResLocationCode())) {
							gtnData.setIsNoWorkInResidentLocality(0);
							isResLocal = true;
						}
					}

					if (locationGrossDetail.getNonTaxableSDIValue().compareTo(BigDecimal.ZERO) > 0 ||
							locationGrossDetail.getNonTaxableSDISuppValue().compareTo(BigDecimal.ZERO) > 0) {

						if (locationGrossDetail.getIsSupplementalPay() == 0) {
							if (!locationStateCode.equals("06") && isNonResCAReg) {
								ste.setWages(locationGrossDetail.getLocationCode(),
										excludeSDI,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages().subtract(locationGrossDetail.getNonTaxableSDIValue())),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							} else {
								ste.setWages(locationGrossDetail.getLocationCode(),
										WageType.REGULAR,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages().subtract(locationGrossDetail.getNonTaxableSDIValue())),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							}

							if (locationStateCode.equals("06") && isResState) {
								gtnData.setCaSDIExemptWages(gtnData.getCaSDIExemptWages().add(locationGrossDetail.getNonTaxableSDIValue()));
							}
							WageType sdi = ste.setCustomWageType(new WageType("ExcludeSDI", 101), "%-000-0000-SDI-000");
							ste.setWages(locationGrossDetail.getLocationCode(),
									sdi,
									getHours(locationGrossDetail.getHours()),  // hours
									getMoney(locationGrossDetail.getNonTaxableSDIValue()),  // wages
									Money.zero(),                       // MTD
									Money.zero(),                       // QTD
									Money.zero()); // YTD

						} else {
							gtnData.setIsSupplementalPay(1);
							if (!locationStateCode.equals("06") && isNonResCASup) {
								ste.setWages(locationGrossDetail.getLocationCode(),
										excludeSDIBonus,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages().subtract(locationGrossDetail.getNonTaxableSDISuppValue())),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							} else {
								ste.setWages(locationGrossDetail.getLocationCode(),
										WageType.SUPPLEMENTAL,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages().subtract(locationGrossDetail.getNonTaxableSDISuppValue())),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							}

							if (locationStateCode.equals("06") && isResState) {
								gtnData.setCaSDIExemptWages(gtnData.getCaSDIExemptWages().add(locationGrossDetail.getNonTaxableSDISuppValue()));
							}
							WageType sdi = ste.setCustomSupplementalWageType(new WageType("ExcludeSDISupp", 102), "%-000-0000-SDI-000");
							ste.setWages(locationGrossDetail.getLocationCode(),
									sdi,
									getHours(locationGrossDetail.getHours()),  // hours
									getMoney(locationGrossDetail.getNonTaxableSDISuppValue()),  // wages
									Money.zero(),                       // MTD
									Money.zero(),
									Money.zero()); // YTD
						}
					} else {
						if (locationGrossDetail.getIsSupplementalPay() == 0) {
							if (!locationStateCode.equals("06") && isNonResCAReg) {
								ste.setWages(locationGrossDetail.getLocationCode(),
										excludeSDI,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages()),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							} else {
								ste.setWages(locationGrossDetail.getLocationCode(),
										WageType.REGULAR,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages()),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							}
						} else {
							gtnData.setIsSupplementalPay(1);
							if (!locationStateCode.equals("06") && isNonResCASup) {
								ste.setWages(locationGrossDetail.getLocationCode(),
										excludeSDIBonus,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages()),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							} else {
								ste.setWages(locationGrossDetail.getLocationCode(),
										WageType.SUPPLEMENTAL,
										getHours(locationGrossDetail.getHours()),  // hours
										getMoney(locationGrossDetail.getWages()),  // wages
										Money.zero(),                      // MTD
										Money.zero(),                      // QTD
										Money.zero()); // YTD
							}
						}
					}

					if (locationStateCode.equals("26")) {
						// TODO: add muni code
						// ste.setStateMiscellaneousParameters(locationGrossDetail.getLocationCode(), "PREDOMINANT_CITY", locationGrossDetail.getLocationCode().substring(locationGrossDetail.getLocationCode().lastIndexOf("-") + 1));
					} else if (locationStateCode.equals("36")) {
						//The New York Employer Compensation Expense Tax
						ste.setECET(locationGrossDetail.getLocationCode(), Money.zero(), new Rate(0.00), getMoney(locationGrossDetail.getWages()), gtnData.getIsExemptLocal() == 1);
						//ste.getECETCalc(locationGrossDetail.getLocationCode());
						//ste.getECETSupplementalCalc(locationGrossDetail.getLocationCode());
					} else if ((locationStateCode.equals("53") && gtnData.getEorId() == 1) || (gtnData.getResStateCode().equals("53") && gtnData.getEorId() == 3)) {
						// Check Washington insurance
						// (int numberEmployees, Rate employerElectedPercentage, Money
						// employerElectedAmt, Money ytdWH, Money wagesYTD, boolean autoAdjust, boolean
						// isExempt)
						ste.setWashingtonPFML(98, new Rate(0), Money.zero(), Money.zero(), Money.zero(), false, false);
						ste.getWashingtonPFML();
					} else if (locationStateCode.equals("54")) {
						// West Virginia Municipal Occupation Fee
						ste.setWVOccupationalParameters(locationGrossDetail.getLocationCode(), gtnData.getIsExemptLocal() == 1, locationStateCode.equals(gtnData.getResStateCode()), 0, Money.zero());
					} else if (locationStateCode.equals("42")) {
						ste.setSchoolDistrictParameters(locationGrossDetail.getLocationCode(),
								locationGrossDetail.getMunicipalityCode(), locationGrossDetail.getSchoolDistrictCode(),
								false, isResLocal);

						if (!isResLocal) {
	/*					ste.setPennsylvaniaEMST(locationGrossDetail.getLocationCode(),
								locationGrossDetail.getMunicipalityCode(), locationGrossDetail.getSchoolDistrictCode(),
								gtnData.getIsExemptLocal() == 1, isResLocal, CalcMethod.EMST_FULL, Money.zero(), Money.zero(),
								false);*/

							ste.setEMST(locationGrossDetail.getLocationCode(), locationGrossDetail.getMunicipalityCode(),
									locationGrossDetail.getSchoolDistrictCode(), false, false, CalcMethod.EMST_SPREAD,
									Money.zero(), false);

						}
					} else if (locationStateCode.equals("25")) { //to get Massachusetts PFLI Tax for Employee and Employer
						ste.setMassachusettsPFML(1000, 1000, new Rate(0), new Rate(0), Money.zero(), Money.zero(), false, false);
						ste.getMassachusettsPFML();
					}
				}

				// Load state wages
				loadStateWagesAndParms(ste, gtnData);

				// local wages, set other set State Miscellaneous Parameters, POP taxes if any
				loadLocalTaxes(ste, gtnData);

				if (gtnData.getIsNoWorkInResidentLocality() == 1) {

					if (gtnData.getResStateCode().equals("42")) {
						ste.setSchoolDistrictParameters(gtnData.getResLocationCode(), gtnData.getResMunicipalityCode(), gtnData.getResSchoolDistrictCode(), false, true);

/*					ste.setPennsylvaniaEMST(gtnData.getResLocationCode(),
							gtnData.getResMunicipalityCode(), gtnData.getResSchoolDistrictCode(),
							gtnData.getIsExemptLocal() == 1, true, CalcMethod.EMST_FULL, Money.zero(), Money.zero(),
							false);*/
					} else if (gtnData.getResStateCode().equals("54")) {
						ste.setWVOccupationalParameters(gtnData.getResLocationCode(), gtnData.getIsExemptLocal() == 1, true, 0, Money.zero());
					}
				}


				// Load pre tax deductions
				if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty()) {
					commonDao.saveAPILog("CalculateTaxes-before-loadPreTaxDeductions", "calling loadPreTaxDeductions ", "eorTax.getTimecardHeaderId() " + gtnData.getTimecardHeaderId(),  "");
					loadPreTaxDeductions(ste, gtnData);

				}

				ArrayList<TaxItem> l = (ArrayList<TaxItem>) ste.getTaxList();

				Iterator<TaxItem> iter = l.iterator();

				while (iter.hasNext()) {
					TaxItem tx = (TaxItem) iter.next();
					//System.out.println("After Local Taxes ---" + tx.getUniqueTaxID() + "--- " + tx.getTaxLimitPeriod() + " -- " + tx.getDescription() + " -- " + tx.getRate() + " -- " + tx.getTaxLimitAmount() + " -- ");
					//System.out.println(tx.getRate());
				}
				// Save STE logs before calculation
				try {
					ObjectMapper mapper = new ObjectMapper();
					List<GtnStateGrossDataDetails> stateGrossDetails = gtnData.getStateGrossDetails();
					String taxDataJson = mapper.writeValueAsString(stateGrossDetails);
					commonDao.saveTaxLog("taxDataToSymmetry: "+taxDataJson,eorEmpId,invoiceGroupId,gtnData.getTimecardHeaderId());
				}catch(Exception e) {
					logger.error(e.getMessage());
				}
				// calculate taxes
				ste.calculateTaxes(); //Calculate SUI Related Taxes based on Total (Federal) Gross when "Force SUI" in effect

				// retrieve taxes
				calculatedTaxes = retrieveTaxes(ste, gtnData);

				//Jurisdiction Calculation for Washington FLI
				for (GtnGrossDataDetail locationGrossDetail : locationGrossDetails) {
					String locationStateCode = locationGrossDetail.getLocationCode().substring(0, 2);
					if ((locationStateCode.equals("53") && gtnData.getEorId() == 1) || (gtnData.getResStateCode().equals("53") && gtnData.getEorId() == 3)) {
						ArrayList<JurisdictionCalculation> steCalcs = ste.getJurisdictionCalculations();
						WageType wageTypeReg = new WageType("REGULAR", 100);
						for (int i = 0; i < steCalcs.size(); i++) {
							/*
							 * System.out.println("Jurisdiction Calc for WA FLI --" +
							 * steCalcs.get(i).getUniqueTaxID() + ": " + steCalcs.get(i).getDescription() +
							 * ", Gross wages = " + steCalcs.get(i).getGrossWages() + ", Subject wages = " +
							 * steCalcs.get(i).getSubjectWages() + ", tax amount = " +
							 * steCalcs.get(i).getTax());
							 */
							ste.getJurisdictionCalculation(steCalcs.get(i).getUniqueTaxID(), steCalcs.get(i).getWageType()!=null?steCalcs.get(i).getWageType():wageTypeReg);
						}
					}
				}

				// Calculate Head and POP Taxes
				if (gtnData.getHasPopTaxes() == 1 || gtnData.getHasHeadTaxes() == 1) {
					// Calculate employer taxes separately
					//ste.clearPayrollCalculations();
					ste.calculateEmployerTaxes();
					calculatedTaxes.addAll(retrievePopAndHeadTaxes(ste, gtnData));
				}

				totalWages = gtnData.getYtdMediWages().add(gtnData.getFedWages()).add(gtnData.getFedSupplementalWages());

				// Calculate MEDICARE 2 taxes.
				if (gtnData.getIsExemptMedi() == 0 && totalWages.compareTo(new BigDecimal(200000)) >= 0
						&& gtnData.getYtdMediWages().compareTo(gtnData.getYtdFitWages()) > 0 && gtnData.getIsBilling() == 0) {
					// Calculated MEDICARE and MEDICARE 2 taxes separately
					// ste.clearPayrollCalculations();

					if ((gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null && gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().intValue() > 0)
							|| (gtnData.getNonTaxableFicaAndMediGrossValue() != null && gtnData.getNonTaxableFicaAndMediGrossValue().intValue() > 0)) {
						//Exempting FICA and MED / MED2
						if (gtnData.getFedWages().compareTo(BigDecimal.ZERO) > 0) {
							//MEDI
							WageType medi = ste.setCustomWageType(new WageType("ExcludeFICAandMEDI", 100), "00-000-0000-MEDI%");
							ste.setWages(TAX_CODE_FEDERAL,
									medi,
									getHours(gtnData.getFedHours()),  // hours
									getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
									Money.zero(),                       // MTD
									Money.zero(),                       // QTD
									getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdMediWages()))); // YTD
							//ER Fica
							WageType medi_ER = ste.setCustomWageType(new WageType("ExcludeFICAandMEDI", 100), "00-000-0000-ER_MEDI-000");
							ste.setWages(TAX_CODE_FEDERAL,
									medi_ER,
									getHours(gtnData.getFedHours()),  // hours
									getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
									Money.zero(),                       // MTD
									Money.zero(),                       // QTD
									getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErMediWages()))); // YTD

						}
						if (gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) > 0) {
							//MEDI
							WageType medi = ste.setCustomSupplementalWageType(new WageType("ExcludeFICAandMEDI", 100), "00-000-0000-MEDI%");
							ste.setWages(TAX_CODE_FEDERAL,
									medi,
									new Hours(0.00),  // hours
									getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
									Money.zero(),                       // MTD
									Money.zero(),                       // QTD
									getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdMediWages()))); // YTD
							//ER Fica
							WageType medi_ER = ste.setCustomSupplementalWageType(new WageType("ExcludeFICAandMEDI", 100), "00-000-0000-ER_MEDI-000");
							ste.setWages(TAX_CODE_FEDERAL,
									medi_ER,
									new Hours(0.00),  // hours
									getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
									Money.zero(),                       // MTD
									Money.zero(),                       // QTD
									getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErMediWages()))); // YTD
						}
					}

					loadLocalFedFicaMediWages(ste, gtnData, gtnData.getYtdMediWages(), false);
					ste.setMedicareParameters(false, getMoney(gtnData.getYtdMediTaxes()));

					ste.calculateTaxes();

					for (GtnCalculatedTaxData calcualtedTax : calculatedTaxes) {
						if (TAX_CODE_MEDICARE.equals(calcualtedTax.getTaxId())) {
							calcualtedTax.setTaxAmount(ste.getEmployerMedicareCalc().toBigDecimal().setScale(2, RoundingMode.HALF_UP));
						}

						if (TAX_CODE_MEDICARE2.equals(calcualtedTax.getTaxId())) {
							calcualtedTax.setTaxAmount(ste.getAdditionalMedicareCalc().toBigDecimal().setScale(2, RoundingMode.HALF_UP));
						}
					}
				}

				// Check for EOR SUTA state logic - if eor employee has set up for  - specify SUTA state / SUI resident state
				if ((StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00"))
						|| gtnData.getIsSuiResState() == 1 || gtnData.getIsForceSuiOnRes() == 1) {
					// Calculate SUTA/SUI/SDI/FLI taxes based on EOR employee SUTA state
					calculatedTaxes.addAll(loadSutaBasedTaxes(ste, gtnData));
				}

				// Check FUTA Supp taxes
				if (gtnData.getHasFutaTaxes() == 1 && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && gtnData.getHasStateWithFutaCreditReduction() == 1) {
					// Process FUTA -SUP Tax
					adjustForFUTACreditReduction(gtnData, calculatedTaxes);
					adjustForFUTABCRCreditReduction(gtnData, calculatedTaxes);
				}

			} catch (Exception e) {
				throw e;
			} finally {
				// steObjectPool.checkIn(ste);
			}
			commonDao.saveAPILog(methodName, step, "calculateTaxes Ends :" + eorEmpId, updateUser + "");
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, step, "Exception occurred for Emp :" + eorEmpId + " and invoiceGroup :" + invoiceGroupId + "-" + ExceptionUtils.getStackTrace(e), updateUser + "");
			throw e;
		}
		return calculatedTaxes;
	}

	@Override
	public List<GtnCalculatedTaxData> calculateFLITaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {

		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		BigDecimal totalWages = BigDecimal.ZERO;
//		boolean isTransitCalculated = false;
		try {
			ste.clearPayrollCalculations();							//Clear employee level fields

			gtnData.setIsNoWorkInResidentState(1);
			gtnData.setIsNoWorkInResidentLocality(1);

			//reseting NJ & PA wages
			gtnData.setTotalPaWages(BigDecimal.ZERO);
			gtnData.setTotalNjWages(BigDecimal.ZERO);

			Date convertedPayDate = null;
			int period = 0;
			try {
				if (StringUtils.isNotBlank(gtnData.getOrigW4PayDate())) {
					convertedPayDate = DateUtil.parseDate(gtnData.getOrigW4PayDate());
				} else if (StringUtils.isNotBlank(gtnData.getOrigAddressPayDate())) {
					convertedPayDate = DateUtil.parseDate(gtnData.getOrigAddressPayDate());
				} else {
					convertedPayDate = DateUtil.parseDate(gtnData.getPayDate());
				}

				period = Integer.parseInt((EMPTY_STRING + gtnData.getWorkPeriod()).substring(4, 6));
			} catch (Exception e) {
				// should not happen
				try {
					period = Integer.parseInt((EMPTY_STRING + gtnData.getWorkPeriod()).substring((EMPTY_STRING + gtnData.getWorkPeriod()).length() - 1));
				} catch (Exception ex) {
					logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
					logger.error(ex.getMessage());
				}
			}

			if(gtnData.getIsFLIwages()==1) {
				gtnData.setIsFLIProcess(1);
			}

			ste.setPayrollRunParameters(convertedPayDate, getAnnualPeriods(gtnData.getPayFrequncey()), period);

			// Load federal wages
			//loadFederalWagesAndParms(ste, gtnData);

			// Set all applicable tax types from each location
			List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
			for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {

				// Pennsylvania wages
				if ("42".equals(locationGrossDetail.getLocationCode().substring(0, 2))) {
					gtnData.setTotalPaWages(gtnData.getTotalPaWages().add(locationGrossDetail.getWages()));
				} else 	if ("34".equals(locationGrossDetail.getLocationCode().substring(0, 2))) {
					// New Jersey wages
					gtnData.setTotalNjWages(gtnData.getTotalNjWages().add(locationGrossDetail.getWages()));
				}
				if (Long.valueOf(12542179).equals(gtnData.getTimecardHeaderId())) {
					logger.info("Debug for TimecardHeaderId 12542179 before setting wages: ResLocationCode: {}, TotalTaxableStateWages: {}, TotalNonTaxableStateWages: {}",
							gtnData.getResLocationCode(), gtnData.getTotalTaxableStateWages(), gtnData.getTotalNonTaxableStateWages());
				}

				if (!GtnServiceHelper.stateHasSwt(locationGrossDetail.getLocationCode().substring(0, 2))) {
					gtnData.setNumberOfNonWhStates(gtnData.getNumberOfNonWhStates() + 1);
					gtnData.setTotalNonTaxableStateWages(gtnData.getTotalNonTaxableStateWages().add(locationGrossDetail.getWages()));
				}
				ste.setTaxList(locationGrossDetail.getLocationCode(), gtnData.getResLocationCode().equals(locationGrossDetail.getLocationCode()), locationGrossDetail.getMunicipalityCode(), locationGrossDetail.getSchoolDistrictCode());
			}

			for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {

				String locationStateCode = locationGrossDetail.getLocationCode().substring(0, 2);

				if (locationGrossDetail.getIsSupplementalPay() == 0 && locationStateCode.equals("36")) {
					ste.setWages(locationGrossDetail.getLocationCode(),
							WageType.REGULAR,
							getHours(locationGrossDetail.getHours()),  // hours
							getMoney(locationGrossDetail.getWages()),  // wages
							Money.zero(), 					  // MTD
							Money.zero(), 					  // QTD
							Money.zero()); // YTD
				} else if (locationGrossDetail.getIsSupplementalPay() == 1 && locationStateCode.equals("36")) {
					gtnData.setIsSupplementalPay(1);
					ste.setWages(locationGrossDetail.getLocationCode(),
							WageType.SUPPLEMENTAL,
							getHours(locationGrossDetail.getHours()),  // hours
							getMoney(locationGrossDetail.getWages()),  // wages
							Money.zero(), 					  // MTD
							Money.zero(), 					  // QTD
							Money.zero()); // YTD
				}

			}

			// Load state wages
			loadStateWagesAndParms(ste, gtnData);

			// local wages, set other set State Miscellaneous Parameters, POP taxes if any
			loadLocalTaxes(ste, gtnData);

			if (gtnData.getIsNoWorkInResidentLocality() == 1) {

				if (gtnData.getResStateCode().equals("42")) {
					ste.setSchoolDistrictParameters(gtnData.getResLocationCode(), gtnData.getResMunicipalityCode(), gtnData.getResSchoolDistrictCode(), false, true);
				} else if (gtnData.getResStateCode().equals("54")) {
					ste.setWVOccupationalParameters(gtnData.getResLocationCode(), gtnData.getIsExemptLocal() == 1, true, 0, Money.zero());
				}
			}



			// Load pre tax deductions
			if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty()) {
				loadPreTaxDeductions(ste, gtnData);
			}

			ArrayList<TaxItem> l = (ArrayList<TaxItem>) ste.getTaxList();

			Iterator<TaxItem> iter = l.iterator();

			while(iter.hasNext())
			{
				TaxItem tx = (TaxItem) iter.next();
				//System.out.println("Calc FLI Fn after local taxes -- " + tx.getUniqueTaxID() + "--- " + tx.getTaxLimitPeriod() + " -- " + tx.getDescription() + " -- " + tx.getRate() + " -- " + tx.getTaxLimitAmount() + " -- ");
				//System.out.println(tx.getRate());
			}

			// calculate taxes
			ste.calculateTaxes(); //Calculate SUI Related Taxes based on Total (Federal) Gross when "Force SUI" in effect

			// retrieve taxes
			calculatedTaxes = retrieveFLITaxes(ste, gtnData);

			totalWages = gtnData.getYtdMediWages().add(gtnData.getFedWages()).add(gtnData.getFedSupplementalWages());

			// Calculate MEDICARE 2 taxes.
			if (gtnData.getIsExemptMedi() == 0 && totalWages.compareTo(new BigDecimal(200000)) >= 0
					&& gtnData.getYtdMediWages().compareTo(gtnData.getYtdFitWages()) > 0 && gtnData.getIsBilling() == 0) {
				// Calculated MEDICARE and MEDICARE 2 taxes separately
				// ste.clearPayrollCalculations();
				if((gtnData.getNonTaxableFicaAndMediGrossValue() != null && gtnData.getNonTaxableFicaAndMediGrossValue().intValue() > 0)
						|| (gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null && gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().intValue() > 0)) {
					//Exempting FICA and MED / MED2
					if (gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) > 0) {
						//MEDI
						WageType medi = ste.setCustomWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-MEDI%");
						ste.setWages(TAX_CODE_FEDERAL,
								medi,
								getHours(gtnData.getFedHours()),  // hours
								getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
								Money.zero(),                       // MTD
								Money.zero(),                       // QTD
								getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdMediWages()))); // YTD
						//ER Fica
						WageType medi_ER = ste.setCustomWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-ER_MEDI-000");
						ste.setWages(TAX_CODE_FEDERAL,
								medi_ER,
								getHours(gtnData.getFedHours()),  // hours
								getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
								Money.zero(),                       // MTD
								Money.zero(),                       // QTD
								getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErMediWages()))); // YTD

					}

					if (gtnData.getFedWages().compareTo(BigDecimal.ZERO) > 0) {
						//MEDI
						WageType medi = ste.setCustomSupplementalWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-MEDI%");
						ste.setWages(TAX_CODE_FEDERAL,
								medi,
								new Hours(0.00),  // hours
								getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
								Money.zero(),                       // MTD
								Money.zero(),                       // QTD
								getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdMediWages()))); // YTD
						//ER Fica
						WageType medi_ER = ste.setCustomSupplementalWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-ER_MEDI-000");
						ste.setWages(TAX_CODE_FEDERAL,
								medi_ER,
								new Hours(0.00),  // hours
								getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
								Money.zero(),                       // MTD
								Money.zero(),                       // QTD
								getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErMediWages()))); // YTD
					}
				}

				loadLocalFedFicaMediWages(ste, gtnData, gtnData.getYtdMediWages(), false);

				ste.setMedicareParameters(false, getMoney(gtnData.getYtdMediTaxes()));

				ste.calculateTaxes();

				for (GtnCalculatedTaxData calcualtedTax : calculatedTaxes) {
					if (TAX_CODE_MEDICARE.equals(calcualtedTax.getTaxId())) {
						calcualtedTax.setTaxAmount(ste.getEmployerMedicareCalc().toBigDecimal().setScale(2, RoundingMode.HALF_UP));
					}

					if (TAX_CODE_MEDICARE2.equals(calcualtedTax.getTaxId())) {
						calcualtedTax.setTaxAmount(ste.getAdditionalMedicareCalc().toBigDecimal().setScale(2, RoundingMode.HALF_UP));
					}
				}
			}

		} catch (Exception e) {
			throw e;
		} finally {
			// steObjectPool.checkIn(ste);
		}
		return calculatedTaxes;
	}
	// Load SUTA based TAXES for PAI OR based on EOR employee's specify SUI setup
	private List<GtnCalculatedTaxData> loadSutaBasedTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {

		// Calculate SUTA/SUI/SDI/FLI taxes based on EOR employee SUTA state

		ste.clearPayrollCalculations();

		String stateCode = gtnData.getResStateCode();


		if (StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00"))  {
			stateCode = GtnServiceHelper.getStateCodeByState(gtnData.getSutaStateCode());
		}

		ste.setTaxList(stateCode + DEFAULT_TAX_CODE, true, null, null);

		boolean nonResCertificate = false;

		if (gtnData.getResStateCode().equals(stateCode)  && hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
			nonResCertificate = true;
		}

		if(stateCode.equals("53")) {
			ste.setWashingtonPFML(98, new Rate(0), Money.zero(), Money.zero(), Money.zero(), false, false);
			ste.getWashingtonPFML();
		}

		if (stateCode.equals("25")) {
			ste.setMassachusettsPFML(1000, 1000, new Rate(0), new Rate(0), Money.zero(), Money.zero(), false, false);
			ste.getMassachusettsPFML();
		}

//		if(gtnData.getResStateCode() == "99") {
//			String messageType = "GTN";
//			String message = "Employee - " + gtnData.getFirstName() + " " + gtnData.getLastName()+ " " + " Symmetry tax calculation error, Non-US Resident location.";
//			try {
//				invoiceService.saveInvoiceMessage(gtnData.getInvoiceGroupId(), gtnData.getUpdateUser(), messageType, message);
//			} catch (Exception e) {
//				// TODO Auto-generated catch block
//				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
//			}
//		}

		ste.setStateParameters(stateCode + DEFAULT_TAX_CODE,
				stateCode.equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
				gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateCode), // is Exempt
				StateRounding.DEFAULTROUNDING, // Rounding option
				getStateAdditinalWh(gtnData, stateCode),  // Additional State Withholding
				getYtdStateTaxable(gtnData, stateCode + TAX_CODE_SIT),  // YTD
				Money.zero(),  // Most Recent Withholding
				nonResCertificate); //Has Non Res Certificate

		if (gtnData.getIsSupplementalPay() == 0) {
			ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
		} else {
			ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
		}

		// Load state miscellaneous parameter
		loadStateMiscellaneousParams(ste, gtnData, stateCode);

		BigDecimal sdiNonTaxWages= gtnData.getNonTaxableSDIGrossSupplementalValue().add(gtnData.getNonTaxableSDIGrossValue());

		// SET regular wages for SDI
		if (gtnData.getIsSupplementalPay() == 0) {
			ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.REGULAR, getHours(gtnData.getFedHours()), getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).subtract(sdiNonTaxWages)), Money.zero(), Money.zero(), Money.zero());
			if(sdiNonTaxWages.compareTo(BigDecimal.ZERO) > 0) {
				WageType sdi = ste.setCustomWageType(new WageType ("ExcludeSDI",101), "%-000-0000-SDI-000");
				ste.setWages(stateCode + DEFAULT_TAX_CODE, sdi, getHours(gtnData.getFedHours()),
						getMoney(sdiNonTaxWages), Money.zero(), Money.zero(), Money.zero()); // YTD
			}
		} else {
			ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.SUPPLEMENTAL, getHours(gtnData.getFedHours()), getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).subtract(sdiNonTaxWages)), Money.zero(), Money.zero(), Money.zero());

			if(sdiNonTaxWages.compareTo(BigDecimal.ZERO) > 0) {
				WageType sdi = ste.setCustomSupplementalWageType(new WageType ("ExcludeSDI",101), "%-000-0000-SDI-000");
				ste.setWages(stateCode + DEFAULT_TAX_CODE, sdi, getHours(gtnData.getFedHours()),
						getMoney(sdiNonTaxWages), Money.zero(), Money.zero(), Money.zero()); // YTD
			}
		}
		GtnGrossYtdData ytdSutaGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-ER_SUTA-000");

		BigDecimal ytdSutaGross = BigDecimal.ZERO;
		if (ytdSutaGrossDto != null) {
			ytdSutaGross = ytdSutaGrossDto.getCalculatedOn();
		}

		// Load SUTA wages for regular pay
		ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.SUTA_GROSS_WAGES, getHours(gtnData.getFedHours()), getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).subtract(sdiNonTaxWages)), Money.zero(), Money.zero(), getMoney(ytdSutaGross));
		ste.setUnemployment(stateCode  + DEFAULT_TAX_CODE, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), gtnData.getIsExemptSuta() == 1);

		// FLI

		GtnGrossYtdData ytdFliGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-FLI-000");

		BigDecimal ytdFliGross = BigDecimal.ZERO;
		if (ytdFliGrossDto != null) {
			ytdFliGross = ytdFliGrossDto.getTaxes();
		}
		if (!(stateCode.equals("23") || stateCode.equals("10") || stateCode.equals("27"))) {
			ste.setFLI(stateCode + DEFAULT_TAX_CODE,
					new Money(ytdFliGross),
					null,
					null,
					gtnData.getIsExemptSdi() == 1);
		}

		// SDI

		GtnGrossYtdData ytdSdiGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-SDI-000");

		BigDecimal ytdSdiGross = BigDecimal.ZERO;
		if (ytdSdiGrossDto != null) {
			ytdSdiGross = ytdSdiGrossDto.getTaxes();
		}

		GtnGrossYtdData cpSdiGrossDto = gtnData.getCurrentPayGrossList().get(stateCode + "-000-0000-SDI-000");

		BigDecimal cpSdiGross = BigDecimal.ZERO;
		if (cpSdiGrossDto != null) {
			cpSdiGross = cpSdiGrossDto.getTaxes();
		}

		ste.setSDI(stateCode + DEFAULT_TAX_CODE,
				//Money.zero(),
				new Money(ytdSdiGross),
				new Money(cpSdiGross),
				null,
				null,
				gtnData.getIsExemptSdi() == 1);


		// SUI
		GtnGrossYtdData ytdSuiGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-SUI-000");
		BigDecimal ytdSuiTaxAmount = BigDecimal.ZERO;
		if (ytdSuiGrossDto != null) {
			ytdSuiTaxAmount = ytdSuiGrossDto.getTaxes();
		}
		ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdSuiTaxAmount), null, null, false);


		GtnGrossYtdData ytdErSdiGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-ER_SDI");
		BigDecimal ytdErSdiTaxAmount = BigDecimal.ZERO;
		if (ytdErSdiGrossDto != null) {
			ytdErSdiTaxAmount = ytdErSdiGrossDto.getTaxes();
		}

		if (stateCode.equals("34")) {
			ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
					SDITaxType.NEW_JERSEY_SDI,
					new Rate(0.005),
					Money.zero(), getMoney(ytdErSdiTaxAmount),
					gtnData.getIsExemptSdi() == 1);
		} else if (stateCode.equals("72")) {
			ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
					SDITaxType.PUERTO_RICO_SDI,
					new Rate(0.00),
					Money.zero(), getMoney(ytdErSdiTaxAmount),
					gtnData.getIsExemptSdi() == 1);
		}

		// Load pre tax deductions
		if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty()) {
			loadPreTaxDeductions(ste, gtnData);
		}

		// Calculated taxes
		ste.calculateTaxes();

		// retrieve calculated taxes
		return retrieveEmployeeResSutaTaxes(ste, gtnData);
	}

	// check for FUTA - SUPP tax and adjust based on SUTA taxes
	void adjustForFUTACreditReduction (GtnGrossData gtnData, List<GtnCalculatedTaxData> calculatedTaxes) {
		List<GtnCalculatedTaxData> calculateOtherStateSutaTax = calculatedTaxes.stream().filter(tax -> tax.getTaxId().endsWith("-000-0000-ER_SUTA-000")).collect(Collectors.toList());
		calculateOtherStateSutaTax.forEach(calculatedTax -> {
			if ((gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0)
					&& getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {

				String taxDesc = gtnData.getApplicableTaxList().get("00-000-0000-ER_FUTA-SUP") + " - " + calculatedTax.getTaxId().substring(0, 2);
				if (gtnData.getAdditionalSutaWages().add(calculatedTax.getTaxGrossSubjectWages()).compareTo(gtnData.getFutaSubjectWages()) < 0) {

					gtnData.setAdditionalSutaWages(gtnData.getAdditionalSutaWages().add(calculatedTax.getTaxGrossSubjectWages()));
					gtnData.setAdditionalFuta(calculatedTax.getTaxGrossSubjectWages().multiply(getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(6, RoundingMode.HALF_UP)));

					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP",
							TAX_CODE_FEDERAL, calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							calculatedTax.getTaxSubjectWages(), gtnData.getAdditionalFuta(), taxDesc, EMPTY_STRING, BigDecimal.ZERO, PERCENTAGE_CALCULATION,
							gtnData.getTimecardHeaderId());

				} else if (gtnData.getAdditionalSutaWages().compareTo(gtnData.getFutaSubjectWages()) < 0) {

					gtnData.setAdditionalFuta(gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalSutaWages()).multiply(getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(6, RoundingMode.HALF_UP)));

					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP",
							TAX_CODE_FEDERAL, calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalSutaWages()), gtnData.getAdditionalFuta(), taxDesc, EMPTY_STRING, BigDecimal.ZERO, PERCENTAGE_CALCULATION,
							gtnData.getTimecardHeaderId());

					gtnData.setAdditionalSutaWages(gtnData.getFutaSubjectWages());
				} else {
					// Already Maxed Out

					gtnData.setAdditionalFuta(gtnData.getFutaSubjectWages().multiply(getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(2, RoundingMode.HALF_UP)));

					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP",
							TAX_CODE_FEDERAL, calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							BigDecimal.ZERO, BigDecimal.ZERO, taxDesc, EMPTY_STRING, BigDecimal.ZERO, PERCENTAGE_CALCULATION,
							gtnData.getTimecardHeaderId());
				}
			}
		});
	}

	// check for FUTA-BCR - SUPP tax and adjust based on SUTA taxes
	void adjustForFUTABCRCreditReduction (GtnGrossData gtnData, List<GtnCalculatedTaxData> calculatedTaxes) {
		List<GtnCalculatedTaxData> calculateOtherStateSuta = calculatedTaxes.stream().filter(tax -> tax.getTaxId().endsWith("-000-0000-ER_SUTA-000")).collect(Collectors.toList());
		calculateOtherStateSuta.forEach(calculatedTax -> {
			if ((gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0)
					&& getRateFcrBCR(gtnData, calculatedTax.getTaxId().substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {

				String bcrTaxDesc = gtnData.getApplicableTaxList().get("00-000-0000-ER_FUTA-SUP-BCR") + " - " + calculatedTax.getTaxId().substring(0, 2);
				if (gtnData.getAdditionalBCRSutaWages().add(calculatedTax.getTaxGrossSubjectWages()).compareTo(gtnData.getFutaSubjectWages()) < 0) {

					gtnData.setAdditionalBCRSutaWages(gtnData.getAdditionalBCRSutaWages().add(calculatedTax.getTaxGrossSubjectWages()));
					gtnData.setAdditionalFuta(calculatedTax.getTaxGrossSubjectWages().multiply(getRateFcrBCR(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(6, RoundingMode.HALF_UP)));
					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP-BCR",
							calculatedTax.getTaxId().substring(0, 2) + "-000-0000", calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							calculatedTax.getTaxSubjectWages(), gtnData.getAdditionalFuta(), bcrTaxDesc, EMPTY_STRING, BigDecimal.ZERO, PERCENTAGE_CALCULATION,
							gtnData.getTimecardHeaderId());

				} else if (gtnData.getAdditionalBCRSutaWages().compareTo(gtnData.getFutaSubjectWages()) < 0) {

					gtnData.setAdditionalFuta(gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalBCRSutaWages()).multiply(getRateFcrBCR(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(6, RoundingMode.HALF_UP)));
					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP-BCR",
							calculatedTax.getTaxId().substring(0, 2) + "-000-0000", calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalBCRSutaWages()), gtnData.getAdditionalFuta(), bcrTaxDesc, EMPTY_STRING, BigDecimal.ZERO, PERCENTAGE_CALCULATION,
							gtnData.getTimecardHeaderId());

					gtnData.setAdditionalBCRSutaWages(gtnData.getFutaSubjectWages());
				} else {
					// Already Maxed Out
					gtnData.setAdditionalFuta(gtnData.getFutaSubjectWages().multiply(getRateFcrBCR(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(2, RoundingMode.HALF_UP)));
					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP-BCR",
							calculatedTax.getTaxId().substring(0, 2) + "-000-0000", calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							BigDecimal.ZERO, BigDecimal.ZERO, bcrTaxDesc, EMPTY_STRING, BigDecimal.ZERO, PERCENTAGE_CALCULATION,
							gtnData.getTimecardHeaderId());
				}
			}
		});
	}

	private void addTax(List<GtnCalculatedTaxData> caclulatedTaxes, final String taxId, final String taxGeoCode,
						BigDecimal taxGrossWages, BigDecimal taxGrossSubjectWages, BigDecimal taxSubjectWages, BigDecimal taxAmount,
						final String descriptin, final String payType, final BigDecimal percentage, final String calcBy,
						final Long timecardHeaderId) {
		GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();

		taxData.setTaxId(taxId);
		taxData.setTaxGeoCode(taxGeoCode);
		taxData.setTaxGrossWages(taxGrossWages);
		taxData.setTaxGrossSubjectWages(taxGrossSubjectWages);
		taxData.setTaxSubjectWages(taxSubjectWages);
		commonDao.saveAPILog("saveEorTax", "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages() +"", " " +
				"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages(),  "");
		taxData.setTaxAmount(taxAmount);
		taxData.setTaxDescription(descriptin);
		taxData.setTaxPayType(payType);
		taxData.setTaxPercentage(percentage);
		taxData.setCalcBy(calcBy);
		taxData.setTimecardHeaderId(timecardHeaderId);

		caclulatedTaxes.add(taxData);
	}

	private void loadPreTaxDeductions(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {

		Map<com.symmetry.ste.BenefitType, BigDecimal> preTaxDeductions = new HashMap<com.symmetry.ste.BenefitType, BigDecimal>();

		Boolean isCatchUp= false;
		// Get unique pre tax deductions
		for (GtnDeductionDto deductionDto : gtnData.getDeductionList()) {
			commonDao.saveAPILog("loadPreTaxDeductions - 1034", "inside loadPreTaxDeductions for loop ", "deductionDto.getPayPeriod():" + deductionDto.getPayPeriod() + "gtnData.getWorkPeriod():" + gtnData.getWorkPeriod() + "deductionDto.getIsNotTaken():" + deductionDto.getIsNotTaken()
					+ "deductionDto.getCalculatedDeduction():" + deductionDto.getCalculatedDeduction() + "deductionDto.getDescription(): " + deductionDto.getDescription() + "deductionDto.getIsPreTax():" + deductionDto.getIsPreTax() + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
			if (deductionDto.getPayPeriod().equals(EMPTY_STRING + gtnData.getWorkPeriod()) &&
                    deductionDto.getIsNotTaken() == 0 && deductionDto.getCalculatedDeduction().compareTo(BigDecimal.ZERO) != 0 && deductionDto.getIsPreTax() == 1) {

				// Always calculate dollar amount and enter as Flat, always set Percentage to zero
				BigDecimal flat = BigDecimal.ZERO;

				/*if (preTaxDeductions.containsKey(deductionDto.getDeductionType())) {
					flat = preTaxDeductions.get(deductionDto.getDeductionType());
				}*/
                flat = flat.add(deductionDto.getCalculatedDeduction());

				preTaxDeductions.put(deductionDto.getDeductionType(), flat);
				gtnData.setIsPreTaxDeductionApplied(1);
				commonDao.saveAPILog("loadPreTaxDeductions - 1046", "inside loadPreTaxDeductions ", "deductionDto.getDeductionType():"+ deductionDto.getDeductionType() + "flat: " + flat +"gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
				if("401K CATCH-UP".equalsIgnoreCase(deductionDto.getDescription())){
					isCatchUp = true;
				}
			}
		}


		// Apply pre tax deduction if any
		if (!preTaxDeductions.isEmpty()) {
			Iterator<com.symmetry.ste.BenefitType> list = preTaxDeductions.keySet().iterator();

			while (list.hasNext()) {
				com.symmetry.ste.BenefitType deductionType = list.next();

				if ("NQDC".equalsIgnoreCase(deductionType.toString())) {
					ste.setCustomBenefitType (deductionType, "%FIT%");
					ste.setCustomBenefitType (deductionType, "%SIT%");
					ste.setCustomBenefitType (deductionType, "%CITY%");
				}

			/*	// If there more than one non-withholding states,
				ste.setBenefits(TAX_CODE_FEDERAL, deductionType.toString(), // benefitReferenceCode
						deductionType, //  benefitType
						WageType.REGULAR,
						new Money(preTaxDeductions.get(deductionType)), // Current amount
						Money.zero(),  // YTD
						Money.zero(),  // limit
						Money.zero(), // percent
						isCatchUp,  // catchUp
						Money.zero(), // employerContribution
						Money.zero(), // employerContributionYTD
						Money.zero(), // employerContributionPercent
						Money.zero()); // catchUpOverride*/
				ste.setV2Benefits(
						TAX_CODE_FEDERAL,
						deductionType,
						true,  // allowSupplementalElection
						true,  // prorateUsingStateWages
						new Money(preTaxDeductions.get(deductionType)),
						Money.zero(),
						Money.zero(),
						Money.zero(),
						isCatchUp,
						Money.zero(),
						Money.zero(),
						Money.zero(),
						Money.zero());

				commonDao.saveAPILog("loadPreTaxDeductions - 1095", "inside while preTaxDeductions ", "deductionType:" + deductionType +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
				// For each states, prorate deductions based on gross amount
				Map<String, BigDecimal> preTaxStates = new HashMap<String, BigDecimal>();

				BigDecimal totalPreTax = BigDecimal.ZERO;

				BigDecimal dcStateWages = BigDecimal.ZERO;
				for (GtnStateGrossDataDetails stateGrossDetail : gtnData.getStateGrossDetails()) {
					commonDao.saveAPILog("loadPreTaxDeductions - 1104", "inside for stateGrossDetail ", "dcStateWages:" + stateGrossDetail.getStateWages() +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
					if (!gtnData.getResStateCode().equals(stateGrossDetail.getStateCode()) && "11".equals(stateGrossDetail.getStateCode())) {
						dcStateWages = stateGrossDetail.getStateWages();
						commonDao.saveAPILog("loadPreTaxDeductions - 1106", "inside for stateGrossDetail ", "dcStateWages:" + dcStateWages +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
						break;
					}
				}
				if (gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).compareTo(BigDecimal.ZERO) != 0) {
					for (GtnStateGrossDataDetails stateGrossDetail : gtnData.getStateGrossDetails()) {

						// Assign prorated pre-tax deduction only taxable states
						if (GtnServiceHelper.stateHasSwt(stateGrossDetail.getStateCode())) {

							// Don't add 401K deductions for PA & NJ and Dont add S125 deductions for NJ
							if (/*
									("34".equals(stateGrossDetail.getStateCode()) &&
									(deductionType.equals(com.symmetry.ste.BenefitType._125) || deductionType.equals(com.symmetry.ste.BenefitType._Custom)))
									||*/
									((deductionType.equals(com.symmetry.ste.BenefitType._401K)
									|| deductionType.equals(com.symmetry.ste.BenefitType._403B)
									|| deductionType.equals(com.symmetry.ste.BenefitType._SimpleIRA)
									|| "NQDC".equalsIgnoreCase(deductionType.toString()))
									&& ("42".equals(stateGrossDetail.getStateCode()) //|| "34".equals(stateGrossDetail.getStateCode())
							))) {
								continue;
							}							commonDao.saveAPILog("loadPreTaxDeductions - 1102", "inside for stateGrossDetail ", "stateGrossDetail.getStateCode():" + stateGrossDetail.getStateCode() +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
							if (Long.valueOf(12542179).equals(gtnData.getTimecardHeaderId())) {
								logger.info("Debug for 12542179 - stateGrossDetail.getStateCode():" + stateGrossDetail.getStateCode() +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId());
							}
							BigDecimal taxableWagesForDeduction = gtnData.getFedWages().add(gtnData.getFedSupplementalWages());
							BigDecimal stateWages = stateGrossDetail.getStateWages();
							commonDao.saveAPILog("loadPreTaxDeductions - 1134", "inside for stateGrossDetail ", "stateGrossDetail.getStateCode():" + stateGrossDetail.getStateCode()+"gtnData.getFedSupplementalWages()" + gtnData.getFedSupplementalWages() +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
							/*if (gtnData.getResStateCode().equals(stateGrossDetail.getStateCode())) {
								stateWages = stateWages.add(gtnData.getTotalNonTaxableStateWages());
							}*/

							taxableWagesForDeduction =
									taxableWagesForDeduction.subtract(dcStateWages).max(BigDecimal.ZERO);

							BigDecimal nonTaxable = gtnData.getTotalNonTaxableStateWages();

							taxableWagesForDeduction =
									taxableWagesForDeduction.subtract(nonTaxable).max(BigDecimal.ZERO);
							commonDao.saveAPILog("loadPreTaxDeductions - 1146", "inside for stateGrossDetail ", "taxableWagesForDeduction:" + taxableWagesForDeduction + "nonTaxable:" +nonTaxable   +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
							BigDecimal partialDeductionAmount =
									taxableWagesForDeduction.compareTo(BigDecimal.ZERO) > 0
											? stateWages.multiply(preTaxDeductions.get(deductionType))
											.divide(taxableWagesForDeduction, 2, RoundingMode.HALF_UP)
											.setScale(2, RoundingMode.HALF_UP)
											: BigDecimal.ZERO;

							totalPreTax = totalPreTax.add(partialDeductionAmount);
							commonDao.saveAPILog("loadPreTaxDeductions - 1155", "inside for stateGrossDetail ", "totalPreTax:" + totalPreTax + "partialDeductionAmount:" +partialDeductionAmount   +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
							preTaxStates.put(stateGrossDetail.getStateCode(), partialDeductionAmount);
						}
					}
				}

				if (!preTaxStates.isEmpty()) {
					Iterator<String> preTaxIterator = preTaxStates.keySet().iterator();

					while (preTaxIterator.hasNext()) {
						String key = preTaxIterator.next();
						ste.setV2Benefits(
								key + DEFAULT_TAX_CODE,
								deductionType,
								true,  // allowSupplementalElection
								true,  // prorateUsingStateWages
								new Money(preTaxStates.get(key)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								false,
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero()); // catchUpOverride
						commonDao.saveAPILog("loadPreTaxDeductions - 1180", "inside while preTaxStates ", "key:" + key +"preTaxStates.get(key):"+ preTaxStates.get(key) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
					}
				} else {
					ste.setV2Benefits(deductionType.toString(), // benefitReferenceCode
							deductionType, //  benefitType
							true, // allowSupplementalElection
							true, // prorateUsingStateWages
							new Money(preTaxDeductions.get(deductionType)), // Current amount
							Money.zero(),  // YTD
							Money.zero(),  // limit
							Money.zero(), // percent
							false,  // catchUp
							Money.zero(), // employerContribution
							Money.zero(), // employerContributionYTD
							Money.zero(), // employerContributionPercent
							Money.zero()); // catchUpOverride

						commonDao.saveAPILog("loadPreTaxDeductions - 1197", "inside while preTaxDeductions ", "deductionType:" + deductionType +"preTaxDeductions.get(deductionType):"+ preTaxDeductions.get(deductionType) + "gtnData.getTimecardHeaderId(): " + gtnData.getTimecardHeaderId(),  "");
				}
			}
		}
	}

	private List<GtnCalculatedTaxData> retrieveEmployeeResSutaTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {

		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();

		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();
		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {
			for (TaxCalculation taxCalculation : symmetryTaxList) {

				// only resident SUTA and SUI taxes
				if (taxCalculation.getUniqueTaxID().contains("SUTA")
						|| taxCalculation.getUniqueTaxID().contains("SUI-")
						|| taxCalculation.getUniqueTaxID().contains("ER_SDI")
						|| (taxCalculation.getUniqueTaxID().contains("SDI-"))
						|| taxCalculation.getUniqueTaxID().contains("FLI-")) {
					boolean isValidTax = true;
					String taxDescription = EMPTY_STRING;
					int pos = -1;
					String taxId = taxCalculation.getUniqueTaxID();
					pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
						if (pos <= 0) {
							pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
						}
					}

					if (pos > 0) {
						taxId = taxId.substring(0, pos);
					}

					if (taxCalculation.getLocationCode().length() > 11) {

						int pos2 = taxCalculation.getLocationCode().substring(7).indexOf(HYPHEN);

						if (pos2 > 0) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
						}
						else if (taxCalculation.getLocationCode().length() > 19) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
						}
					}
					String payType = EMPTY_STRING;
					String calcBy = PERCENTAGE_CALCULATION;
					BigDecimal percent = BigDecimal.ZERO;

					// Check whether caps allows this tax or not

					isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);

					if (!isValidTax) {
						continue;
					}
					taxDescription = gtnData.getApplicableTaxList().get(taxId);

					if (taxId.contains("ER_EHT")) {
						calcBy = FLAT_CALCULATION;
					} else if (taxId.contains("ER_HCSO")) {
						calcBy = HOURLY_CALCULATION;
					}

					if (taxId.endsWith("-000-0000-ER_SUTA-000") && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && GtnServiceHelper.getFcrRate(gtnData, taxId.substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {
						gtnData.setHasStateWithFutaCreditReduction(1);
					}

					GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();

					taxData.setTaxId(taxId);
					taxData.setTaxGeoCode(taxCalculation.getLocationCode());
					taxData.setTaxGrossWages(taxCalculation.getGrossWages().toBigDecimal());
					taxData.setTaxGrossSubjectWages(taxCalculation.getGrossSubjectWages().toBigDecimal());
					taxData.setTaxSubjectWages(taxCalculation.getSubjectWages().toBigDecimal());
					taxData.setTaxAmount(taxCalculation.getTaxAmt().toBigDecimal());
					commonDao.saveAPILog("retrieveEmployeeResSutaTaxes", "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages() +"", " " +
							"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages(),  "");
					taxData.setTaxDescription(taxDescription);
					taxData.setTaxPayType(payType);
					taxData.setTaxPercentage(percent);
					taxData.setCalcBy(calcBy);
					taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());

					//System.out.println("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
					calculatedTaxes.add(taxData);
				}
			}
		}

		return calculatedTaxes;
	}

	private List<GtnCalculatedTaxData> retrievePopAndHeadTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {

		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();
		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {

			for (TaxCalculation taxCalculation : symmetryTaxList) {
				boolean foundOptTax = false;
				// only POP and Head taxes
				if (taxCalculation.getUniqueTaxID().contains("ER_EHT-")
						|| taxCalculation.getUniqueTaxID().contains("HEAD_TAX")
						|| taxCalculation.getUniqueTaxID().contains("ER_POP-")
						|| taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX")
					//|| taxCalculation.getUniqueTaxID().contains("ER_FLI")
				) {
					boolean isValidTax = true;
					String taxDescription = EMPTY_STRING;
					int pos = -1;
					String taxId = taxCalculation.getUniqueTaxID();
					pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
						if (pos <= 0) {
							pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
						}
					}

					if (pos > 0) {
						taxId = taxId.substring(0, pos);
					}

					if (taxCalculation.getLocationCode().length() > 11) {

						int pos2 = taxCalculation.getLocationCode().substring(7).indexOf(HYPHEN);

						if (pos2 > 0) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
						}
						else if (taxCalculation.getLocationCode().length() > 19) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
						}
					}


					String payType = EMPTY_STRING;
					String calcBy = PERCENTAGE_CALCULATION;
					BigDecimal percent = BigDecimal.ZERO;

					// Check whether caps allows this tax or not

					isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);

					if (!isValidTax) {
						continue;
					}
					taxDescription = gtnData.getApplicableTaxList().get(taxId);

					if (taxId.contains("ER_EHT")) {
						calcBy = FLAT_CALCULATION;
					} else if (taxId.contains("ER_HCSO")) {
						calcBy = HOURLY_CALCULATION;
					}

					String localTaxCode = taxCalculation.getUniqueTaxID().substring(2, taxCalculation.getUniqueTaxID().length());

					pos = localTaxCode.indexOf("-Res");

					if (pos <= 0) {
						pos = localTaxCode.indexOf("-Non");

						if (pos <= 0) {
							pos = localTaxCode.indexOf("-N/A");
						}
					}


					if (pos > 0) {
						localTaxCode = localTaxCode.substring(0, pos);
					}
					String localCode = localTaxCode.substring(0, findEndOfLocationCode(localTaxCode));
					String countyCode = localCode.substring(1, 4);
					String featureCode = localCode.substring(5);
					// Recalculate Wages and Taxes
					BigDecimal actualTaxableWages = taxCalculation.getSubjectWages().asBigDecimal();
					BigDecimal taxAmount = taxCalculation.getTaxAmt().toBigDecimal();

					MtdLocalTaxLimitData cityTaxData = null;
					if (taxCalculation.getUniqueTaxID().contains("ER_POP-")
							|| taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX")) {
						actualTaxableWages = GtnServiceHelper.findWages(taxCalculation.getLocationCode().substring(0, 2), countyCode, featureCode, gtnData.getLocationGrossDetails(), 0);
						taxAmount = taxCalculation.getTaxAmt().toBigDecimal();

						if (taxAmount.compareTo(BigDecimal.ZERO) != 0) {
							taxAmount = ((taxAmount.setScale(2, RoundingMode.HALF_UP).multiply(actualTaxableWages.setScale(2, RoundingMode.HALF_UP))).divide(taxCalculation.getSubjectWages().asBigDecimal(), 2, RoundingMode.HALF_UP)).setScale(2, RoundingMode.HALF_UP);
						}
						if(taxId.equals("36-000-0000-ER_POP-008") || taxId.equals("36-000-0000-ER_POP-008-Zone_2")) {
							ArrayList<JurisdictionCalculation> steCalcs = ste.getJurisdictionCalculations();
							for (JurisdictionCalculation steCalc : steCalcs) {
							ArrayList<JurisdictionSubAcct>	subaccounts = steCalc.getSubAcctDetails();
								for (JurisdictionSubAcct subAccount : subaccounts) {

									String description = subAccount.getDescription();
									BigDecimal subTaxAmount = subAccount.getTaxAmt() != null
											? subAccount.getTaxAmt().toBigDecimal()
											: BigDecimal.ZERO;

									if (taxAmount.compareTo(subTaxAmount) == 0 && description != null) {

										if (description.startsWith("Zone 1")) {
											taxDescription += " - Zone 1";

										} else if (description.startsWith("Zone 2")) {
											taxDescription += " - Zone 2";
											taxId += "-Zone_2";
										}
									}
								}
							}
						}
					} else if (taxCalculation.getUniqueTaxID().contains("ER_EHT")) {
						// OPT Taxes
						cityTaxData = gtnData.getMtdLocalTaxes().get(taxId);

						GtnGrossYtdData mtdGrossDto = GtnServiceHelper.getMtdTaxDto(gtnData, taxCalculation.getLocationCode().substring(0, 2) + localTaxCode);

						if (actualTaxableWages.compareTo(BigDecimal.ZERO) == 0) {
							actualTaxableWages = GtnServiceHelper.findWages(taxCalculation.getLocationCode().substring(0, 2), countyCode, featureCode, gtnData.getLocationGrossDetails(), 0);
						}

						if (cityTaxData != null) {
							foundOptTax = true;
							if ((actualTaxableWages.add(mtdGrossDto.getTaxable())).compareTo(cityTaxData.getTaxLimit()) < 0) {
								// current (taxable wages + monthly taxables) wages less than tax limit, then cancel opt tax
								taxAmount = BigDecimal.ZERO;
								foundOptTax = false;
							}
						}
					}

					GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();

					taxData.setTaxId(taxId);
					taxData.setTaxGeoCode(taxCalculation.getLocationCode());
					taxData.setTaxGrossWages(actualTaxableWages);
					taxData.setTaxGrossSubjectWages(actualTaxableWages);
					taxData.setTaxSubjectWages(actualTaxableWages);
					commonDao.saveAPILog("retrievePopAndHeadTaxes", "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages() +"", " " +
							"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages(),  "");
					taxData.setTaxAmount(taxAmount);
					taxData.setTaxDescription(taxDescription);
					taxData.setTaxPayType(payType);
					taxData.setTaxPercentage(percent);
					taxData.setCalcBy(calcBy);
					taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());

					//System.out.println("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
					calculatedTaxes.add(taxData);

					if (foundOptTax && gtnData.getIsBilling() == 0) {
						// Insert equivalent city tax for OPT Tax

						taxData = new GtnCalculatedTaxData();
						taxData.setTaxId(cityTaxData.getCityTaxType());
						taxData.setTaxGeoCode(taxCalculation.getLocationCode());
						taxData.setTaxGrossWages(actualTaxableWages);
						taxData.setTaxGrossSubjectWages(actualTaxableWages);
						taxData.setTaxSubjectWages(actualTaxableWages);
						taxData.setTaxAmount(cityTaxData.getCityTaxAmount());
						commonDao.saveAPILog("retrievePopAndHeadTaxes", "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages() +"", " " +
								"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages(),  "");
						taxData.setTaxDescription(cityTaxData.getCityTaxDescription());
						taxData.setTaxPayType(payType);
						taxData.setTaxPercentage(percent);
						taxData.setCalcBy(calcBy);
						taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());
						calculatedTaxes.add(taxData);
					}
				}
			}
		}

		return calculatedTaxes;
	}

	private List<GtnCalculatedTaxData> retrieveTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {

		List<GtnCalculatedTaxData> calculatedTaxes = gtnData.getCalculatedTaxList();

		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();
		for (TaxCalculation symmetryTax: symmetryTaxList) {
			commonDao.saveAPILog("retrieveTaxes", "symmetryTaxList-FOr loop Timecard Unique TaxId" + symmetryTax.getUniqueTaxID() +"Location Code" +symmetryTax.getLocationCode() + "Description" + symmetryTax.getDescription()+ symmetryTax.getGrossWages() +"", " " +
					"symmetryTax.getTaxGrossSubjectWages()" + symmetryTax.getGrossSubjectWages() + " and symmetryTax. taxData.getTaxSubjectWages()() :" + symmetryTax.getSubjectWages() +" symmetryTax.getTaxAmt() : " + symmetryTax.getTaxAmt()+ "getTimecardHeaderId: " + gtnData.getTimecardHeaderId(),  "");

		}
		//capture calculated tax list from symmetry into logs
			try {
				String taxDataJson = CommonUtil.buildTaxJson(symmetryTaxList);
				commonDao.saveTaxLog("taxesFromSymmetry: " + taxDataJson, gtnData.getEorEmployeeId(), gtnData.getInvoiceGroupId(), gtnData.getTimecardHeaderId());
			}catch (Exception e) {
				logger.error(e.getMessage());
			}

		BigDecimal resStateTaxableWages = BigDecimal.ZERO;
		BigDecimal nonresStateTaxableWages = BigDecimal.ZERO;
		BigDecimal nonresStateTaxAmount = BigDecimal.ZERO;
		BigDecimal nonresStateTaxAmountForOR = BigDecimal.ZERO;
		boolean  ORstateW4Status = false;
		int i = -1;
		int resStateTaxPos = -1;
		String resTaxCode = null;

		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {

			BigDecimal nonTaxableStateWages = BigDecimal.ZERO;

			for (TaxCalculation taxCalculation : symmetryTaxList) {

				// Don't process if POP & HEAD Taxes. POP and Head taxes are processed separately
				// OR dont process if eor employee has set up for  - specify SUTA state / Sui resisdent state
				if ((taxCalculation.getUniqueTaxID().contains("ER_EHT-")
						|| taxCalculation.getUniqueTaxID().contains("HEAD_TAX")
						|| taxCalculation.getUniqueTaxID().contains("ER_POP-")
						|| taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX"))
						|| (((StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00")) || gtnData.getIsForceSuiOnRes() == 1 || gtnData.getIsSuiResState() == 1)
						&& (taxCalculation.getUniqueTaxID().contains("SUTA")
						|| taxCalculation.getUniqueTaxID().contains("SUI-")
						|| taxCalculation.getUniqueTaxID().contains("ER_SDI")
						|| (taxCalculation.getUniqueTaxID().contains("SDI-") && !taxCalculation.getUniqueTaxID().startsWith("53"))
						|| (taxCalculation.getUniqueTaxID().contains("FLI-") && (!taxCalculation.getUniqueTaxID().startsWith("10") && !taxCalculation.getUniqueTaxID().startsWith("23") && !taxCalculation.getUniqueTaxID().startsWith("27")) )))) {  // condition to include FLI taxes for states Delaware and Maine for PAI batches (Suta states)
					continue;
				}
								
				boolean isValidTax = true;
				String taxDescription = EMPTY_STRING;

				String taxId = taxCalculation.getUniqueTaxID();
				if (gtnData.getResStateCode() != null && "06".equalsIgnoreCase(gtnData.getResStateCode())) {
					if (!gtnData.getResStateCode().equals(taxId.substring(0, 2)) && taxId.endsWith("-000-0000-ER_SUTA-000")) {
						continue;
					}
				}
				int pos = -1;
				pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

				if (pos <= 0) {
					pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
					}
				}

				if (pos > 0) {
					taxId = taxId.substring(0, pos);
				}

				if (taxCalculation.getLocationCode().length() > 11) {

					int pos2 = taxCalculation.getLocationCode().substring(7).indexOf(HYPHEN);

					if (pos2 > 0) {
						taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
					}
					else if (taxCalculation.getLocationCode().length() > 19) {
						taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
					}
				}
				String payType = EMPTY_STRING;
				String calcBy = PERCENTAGE_CALCULATION;
				BigDecimal percent = BigDecimal.ZERO;

				// Check whether caps allows this tax or not

				if (!taxId.contains("MEDI2")) {
					if(gtnData.getApplicableTaxList() != null) {
					isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);
					}

					if (!isValidTax) {
						continue;
					}
					if(gtnData.getApplicableTaxList() != null) {
					taxDescription = gtnData.getApplicableTaxList().get(taxId);
					}
					
				} else {
					if (gtnData.getIsBilling() == 1) {
						continue;
					}
					taxDescription = "Medicare";
				}

				if (taxId.equals("00-000-0000-ER_FUTA-000")) {
					//FUTA Tax found that's not totally exceeded Wage Base
					gtnData.setHasFutaTaxes(1);
					gtnData.setFutaSubjectWages(gtnData.getFutaSubjectWages().add(taxCalculation.getSubjectWages().toBigDecimal()));
				} else if (taxId.endsWith("-000-0000-ER_SUTA-000") && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && GtnServiceHelper.getFcrRate(gtnData, taxId.substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {
					gtnData.setHasStateWithFutaCreditReduction(1);
				} else if ((taxId.endsWith("-000-0000-FIT-000") || taxId.endsWith("-000-0000-SIT-000")) && taxCalculation.getPaytype().toString().equals("SUPPLEMENTAL")) {
					payType = "SUPPLEMENTAL";
					//saveSupplementalRate(ste, gtnData, taxId);
				}
				else if ((taxId.endsWith("-000-0000-FIT-000") || taxId.endsWith("-000-0000-SIT-000")) && taxCalculation.getPaytype().toString().equals("REGULAR")) {
					payType = "REGULAR";
				}
				if (taxId.contains("ER_EHT")) {
					calcBy = FLAT_CALCULATION;
				} else if (taxId.contains("ER_HCSO")) {
					calcBy = HOURLY_CALCULATION;
				}

				GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
				i++;
				if (taxId.endsWith("-000-0000-SIT-000")) {

					if (!GtnServiceHelper.stateHasSwt(taxId.substring(0, 2))) {
						if (taxCalculation.getGrossSubjectWages().toBigDecimal().compareTo(BigDecimal.ZERO) > 0) {
							nonTaxableStateWages= nonTaxableStateWages.add(taxCalculation.getGrossSubjectWages().toBigDecimal());
						} else {
							nonTaxableStateWages= nonTaxableStateWages.add(taxCalculation.getGrossWages().toBigDecimal());
						}
						taxData.setIsCourtesyTax(0);
					}

					if (gtnData.getResLocationCode().substring(0, 2).equals(taxId.substring(0, 2))) {
						resStateTaxableWages = resStateTaxableWages.add(taxCalculation.getGrossSubjectWages().toBigDecimal());
						resStateTaxPos= i;
						resTaxCode = taxId.substring(0, 2);
						taxData.setIsCourtesyTax(1);
					} else {
						nonresStateTaxableWages = nonresStateTaxableWages.add(taxCalculation.getGrossSubjectWages().toBigDecimal());
						nonresStateTaxAmount = nonresStateTaxAmount.add(taxCalculation.getTaxAmt().toBigDecimal());
						if(taxId.startsWith("41-000-0000-SIT")) {
							ORstateW4Status = true;
						}
						taxData.setIsCourtesyTax(0);
					}
				}

				// This condition is used to calculate 8% flat tax for Oregon state W4 not submitted users
//				if(taxId.startsWith("41-000-0000-SIT")) {
//					List<EorEmployeeW4StateParamDto> eorEmployeeW4StateParamDtos = eorEmployeeDao.getOregonW4EmpDetails(gtnData.getEorEmployeeId());
//					if(eorEmployeeW4StateParamDtos == null || eorEmployeeW4StateParamDtos.isEmpty()) {
//						BigDecimal percentageTax = BigDecimal.ZERO;
//						if(gtnData.getResLocationCode().substring(0, 2).equals(taxId.substring(0, 2)) ) {
//							BigDecimal totalWages  = gtnData.getFedWages().add(gtnData.getFedSupplementalWages());
//							percentageTax = (new BigDecimal(8).divide(new BigDecimal(100), MathContext.DECIMAL32)).multiply(totalWages).setScale(2, BigDecimal.ROUND_DOWN);
//							if(taxCalculation.getGrossWages().asBigDecimal().compareTo(new BigDecimal(0)) == 0) {
//								taxCalculation.setGrossWages(new Money(gtnData.getTotalTaxableStateWages()));
//								taxCalculation.setGrossSubjectWages(new Money(gtnData.getTotalTaxableStateWages()));
//								percentageTax = (new BigDecimal(8).divide(new BigDecimal(100), MathContext.DECIMAL32)).multiply(totalWages).setScale(2, BigDecimal.ROUND_DOWN);
//							}
//						}else {
//							percentageTax = (new BigDecimal(8).divide(new BigDecimal(100), MathContext.DECIMAL32)).multiply(taxCalculation.getSubjectWages().asBigDecimal()).setScale(2, BigDecimal.ROUND_DOWN);
//							if(taxCalculation.getGrossWages().asBigDecimal().compareTo(new BigDecimal(0)) == 0) {
//								taxCalculation.setGrossWages(new Money(gtnData.getTaxGrossWages()));
//								taxCalculation.setGrossSubjectWages(new Money(gtnData.getTaxGrossWages()));
//								percentageTax = (new BigDecimal(8).divide(new BigDecimal(100), MathContext.DECIMAL32)).multiply(taxCalculation.getSubjectWages().asBigDecimal()).setScale(2, BigDecimal.ROUND_DOWN);
//							}
//						}
//						Money money = new Money(percentageTax);
//						taxCalculation.setTaxAmt(money);
//					}
//				}
				
				taxData.setTaxId(taxId);
				taxData.setTaxGeoCode(taxCalculation.getLocationCode());
				taxData.setTaxGrossWages(taxId.contains("41-000-0000-WC-000") || taxId.contains("41-000-0000-ER_WC-000")? gtnData.getLocationGrossDetails().get(0).getHours() : taxCalculation.getGrossWages().toBigDecimal());
				taxData.setTaxGrossSubjectWages(taxCalculation.getGrossSubjectWages().toBigDecimal()); // taxable amount
				taxData.setTaxSubjectWages(taxId.contains("41-000-0000-WC-000") || taxId.contains("41-000-0000-ER_WC-000") ? gtnData.getLocationGrossDetails().get(0).getHours() : taxCalculation.getSubjectWages().toBigDecimal());
				taxData.setTaxAmount(taxCalculation.getTaxAmt().toBigDecimal());
				taxData.setTaxDescription(taxDescription);
				commonDao.saveAPILog("retrieveTaxes", "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages() +"", " " +
						"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages() + "getTimecardHeaderId: " + gtnData.getTimecardHeaderId(),  "");
				taxData.setTaxPayType(payType);
				taxData.setTaxPercentage(percent);
				taxData.setCalcBy(taxId.contains("41-000-0000-WC-000") || taxId.contains("41-000-0000-ER_WC-000") ? "H" : calcBy);
				taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());

				//System.out.println("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
				calculatedTaxes.add(taxData);
			}

			// changed the home state calculation logic based on new tax team
			// If employee is resident of CA and working in different states. The SIT should calculate on their actual wages worked on that state.
			/*if (gtnData.getIsBilling() == 0 && resStateTaxPos != -1 && !calculatedTaxes.isEmpty() && GtnServiceHelper.stateWithAllSwt(resTaxCode)) {
				BigDecimal correctTaxable = resStateTaxableWages.subtract(nonresStateTaxableWages);

				*//*
				 * if (correctTaxable.compareTo(BigDecimal.ZERO) < 0) { correctTaxable =
				 * resStateTaxableWages; } else { correctTaxable =
				 * correctTaxable.add(nonTaxableStateWages); }
				 *//*

				GtnCalculatedTaxData residentStateTax = calculatedTaxes.get(resStateTaxPos);
				residentStateTax.setTaxGrossSubjectWages(correctTaxable);
				residentStateTax.setTaxSubjectWages(correctTaxable);
				*//*
				if (gtnData.getIsPreTaxDeductionApplied() == 1) {
					BigDecimal deductionGross = calculateDeductionResGross(residentStateTax, gtnData);
					residentStateTax.setTaxGrossWages(deductionGross);
					if (deductionGross != null && deductionGross.compareTo(BigDecimal.ZERO) > 0) {
						residentStateTax.setTaxGrossSubjectWages(deductionGross);
						residentStateTax.setTaxSubjectWages(deductionGross);
					}
				}
				*//*
				// As per #7826 changes are adding
				if (ORstateW4Status) {
					String stateNum = residentStateTax.getTaxId().substring(0, 1);
					// Difference or ALL credit types
					if(GtnServiceHelper.getStateCreditType(stateNum).equals(ApplicationConstants.CREDIT_TYPE_DIFFERENCE)
							|| GtnServiceHelper.getStateCreditType(stateNum).equals(ApplicationConstants.CREDIT_TYPE_ALL)) {
						if (residentStateTax.getTaxAmount().subtract(nonresStateTaxAmount).compareTo(BigDecimal.ZERO) > 0) {
							residentStateTax.setTaxAmount(residentStateTax.getTaxAmount().subtract(nonresStateTaxAmountForOR));
						} else {
							residentStateTax.setTaxAmount(BigDecimal.ZERO);
						}
					}
				}
			}*/
		}
		gtnData.setCalculatedTaxes(calculatedTaxes);
		try {
			ObjectMapper mapper = new ObjectMapper();
			String taxDataJson = mapper.writeValueAsString(calculatedTaxes);
			commonDao.saveTaxLog("modifiedSymmetryTaxes: "+taxDataJson,gtnData.getEorEmployeeId(),gtnData.getInvoiceGroupId(),gtnData.getTimecardHeaderId());
		}catch(Exception e) {
			logger.error(e.getMessage());
		}
		return calculatedTaxes;
	}

	private List<GtnCalculatedTaxData> retrieveFLITaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {

		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();
		List<GtnCalculatedTaxData> calculatedTaxes = gtnData.getCalculatedTaxes();

		BigDecimal resStateTaxableWages = BigDecimal.ZERO;
		BigDecimal nonresStateTaxableWages = BigDecimal.ZERO;
		BigDecimal nonresStateTaxAmount = BigDecimal.ZERO;
		// int i = -1;
		// int resStateTaxPos = -1;

		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {

			BigDecimal nonTaxableStateWages = BigDecimal.ZERO;

			for (TaxCalculation taxCalculation : symmetryTaxList) {
				if (taxCalculation.getUniqueTaxID().contains("36-000-0000-FLI-000")) {
					// Don't process if POP & HEAD Taxes. POP and Head taxes are processed separately
					// OR dont process if eor employee has set up for  - specify SUTA state / Sui resisdent state
					if ((((StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00")) || gtnData.getIsForceSuiOnRes() == 1 || gtnData.getIsSuiResState() == 1)
							&& ( taxCalculation.getUniqueTaxID().contains("FLI-")))) {
						continue;
					}

					boolean isValidTax = true;
					String taxDescription = EMPTY_STRING;
					int pos = -1;
					String taxId = taxCalculation.getUniqueTaxID();
					pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
						if (pos <= 0) {
							pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
						}
					}

					if (pos > 0) {
						taxId = taxId.substring(0, pos);
					}

					if (taxCalculation.getLocationCode().length() > 11) {

						int pos2 = taxCalculation.getLocationCode().substring(7).indexOf(HYPHEN);

						if (pos2 > 0) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
						}
						else if (taxCalculation.getLocationCode().length() > 19) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
						}
					}
					String payType = EMPTY_STRING;
					String calcBy = PERCENTAGE_CALCULATION;
					BigDecimal percent = BigDecimal.ZERO;

					// Check whether caps allows this tax or not

					if (!taxId.contains("MEDI2")) {
						isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);

						if (!isValidTax) {
							continue;
						}
						taxDescription = gtnData.getApplicableTaxList().get(taxId);
					} else {
						if (gtnData.getIsBilling() == 1) {
							continue;
						}
						taxDescription = "Medicare";
					}

					if (taxId.equals("00-000-0000-ER_FUTA-000")) {
						//FUTA Tax found that's not totally exceeded Wage Base
						gtnData.setHasFutaTaxes(1);
						gtnData.setFutaSubjectWages(gtnData.getFutaSubjectWages().add(taxCalculation.getSubjectWages().toBigDecimal()));
					} else if (taxId.endsWith("-000-0000-ER_SUTA-000") && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && GtnServiceHelper.getFcrRate(gtnData, taxId.substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {
						gtnData.setHasStateWithFutaCreditReduction(1);
					} else if ((taxId.endsWith("-000-0000-FIT-000") || taxId.endsWith("-000-0000-SIT-000")) && taxCalculation.getPaytype().toString().equals("SUPPLEMENTAL")) {
						payType = "SUPPLEMENTAL";
						//saveSupplementalRate(ste, gtnData, taxId);
					}

					if (taxId.contains("ER_EHT")) {
						calcBy = FLAT_CALCULATION;
					} else if (taxId.contains("ER_HCSO")) {
						calcBy = HOURLY_CALCULATION;
					}

					GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
					// i++;
					if (taxId.endsWith("-000-0000-SIT-000")) {

						if (!GtnServiceHelper.stateHasSwt(taxId.substring(0, 2))) {
							if (taxCalculation.getGrossSubjectWages().toBigDecimal().compareTo(BigDecimal.ZERO) > 0) {
								nonTaxableStateWages= nonTaxableStateWages.add(taxCalculation.getGrossSubjectWages().toBigDecimal());
							} else {
								nonTaxableStateWages= nonTaxableStateWages.add(taxCalculation.getGrossWages().toBigDecimal());
							}

						}

						if (gtnData.getResLocationCode().substring(0, 2).equals(taxId.substring(0, 2))) {
							resStateTaxableWages = resStateTaxableWages.add(taxCalculation.getGrossSubjectWages().toBigDecimal());
							//resStateTaxPos= i;
						} else {
							nonresStateTaxableWages = nonresStateTaxableWages.add(taxCalculation.getGrossSubjectWages().toBigDecimal());
							nonresStateTaxAmount = nonresStateTaxAmount.add(taxCalculation.getTaxAmt().toBigDecimal());
						}
					}

					taxData.setTaxId(taxId);
					taxData.setTaxGeoCode(taxCalculation.getLocationCode());
					taxData.setTaxGrossWages(taxCalculation.getGrossWages().toBigDecimal());
					taxData.setTaxGrossSubjectWages(taxCalculation.getGrossSubjectWages().toBigDecimal());
					taxData.setTaxSubjectWages(taxCalculation.getSubjectWages().toBigDecimal());
					taxData.setTaxAmount(taxCalculation.getTaxAmt().toBigDecimal());
					taxData.setTaxDescription(taxDescription);
					commonDao.saveAPILog("retrieveFLITaxes", "taxData.getTaxGrossWages()-saveEorTax" + taxData.getTaxGrossWages() +"", " " +
							"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages(),  "");

					taxData.setTaxPayType(payType);
					taxData.setTaxPercentage(percent);
					taxData.setCalcBy(calcBy);
					taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());
				//System.out.println("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
					calculatedTaxes.add(taxData);
				}
			}

		}

		return calculatedTaxes;
	}

	// Load federal taxes
	private void loadFederalWagesAndParms(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		BigDecimal fedYTDWages = BigDecimal.ZERO;
		if((gtnData.getNonTaxableFicaAndMediGrossValue() != null && gtnData.getNonTaxableFicaAndMediGrossValue().intValue() > 0)
				|| (gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null && gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().intValue() > 0)) {
			fedYTDWages = splitYTDWages(true, gtnData.getYtdFitWages(), gtnData.getYtdFicaWages());
			if (fedYTDWages.compareTo(BigDecimal.ZERO) == 0) {
				fedYTDWages = gtnData.getYtdFitWages();
			}
		} else {
			fedYTDWages = gtnData.getYtdFitWages();
		}
		//set Federal gross and YTD wages
		loadLocalFedFicaMediWages(ste, gtnData, fedYTDWages, true);
		ste.setFederalParameters(gtnData.getIsExemptFwt() == 1 || gtnData.getIsExemptW4Fwt() == 1,
				gtnData.getFilingStatus() == null ? FederalFilingStatus.SINGLE: gtnData.getFilingStatus(),
				gtnData.getNumberExemptions(), gtnData.getIsRoundFwt() == 1, getMoney(gtnData.getAdditionalWh()), getMoney(gtnData.getYtdFitTaxes()), Money.zero());

		//Exempting FICA and MED / MED2
		if (gtnData.getFedWages().compareTo(BigDecimal.ZERO) > 0) {

			if(gtnData.getNonTaxableFicaAndMediGrossValue() != null && gtnData.getNonTaxableFicaAndMediGrossValue().intValue() > 0) {
				//Fica
				WageType fica = ste.setCustomWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-FICA-000");
				ste.setWages(GtnConstants.TAX_CODE_FEDERAL,
						fica,
						getHours(gtnData.getFedHours()),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdFicaWages()))); // YTD
				commonDao.saveAPILog("//Fica-splitYTDWages(false", "ste.setWages(GtnConstants.TAX_CODE_FEDERAL-step", "splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdFicaWages())) : " + splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdFicaWages()) + " gtnData.getYtdFitWages() :" + gtnData.getYtdFitWages(),  "");
				//ER Fica
				BigDecimal erFicaYtdWages = BigDecimal.ZERO;
				if (gtnData.getIsBilling() == 1) {
					erFicaYtdWages = splitYTDBillingWages(false, gtnData.getYtdErFutaCalculatedOn(), gtnData.getYtdErFicaWages());
					commonDao.saveAPILog("loadFederalWagesAndParms", "splitYTDBillingWages-step", " - 1856 erFicaYtdWages : " + erFicaYtdWages + " gtnData.getYtdErFutaCalculatedOn() :" + gtnData.getYtdErFutaCalculatedOn(),  "");
				} else {
					erFicaYtdWages = splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErFicaWages());
					commonDao.saveAPILog("loadFederalWagesAndParms", "splitYTDWages-step", "- 1859 erFicaYtdWages : " + erFicaYtdWages + " gtnData.getYtdErFicaWages() :" + gtnData.getYtdErFicaWages(),  "");
				}
				commonDao.saveAPILog("loadFederalWagesAndParms", erFicaYtdWages +"", "after if conditions erFicaYtdWages: - 1861 " + erFicaYtdWages + " and gtnData.getYtdFitWages() :" + gtnData.getYtdFitWages(),  "");

				WageType fica_ER = ste.setCustomWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-ER_FICA-000");
				ste.setWages(TAX_CODE_FEDERAL,
						fica_ER,
						getHours(gtnData.getFedHours()),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(erFicaYtdWages)); // YTD
				commonDao.saveAPILog("loadFederalWagesAndParms", erFicaYtdWages +"", "after if conditions erFicaYtdWages: " + erFicaYtdWages + " and gtnData.getYtdFitWages() :" + gtnData.getYtdFitWages(),  "");
				//MEDI
				WageType medi = ste.setCustomWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-MEDI%");
				ste.setWages(TAX_CODE_FEDERAL,
						medi,
						getHours(gtnData.getFedHours()),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdMediWages()))); // YTD
				//ER Fica
				BigDecimal erMediYtdWages = BigDecimal.ZERO;
				if (gtnData.getIsBilling() == 1) {
					erMediYtdWages = splitYTDBillingWages(false, gtnData.getYtdErFutaCalculatedOn(), gtnData.getYtdErMediWages());
				} else {
					erMediYtdWages = splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErMediWages());
				}
				WageType medi_ER = ste.setCustomWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-ER_MEDI-000");
				ste.setWages(TAX_CODE_FEDERAL,
						medi_ER,
						getHours(gtnData.getFedHours()),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(erMediYtdWages)); // YTD
			}
		}

		// Bonus Pay
		if (gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) > 0) {
			if(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null && gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().intValue() > 0) {
				//Fica
				WageType fica = ste.setCustomSupplementalWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-FICA-000");
				ste.setWages(TAX_CODE_FEDERAL,
						fica,
						new Hours(0.00),
						getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdFicaWages()))); // YTD
				commonDao.saveAPILog("loadFederalWagesAndParms-TAX_CODE_FEDERAL", "TAX_CODE_FEDERAL-step", " gtnData.getYtdFicaWages() : " +  gtnData.getYtdFicaWages() + " gtnData.getTimecardHeaderId() :" + gtnData.getTimecardHeaderId(),  "");
				//ER Fica
				BigDecimal erFicaYtdWages = BigDecimal.ZERO;
				if (gtnData.getIsBilling() == 1) {
					erFicaYtdWages = splitYTDBillingWages(false, gtnData.getYtdErFutaCalculatedOn(), gtnData.getYtdErFicaWages());
					commonDao.saveAPILog("loadFederalWagesAndParms", "splitYTDBillingWages-step", "erFicaYtdWages : " + erFicaYtdWages + " gtnData.getYtdErFutaCalculatedOn() :" + gtnData.getYtdErFutaCalculatedOn(),  "");
				} else {
					erFicaYtdWages = splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErFicaWages());
					commonDao.saveAPILog("loadFederalWagesAndParms", "splitYTDWages-step", "erFicaYtdWages : " + erFicaYtdWages + " gtnData.getYtdErFicaWages() :" + gtnData.getYtdErFicaWages(),  "");
				}
				WageType fica_ER = ste.setCustomSupplementalWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-ER_FICA-000");
				ste.setWages(TAX_CODE_FEDERAL,
						fica_ER,
						new Hours(0.00),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(erFicaYtdWages)); // YTD
				commonDao.saveAPILog("loadFederalWagesAndParms", erFicaYtdWages +"", "after if conditions erFicaYtdWages: " + erFicaYtdWages + " and gtnData.getYtdFitWages() :" + gtnData.getYtdFitWages(),  "");
				//MEDI
				WageType medi = ste.setCustomSupplementalWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-MEDI%");
				ste.setWages(TAX_CODE_FEDERAL,
						medi,
						new Hours(0.00),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdMediWages()))); // YTD
				//ER Fica
				BigDecimal erMediYtdWages = BigDecimal.ZERO;
				if (gtnData.getIsBilling() == 1) {
					erMediYtdWages = splitYTDBillingWages(false, gtnData.getYtdErFutaCalculatedOn(), gtnData.getYtdErMediWages());
				} else {
					erMediYtdWages = splitYTDWages(false, gtnData.getYtdFitWages(), gtnData.getYtdErMediWages());
				}
				WageType medi_ER = ste.setCustomSupplementalWageType(new WageType ("ExcludeFICAandMEDI",100), "00-000-0000-ER_MEDI-000");
				ste.setWages(TAX_CODE_FEDERAL,
						medi_ER,
						new Hours(0.00),  // hours
						getMoney(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue()),  // wages
						Money.zero(),                       // MTD
						Money.zero(),                       // QTD
						getMoney(erMediYtdWages)); // YTD
			}

		}

		//set FICA YTD wage
		loadLocalFedFicaMediWages(ste, gtnData, gtnData.getYtdFicaWages(), false);
		ste.setFICAParameters(gtnData.getIsExemptFica() == 1, gtnData.getIsExemptFicaEmployer() == 1, getMoney(gtnData.getYtdFicaTaxes()), getMoney(gtnData.getYtdErFicaTaxes()), false);

		//set Medicare YTD wage
		loadLocalFedFicaMediWages(ste, gtnData, gtnData.getYtdMediWages(), false);
		ste.setMedicareParameters(gtnData.getIsExemptMedi() == 1, getMoney(gtnData.getYtdMediTaxes()));

		if (gtnData.getIsExemptFuta() == 0) {
			if((gtnData.getNonTaxableFicaAndMediGrossValue() != null && gtnData.getNonTaxableFicaAndMediGrossValue().intValue() > 0)
					|| (gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null && gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().intValue() > 0)) {
				BigDecimal erFutaYtdWages = BigDecimal.ZERO;
				if (gtnData.getIsBilling() == 1) {
					erFutaYtdWages = splitYTDBillingWages(true, gtnData.getYtdErFutaCalculatedOn(), gtnData.getYtdErFicaWages());
				} else {
					erFutaYtdWages = splitYTDBillingWages(true, gtnData.getYtdErFutaCalculatedOn(), gtnData.getYtdFicaWages());
				}
				if (erFutaYtdWages.compareTo(BigDecimal.ZERO) == 0) {
					erFutaYtdWages = gtnData.getYtdErFutaCalculatedOn();
				}

				ste.setWages(TAX_CODE_FEDERAL, WageType.FUTA_GROSS_WAGES,
						new Hours(gtnData.getFedHours()), //0.00 #346 taxEngine
						getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).subtract(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().add(gtnData.getNonTaxableFicaAndMediGrossValue()))),
						Money.zero(),																	//MTD
						Money.zero(),																	//QTD
						getMoney(erFutaYtdWages));

				ste.setUnemployment(TAX_CODE_FEDERAL,
						new Rate(gtnData.getFutaRate()), // FUTA Rate
						false);
			} else {
				ste.setWages(TAX_CODE_FEDERAL, WageType.FUTA_GROSS_WAGES,
						new Hours(gtnData.getFedHours()), //0.00 #346 taxEngine
						getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())),
						Money.zero(),																	//MTD
						Money.zero(),																	//QTD
						getMoney(gtnData.getYtdErFutaCalculatedOn()));

				ste.setUnemployment(TAX_CODE_FEDERAL,
						new Rate(gtnData.getFutaRate()), // FUTA Rate
						false);
			}
			// Exempt
		}

		loadFederalMiscellaneousParams(ste, gtnData);
	}

	// Load state taxes and its miscellaneous parameter
	private void loadStateWagesAndParms(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		int year = 0;
		Integer isRegularPay = 0;
		try {
			year = DateUtil.getYear(gtnData.getPayDate());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getMessage());
		}
		if (gtnData.getStateGrossDetails() != null && !gtnData.getStateGrossDetails().isEmpty()) {
			for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateGrossDetails()) {
				// Sit Taxes for Regular pay
				boolean nonResCertificate = false;

				if (!gtnData.getResStateCode().equals(stateGrossDto.getStateCode())  && hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
					nonResCertificate = true;
				}
				ste.setStateParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
						stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()), // is Exempt
						StateRounding.DEFAULTROUNDING, // Rounding option
						getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),  // Additional State Withholding
						getYtdStateTaxable(gtnData, stateGrossDto.getStateCode() + TAX_CODE_SIT),  // YTD
						Money.zero(),  // Most Recent Withholding
						nonResCertificate); //Has Non Res Certificate

				if (stateGrossDto.getStateCode().equals("41")) {
					if(stateGrossDto.getStateGeoCode().contains("1120527") && year >= 2021) {
						//To calculate Oregon - Eugene Community Safety Payroll Tax
						ste.setJurisdictionData("41-000-1120527-CSPT-000",
								stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
								stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								nonResCertificate,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
					}
					if(stateGrossDto.getStateGeoCode().contains("1136645") && year >= 2021) {
						//To calculate Multnomah County Preschool Tax
						ste.setJurisdictionData("41-051-0000-SST-002",
								//stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
								stateGrossDto.getStateGeoCode(),
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
								stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								nonResCertificate,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
						//To calculate Metro SHS Tax
						ste.setJurisdictionData("41-000-0000-SST-001",
								stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
								//stateGrossDto.getStateGeoCode(),
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
								stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								nonResCertificate,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
					}
				}

				
				/*if (stateGrossDto.getStateCode().equals("39")) {
					//To calculate Norton Barberton JEDZ Tax
					ste.setJurisdictionData("39-000-0000-JEDD-132",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate : Austin Center JEDD Tax
					ste.setJurisdictionData("39-000-0000-JEDD-064",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Milford JEDD VII Tax
					ste.setJurisdictionData("39-000-0000-JEDD-133",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Evans Farm JEDD Tax
					ste.setJurisdictionData("39-000-0000-JEDD-134",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Carrollton City Tax
					ste.setJurisdictionData("39-000-1056769-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Butler City Tax
					ste.setJurisdictionData("39-000-1060914-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Gibsonburg City Tax
					ste.setJurisdictionData("39-000-1061095-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Midvale City Tax
					ste.setJurisdictionData("39-000-1048975-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Powell City Tax
					ste.setJurisdictionData("39-000-1061569-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate West Alexandria City Tax
					ste.setJurisdictionData("39-000-1061732-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//  To calculate Rittman City Tax
					ste.setJurisdictionData("39-000-1061609-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//  To calculate Yorkshire City Tax
					ste.setJurisdictionData("39-000-1058155-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}*/
				if (stateGrossDto.getStateCode().equals("21")) {
					//To calculate Cumberland County - OLF
					ste.setJurisdictionData("21-057-0000-OLF-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Fort Wright OLF
					ste.setJurisdictionData("21-000-492358-OLF-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}
				if (stateGrossDto.getStateCode().equals("36")) {
					/*isRegularPay = 1;
					String mctmtLocation = GtnServiceHelper.getErPopMcMtLocation(gtnData, "36");
					if (StringUtils.isNotBlank(mctmtLocation)) {
						ste.setJurisdictionData("36-000-0000-ER_POP-008",
								gtnData.getLocationGrossDetails().get(0).getLocationCode(),
								false,
								false,
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								false,
								new Rate(0.0),
								Money.zero(),
								new Rate(0.0),
								Money.zero());
					}*/
				}
				// To calculate Washington
				if(stateGrossDto.getStateCode().equals("53") && gtnData.getApplicableTaxList().containsKey("53-000-0000-LTI-000")) {
					ste.setJurisdictionData("53-000-0000-LTI-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}
				if ("50".equals(stateGrossDto.getStateCode())) {
					//To calculate Cumberland County - OLF
					ste.setJurisdictionData("50-000-0000-CCC-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							false,
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							false,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Fort Wright OLF
					ste.setJurisdictionData("50-000-0000-ER_CCC-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							false,
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							false,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}

				// Maine Jurisdiction Data
				if ("23".equals(stateGrossDto.getStateCode())) {
					ste.setJurisdictionData("23-000-0000-FLI-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							false,
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							false,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());

					ste.setJurisdictionData("23-000-0000-ER_FLI-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							false,
							true,
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							false,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}
				// Delaware Jurisdiction Data
				if ("10".equals(stateGrossDto.getStateCode())) {
					ste.setJurisdictionData("10-000-0000-FLI-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							false,
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							false,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());

					ste.setJurisdictionData("10-000-0000-ER_FLI-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							false,
							true,
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							JurisdictionRounding.DEFAULT,
							false,
							false,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}

                // Minnesota Jurisdiction Data
                if ("27".equals(stateGrossDto.getStateCode())) {
                    ste.setJurisdictionData("27-000-0000-FLI-000",
                            stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
                            false,
                            stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
                            Money.zero(),
                            Money.zero(),
                            Money.zero(),
                            Money.zero(),
                            Money.zero(),
                            JurisdictionRounding.DEFAULT,
                            false,
                            false,
                            new Rate(0),
                            Money.zero(),
                            new Rate(0),
                            Money.zero());

                    ste.setJurisdictionData("27-000-0000-ER_FLI-000",
                            stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
                            false,
                            true,
                            Money.zero(),
                            Money.zero(),
                            Money.zero(),
                            Money.zero(),
                            Money.zero(),
                            JurisdictionRounding.DEFAULT,
                            false,
                            false,
                            new Rate(0),
                            Money.zero(),
                            new Rate(0),
                            Money.zero());
                }

                ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
				//ste.setWages(stateGrossDto.getStateCode() + TAX_CODE_SIT, WageType.REGULAR, new Hours(stateGrossDto.getStateHours()), new Money(stateGrossDto.getStateWages()), Money.zero(), Money.zero(), Money.zero());

				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGrossDto.getStateCode());

				// Load SUTA wages for regular pay
				if (gtnData.getEorId() == 1) {
					//res not CA
					if (!gtnData.getResStateCode().equals("06")) {
						loadSutaTaxesWages(ste, gtnData, stateGrossDto, false, isRegularPay);
					} else if (year <= 2019) {
						loadSutaTaxesWages(ste, gtnData, stateGrossDto, false, isRegularPay);
					}  else if (year >= 2020 && gtnData.getResStateCode().equals("06") && stateGrossDto.getStateCode().equals("06")) {
						loadSutaTaxesWages(ste, gtnData, stateGrossDto, false, isRegularPay);
					}
				} else {
					loadSutaTaxesWages(ste, gtnData, stateGrossDto, false, isRegularPay);
				}

				/* #9474 Calculate OR Transit Tax */
				boolean isResState = stateGrossDto.getStateCode().equals(gtnData.getResStateCode());
				if ((stateGrossDto.getStateCode().equals("41") && gtnData.getResStateCode().equals("41")) || isResState) {
					ste.setStateTransitParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, new Rate(0.00), isResState, true, gtnData.getIsExemptLocal() == 1);
				} else if (stateGrossDto.getStateCode().equals("41")) {
					ste.setStateTransitParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, new Rate(0.00), isResState, true, gtnData.getIsExemptLocal() == 1);
				} else if (gtnData.getResStateCode().equals("41")) {
					ste.setStateTransitParameters(gtnData.getResStateCode() + DEFAULT_TAX_CODE, new Rate(0.00), true, true, gtnData.getIsExemptLocal() == 1);
				}
			}

			if (gtnData.getIsNoWorkInResidentState() == 1) {
				// Add resident state with ZERO gross
				ste.setStateParameters(gtnData.getResLocationCode().substring(0, 2) + DEFAULT_TAX_CODE,
						true,  // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, gtnData.getResLocationCode().substring(0, 2)),  // is Exempt
						StateRounding.DEFAULTROUNDING,  // Rounding option
						getStateAdditinalWh(gtnData, gtnData.getResLocationCode().substring(0, 2)), // Additional State Withholding
						Money.zero(), // YTD
						Money.zero(), // Most Recent Withholding
						hasStateNonResCertificate(gtnData, gtnData.getResLocationCode().substring(0, 2))); //Has Non Res Certificate

				ste.setCalculationMethod(gtnData.getResLocationCode().substring(0, 2) + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
				// ste.setWages(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, WageType.REGULAR, new Hours(0.00), new Money(0.00), Money.zero(), Money.zero(), Money.zero());

				loadStateMiscellaneousParams(ste, gtnData, gtnData.getResLocationCode().substring(0, 2));
			}
		}

		if (gtnData.getStateSuppGrossDetails() != null && !gtnData.getStateSuppGrossDetails().isEmpty()) {

			for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateSuppGrossDetails()) {
				// Sit Taxes for Supplemental pay

				boolean nonResCertificate = false;

				if (!gtnData.getResStateCode().equals(stateGrossDto.getStateCode())  && hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
					nonResCertificate = true;
				}

				ste.setStateParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
						stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()), // is Exempt
						StateRounding.DEFAULTROUNDING, // Rounding option
						getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),  // Additional State Withholding
						getYtdStateTaxable(gtnData, stateGrossDto.getStateCode() + DEFAULT_TAX_CODE),  // YTD
						Money.zero(),  // Most Recent Withholding
						nonResCertificate); //Has Non Res Certificate

				if (stateGrossDto.getStateCode().equals("41")) {
					if(stateGrossDto.getStateGeoCode().contains("1120527") && year >= 2021) {
						//To calculate Oregon - Eugene Community Safety Payroll Tax
						ste.setJurisdictionData("41-000-1120527-CSPT-000",
								stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
								stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								nonResCertificate,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
					}
					if(stateGrossDto.getStateGeoCode().contains("1136645") && year >= 2021) {
						//To calculate Multnomah County Preschool Tax
						ste.setJurisdictionData("41-051-0000-SST-002",
								//stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
								stateGrossDto.getStateGeoCode(),
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
								stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								nonResCertificate,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
						//To calculate Metro SHS Tax
						ste.setJurisdictionData("41-000-0000-SST-001",
								stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
								//stateGrossDto.getStateGeoCode(),
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
								stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
								JurisdictionRounding.DEFAULT,
								false,
								nonResCertificate,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
					}
				}
				/*if (stateGrossDto.getStateCode().equals("39")) {
					//To calculate Norton Barberton JEDZ Tax
					ste.setJurisdictionData("39-000-0000-JEDD-132",
							//stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate : Austin Center JEDD Tax
					ste.setJurisdictionData("39-000-0000-JEDD-064",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Milford JEDD VII Tax
					ste.setJurisdictionData("39-000-0000-JEDD-133",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Evans Farm JEDD Tax
					ste.setJurisdictionData("39-000-0000-JEDD-134",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Carrollton City Tax
					ste.setJurisdictionData("39-000-1056769-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Butler City Tax
					ste.setJurisdictionData("39-000-1060914-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Gibsonburg City Tax
					ste.setJurisdictionData("39-000-1061095-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Midvale City Tax
					ste.setJurisdictionData("39-000-1048975-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Powell City Tax
					ste.setJurisdictionData("39-000-1061569-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate West Alexandria City Tax
					ste.setJurisdictionData("39-000-1061732-CITY-000",
							stateGrossDto.getStateGeoCode(),
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}*/
				if (stateGrossDto.getStateCode().equals("21")) {
					//To calculate Cumberland County - OLF
					ste.setJurisdictionData("21-057-0000-OLF-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
					//To calculate Fort Wright OLF
					ste.setJurisdictionData("21-000-492358-OLF-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());
				}
				// To calculate Hawaii
				if (stateGrossDto.getStateCode().equals("15")) {
					ste.setJurisdictionData("15-000-0000-SDI-000",
							stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
							gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()),
							stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),
							JurisdictionRounding.DEFAULT,
							false,
							nonResCertificate,
							new Rate(0),
							Money.zero(),
							new Rate(0),
							Money.zero());

				}

				ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.FLAT);

				//ste.setWages(stateGrossDto.getStateCode() + TAX_CODE_SIT, WageType.SUPPLEMENTAL, new Hours(stateGrossDto.getStateHours()), new Money(stateGrossDto.getStateWages()), Money.zero(), Money.zero(), Money.zero());

				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGrossDto.getStateCode());
				//Adding Supplemental Pay for State CA
				if ("06".equals(stateGrossDto.getStateCode())) {
					try {
						ste.setJurisdictionMiscellaneousParms("06-000-0000-SIT-000", "SUPPLEMENTAL", "BONUS");
					} catch (Exception e) {
						ste.getErrorNo();
						logger.error(e.getMessage());
					}
				}

				// Load SUTA wages for supplemental pay
				if (gtnData.getEorId() == 1) {
					//res not CA
					if (!gtnData.getResStateCode().equals("06")) {
						loadSutaTaxesWages(ste, gtnData, stateGrossDto, true,isRegularPay);
					} else if (year <= 2019) {
						loadSutaTaxesWages(ste, gtnData, stateGrossDto, true,isRegularPay);
					} else if (year >= 2020 && gtnData.getResStateCode().equals("06") && stateGrossDto.getStateCode().equals("06")) {
						loadSutaTaxesWages(ste, gtnData, stateGrossDto, true,isRegularPay);
					}
				} else {
					loadSutaTaxesWages(ste, gtnData, stateGrossDto, true,isRegularPay);
				}

				/* #9474 Calculate OR Transit Tax */
				boolean isResState = stateGrossDto.getStateCode().equals(gtnData.getResStateCode());
				if ((stateGrossDto.getStateCode().equals("41") && gtnData.getResStateCode().equals("41")) || isResState) {
					ste.setStateTransitParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, new Rate(0.00), isResState, true, gtnData.getIsExemptLocal() == 1);
				} else if (stateGrossDto.getStateCode().equals("41")) {
					ste.setStateTransitParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, new Rate(0.00), isResState, true, gtnData.getIsExemptLocal() == 1);
				} else if (gtnData.getResStateCode().equals("41")) {
					ste.setStateTransitParameters(gtnData.getResStateCode() + DEFAULT_TAX_CODE, new Rate(0.00), true, true, gtnData.getIsExemptLocal() == 1);
				}
			}

			if (gtnData.getIsNoWorkInResidentState() == 1) {
				ste.setStateParameters(gtnData.getResLocationCode().substring(0, 2) + DEFAULT_TAX_CODE,
						true,  // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, gtnData.getResLocationCode().substring(0, 2)),  // is Exempt
						StateRounding.DEFAULTROUNDING,  // Rounding option
						getStateAdditinalWh(gtnData, gtnData.getResLocationCode().substring(0, 2)), // Additional State Withholding
						Money.zero(), // YTD
						Money.zero(), // Most Recent Withholding
						hasStateNonResCertificate(gtnData, gtnData.getResLocationCode().substring(0, 2))); //Has Non Res Certificate

				ste.setCalculationMethod(gtnData.getResLocationCode().substring(0, 2) + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
				//ste.setWages(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, WageType.SUPPLEMENTAL, new Hours(0.00), new Money(0.00), Money.zero(), Money.zero(), Money.zero());

				loadStateMiscellaneousParams(ste, gtnData, gtnData.getResLocationCode().substring(0, 2));
			}
		}
		String residentGeoCode = gtnData.getResLocationCode();
		if("39".equals(residentGeoCode.substring(0, 2))) {
			String schoolDistCode = gtnData.getResSchoolDistrictCode();
			commonDao.saveAPILog("loadStateWagesAndParms", "OH-CSD", "schoolDistCode: " + schoolDistCode, "");
			//OHIO CSD Tax
			if (!EMPTY_STRING.equals(CommonUtil.nullCheck(schoolDistCode))) {
				ste.setJurisdictionData("39-000-0000-SCHL-" + schoolDistCode,
						residentGeoCode,
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, residentGeoCode.substring(0, 2)),
						true,
						Money.zero(),
						Money.zero(),
						Money.zero(),
						Money.zero(),
						getStateAdditinalWh(gtnData, residentGeoCode.substring(0, 2)),
						JurisdictionRounding.DEFAULT,
						false,
						false,
						new Rate(0),
						Money.zero(),
						new Rate(0),
						Money.zero());
			}
			//OHIO CITY Tax
			List<GtnStateGrossDataDetails> gtngrossDetails = gtnData.getStateGrossDetails();
			if(!gtngrossDetails.isEmpty()){
				List<String> stateList = gtngrossDetails.stream().map(d -> d.getStateCode()).collect(Collectors.toList());
				if(!stateList.isEmpty() && !stateList.contains("39")) {
					commonDao.saveAPILog("loadStateWagesAndParms", "OH-wyomming-City", "wyomming-CityCode: " + residentGeoCode, "");
					String[] parts = residentGeoCode.split("-");
					String cityCode = parts[2];
					if (!EMPTY_STRING.equals(CommonUtil.nullCheck(cityCode))) {
						ste.setJurisdictionData("39-000-" + cityCode + "-CITY-000",
								residentGeoCode,
								gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, parts[0]),
								true,
								Money.zero(),
								Money.zero(),
								Money.zero(),
								Money.zero(),
								getStateAdditinalWh(gtnData, parts[0]),
								JurisdictionRounding.DEFAULT,
								false,
								false,
								new Rate(0),
								Money.zero(),
								new Rate(0),
								Money.zero());
					}
				}
			}
		}
	}

	// Load miscellaneous parameters for the state
	private void loadStateMiscellaneousParams(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode) throws STEException {

		List<GtnStateW4Dto> stateParmsList = gtnData.getStateW4InfoList().get(stateCode);
//		if(stateCode !=null && stateCode.equals("15")) {
//			GtnStateW4Dto stateW4Dto = new GtnStateW4Dto();
//			stateW4Dto.setInternalParmName("PREMIUM_COST");
//			stateW4Dto.setParmValue("0");
//			stateParmsList.add(stateW4Dto);
//		}
        // Change for MD state to set RESIDENT parm as true and COUNTYPERCENT as 0.027 if the employee is resident of MD state
        if (stateCode !=null && stateCode.equals("24") && "24".equals(gtnData.getResStateCode()) && stateParmsList != null) {
            stateParmsList.stream()
                    .filter(dto -> "RESIDENT".equals(dto.getInternalParmName()))
                    .forEach(dto -> dto.setParmValue("true"));

            stateParmsList.stream()
                    .filter(dto -> "COUNTYPERCENT".equals(dto.getInternalParmName()))
                    .forEach(dto -> dto.setParmValue("0.027"));
        }
		if(stateCode !=null && stateCode.equals("13")) {
			GtnStateW4Dto stateW4Dto = new GtnStateW4Dto();
			stateW4Dto.setInternalParmName("INCLUDE_SURCHARGE_AT_MIN_MAX");
			stateW4Dto.setuTaxId("13-000-0000-ER_SUTA_SC-011");
			stateW4Dto.setParmValue("True");
			stateParmsList.add(stateW4Dto);

		}
		if(stateCode !=null && "50".equals(stateCode)) {
			GtnStateW4Dto stateW4Dto = new GtnStateW4Dto();
			stateW4Dto.setInternalParmName("EMPLOYEE_PERCENT");
			stateW4Dto.setuTaxId("50-000-0000-CCC-000");
			stateW4Dto.setParmValue("0.11");
			stateParmsList.add(stateW4Dto);

		}
		if(stateCode !=null && stateCode.equals("15")) {
			GtnStateW4Dto stateW4Dto = new GtnStateW4Dto();
			stateW4Dto.setInternalParmName("INCLUDE_SURCHARGE_AT_MIN_MAX");
			stateW4Dto.setuTaxId("15-000-0000-ER_SUTA_SC-012");
			stateW4Dto.setParmValue("True");
			stateParmsList.add(stateW4Dto);
		}
		if(stateCode !=null && stateCode.equals("23")) {
			GtnStateW4Dto stateW4Dto = new GtnStateW4Dto();
			stateW4Dto.setuTaxId("23-000-0000-ER_FLI-000");
			stateW4Dto.setInternalParmName("EMPLOYEE_CONTRIBUTION_PERCENTAGE");
			stateW4Dto.setParmValue("50");
			stateParmsList.add(stateW4Dto);

			GtnStateW4Dto stateW4Dto1 = new GtnStateW4Dto();
			stateW4Dto1.setuTaxId("23-000-0000-ER_FLI-000");
			stateW4Dto1.setInternalParmName("NUMBER_EMPLOYEES");
			stateW4Dto1.setParmValue("25");
			stateParmsList.add(stateW4Dto1);
		}
		if(stateCode !=null && stateCode.equals("10")) {
			GtnStateW4Dto stateW4Dto = new GtnStateW4Dto();
			stateW4Dto.setuTaxId("10-000-0000-ER_FLI-000");
			stateW4Dto.setInternalParmName("EMPLOYEE_CONTRIBUTION_PERCENTAGE");
			stateW4Dto.setParmValue("50");
			stateParmsList.add(stateW4Dto);

			GtnStateW4Dto stateW4Dto1 = new GtnStateW4Dto();
			stateW4Dto1.setuTaxId("10-000-0000-ER_FLI-000");
			stateW4Dto1.setInternalParmName("NUMBER_EMPLOYEES");
			stateW4Dto1.setParmValue("25");
			stateParmsList.add(stateW4Dto1);
		}

        if(stateCode !=null && stateCode.equals("27")) {
            GtnStateW4Dto stateW4Dto1 = new GtnStateW4Dto();
            stateW4Dto1.setuTaxId("27-000-0000-ER_FLI-000");
            stateW4Dto1.setInternalParmName("NUMBER_EMPLOYEES");
            stateW4Dto1.setParmValue("31");
            stateParmsList.add(stateW4Dto1);
        }
		if (stateParmsList != null && !stateParmsList.isEmpty()) {

			for (GtnStateW4Dto stateParam : stateParmsList) {
				//System.out.println("Loaded State miscellaneous parameters " + stateParam.getInternalParmName() + " with value " + stateParam.getParmValue()) ;
				try {
					if (!("06".equals(stateCode) && stateParam.getInternalParmName().toUpperCase().contains("SUPPLEMENTAL"))) {//For not CA state
						if (stateParam.getuTaxId() == null) {
							ste.setStateMiscellaneousParameters(stateCode + DEFAULT_TAX_CODE, stateParam.getInternalParmName(), stateParam.getParmValue());
						} else {
							ste.setJurisdictionMiscellaneousParms(stateParam.getuTaxId(), stateParam.getInternalParmName(), stateParam.getParmValue());
						}
					}
				} catch (Exception e) {
					ste.getErrorNo();
					logger.error(e.getMessage());
				}
			}
		}


	}

	// Load miscellaneous parameters for the 2020 Federal
	private void loadFederalMiscellaneousParams(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		List<GtnStateW4Dto> fedParmsList = gtnData.getStateW4InfoList().get("00");

		if (fedParmsList != null && !fedParmsList.isEmpty()) {
			for (GtnStateW4Dto fedParam : fedParmsList) {
				//System.out.println("Loaded Federal miscellaneous parameters " + fedParam.getInternalParmName() + " with value " + fedParam.getParmValue()) ;
				try {
					ste.setStateMiscellaneousParameters(fedParam.getStateNum() + DEFAULT_TAX_CODE, fedParam.getInternalParmName(), fedParam.getParmValue());
				} catch (Exception e) {
					ste.getErrorNo();
					logger.error(e.getMessage());
				}
			}
		}
	}

	//Split ytd wages for Fed, Futa and custom
	private BigDecimal splitYTDWages(boolean isFed, BigDecimal ytdWages1, BigDecimal ytdWages2) {
		BigDecimal splitYtdWages = BigDecimal.ZERO;
		if (ytdWages1.compareTo(BigDecimal.ZERO) > 0 && ytdWages1.compareTo(ytdWages2) == 0) {
			splitYtdWages = ytdWages1.divide(new BigDecimal("2"), 2, RoundingMode.CEILING);
		} else if (ytdWages1.compareTo(BigDecimal.ZERO) > 0 && ytdWages1.compareTo(ytdWages2) == 1 && isFed) {
			splitYtdWages = ytdWages1.subtract(ytdWages2);
		} else if (!isFed) {
			splitYtdWages = ytdWages2;
		}
		return splitYtdWages;
	}

	//Split ytd billing wages for Fed, Futa and custom
	private BigDecimal splitYTDBillingWages(boolean isFed, BigDecimal ytdWages1, BigDecimal ytdWages2) {
		BigDecimal splitYtdWages = BigDecimal.ZERO;
		if (ytdWages1.compareTo(BigDecimal.ZERO) > 0 && ytdWages1.compareTo(ytdWages2) == 0) {
			splitYtdWages = ytdWages1.divide(new BigDecimal("2"), 2, RoundingMode.CEILING);
		} else if (ytdWages1.compareTo(BigDecimal.ZERO) > 0 && ytdWages1.compareTo(ytdWages2) == 1 && isFed) {
			splitYtdWages = ytdWages1.subtract(ytdWages2);
		} else if (ytdWages1.compareTo(BigDecimal.ZERO) > 0 && ytdWages1.compareTo(ytdWages2) == -1 && isFed) {
			splitYtdWages = ytdWages2.subtract(ytdWages1);
		} else if (!isFed) {
			splitYtdWages = ytdWages2;
		}
		return splitYtdWages;
	}

	//Load Fica and Medicare YTD, wages
	private void loadLocalFedFicaMediWages(STEPayrollCalculator ste, GtnGrossData gtnData, BigDecimal ytdWages, boolean isCalc) throws STEException {
		BigDecimal ytdSupplementWages = ytdWages;
		if (gtnData.getFedWages().compareTo(BigDecimal.ZERO) > 0 && gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) > 0) {
			ytdSupplementWages = BigDecimal.ZERO;
		}
		if (gtnData.getFedWages().compareTo(BigDecimal.ZERO) > 0) {
			if(gtnData.getNonTaxableFicaAndMediGrossValue() != null && gtnData.getNonTaxableFicaAndMediGrossValue().intValue() > 0) {
				ste.setWages(TAX_CODE_FEDERAL,
						WageType.REGULAR,
						getHours(gtnData.getFedHours()),
						getMoney(gtnData.getFedWages().subtract(gtnData.getNonTaxableFicaAndMediGrossValue())),
						Money.zero(),
						Money.zero(),
						getMoney(ytdWages));
			} else {
				ste.setWages(TAX_CODE_FEDERAL,
						WageType.REGULAR,
						getHours(gtnData.getFedHours()),
						getMoney(gtnData.getFedWages()),
						Money.zero(),
						Money.zero(),
						getMoney(ytdWages));
				commonDao.saveAPILog("loadLocalFedFicaMediWages-TAX_CODE_FEDERAL", "TAX_CODE_FEDERAL-step", " gtnData.getYtdFicaWages() : " +  gtnData.getYtdFicaWages() + " gtnData.getTimecardHeaderId() :" + gtnData.getTimecardHeaderId(),  "");
			}
			if (isCalc) {
				ste.setCalculationMethod(TAX_CODE_FEDERAL, CalcMethod.ANNUALIZED, CalcMethod.NONE);
			}
		}
		if (gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) > 0) {
			if(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue() != null && gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().intValue() > 0) {
				ste.setWages(TAX_CODE_FEDERAL,
						WageType.SUPPLEMENTAL,
						new Hours(0.00),
						getMoney(gtnData.getFedSupplementalWages().subtract(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue())),
						Money.zero(),
						Money.zero(),
						getMoney(ytdSupplementWages));
			} else {
				ste.setWages(TAX_CODE_FEDERAL,
						WageType.SUPPLEMENTAL,
						new Hours(0.00),
						getMoney(gtnData.getFedSupplementalWages()),
						Money.zero(),
						Money.zero(),
						getMoney(ytdSupplementWages));
				commonDao.saveAPILog("loadLocalFedFicaMediWages-TAX_CODE_FEDERAL", "TAX_CODE_FEDERAL-step", " ytdSupplementWages : " +  ytdSupplementWages+ " gtnData.getTimecardHeaderId() :" + gtnData.getTimecardHeaderId(),  "");
			}
			if (isCalc) {
				ste.setCalculationMethod(TAX_CODE_FEDERAL, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
			}
		}
	}

	// Load SUTA Taxes
	private void loadSutaTaxesWages(STEPayrollCalculator ste, GtnGrossData gtnData, GtnStateGrossDataDetails stateGrossDto, final boolean isSupplementalPay, Integer isRegularPay) throws STEException {

		if(isSupplementalPay && isRegularPay == 1 && "36".equals(stateGrossDto.getStateCode()) && (gtnData.getResLocationCode().substring(7, 13).equals("975772") || gtnData.getResLocationCode().substring(7, 13).equals("971828"))) {
			ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.COMBINED);
		}else if (isSupplementalPay) {
			ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
		} else {
			ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
		}

		BigDecimal stateWages = stateGrossDto.getStateWages();
		BigDecimal totalStateSDIExcemptWages = stateGrossDto.getNonTaxableSDIValue();
		if (isSupplementalPay) {
			totalStateSDIExcemptWages = totalStateSDIExcemptWages.add(GtnServiceHelper.getStateSDINontaxableWages(gtnData.getStateGrossDetails(), stateGrossDto.getStateCode()));
			stateWages = stateWages.add(GtnServiceHelper.getStateWages(gtnData.getStateGrossDetails(), stateGrossDto.getStateCode()));
		} else {
			stateWages = stateWages.add(GtnServiceHelper.getStateWages(gtnData.getStateSuppGrossDetails(), stateGrossDto.getStateCode()));
			totalStateSDIExcemptWages = totalStateSDIExcemptWages.add(GtnServiceHelper.getStateSDINontaxableWages(gtnData.getStateSuppGrossDetails(), stateGrossDto.getStateCode()));
		}

		GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateGrossDto.getStateCode() + "-000-0000-ER_SUTA-000");

		BigDecimal ytdStateGross = BigDecimal.ZERO;
		if (ytdStateGrossDto != null) {
			ytdStateGross = ytdStateGrossDto.getCalculatedOn();
		}
		ste.setWages(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, WageType.SUTA_GROSS_WAGES, getHours(stateGrossDto.getStateHours()), getMoney(stateWages.subtract(totalStateSDIExcemptWages)), Money.zero(), Money.zero(), getMoney(ytdStateGross));

		String sutaState = stateGrossDto.getStateCode();
		if (gtnData.getIsForceSuiOnRes() == 1 && gtnData.getIsSuiResState() == 1 && gtnData.getIsSpecifySuiState() == 1) {
			sutaState = gtnData.getResStateCode();
		}
		ste.setUnemployment(sutaState  + DEFAULT_TAX_CODE, new Rate(GtnServiceHelper.getSutaRate(gtnData, sutaState)), gtnData.getIsExemptSuta() == 1);
	}

	// Load SUTA SurCharge.
	private void loadSutaSurChargeTaxes(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode, final String localTaxCode) throws STEException {

		switch (stateCode) {
			case "01":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.ALABAMA_EMPLOYMENT_SECURITY_ASSESSMENT, new Rate(0), false);
				break;

			case "04":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.ARIZONA_JOB_TRAINING_TAX, new Rate(0), false);	//Ticket #2583
				break;
			case "06":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.CALIFORNIA_EMPLOYMENT_TRAINING_TAX, new Rate(0), false);
				break;
			case "08":
				if (localTaxCode.equals("-000-0000-ER_SUTA_SC-005")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.COLORADO_SOLVENCY_SURCHARGE, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), false);
				} else if (localTaxCode.equals("-000-0000-ER_SUTA_SC-063")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.COLORADO_SUPPORT_SURCHARGE, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), false);
				}
				break;
			case "10":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DELAWARE_TRAINING_TAX, new Rate(0), false);
				break;
			case "11":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DC_ADMINISTRATIVE_FUNDING_TAX, new Rate(0), false);
				break;
			case "13":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.GEORGIA_ADMINISTRATIVE_ASSESSMENT_TAX, new Rate(0), false);
				break;
			case "15":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.HAWAII_EMPLOYMENT_AND_TRAINING_TAX, new Rate(0), false);
				break;
			case "16":
				if (localTaxCode.equals("-000-0000-ER_SUTA_SC-013")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IDAHO_ADMINISTRATIVE_RESERVE, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), false);    //Rate is EOR specific
				} else if (localTaxCode.equals("-000-0000-ER_SUTA_SC-049")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IDAHO_WORKFORCE_DEVELOPMENT, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), false);	//Rate is EOR specific
				}
				break;
			case "18":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.INDIANA_SKILLS_TRAINING_ASSESSMENT, new Rate(0), false);
				break;
			case "19":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IOWA_ADMINISTRATIVE_SURCHARGE, new Rate(0), false);
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IOWA_RESERVE_FUND, new Rate(0), false);
				break;
			case "21":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.KENTUCKY_SERVICE_CAPACITY_UPGRADE_FUND, new Rate(0), false);
				break;
			case "23":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MAINE_CSSF, new Rate(0), false);
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MAINE_UPAF, new Rate(0), false);
				break;
			case "25":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MASSACHUSETTS_WORKFORCE_TRAINING_FUND, new Rate(0), false);

				GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
				BigDecimal ytdStateGross = BigDecimal.ZERO;
				if (ytdStateGrossDto != null) {
					ytdStateGross = ytdStateGrossDto.getCalculatedOn();
				}
				ste.setMassachusettsEMAC(getMoney(ytdStateGross), new Rate(0.0036), null, false);
				break;
			case "27":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_ADDITIONAL_ASSESSMENT, new Rate(0), false);
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_FEDERAL_LOAN_INTEREST_ASSESSMENT, new Rate(0), false);
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_WORKFORCE_ENHANCEMENT_FEE, new Rate(0), false);
				break;
			case "28":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSISSIPPI_WORKFORCE_TRAINING_ENHANCEMENT, new Rate(0), false);
				break;
			case "29":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSOURI_AUTOMATION_SURCHARGE, new Rate(0), false);
				break;
			case "30":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MONTANA_ADMINISTRATIVE_FUND_TAX, new Rate(0), false);	//Some Rates are EOR specific
				break;
			case "32":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEVADA_CAREER_ENHANCEMENT_PROGRAM, new Rate(0), false);
				break;
			case "33":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEW_HAMPSHIRE_ADMINISTRATIVE_CONTRIBUTION, new Rate(0), false);
				break;
			case "34":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NJ_HEALTH_CARE_SUBSIDY_FUND, new Rate(0), false);
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NJ_WORKFORCE_SWF, new Rate(0), false);
				break;
			case "36":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEW_YORK_REEMPLOYMENT_FUND, new Rate(0), false);
				break;
			case "40":
				if(localTaxCode.equals("-000-0000-ER_SUTA_SC-057")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.OKLAHOMA_TECHNOLOGY_FUND, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode).multiply(new BigDecimal("0.05"))), false);
				}
				break;
			case "44":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.RHODE_ISLAND_JOB_DEVELOPMENT_FUND, new Rate(0), false);
				break;
			case "45":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_CAROLINA_SUI_ADMIN_CONTINGENCY_ASSESSMENT_TAX, new Rate(0), false);
				break;
			case "46":
				if (localTaxCode.equals("-000-0000-ER_SUTA_SC-033")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_EMPLOYER_INVESTMENT_FEE_TAX, new Rate(0), false);	//Rate is EOR specific
				} else if (localTaxCode.equals("-000-0000-ER_SUTA_SC-044")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_TRUST_FUND_FEE, new Rate(0), false);	//Rate is EOR specific
				} else if (localTaxCode.equals("-000-0000-ER_SUTA_SC-058")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_ADMINISTRATIVE_FEE, new Rate(0), false);	//Rate is Admin Fee
				}
				break;
			case "53":
				if (localTaxCode.equals("-000-0000-ER_SUTA_SC-052")) {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.WASHINGTON_RATE_CLASS_1_40_EMPLOYMENT_ADMIN_FUND, new Rate(0), false);
				} else {
					ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.WASHINGTON_RATE_CLASS_1_THRU_19_EMPLOYMENT_ADMIN_FUND, new Rate(0), false);
				}
				break;
			case "72":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.PUERTO_RICO_SPECIAL_ASSESSMENT_TAX, new Rate(0), false);
				break;
			default:
				break;
		}
	}

	private void loadLocalTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		ArrayList<TaxItem> taxList = ste.getTaxList();
		String localTaxCode = EMPTY_STRING;
		String localCode = EMPTY_STRING;
		String countyCode = EMPTY_STRING;
		String featureCode = EMPTY_STRING;
		String fullLocation = EMPTY_STRING;
		String stateCode = EMPTY_STRING;
		int pos = 0;

		boolean isResident = false;

		boolean isSfoPayrollExpenseTax = false;
		boolean isStLouisPayrollExpenseTax = false;
		boolean isNvMbtGeneralBusinessTax = false;
		boolean isNewarkPayrollTax = false;
		boolean isPittsBurghPayrollExpenseTax = false;
		boolean isScrantonPayrollPreparationTax = false;
		boolean isNyMcmt = false;
		boolean isNjWaterFrontPayrollTax = false;
		int year = 0;
		try {
			year = DateUtil.getYear(gtnData.getPayDate());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getMessage());
		}

		for (TaxItem tax : taxList) {

			stateCode = tax.getUniqueTaxID().substring(0, 2);
			localTaxCode = tax.getUniqueTaxID().substring(2, tax.getUniqueTaxID().length());

			pos = localTaxCode.indexOf("-Res");

			if (pos <= 0) {
				pos = localTaxCode.indexOf("-Non");

				if (pos <= 0) {
					pos = localTaxCode.indexOf("-N/A");
				}
			}


			if (pos > 0) {
				localTaxCode = localTaxCode.substring(0, pos);
			}

			// Check for EHT & POP Taxes
			if (tax.getUniqueTaxID().contains("ER_EHT")) {
				gtnData.setHasHeadTaxes(1);
			} else if (tax.getUniqueTaxID().contains("ER_POP-")) {
				gtnData.setHasPopTaxes(1);
			}


			localCode = localTaxCode.substring(0, findEndOfLocationCode(localTaxCode));
			countyCode = localCode.substring(1, 4);
			featureCode = localCode.substring(5);
			fullLocation = findFullLocationByTaxLocation(gtnData, stateCode, countyCode, featureCode);

			isResident = stateCode.equals(gtnData.getResStateCode());

			if (!tax.getUniqueTaxID().startsWith(TAX_CODE_FEDERAL) && !localTaxCode.startsWith(TAX_CODE_SIT)) {

				if (localTaxCode.startsWith("-000-0000-SDI")) {
					// Employee Disability Insurance (SDI) - will follow SUTA State
					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}

					GtnGrossYtdData cpSdiGrossDto = gtnData.getCurrentPayGrossList().get(stateCode + "-000-0000-SDI-000");

					BigDecimal cpSdiGross = BigDecimal.ZERO;
					if (cpSdiGrossDto != null) {
						cpSdiGross = cpSdiGrossDto.getTaxes();
					}
					//set wages REG when res is CA for SDI tax
					if (gtnData.getResStateCode().equals("06") && isResident && gtnData.getIsNoWorkInResidentState() == 1 && gtnData.getEorId() == 1 && year >= 2020) {
						// SET regular wages for SDI
						if (gtnData.getIsSupplementalPay() == 0) {
							ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.REGULAR, getHours(gtnData.getFedHours()), Money.zero(), Money.zero(), Money.zero(), getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())));
						} else {
							ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.SUPPLEMENTAL, getHours(gtnData.getFedHours()), Money.zero(), Money.zero(), Money.zero(), getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())));
						}
						ste.setSDI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), new Money(cpSdiGross), null, null, gtnData.getIsExemptSdi() == 1);
					}

					if (gtnData.getEorId() == 1) {
						if (!gtnData.getResStateCode().equals("06")) {
							ste.setSDI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), new Money(cpSdiGross), null, null, gtnData.getIsExemptSdi() == 1);
						} else if (year <= 2019) {
							ste.setSDI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), new Money(cpSdiGross), null, null, gtnData.getIsExemptSdi() == 1);
						} else if (year >= 2020 && gtnData.getResStateCode().equals("06") && stateCode.equals("06")) {
							ste.setSDI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), new Money(cpSdiGross), null, null, gtnData.getIsExemptSdi() == 1);
						}
					} else {
						ste.setSDI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), new Money(cpSdiGross), null, null, gtnData.getIsExemptSdi() == 1);
					}

				} else if (localTaxCode.startsWith("-000-0000-ER_SDI")) {
					if (gtnData.getEorId() == 1) {
						if (!gtnData.getResStateCode().equals("06")) {
							loadEmployerSDITaxes(ste, gtnData, stateCode, localTaxCode);
						} else if (year <= 2019) {
							loadEmployerSDITaxes(ste, gtnData, stateCode, localTaxCode);
						} else if (year >= 2020 && gtnData.getResStateCode().equals("06") && gtnData.getIsNoWorkInResidentState() == 0) {
							loadEmployerSDITaxes(ste, gtnData, stateCode, localTaxCode);
						}
					} else {
						loadEmployerSDITaxes(ste, gtnData, stateCode, localTaxCode);
					}
				} else if ((localTaxCode.startsWith("-000-0000-FLI") || (localTaxCode.startsWith("-000-0000-ER_FLI") && stateCode.equals("11")))
						&& (gtnData.getIsFLIProcess() != 2 || stateCode.equals("53") || stateCode.equals("34"))) {
					// Employee Family Leave Insurance (FLI) - will follow SUTA State

					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}
					if (!(stateCode.equals("23") || stateCode.equals("10") || stateCode.equals("27"))) {
						ste.setFLI(stateCode + DEFAULT_TAX_CODE,
								getMoney(ytdStateTaxAmount),
								null,
								null,
								gtnData.getIsExemptSdi() == 1);
					}

				} else if (localTaxCode.startsWith("-000-0000-WC")) {
					// Employee Workers Compensation (WC)

					ste.setWorkersComp(stateCode + DEFAULT_TAX_CODE,
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							false);

				} else if (localTaxCode.startsWith("-000-0000-ER_EHT")) {
					// Employer Head Tax (EHT)
					ste.setWorkersComp(stateCode + DEFAULT_TAX_CODE,
							Money.zero(),
							Money.zero(),
							Money.zero(),
							Money.zero(),
							false);
				} else if (localTaxCode.startsWith("-000-0000-SUI")) {
					// Employee SUI
					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}
					if (gtnData.getEorId() == 1) {
						if (!gtnData.getResStateCode().equals("06")) {
							ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), null, null, false);
						} else if (year <= 2019) {
							ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), null, null, false);
						} else if (year >= 2020 && gtnData.getResStateCode().equals("06") && stateCode.equals("06")) {
							ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), null, null, false);
						}
					} else {
						ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), null, null, false);
					}

				} else if (localTaxCode.startsWith("-000-0000-ER_SUTA_SC")) {
					//Employer SUI Surcharge - will follow SUTA State
					loadSutaSurChargeTaxes(ste, gtnData, stateCode, localTaxCode);
				} else if (localTaxCode.startsWith("-000-0000-ER_SUTA") && gtnData.getResStateCode().equals("06") && isResident && gtnData.getEorId() == 1 && year >= 2020) {
					// set wages SUTA Gross when res is CA for SUTA tax
					GtnGrossYtdData ytdSutaGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-ER_SUTA-000");

					BigDecimal ytdSutaGross = BigDecimal.ZERO;
					if (ytdSutaGrossDto != null) {
						ytdSutaGross = ytdSutaGrossDto.getCalculatedOn();
					}
					// Load SUTA wages for regular pay
					ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.SUTA_GROSS_WAGES, getHours(gtnData.getFedHours()), getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).subtract(gtnData.getCaSDIExemptWages())), Money.zero(), Money.zero(), getMoney(ytdSutaGross));
					ste.setUnemploymentExt(stateCode  + DEFAULT_TAX_CODE, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), Money.zero(), gtnData.getIsExemptSuta() == 1);
				} else if (gtnData.getIsExemptSuta() == 0
						&& (!localCode.startsWith(DEFAULT_TAX_CODE) || localTaxCode.contains("ER_TRANS")
						|| localTaxCode.contains("ER_EHT-") || localTaxCode.contains("ER_POP-"))) {
					// TODO: Load Local Parameters

					if (localTaxCode.contains("ER_EHT-")) {
						// Employer head count
						// BigDecimal wages = GtnServiceHelper.findWages(stateCode, countyCode, featureCode, gtnData.getLocationGrossDetails()).setScale(2, RoundingMode.HALF_UP);

						if ((stateCode.equals("08")  // COLORADO
								|| stateCode.equals("10")
								|| stateCode.equals("17"))
								&& GtnServiceHelper.getMtdTaxes(gtnData, stateCode + localTaxCode).compareTo(BigDecimal.ZERO) == 0) {
							// Monthly Limit
							ste.setHeadTax(fullLocation, 1, false);

						} else if ((stateCode.equals("35") || stateCode.equals("50")) && GtnServiceHelper.getQtdTaxes(gtnData, localTaxCode).compareTo(BigDecimal.ZERO) == 0) {
							// Quarterly Limit
							ste.setHeadTax(fullLocation, 1, false);
						}

					} else if (localTaxCode.contains("-000-0000-ER_TRANS")) {
						// Transit Tax
						String transitCode = GtnServiceHelper.getTransitCode(gtnData, stateCode, countyCode, featureCode);

						if (StringUtils.isNotBlank(transitCode))  {
							ste.setTransitTax(GtnServiceHelper.getTransitCodeLocationCode(gtnData, stateCode, transitCode), TransitTaxType.matchEnumVal(Integer.parseInt(transitCode)), false);
						}
					} else if (localTaxCode.contains("ER_POP-")) {

						// get state taxable wages;

						BigDecimal popWages = GtnServiceHelper.findWages(stateCode, countyCode, featureCode, gtnData.getLocationGrossDetails(), 0).setScale(2, RoundingMode.HALF_UP);

						// Pop taxes will be calculated on total employer payroll. So hard coding big amount and later we will be recalculating based on state taxable wages.
						if (stateCode.equals("32")) {
							popWages = popWages.add(new BigDecimal(62500));
						} else if (!stateCode.equals("53") && !stateCode.equals("36")) {
							popWages = popWages.add(new BigDecimal(1000000));
						}

						if (fullLocation.substring(0, 2).equals("36")) {
							// NY

							if (tax.getUniqueTaxID().equals("36-000-0000-ER_POP-008")) {

                                if (gtnData.getCalculatedTaxList() != null &&
                                        gtnData.getCalculatedTaxList()
                                                .stream()
                                                .anyMatch(taxes -> "36-000-0000-ER_POP-008".equals(taxes.getTaxId()) ||
																	"36-000-0000-ER_POP-008-Zone_2".equals(taxes.getTaxId()))) {

                                    isNyMcmt = true;
                                }
								if (!isNyMcmt) {
									String mcmtLocation = GtnServiceHelper.getErPopMcMtLocation(gtnData, stateCode);
									if (StringUtils.isNotBlank(mcmtLocation)) {
										ste.setJurisdictionData("36-000-0000-ER_POP-008",
												mcmtLocation,
												false,
												false,
												Money.zero(),
												Money.zero(),
												Money.zero(),
												Money.zero(),
												Money.zero(),
												JurisdictionRounding.DEFAULT,
												false,
												false,
												new Rate(0.0),
												Money.zero(),
												new Rate(0.0),
												Money.zero());

										ZoneWagesDto wages  = GtnServiceHelper.getErPopMcMtZone(gtnData, "36");
										BigDecimal zone1 = wages.getZone1Wages();
										BigDecimal zone2 = wages.getZone2Wages();

										ste.setJurisdictionMiscellaneousParms("36-000-0000-ER_POP-008", "TOTAL_ZONE_1_WAGES", new Money(zone1));
										ste.setJurisdictionMiscellaneousParms("36-000-0000-ER_POP-008", "TOTAL_ZONE_2_WAGES", new Money(zone2));
										//ste.setPercentTotalPayrollTax(mcmtLocation, PercentOfPayrollTax.NEW_YORK_MCTMT, new Money(popWages), false, Money.zero());
										isNyMcmt = true;
									}

								}
							}
						} else if (stateCode.equals("34")) {
							// NJ
							if (tax.getUniqueTaxID().equals("34-000-878762-ER_POP-007")) {
								if (!isNewarkPayrollTax) {
									ste.setPercentTotalPayrollTax(GtnServiceHelper.getErPopLocation(gtnData, stateCode, fullLocation, false), PercentOfPayrollTax.NEWARK_PAYROLL_TAX, new Money(popWages), false, Money.zero());
									isNewarkPayrollTax = true;
								}
							} else if (tax.getUniqueTaxID().equals("34-000-0000-ER_POP-001")) {
								if (!isNjWaterFrontPayrollTax) {
									ste.setPercentTotalPayrollTax(gtnData.getResLocationCode(), PercentOfPayrollTax.NJ_NY_WATERFRONT_TAX, new Money(popWages), false, Money.zero());
									isNjWaterFrontPayrollTax = true;
								}
							}
						} else if (stateCode.equals("06")) {
							// CA
							if (!isSfoPayrollExpenseTax) {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.SAN_FRANCISCO_PAYROLL_EXPENSE_TAX, new Money(popWages), false, Money.zero());
								isSfoPayrollExpenseTax = true;
							}
						} else if (stateCode.equals("29")) {
							// St Louis
							if (!isStLouisPayrollExpenseTax) {
								ste.setPercentTotalPayrollTax(GtnServiceHelper.getErPopLocation(gtnData, stateCode, fullLocation, false), PercentOfPayrollTax.ST_LOUIS_PAYROLL_EXPENSE_TAX, new Money(popWages), false, Money.zero());
								isStLouisPayrollExpenseTax = true;
							}
						} else if (stateCode.equals("32")) {
							// Nevada
							if (!isNvMbtGeneralBusinessTax && tax.getUniqueTaxID().equals("34-000-878762-ER_POP-007")) {
								if ((StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00"))
										|| gtnData.getIsSuiResState() == 1 || gtnData.getIsForceSuiOnRes() == 1) {
									popWages = gtnData.getFedWages();
								}
								popWages = gtnData.getFedWages();
								ste.setPercentTotalPayrollTax("32-000-0000", PercentOfPayrollTax.NEVADA_MBT_GENERAL_BUSINESS_TAX, new Money(popWages), false, Money.zero());
								isNvMbtGeneralBusinessTax = true;
							}
						} else if (stateCode.equals("42")) {
							if (!isScrantonPayrollPreparationTax && tax.getUniqueTaxID().equals("42-000-1213652-ER_POP-011")) {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.SCRANTON_PAYROLL_PREPARATION_TAX, new Money(popWages), false, Money.zero());
								isScrantonPayrollPreparationTax = true;
							}
							if(!isPittsBurghPayrollExpenseTax) {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.PITTSBURGH_PAYROLL_TAX, new Money(popWages), false, Money.zero());
								isPittsBurghPayrollExpenseTax = true;
							}

						}

					} else if (localTaxCode.contains("CITY")) {
						// City Taxes
						if (!fullLocation.substring(0, 2).equals("08")) {

							if (fullLocation.substring(0, 2).equals("36")) {
								if (gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) == 0) {
									ste.setCalculationMethod(gtnData.getResLocationCode(), CalcMethod.ANNUALIZED, CalcMethod.NONE);
								} else {
									ste.setCalculationMethod(gtnData.getResLocationCode(), CalcMethod.ANNUALIZED, CalcMethod.FLAT);
								}
								ste.setNexus(gtnData.getResLocationCode(), true);
								ste.setCityParameters(gtnData.getResLocationCode(), false, true, 0, new Money(0.0));
							} else if (fullLocation.substring(0, 2).equals("26")) {
								// Michigan
								if (gtnData.getApplicableTaxList().containsKey(tax.getUniqueTaxID())) {
									boolean isResidentLocal = getLocationCodeForCityTax(gtnData, fullLocation).equals(gtnData.getResLocationCode());
									ste.setCityParameters(getLocationCodeForCityTax(gtnData, fullLocation), false, isResidentLocal, gtnData.getTotalExemptForDetroit(), new Money(0.0));
								}
							} else {
								boolean isResidentLocal = getLocationCodeForCityTax(gtnData, fullLocation).equals(gtnData.getResLocationCode());
								ste.setCityParameters(getLocationCodeForCityTax(gtnData, fullLocation), false, isResidentLocal, 0, new Money(0.0));
							}
						}

					} else if (localTaxCode.contains("CNTY")) {
						// County Taxes
						ste.setCountyParameters(getCountynCodeForCountyTax(gtnData, fullLocation),
								false, 			// Is Exempt
								stateCode.equals(gtnData.getResStateCode()));	// Is Resident
					} else {
						if (fullLocation.substring(0, 2).equals("21")) {
							isResident = fullLocation.substring(0, 6).equals(gtnData.getResLocationCode().substring(0, 6));
							Map<String, GtnGrossYtdData> currentPayGrossList = gtnData.getCurrentPayGrossList();

							BigDecimal currentTaxes = BigDecimal.ZERO;

							if (currentPayGrossList != null && currentPayGrossList.containsKey(stateCode + localTaxCode)) {
								currentTaxes  = currentPayGrossList.get(stateCode + localTaxCode).getTaxes();
							}
							ste.setCityParameters(fullLocation, false, isResident, 0, new Money(currentTaxes));

							Map<String, GtnGrossYtdData> ytdTaxesMap  = gtnData.getYtdStateTaxGross();

							BigDecimal ytdTaxAmount = BigDecimal.ZERO;

							if (ytdTaxesMap != null && ytdTaxesMap.containsKey(stateCode + localTaxCode)) {
								ytdTaxAmount = ytdTaxesMap.get(stateCode + localTaxCode).getTaxable();
							}

							ste.setKYCountyParameters(fullLocation, CountyTax.KY_MENTAL_HEALTH,
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));

							ste.setKYCountyParameters(fullLocation, CountyTax.KY_OLF,
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));

							ste.setKYCountyParameters(fullLocation, CountyTax.KY_OLTS,
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));

							ste.setKYCountyParameters(fullLocation, CountyTax.KY_SENIOR_CITIZEN,
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));

							ste.setKYCountyParameters(fullLocation, CountyTax.KY_TRANSIT,
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));
						}
					}
				}

			}

		}
	}

	private void loadEmployerSDITaxes(STEPayrollCalculator ste, GtnGrossData gtnData, String stateCode, String localTaxCode) throws STEException {
		// Employer Disability Insurance (SDI) - will follow SUTA State
		GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
		BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
		if (ytdStateGrossDto != null) {
			ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
		}

		if (stateCode.equals("34")) {
			ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
					SDITaxType.NEW_JERSEY_SDI,
					new Rate(0.005),
					Money.zero(), getMoney(ytdStateTaxAmount),
					gtnData.getIsExemptSdi() == 1);
		} else if (stateCode.equals("72")) {
			ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE,
					SDITaxType.PUERTO_RICO_SDI,
					new Rate(0.00),
					Money.zero(), getMoney(ytdStateTaxAmount),
					gtnData.getIsExemptSdi() == 1);
		}
	}

	private int getAnnualPeriods(String payFrequency) {

		if ("D".equals(payFrequency)) {
			return 260;
		} else if ("W".equals(payFrequency)) {
			return 52;
		}  else if ("BW".equals(payFrequency)) {
			return 26;
		} else if ("SM".equals(payFrequency)) {
			return 24;
		} else if ("M".equals(payFrequency)) {
			return 12;
		} else if ("Q".equals(payFrequency)) {
			return 4;
		} else if ("SA".equals(payFrequency)) {
			return 2;
		} else if ("A".equals(payFrequency)) {
			return 1;
		}

		return 1;
	}

	private Money getMoney(BigDecimal value) {
		Money moneyAmt = null;
		try {
			if (value != null) {
				moneyAmt = new Money(value);
			}
		} catch (Exception e) {
			moneyAmt = new Money(BigDecimal.ZERO);
		}
		return moneyAmt;

	}

	private boolean hasExemptW4Swt(GtnGrossData gtnData, final String stateCode) {
		return gtnData.getExemptW4Swt().containsKey(stateCode) && gtnData.getExemptW4Swt().get(stateCode);
	}

	private boolean hasStateNonResCertificate(GtnGrossData gtnData, final String stateCode) {
		return gtnData.getStateNonResCertificate().containsKey(stateCode) && gtnData.getStateNonResCertificate().get(stateCode);
	}

	private Money getStateAdditinalWh(GtnGrossData gtnData, final String stateCode) {
		if (gtnData.getAdditionalSwtWh().containsKey(stateCode)) {
			return new Money(gtnData.getAdditionalSwtWh().get(stateCode));
		}
		return Money.zero();
	}

	private Money getYtdStateTaxable(GtnGrossData gtnData, final String locationCode) {
		GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(locationCode);
		if (ytdStateGrossDto != null) {
			BigDecimal ytdStateGross = ytdStateGrossDto.getTaxable();
			return new Money(ytdStateGross);
		}

		return Money.zero();
	}

	private Hours getHours(BigDecimal value) {
		Hours hours = null;
		try {
			if (value != null) {
				hours = new Hours(value);
			}
		} catch (Exception e) {
			hours = new Hours(BigDecimal.ZERO);
		}
		return hours;

	}

	int findEndOfLocationCode(String location) {
		int i = 1;
		for (int j = 0; j < location.length(); j++) {
			if ((location.substring(j, j + 1).compareTo("A") >= 0)
					&& (location.substring(j, j + 1).compareTo("Z") <= 0)) {
				return j - 1;
			}
		}
		return i;
	}

	public boolean isSwtState(String stateCode) {
		if (stateCode.equals("02") 		//Alaska
				|| stateCode.equals("12") 		//Florida
				|| stateCode.equals("32") 		//Nevada
				|| stateCode.equals("33") 		//New Hampshire
				|| stateCode.equals("46") 		//South Dakota
				|| stateCode.equals("47") 		//Tennessee
				|| stateCode.equals("48") 		//Texas
				|| stateCode.equals("53") 		//Washington
				|| stateCode.equals("56")) {	//Wyoming
			return false;
		}
		return true;
	}

	public String findFullLocationByTaxLocation(GtnGrossData gtnData, String state, final String county, final String feature) {

		List<GtnGrossDataDetail> locationList  = gtnData.getLocationGrossDetails();

		if (locationList != null && !locationList.isEmpty()) {
			for (GtnGrossDataDetail locationDto : locationList) {
				if (locationDto.getLocationCode().substring(0, 2).equals(state)
						&& locationDto.getLocationCode().substring(3, 6).equals(county)
						&& locationDto.getLocationCode().substring(7).equals(feature)) {
					// Tax found
					return locationDto.getLocationCode();
				}
			}

			for (GtnGrossDataDetail locationDto : locationList) {
				if (locationDto.getLocationCode().substring(0, 2).equals(state)
						&& locationDto.getLocationCode().substring(7).equals(feature)) {
					// Tax found
					return locationDto.getLocationCode();
				}
			}

			for (GtnGrossDataDetail locationDto : locationList) {
				if (locationDto.getLocationCode().substring(0, 2).equals(state)
						&& locationDto.getLocationCode().substring(3, 6).equals(county)) {
					// Tax found
					return locationDto.getLocationCode();
				}
			}
		}
		return state + "-" + county + "-" + feature;
	}

	public BigDecimal getRateFcr(GtnGrossData gtnData, String state) {

		List<GtnFcrData> fcrList = gtnData.getFcrList();
		for (GtnFcrData gtnFcrData : fcrList) {
			if (state.equals(gtnFcrData.getState())) {
				return gtnFcrData.getRateFCR();
			}
		}

		return BigDecimal.ZERO;

	}

	private String getLocationCodeForCityTax(GtnGrossData gtnData, String locationCode) {

		if (gtnData.getResStateCode().equals(locationCode.substring(0, 2))
				&& gtnData.getResLocationCode().replaceAll(HYPHEN, EMPTY_STRING).substring(5).equals(locationCode.substring(5))) {
			return gtnData.getResLocationCode();
		}

		List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
		for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
			if (locationCode.substring(0, 2).equals(locationGrossDetail.getLocationCode().substring(0,  2))
					&& locationCode.substring(5).equals(locationGrossDetail.getLocationCode().replaceAll(HYPHEN, EMPTY_STRING).substring(5))) {
				return locationGrossDetail.getLocationCode();
			}
		}

		return locationCode;
	}

	private String getCountynCodeForCountyTax(GtnGrossData gtnData, String locationCode) {

		if (gtnData.getResStateCode().equals(locationCode.substring(0, 2))
				&& gtnData.getResLocationCode().replaceAll(HYPHEN, EMPTY_STRING).substring(2, 5).equals(locationCode.substring(2, 5))) {
			return gtnData.getResLocationCode();
		}

		List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
		for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
			if (locationCode.substring(0, 2).equals(locationGrossDetail.getLocationCode().substring(0,  2))
					&& locationCode.substring(2, 5).equals(locationGrossDetail.getLocationCode().replaceAll(HYPHEN, EMPTY_STRING).substring(2, 5))) {
				return locationGrossDetail.getLocationCode();
			}
		}

		return locationCode;
	}

	private BigDecimal calculateDeductionResGross(GtnCalculatedTaxData residentStateTax, GtnGrossData gtnData) {
		BigDecimal partialDeductionAmount = BigDecimal.ZERO;
		if (gtnData.getDeductionList().size() > 0) {
			Map<com.symmetry.ste.BenefitType, BigDecimal> preTaxDeductions = new HashMap<com.symmetry.ste.BenefitType, BigDecimal>();
			BigDecimal flat = BigDecimal.ZERO;
			for (GtnDeductionDto deductionDto : gtnData.getDeductionList()) {
				if (deductionDto.getPayPeriod().equals(EMPTY_STRING + gtnData.getWorkPeriod()) && deductionDto.getIsNotTaken() == 0 && deductionDto.getCalculatedDeduction().compareTo(BigDecimal.ZERO) != 0 && deductionDto.getIsPreTax() == 1) {
					// Always calculate dollar amount and enter as Flat, always set Percentage to zero
					if (preTaxDeductions.containsKey(deductionDto.getDeductionType())) {
						flat = preTaxDeductions.get(deductionDto.getDeductionType());
					}
					flat = flat.add(deductionDto.getCalculatedDeduction());
					preTaxDeductions.put(deductionDto.getDeductionType(), flat);
				}
			}
			BigDecimal dcStateWages = BigDecimal.ZERO;
			for (GtnStateGrossDataDetails stateGrossDetail : gtnData.getStateGrossDetails()) {
				if (!gtnData.getResStateCode().equals(stateGrossDetail.getStateCode()) && "11".equals(stateGrossDetail.getStateCode())) {
					dcStateWages = stateGrossDetail.getStateWages();
					break;
				}
			}
			if (gtnData.getFedWages().add(gtnData.getFedSupplementalWages()).compareTo(BigDecimal.ZERO) != 0) {
				BigDecimal taxableWagesForDeduction = gtnData.getFedWages().add(gtnData.getFedSupplementalWages());
				if (taxableWagesForDeduction.subtract(dcStateWages).compareTo(BigDecimal.ZERO) != 0) {
					taxableWagesForDeduction = taxableWagesForDeduction.subtract(dcStateWages);
				}
				if (taxableWagesForDeduction.subtract(gtnData.getTotalNonTaxableStateWages()).compareTo(BigDecimal.ZERO) != 0) {
					taxableWagesForDeduction = taxableWagesForDeduction.subtract(gtnData.getTotalNonTaxableStateWages());
				}
				partialDeductionAmount = residentStateTax.getTaxGrossWages().multiply(flat)
						.divide(taxableWagesForDeduction, 2, RoundingMode.HALF_UP).setScale(2, RoundingMode.HALF_UP);
			}
		}
		BigDecimal correctDeductionGross = residentStateTax.getTaxGrossWages().subtract(partialDeductionAmount);
		return correctDeductionGross;
	}

	public BigDecimal getRateFcrBCR (GtnGrossData gtnData, String state) {
		List<GtnFcrBCRData> fcrBCRList = gtnData.getFcrBCRList();
		for (GtnFcrBCRData gtnFcrBCRData : fcrBCRList) {
			if (state.equals(gtnFcrBCRData.getState())) {
				return gtnFcrBCRData.getRateFcrBCR();
			}
		}
		return BigDecimal.ZERO;
	}
}