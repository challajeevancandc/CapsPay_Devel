package com.capspay.service.symmetry.impl;

import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;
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

import java.util.ArrayList;
import java.util.Collections;

import org.springframework.web.client.RestTemplate;
@Service(value = "PayCalcService")
@RestController
@PropertySource("file:///var/capspay/login.properties")
public class PayCalcServiceImpl implements PayCalcService {
    private static final Logger logger = LoggerFactory.getLogger(PayCalcServiceImpl.class);
    @Autowired
    private Environment environment;

    @Autowired
    private PayCalcService payCalcService;

    @RequestMapping(value = "/steCanada/payCalc", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String generatePayCalc(@RequestBody PayCalcRequestWrapper payCalcRequestWrapper ) {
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
            payCalcService.processPayCalcResponse(objectMapper.readValue(response.getBody(), PayCalcResponseDto.class));


        }catch(Exception e){
            logger.info("Exception in getPayCalc : " + e.getMessage());
        }
        return response.getBody();

    }
    public void processPayCalcResponse(PayCalcResponseDto responseDto) {

        if (responseDto != null && responseDto.getPayCalcResponse() != null) {
            PayCalcResponseDto.PayCalcResponse response = responseDto.getPayCalcResponse();
            response.getPayCalc().forEach(payCalc -> {
                System.out.println("Employee ID: " + payCalc.getEmployeeID());
                payCalc.getTaxCalculation().forEach(taxCalculation -> {
                    System.out.println("Tax Calculation for Location: " + taxCalculation.getLocationCode());
                    System.out.println("Tax Amount: " + taxCalculation.getTaxAmount());

                });
            });
        } else {
            System.out.println("Invalid response received.");
        }
    }
}
