package com.capspay.service.symmetry.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.symmetry.PayCalcDAO;
import com.capspay.dao.symmetry.TaxIdLIstDAO;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.dto.symmetry.CurrencyExchangeRateDTO;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;
import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;
import com.capspay.model.eor.EorTax;
import com.capspay.model.symmetry.JurisdictionData;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.symmetry.PayCalcService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.GtnConstants;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.temporal.WeekFields;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;

@Service(value = "PayCalcService")
@RestController
@PropertySource("file:///var/capspay/login.properties")
public class PayCalcServiceImpl implements PayCalcService {
    private static final Logger logger = LoggerFactory.getLogger(PayCalcServiceImpl.class);
    @Autowired
    Environment environment;

    @Autowired
    PayCalcService payCalcService;

    @Autowired
    TaxIdLIstDAO taxIdListDAO;

    @Autowired
    PayCalcDAO payCalcDAO;

    @Autowired
    GtnCalculationDao gtnCalculationDao;

    @Autowired
    GtnCalculationService gtnCalculationService;

    @Autowired
    CommonDao commonDao;

    public Boolean calculateCanadaTaxes(Long invGrpId, Integer userId) {
        List<TaxableGrossDto> taxableGrossList = new ArrayList<>();
        Boolean returnStatus = false;
        try {
            commonDao.saveAPILog("calculateCanadaTaxes", "Started Calculating Canada taxes", "For Invoice Group" + invGrpId, userId + "");

            List<PayCalcGrossWagesDTO> grossList = payCalcDAO.getCanadaTaxableGrossList(invGrpId);
            BigDecimal exchangeRate = BigDecimal.ONE;
            if (grossList != null && grossList.size()>0) {

                Long previousEmpId = null;
                PayCalcRequestDto payCalcRequestDto = new PayCalcRequestDto();
                List<PayCalcRequestDto.PayCalc> payCalcList = new ArrayList<>();

                List<JurisdictionData> fedaralJurisdictionList = taxIdListDAO.getJurisdictionData(GtnConstants.CANADA_FEDERAL_TAX_ID);

                if(fedaralJurisdictionList == null || fedaralJurisdictionList.size() == 0){
                    logger.error("No Jurisdiction Data found for the Federal Tax Type : " + GtnConstants.CANADA_FEDERAL_TAX_ID);
                    commonDao.saveAPILog("calculateCanadaTaxes", "No Jurisdiction Data found for the Federal Tax Type", "No Jurisdiction Data found for the Federal Tax Type : " + GtnConstants.CANADA_FEDERAL_TAX_ID, userId + "");
                    gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation", ApplicationConstants.ERROR,  userId, "The jurisdiction data for Canada is not available for Federal Tax Type");
                    return false;
                }

                CurrencyExchangeRateDTO currencyExchangeRateDTO = payCalcDAO.getCurrencyExchangeRate("CAN");

                exchangeRate = currencyExchangeRateDTO != null ? currencyExchangeRateDTO.getExchangeRate() : BigDecimal.ONE;

                for (PayCalcGrossWagesDTO grossRow : grossList) {
                    if (grossRow != null && "CA".equalsIgnoreCase(grossRow.getCountry())) {

                       /* CanadaTaxItem canadaTaxItem = taxIdListDAO.getCanadaTaxItems(grossRow.getTaxType());*/

                        List<JurisdictionData> jurisdictionDataList = new ArrayList<>();
                        jurisdictionDataList.addAll(taxIdListDAO.getJurisdictionData(grossRow.getTaxType()));
                        if(jurisdictionDataList == null || jurisdictionDataList.size() == 0){
                            logger.error("No Jurisdiction Data found for the Tax Type : " + grossRow.getTaxType());
                            commonDao.saveAPILog("calculateCanadaTaxes", "No Jurisdiction Data found for the Tax Type", "No Jurisdiction Data found for the Tax Type : " + grossRow.getTaxType(), userId + "");
                            gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation", ApplicationConstants.ERROR,  userId, "The jurisdiction data for Canada is not available for this province: " + grossRow.getState());
                            return false;
                        }

                        PayCalcRequestDto.PayCalc payCalc;
                        if (!Objects.equals(previousEmpId, grossRow.getEmployeeId())) {
                            previousEmpId = grossRow.getEmployeeId();
                            payCalc = new PayCalcRequestDto.PayCalc();
                            payCalc.setEmployeeID(String.valueOf(encodeEmployeeId(grossRow.getEmployeeId())));

                            PayCalcRequestDto.PayrollRunParameters payrollRunParameters = new PayCalcRequestDto.PayrollRunParameters();
                            LocalDate payDate = LocalDate.parse(grossRow.getPayDate());
                            switch (grossRow.getPayFrequency()) {
                                case GtnConstants.PAY_FREQUENCY_WEEKLY:
                                    payrollRunParameters.setPayPeriodsPerYear(52);
                                    payrollRunParameters.setPayPeriodNumber(payDate.get(WeekFields.ISO.weekOfYear()));
                                    break;
                                case GtnConstants.PAY_FREQUENCY_BIWEEKLY:
                                    payrollRunParameters.setPayPeriodsPerYear(26);
                                    int dayOfWeekValue = payDate.getDayOfWeek().getValue(); // 1 (Monday) to 7 (Sunday)
                                    int startOfWeek = payDate.minusDays(dayOfWeekValue - 1).getDayOfYear();
                                    int weekOfYear = (payDate.getDayOfYear() - startOfWeek) / 14 + 1;
                                    payrollRunParameters.setPayPeriodNumber(weekOfYear);
                                    break;
                                case GtnConstants.PAY_FREQUENCY_MONTHLY:
                                    payrollRunParameters.setPayPeriodsPerYear(12);
                                    payrollRunParameters.setPayPeriodNumber(payDate.getMonthValue());
                                    break;
                                case GtnConstants.PAY_FREQUENCY_SEMI_MONTHLY:
                                    payrollRunParameters.setPayPeriodsPerYear(24);
                                    int dayOfMonth = payDate.getDayOfMonth();
                                    if (dayOfMonth <= 15) {
                                        payrollRunParameters.setPayPeriodNumber((payDate.getMonthValue() - 1) * 2 + 1);
                                    } else {
                                        payrollRunParameters.setPayPeriodNumber((payDate.getMonthValue() - 1) * 2 + 2);
                                    }
                                    break;
                                case GtnConstants.PAY_FREQUENCY_QUERTERLY:
                                    payrollRunParameters.setPayPeriodsPerYear(4);
                                    payrollRunParameters.setPayPeriodNumber((payDate.getMonthValue() - 1) / 3 + 1);
                                    break;
                                case GtnConstants.PAY_FREQUENCY_DAY:
                                    payrollRunParameters.setPayPeriodsPerYear(365); // Number of days in a year
                                    payrollRunParameters.setPayPeriodNumber(payDate.getDayOfYear());
                                    break;
                                case GtnConstants.PAY_FREQUENCY_ANNUALLY:
                                    payrollRunParameters.setPayPeriodsPerYear(1); // One period per year
                                    payrollRunParameters.setPayPeriodNumber(1); // Always 1
                                    break;
                                case GtnConstants.PAY_FREQUENCY_SEMI_ANNUALLY:
                                    payrollRunParameters.setPayPeriodsPerYear(2); // Two periods per year
                                    payrollRunParameters.setPayPeriodNumber((payDate.getMonthValue() - 1) / 6 + 1);
                                    break;
                                default:
                                    payrollRunParameters.setPayPeriodsPerYear(52);
                                    payrollRunParameters.setPayPeriodNumber(payDate.get(WeekFields.ISO.weekOfYear()));
                            }
                            payrollRunParameters.setPayDate(grossRow.getPayDate());
                            payCalc.setPayrollRunParameters(payrollRunParameters);

                            ArrayList<PayCalcRequestDto.Wage> wages = new ArrayList<>();
                            PayCalcRequestDto.Wage wage1 = new PayCalcRequestDto.Wage();
                            wage1.setLocationCode(GtnConstants.CANADA_FEDERAL_LOC_CODE);
                            wage1.setWageType("Regular");
                            wage1.setCalcMethodRegularWages(GtnConstants.ANNUALIZED);
                            wage1.setCalcMethodSupplementalWages("None");
                            wage1.setHasNexus(false);
                            wage1.setHours(grossRow.getHours());
                            wage1.setGrossWages(grossRow.getGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wage1.setMtdWages(grossRow.getMonthlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wage1.setQtdWages(grossRow.getQuarterlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wage1.setYtdWages(grossRow.getYearlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wages.add(wage1);

                            //For CanadaTaXItem
                            PayCalcRequestDto.Wage wage = new PayCalcRequestDto.Wage();
                            wage.setLocationCode(grossRow.getLocationCode());
                            wage.setWageType(grossRow.getWageType());
                            wage.setCalcMethodRegularWages(GtnConstants.ANNUALIZED);
                            wage.setCalcMethodSupplementalWages("None");
                            wage.setHasNexus(false);
                            wage.setHours(grossRow.getHours());
                            wage.setGrossWages(grossRow.getGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wage.setMtdWages(grossRow.getMonthlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wage.setQtdWages(grossRow.getQuarterlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wage.setYtdWages(grossRow.getYearlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            wages.add(wage);
                            payCalc.setWages(wages);

                            PayCalcRequestDto.TaxJurisdictionParm taxParm1 = new PayCalcRequestDto.TaxJurisdictionParm();
                            taxParm1.setUniqueTaxID(GtnConstants.CANADA_FEDERAL_TAX_ID);
                            taxParm1.setLocationCode(GtnConstants.CANADA_FEDERAL_LOC_CODE);
                            taxParm1.setExempt(false);
                            taxParm1.setResident(false);
                            taxParm1.setPeriodWH(0);
                            taxParm1.setMtdWH(0);
                            taxParm1.setQtdWH(0);
                            taxParm1.setYtdWH(0);
                            taxParm1.setRoundResult("No");
                            taxParm1.setAutoAdjust(false);
                            taxParm1.setOverrideRate(0);
                            taxParm1.setOverrideWageBase(0);
                            taxParm1.setHasNonResCertificate(false);

                            ArrayList<PayCalcRequestDto.MiscParameter> miscParameters1 = new ArrayList<>();
                            for (JurisdictionData federalJurisdiction : fedaralJurisdictionList) {
                                PayCalcRequestDto.MiscParameter miscParam1 = new PayCalcRequestDto.MiscParameter();
                                miscParam1.setParmName(federalJurisdiction.getParameterName());
                                miscParam1.setParmValue(federalJurisdiction.getDefaultValue());
                                miscParameters1.add(miscParam1);
                            }

                            taxParm1.setMiscParameters(miscParameters1);

                            ArrayList<PayCalcRequestDto.TaxJurisdictionParm> taxJurisdictionParms = new ArrayList<>();
                            taxJurisdictionParms.add(taxParm1);

                            //For CanadaTaXItem
                            PayCalcRequestDto.TaxJurisdictionParm taxParm = new PayCalcRequestDto.TaxJurisdictionParm();
                            taxParm.setUniqueTaxID(grossRow.getTaxType());
                            taxParm.setLocationCode(grossRow.getLocationCode());
                            taxParm.setExempt(false);
                            taxParm.setResident(false);
                            taxParm.setPeriodWH(0);
                            taxParm.setMtdWH(0);
                            taxParm.setQtdWH(0);
                            taxParm.setYtdWH(0);
                            taxParm.setRoundResult("No");
                            taxParm.setAutoAdjust(false);
                            taxParm.setOverrideRate(0);
                            taxParm.setOverrideWageBase(0);
                            taxParm.setHasNonResCertificate(false);

                            ArrayList<PayCalcRequestDto.MiscParameter> miscParameters = new ArrayList<>();
                            for (JurisdictionData jurisdictionData : jurisdictionDataList) {
                                PayCalcRequestDto.MiscParameter miscParam2 = new PayCalcRequestDto.MiscParameter();
                                miscParam2.setParmName(jurisdictionData.getParameterName());
                                miscParam2.setParmValue(jurisdictionData.getDefaultValue());
                                miscParameters.add(miscParam2);
                            }
                            taxParm.setMiscParameters(miscParameters);
                            taxJurisdictionParms.add(taxParm);

                            payCalc.setTaxJurisdictionParms(taxJurisdictionParms);
                            payCalcList.add(payCalc);
                        } else {
                            payCalc = payCalcList.get(payCalcList.size() - 1);

                            //For CanadaTaXItem
                            PayCalcRequestDto.Wage wage = new PayCalcRequestDto.Wage();
                            wage.setLocationCode(grossRow.getLocationCode());
                            wage.setWageType(grossRow.getWageType());
                            wage.setCalcMethodRegularWages(GtnConstants.ANNUALIZED);
                            wage.setCalcMethodSupplementalWages("None");
                            wage.setHasNexus(false);
                            wage.setHours(grossRow.getHours());
                            payCalc.getWages().get(0).setHours(payCalc.getWages().get(0).getHours().add(grossRow.getHours())); // Add hours to Federal wage
                            wage.setGrossWages(grossRow.getGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            payCalc.getWages().get(0).setGrossWages(payCalc.getWages().get(0).getGrossWages().add(grossRow.getGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP))); // Add gross wages to Federal wage
                            wage.setMtdWages(grossRow.getMonthlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            payCalc.getWages().get(0).setMtdWages(payCalc.getWages().get(0).getMtdWages().add(grossRow.getMonthlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP))); // Add Monthly wages to Federal wage
                            wage.setQtdWages(grossRow.getQuarterlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            payCalc.getWages().get(0).setQtdWages(payCalc.getWages().get(0).getQtdWages().add(grossRow.getQuarterlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP))); // Add Quarterly wages to Federal wage
                            wage.setYtdWages(grossRow.getYearlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP));
                            payCalc.getWages().get(0).setYtdWages(payCalc.getWages().get(0).getYtdWages().add(grossRow.getYearlyGrossWages().divide(exchangeRate, 2, BigDecimal.ROUND_HALF_UP))); // Add Yearly wages to Federal wage
                            payCalc.getWages().add(wage);

                            //For CanadaTaXItem
                            PayCalcRequestDto.TaxJurisdictionParm taxParm = new PayCalcRequestDto.TaxJurisdictionParm();
                            taxParm.setUniqueTaxID(grossRow.getTaxType());
                            taxParm.setLocationCode(grossRow.getLocationCode());
                            taxParm.setExempt(false);
                            taxParm.setResident(false);
                            taxParm.setPeriodWH(0);
                            taxParm.setMtdWH(0);
                            taxParm.setQtdWH(0);
                            taxParm.setYtdWH(0);
                            taxParm.setRoundResult("No");
                            taxParm.setAutoAdjust(false);
                            taxParm.setOverrideRate(0);
                            taxParm.setOverrideWageBase(0);
                            taxParm.setHasNonResCertificate(false);

                            ArrayList<PayCalcRequestDto.MiscParameter> miscParameters = new ArrayList<>();
                            for (JurisdictionData jurisdictionData : jurisdictionDataList) {
                                PayCalcRequestDto.MiscParameter miscParam2 = new PayCalcRequestDto.MiscParameter();
                                miscParam2.setParmName(jurisdictionData.getParameterName());
                                miscParam2.setParmValue(jurisdictionData.getDefaultValue());
                                miscParameters.add(miscParam2);
                            }
                            taxParm.setMiscParameters(miscParameters);

                            payCalc.getTaxJurisdictionParms().add(taxParm);
                            payCalcList.remove(payCalcList.size() - 1);  // removing the last element which will be duplicate and adding the updated one
                            payCalcList.add(payCalc);
                        }
                    }
                }
                payCalcRequestDto.setPayCalc(payCalcList);
                PayCalcRequestWrapper payCalcRequestWrapper = new PayCalcRequestWrapper(payCalcRequestDto);
                String response = payCalcService.generatePayCalc(payCalcRequestWrapper, userId, invGrpId);

                ObjectMapper objectMapper = new ObjectMapper();
                objectMapper.configure(SerializationFeature.WRAP_ROOT_VALUE, true);
                objectMapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
                if (response != null && !response.isEmpty()) {
                 try{
                    PayCalcResponseDto payCalcResponseDto = objectMapper.readValue(response, PayCalcResponseDto.class);
                    returnStatus = payCalcService.processPayCalcResponse(payCalcResponseDto, grossList, userId, exchangeRate, invGrpId);
                    commonDao.saveAPILog("calculateCanadaTaxes", "End of the calculateCanadaTaxes", "Return Status of the Canada tax calculation response process : " + returnStatus, userId + "");
                } catch (JsonProcessingException e) {
                     commonDao.saveAPILog("calculateCanadaTaxes", "PayCalc-Response processing ", "Exception occurred in PayCalc-Response processing " + e.getStackTrace(), userId + "");
                     logger.error("Exception in calculateCanadaTaxes while PayCalc-Response processing : " + e.getMessage(), e);
                     gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax - PayCalc Response", ApplicationConstants.ERROR,  userId, "Invalid PayCalc Response for Canada tax calculation ");
                }
                } else {
                    commonDao.saveAPILog("calculateCanadaTaxes", "End of the calculateCanadaTaxes", "Response is null", userId + "");
                    logger.info("Response is null");
                    gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax - PayCalc Response", ApplicationConstants.ERROR,  userId, "Empty PayCalc Response for Canada tax calculation ");
                    returnStatus = false;
                }
            } else {
                commonDao.saveAPILog("calculateCanadaTaxes", "No Canada Taxable Gross List", "No Canada Taxable Gross List found for Invoice Group : " + invGrpId, userId + "");
                logger.info("No Canada Taxable Gross List found for Invoice Group : " + invGrpId);
                returnStatus = true;
            }
        } catch (Exception e) {
            //saveInvoiceMessage(invGrpId, userId, "PayCalc-calculateCanadaTaxes","Symmetry Canada Tax Calculation Error ");
            commonDao.saveAPILog("calculateCanadaTaxes", "Exception in calculateCanadaTaxes", "Exception occurred in PayCalc-calculateCanadaTaxes " + ExceptionUtils.getStackTrace(e), userId + "");
            logger.error("Exception in calculateCanadaTaxes : " + e.getMessage(), e);
            gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation", ApplicationConstants.ERROR,  userId, "Exception occurred in PayCalc- Canada tax calculation ");
            return false;
        }
        return returnStatus;
    }

    @RequestMapping(value = "/steCanada/payCalc", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String generatePayCalc(@RequestBody PayCalcRequestWrapper payCalcRequestWrapper, Integer userId, Long invGrpId) {
        ResponseEntity<String> response = null;
        String jsonString = "";
        try {
            commonDao.saveAPILog("generatePayCalc", "Started PayCalc API calling", "", userId + "");
            String apiUrl = environment.getProperty("STE_ENDPOINT_URL");
            String apiKey = environment.getProperty("STE_API_KEY");
            if (apiUrl == null || apiUrl.isEmpty() || apiKey == null || apiKey.isEmpty()) {
                throw new IllegalArgumentException("STE_ENDPOINT_URL or STE_API_KEY is not set in login.properties");
            }
            apiUrl = apiUrl + "payCalc";

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("Authorization", apiKey);

            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.configure(SerializationFeature.WRAP_ROOT_VALUE, true);

            jsonString = objectMapper.writeValueAsString(payCalcRequestWrapper);
            logger.info("JSOn Request String == " + jsonString);
            commonDao.saveAPILog("generatePayCalc", "Request Body", jsonString, userId + "");

            HttpEntity<PayCalcRequestWrapper> payCalcrequest = new HttpEntity<>(payCalcRequestWrapper, headers);
            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrl, HttpMethod.POST, payCalcrequest, String.class);
        } catch (Exception e) {
            commonDao.saveAPILog("generatePayCalc", "Exception in generatePayCalc", "Exception occurred in Canada Tax- generatePayCalc " + ExceptionUtils.getStackTrace(e), userId + "");
            logger.error("Exception in getPayCalc : " + e.getMessage());
            gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation PayCalc request Calling", ApplicationConstants.ERROR,  userId, "Exception occurred in Canada tax calculation PayCalc request Calling ");
        }
        if (response != null) {
            commonDao.saveAPILog("generatePayCalc", "Response of the PayCalc", response.getBody(), userId + "");
            logger.info("STE PayCalc Response : " + response.getBody());
            return response.getBody();
        } else {
            logger.error("Response is null");
            commonDao.saveAPILog("generatePayCalc", "Null Response", "Null Response from the PayCalc API", userId + "");
            return null;
        }

    }
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public Boolean processPayCalcResponse(PayCalcResponseDto responseDto, List<PayCalcGrossWagesDTO> grossList, Integer userId, BigDecimal exchangeRate, Long invGrpId ) {
        try {
            commonDao.saveAPILog("processPayCalcResponse", "Started PayCalc response processing to EOR TAX", "", userId+"");

            if (responseDto != null && responseDto.getPayCalcResponse() != null) {
                PayCalcResponseDto.PayCalcResponse response = responseDto.getPayCalcResponse();

            if(response.getPayCalc() != null && response.getPayCalc().size() > 0) {

                Integer federalTaxTypeId = payCalcDAO.getFedaralTaxTypeId();
                if(federalTaxTypeId == null){
                    logger.error("Federal Tax Type Id is null");
                    commonDao.saveAPILog("processPayCalcResponse", "Federal Tax Type Id is null", "Federal Tax Type Id is null, Canada Tax types have not loaded in tax type table", userId+"");
                    gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation PayCalc processing", ApplicationConstants.ERROR,  userId, "Canada tax types have not been loaded into the tax type table");
                    return false;
                }
                response.getPayCalc().forEach(payCalc -> {
                    Long employeeId = decodeEmployeeId(Long.parseLong(payCalc.getEmployeeID()));
                    logger.info("Employee ID: " + employeeId);

                    payCalc.getTaxCalculation().forEach(taxCalculation -> {
                        logger.info("Tax Calculation for Location: " + taxCalculation.getLocationCode());
                        logger.info("Tax Amount: " + taxCalculation.getTaxAmount());

                        EorTax eorTax = new EorTax();
                        eorTax.setAmount(taxCalculation.getTaxAmount().multiply(exchangeRate));
                        eorTax.setTaxableAmount(taxCalculation.getSubjectWages().multiply(exchangeRate));
                        eorTax.setAmountCalculatedOn(taxCalculation.getGrossWages().multiply(exchangeRate));
                        eorTax.setTaxRate(taxCalculation.getRate().multiply(exchangeRate));
                        eorTax.setGeoCode("00-000-0000");
                        eorTax.setPayYearMonth(Integer.parseInt(grossList.get(0).getPayDate().substring(0, 7).replace("-", "")));
                        //eorTax.setOriginalPayYearMonth(Integer.parseInt(grossList.get(0).getPayDate().substring(0, 7).replace("-", "")));
                        eorTax.setCountry("CA");
                        if (GtnConstants.CANADA_FEDERAL_LOC_CODE.equalsIgnoreCase(taxCalculation.getLocationCode())){
                            eorTax.setTaxType(GtnConstants.CANADA_FEDERAL_TAX_ID);
                            eorTax.setTaxTypeId(federalTaxTypeId);
                            eorTax.setTimecardHeaderId(grossList.stream().filter(gross -> gross.getEmployeeId().equals(employeeId)).findFirst().get().getTimecardHeaderId());
                            eorTax.setState("");
                        } else {
                            eorTax.setTaxType(taxCalculation.getUniqueTaxID());
                            eorTax.setTaxTypeId(grossList.stream().filter(gross -> gross.getTaxType().equals(taxCalculation.getUniqueTaxID())).findFirst().get().getTaxTypeId());
                            eorTax.setTimecardHeaderId(grossList.stream().filter(gross -> gross.getEmployeeId().equals(employeeId)).findFirst().get().getTimecardHeaderId());
                            eorTax.setState(grossList.stream().filter(gross -> gross.getEmployeeId().equals(employeeId) && gross.getLocationCode().equals(taxCalculation.getLocationCode())).findFirst().get().getState());
                        }
                        eorTax.setIsEmployeeTax(1);
                        eorTax.setIsSupplementalPay(0);
                        eorTax.setIsPending(0);
                        eorTax.setDeleted(0);
                        eorTax.setUpdateCount(0);
                        eorTax.setCreateDatetime(new java.util.Date());
                        eorTax.setUpdateDatetime(new java.util.Date());
                        eorTax.setUpdateUser(userId);
                        eorTax.setIsCourtesyTax(0);
                        gtnCalculationDao.saveOrUpdateEorTaxes(eorTax);
                    });
                });
                     String errorMessage =   payCalcDAO.getUpdateUsTaxforCanada(invGrpId, userId);
                     if (errorMessage == null) {
                         logger.error("US Fed and State tax has been updated successfully for Canada");
                         commonDao.saveAPILog("processPayCalcResponse", "Updating US tax for Canada", "US Fed and State tax has been updated successfully for Canada", userId+"");
                     }else {
                         logger.error("Error in updating US tax for Canada");
                         commonDao.saveAPILog("processPayCalcResponse", "Error in updating US tax for Canada", "Error in updating US tax for Canada", userId+"");
                         gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation PayCalc response processing", ApplicationConstants.ERROR,  userId, "Error in updating US tax for Canada");
                         return false;
                     }
            } else {
                logger.info("No PayCalc data found in the response.");
                commonDao.saveAPILog("processPayCalcResponse", "No PayCalc data found in the response", "Response Error message is = "+response.getErrorStatus().getErrorMessage(), userId + "");
                gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation PayCalc response", ApplicationConstants.ERROR,  userId, "Not a valid PayCalc Response for Canada tax calculation");
                return false;
            }
            } else {
                logger.info("Invalid response received.");
                commonDao.saveAPILog("processPayCalcResponse", "Invalid response received", "The Response of the PayCalc is Invalid" , userId+"");
                gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation PayCalc response", ApplicationConstants.ERROR,  userId, "Empty PayCalc Response for Canada tax calculation");
                return false;
            }
        } catch (Exception e) {
            logger.error("Exception in processPayCalcResponse : " + e.getMessage(), e);
            commonDao.saveAPILog("processPayCalcResponse", "Exception in the processPayCalcResponse", "Exception occurred in Canada Tax- processPayCalcResponse "+ ExceptionUtils.getStackTrace(e), userId+"");
            gtnCalculationService.saveInvoiceMessage(invGrpId, "GTN-Canada Tax Calculation PayCalc response processing", ApplicationConstants.ERROR,  userId, "Exception occurred at Canada Tax Calculation PayCalc response processing");
            return false;
        }

        return true;
    }

    public static long encodeEmployeeId(long employeeId) {
        return employeeId ^ GtnConstants.XOR_KEY;
    }

    public static long decodeEmployeeId(long obfuscatedEmployeeId) {
        return obfuscatedEmployeeId ^ GtnConstants.XOR_KEY;
    }


}
