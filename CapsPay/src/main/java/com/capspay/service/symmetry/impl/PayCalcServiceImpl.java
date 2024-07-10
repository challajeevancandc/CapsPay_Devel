package com.capspay.service.symmetry.impl;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.symmetry.PayCalcDAO;
import com.capspay.dao.symmetry.TaxIdLIstDAO;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;
import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;
import com.capspay.model.eor.EorTax;
import com.capspay.model.symmetry.CanadaTaxItem;
import com.capspay.model.symmetry.JurisdictionData;
import com.capspay.service.symmetry.PayCalcService;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;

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

    public List<TaxableGrossDto> calculateCanadaTaxes(Long invGrpId) {
        List<TaxableGrossDto> taxableGrossList = new ArrayList<>();
        try {

            List<PayCalcGrossWagesDTO> grossList = payCalcDAO.getCanadaTaxableGrossList(invGrpId);
            int empId = 0;
            PayCalcRequestWrapper payCalcRequestWrapper = new PayCalcRequestWrapper();
            PayCalcRequestDto payCalcRequestDto = new PayCalcRequestDto();
           for(PayCalcGrossWagesDTO grossRow : grossList){
                if (grossRow != null && "CA".equalsIgnoreCase(grossRow.getCountry())) {

                    List<CanadaTaxItem> canadaTaxItemList = new ArrayList<>();
                    List<JurisdictionData> jurisdictionDataList = new ArrayList<>();
                    taxIdListDAO.getCanadaTaxItems(grossRow.getTaxType()).forEach(canadaTaxItem -> {
                        canadaTaxItemList.add(canadaTaxItem);
                        taxIdListDAO.getJurisdictionData(canadaTaxItem.getCanadaTaxItemId().toString()).forEach(jurisdictionData -> {
                            jurisdictionDataList.add(jurisdictionData);
                        });
                    });

                    PayCalcRequestDto.PayCalc payCalc = new PayCalcRequestDto.PayCalc();
                    payCalc.setEmployeeID(String.valueOf(empId+1));

                    PayCalcRequestDto.PayrollRunParameters payrollRunParameters = new PayCalcRequestDto.PayrollRunParameters();
                    if ("W".equals(grossRow.getPayFrequency())) {
                        payrollRunParameters.setPayPeriodsPerYear(52);
                    } else if ("B".equals(grossRow.getPayFrequency())) {
                        payrollRunParameters.setPayPeriodsPerYear(26);
                    } else if ("M".equals(grossRow.getPayFrequency())) {
                        payrollRunParameters.setPayPeriodsPerYear(12);
                    } else if ("S".equals(grossRow.getPayFrequency())) {
                        payrollRunParameters.setPayPeriodsPerYear(24);
                    } else if ("Q".equals(grossRow.getPayFrequency())) {
                        payrollRunParameters.setPayPeriodsPerYear(4);
                    } else if ("A".equals(grossRow.getPayFrequency())) {
                        payrollRunParameters.setPayPeriodsPerYear(1);
                    } else {
                        payrollRunParameters.setPayPeriodsPerYear(52);
                    }
                    payrollRunParameters.setPayPeriodNumber(25);
                    payrollRunParameters.setPayDate(grossRow.getPayDate());
                    payCalc.setPayrollRunParameters(payrollRunParameters);


                    PayCalcRequestDto.Wage wage1 = new PayCalcRequestDto.Wage();
                    ArrayList<PayCalcRequestDto.Wage> wages = new ArrayList<>();

                    wage1.setLocationCode("80-000-0000");
                    wage1.setWageType("Regular");
                    wage1.setCalcMethodRegularWages("Annualized");
                    wage1.setCalcMethodSupplementalWages("None");
                    wage1.setHasNexus(false);
                    wage1.setHours(grossRow.getHours());
                    wage1.setGrossWages(grossRow.getGrossWages());
                    wage1.setMtdWages(0);
                    wage1.setQtdWages(0);
                    wage1.setYtdWages(0);
                    wages.add(wage1);
                    for ( CanadaTaxItem canadaTaxItem : canadaTaxItemList) {

                        wage1 = new PayCalcRequestDto.Wage();
                        //wage1.setLocationCode(canadaTaxItem.getUniqueTaxID().substring(0, Math.min(canadaTaxItem.getUniqueTaxID().length(), 11)));
                        wage1.setLocationCode(grossRow.getLocationCode());
                        wage1.setWageType(grossRow.getWageType());
                        wage1.setCalcMethodRegularWages("Annualized");
                        wage1.setCalcMethodSupplementalWages("None");
                        wage1.setHasNexus(false);
                        wage1.setHours(grossRow.getHours());
                        wage1.setGrossWages(grossRow.getGrossWages());
                        wage1.setMtdWages(0);
                        wage1.setQtdWages(0);
                        wage1.setYtdWages(0);
                        wages.add(wage1);
                        payCalc.setWages(wages);
                    }
                    PayCalcRequestDto.TaxJurisdictionParm taxParm1 = new PayCalcRequestDto.TaxJurisdictionParm();
                    ArrayList<PayCalcRequestDto.TaxJurisdictionParm> taxJurisdictionParms = new ArrayList<>();
                    taxParm1.setUniqueTaxID("80-000-0000-FIT-000");
                    taxParm1.setLocationCode("80-000-0000");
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

                    PayCalcRequestDto.MiscParameter miscParam1 = new PayCalcRequestDto.MiscParameter();
                    ArrayList<PayCalcRequestDto.MiscParameter> miscParameters1 = new ArrayList<>();
                    miscParam1.setParmName("PRESCRIBED_ZONE_AMOUNT");
                    miscParam1.setParmValue("0.0");
                    miscParameters1.add(miscParam1);

                    miscParam1 = new PayCalcRequestDto.MiscParameter();
                    miscParam1.setParmName("FEDERAL_TOTAL_CLAIM_AMOUNT");
                    miscParam1.setParmValue("0.0");
                    miscParameters1.add(miscParam1);

                    taxParm1.setMiscParameters(miscParameters1);

                    taxJurisdictionParms.add(taxParm1);

                    for ( CanadaTaxItem canadaTaxItem : canadaTaxItemList) {
                        taxParm1 = new PayCalcRequestDto.TaxJurisdictionParm();
                        taxParm1.setUniqueTaxID(grossRow.getTaxType());
                        taxParm1.setLocationCode(grossRow.getLocationCode());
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

                        for (JurisdictionData jurisdictionData : jurisdictionDataList) {
                            PayCalcRequestDto.MiscParameter miscParam2 = new PayCalcRequestDto.MiscParameter();
                            ArrayList<PayCalcRequestDto.MiscParameter> miscParameters = new ArrayList<>();
                            miscParam2.setParmName(jurisdictionData.getParameterName());
                            miscParam2.setParmValue(jurisdictionData.getDefaultValue());
                            miscParameters.add(miscParam2);
                            taxParm1.setMiscParameters(miscParameters);

                            taxJurisdictionParms.add(taxParm1);
                        }
                    }

                    payCalc.setTaxJurisdictionParms(taxJurisdictionParms);

                    payCalcRequestDto.setPayCalc(Collections.singletonList(payCalc));

                }

            }
            payCalcRequestWrapper = new PayCalcRequestWrapper(payCalcRequestDto);
            this.generatePayCalc(payCalcRequestWrapper, grossList);

        } catch (Exception e) {
            logger.info("Exception in generatePayCalc : " + e.getMessage());
        }
        return taxableGrossList;
    }

    @RequestMapping(value = "/steCanada/payCalc", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String generatePayCalc(@RequestBody PayCalcRequestWrapper payCalcRequestWrapper, List<PayCalcGrossWagesDTO> grossList ) {
        ResponseEntity<String> response = null;
        String jsonString = "";
        try {
            /*PayCalcRequestDto.PayCalc payCalc = new PayCalcRequestDto.PayCalc();
            payCalc.setEmployeeID("01");

            PayCalcRequestDto.PayrollRunParameters payrollRunParameters = new PayCalcRequestDto.PayrollRunParameters();
            payrollRunParameters.setPayPeriodsPerYear(1);
            payrollRunParameters.setPayPeriodNumber(1);
            payrollRunParameters.setPayDate("2024-06-11");
            payCalc.setPayrollRunParameters(payrollRunParameters);

            PayCalcRequestDto.Wage wage1 = new PayCalcRequestDto.Wage();
            ArrayList<PayCalcRequestDto.Wage> wages = new ArrayList<>();
            wage1.setLocationCode("81-000-0000");
            wage1.setWageType("Regular");
            wage1.setCalcMethodRegularWages("Annualized");
            wage1.setCalcMethodSupplementalWages("None");
            wage1.setHasNexus(false);
            wage1.setHours(40);
            wage1.setGrossWages(15000);
            wage1.setMtdWages(0);
            wage1.setQtdWages(0);
            wage1.setYtdWages(0);

            wages.add(wage1);

            wage1 =  new PayCalcRequestDto.Wage();
            wage1.setLocationCode("80-000-0000");
            wage1.setWageType("Regular");
            wage1.setCalcMethodRegularWages("Annualized");
            wage1.setCalcMethodSupplementalWages("None");
            wage1.setHasNexus(false);
            wage1.setHours(40);
            wage1.setGrossWages(15000);
            wage1.setMtdWages(0);
            wage1.setQtdWages(0);
            wage1.setYtdWages(0);

            wages.add(wage1);

            payCalc.setWages(wages);

            PayCalcRequestDto.TaxJurisdictionParm taxParm1 = new PayCalcRequestDto.TaxJurisdictionParm();
            ArrayList<PayCalcRequestDto.TaxJurisdictionParm> taxJurisdictionParms = new ArrayList<>();
            taxParm1.setUniqueTaxID("81-000-0000-PIT-000");
            taxParm1.setLocationCode("81-000-0000");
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

            taxParm1.setMiscParameters(Collections.emptyList());

            taxJurisdictionParms.add(taxParm1);

            taxParm1 = new PayCalcRequestDto.TaxJurisdictionParm();
            taxParm1.setUniqueTaxID("80-000-0000-FIT-000");
            taxParm1.setLocationCode("80-000-0000");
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

            PayCalcRequestDto.MiscParameter  miscParam2 = new PayCalcRequestDto.MiscParameter();
            ArrayList<PayCalcRequestDto.MiscParameter> miscParameters = new ArrayList<>();
            miscParam2.setParmName("PRESCRIBED_ZONE_AMOUNT");
            miscParam2.setParmValue("0.0");
            miscParameters.add(miscParam2);

            miscParam2 = new PayCalcRequestDto.MiscParameter();
            miscParam2.setParmName("FEDERAL_TOTAL_CLAIM_AMOUNT");
            miscParam2.setParmValue("0.0");
            miscParameters.add(miscParam2);

            taxParm1.setMiscParameters(miscParameters);

            taxJurisdictionParms.add(taxParm1);

            payCalc.setTaxJurisdictionParms(taxJurisdictionParms);

            payCalcRequestDto.setPayCalc(Collections.singletonList(payCalc));*/

            String apiUrl = environment.getProperty("STE_ENDPOINT_URL");
            String apiKey = environment.getProperty("STE_API_KEY");
            if(apiUrl == null || apiUrl.isEmpty() || apiKey == null || apiKey.isEmpty()){
                throw new Exception("STE_ENDPOINT_URL or STE_API_KEY is not set in login.properties");
            }
            apiUrl = apiUrl+ "payCalc";
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("Authorization", apiKey);

            //payCalcRequestWrapper = new PayCalcRequestWrapper(payCalcRequestDto);

            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.configure(SerializationFeature.WRAP_ROOT_VALUE, true);

            jsonString = objectMapper.writeValueAsString(payCalcRequestWrapper);
            System.out.println("JSOn Request String == "+jsonString);

            HttpEntity<PayCalcRequestWrapper> payCalcrequest = new HttpEntity<>(payCalcRequestWrapper, headers);
            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrl, HttpMethod.POST, payCalcrequest, String.class);
                    //restTemplate.postForObject(apiUrl, request, String.class);

            logger.info("STE PayCalc Response : " + response.getBody());
            //logger.info("STE PayCalc Request : " + payCalcRequestWrapper);
            payCalcService.processPayCalcResponse(objectMapper.readValue(response.getBody(), PayCalcResponseDto.class), grossList);


        }catch(Exception e){
            logger.info("Exception in getPayCalc : " + e.getMessage());
        }
        return response.getBody();

    }
    /*public void processPayCalcResponse(PayCalcResponseDto responseDto, List<PayCalcGrossWagesDTO> grossList) {

        if (responseDto != null && responseDto.getPayCalcResponse() != null) {
            PayCalcResponseDto.PayCalcResponse response = responseDto.getPayCalcResponse();

            response.getPayCalc().forEach(payCalc -> {
                System.out.println("Employee ID: " + payCalc.getEmployeeID());

                payCalc.getTaxCalculation().forEach(taxCalculation -> {
                    System.out.println("Tax Calculation for Location: " + taxCalculation.getLocationCode());
                    System.out.println("Tax Amount: " + taxCalculation.getTaxAmount());

                    EorTax eorTax = new EorTax();

                    eorTax.setAmount(BigDecimal.valueOf(taxCalculation.getTaxAmount()));
                    eorTax.setTaxableAmount(BigDecimal.valueOf(taxCalculation.getSubjectWages()));
                    eorTax.setAmountCalculatedOn(BigDecimal.valueOf(taxCalculation.getGrossWages()));
                    eorTax.setTaxRate(BigDecimal.valueOf(taxCalculation.getRate()));
                    eorTax.setGeoCode("00-000-0000");
                    grossList.forEach(gross -> {
                        if(gross.getLocationCode().equals(taxCalculation.getLocationCode()) && gross.getGrossWages() == BigDecimal.valueOf(taxCalculation.getGrossWages())) {
                            eorTax.setTimecardHeaderId(gross.getTimecardHeaderId());
                            eorTax.setPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setOriginalPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setCountry(gross.getCountry());
                            eorTax.setState(gross.getState());
                            eorTax.setTaxType(taxCalculation.getUniqueTaxID());
                            eorTax.setTaxTypeId(grossList.get(0).getTaxTypeId());
                            }
                        else if ("80-000-0000".equalsIgnoreCase(taxCalculation.getLocationCode()) && gross.getGrossWages() == BigDecimal.valueOf(taxCalculation.getGrossWages())) {
                            eorTax.setTaxType("80-000-0000-FIT-000");
                            eorTax.setTaxTypeId(13312);
                            eorTax.setTimecardHeaderId(gross.getTimecardHeaderId());
                            eorTax.setPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setOriginalPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setCountry(gross.getCountry());
                            eorTax.setState(gross.getState());
                        }
                    });
                    eorTax.setIsEmployeeTax(1);
                    eorTax.setIsSupplementalPay(0);
                    eorTax.setIsPending(0);

                    eorTax.setDeleted(0);
                    eorTax.setUpdateCount(0);
                    eorTax.setCreateDatetime(new java.util.Date());
                    eorTax.setUpdateDatetime(new java.util.Date());
                    eorTax.setUpdateUser(0);

                    eorTax.setIsCourtesyTax(0);
                    gtnCalculationDao.saveOrUpdateEorTaxes(eorTax);
                });
            });
      } else {
            System.out.println("Invalid response received.");
        }
    }*/

    public void processPayCalcResponse(PayCalcResponseDto responseDto, List<PayCalcGrossWagesDTO> grossList) {
        if (responseDto != null && responseDto.getPayCalcResponse() != null) {
            PayCalcResponseDto.PayCalcResponse response = responseDto.getPayCalcResponse();

            response.getPayCalc().forEach(payCalc -> {
                System.out.println("Employee ID: " + payCalc.getEmployeeID());

                payCalc.getTaxCalculation().forEach(taxCalculation -> {
                    System.out.println("Tax Calculation for Location: " + taxCalculation.getLocationCode());
                    System.out.println("Tax Amount: " + taxCalculation.getTaxAmount());

                    EorTax eorTax = new EorTax();

                    eorTax.setAmount(BigDecimal.valueOf(taxCalculation.getTaxAmount()));
                    eorTax.setTaxableAmount(BigDecimal.valueOf(taxCalculation.getSubjectWages()));
                    eorTax.setAmountCalculatedOn(BigDecimal.valueOf(taxCalculation.getGrossWages()));
                    eorTax.setTaxRate(BigDecimal.valueOf(taxCalculation.getRate()));
                    eorTax.setGeoCode("00-000-0000");

                    // Find matching gross information
                    boolean found = false;
                    for (PayCalcGrossWagesDTO gross : grossList) {
                        if (gross.getLocationCode().equals(taxCalculation.getLocationCode()) &&
                                gross.getGrossWages().compareTo(BigDecimal.valueOf(taxCalculation.getGrossWages())) == 0) {
                            eorTax.setTimecardHeaderId(gross.getTimecardHeaderId());
                            eorTax.setPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setOriginalPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setCountry(gross.getCountry());
                            eorTax.setState(gross.getState());
                            eorTax.setTaxType(taxCalculation.getUniqueTaxID());
                            eorTax.setTaxTypeId(gross.getTaxTypeId());
                            found = true;
                            break;
                        } else if ("80-000-0000".equalsIgnoreCase(taxCalculation.getLocationCode()) &&
                                gross.getGrossWages().compareTo(BigDecimal.valueOf(taxCalculation.getGrossWages())) == 0) {
                            eorTax.setTaxType("80-000-0000-FIT-000");
                            eorTax.setTaxTypeId(13312);
                            eorTax.setTimecardHeaderId(gross.getTimecardHeaderId());
                            eorTax.setPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setOriginalPayYearMonth(Integer.parseInt(gross.getPayDate().substring(0, 7).replace("-", "")));
                            eorTax.setCountry(gross.getCountry());
                            eorTax.setState(gross.getState());
                            found = true;
                            break;
                        }
                    }

                    if (!found) {
                        // Handle case where no matching gross information was found
                        System.out.println("No matching gross information found for tax calculation.");
                        return; // Skip saving EorTax if no match found
                    }

                    eorTax.setIsEmployeeTax(1);
                    eorTax.setIsSupplementalPay(0);
                    eorTax.setIsPending(0);
                    eorTax.setDeleted(0);
                    eorTax.setUpdateCount(0);
                    eorTax.setCreateDatetime(new java.util.Date());
                    eorTax.setUpdateDatetime(new java.util.Date());
                    eorTax.setUpdateUser(0);
                    eorTax.setIsCourtesyTax(0);

                    gtnCalculationDao.saveOrUpdateEorTaxes(eorTax);
                });
            });
        } else {
            System.out.println("Invalid response received.");
        }
    }


}
