package com.capspay.service.common.impl;

import com.amazonaws.auth.profile.ProfileCredentialsProvider;
import com.amazonaws.services.sns.AmazonSNS;
import com.amazonaws.services.sns.AmazonSNSClientBuilder;
import com.amazonaws.services.sns.model.PublishRequest;
import com.amazonaws.services.sns.model.PublishResult;
import com.businessobjects.report.web.json.JSONObject;
import com.capspay.dao.common.CommonDao;
import com.capspay.service.common.PayrollModificationsNotifier;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Map;

@Service(value = "PayrollModificationsNotifier")
@PropertySource("file:///var/capspay/login.properties")
public class PayrollModificationsNotifierImpl implements PayrollModificationsNotifier {

    private static final Logger logger = LoggerFactory.getLogger(PayrollModificationsNotifierImpl.class);

    @Autowired
    private Environment environment;
    @Autowired
    CommonDao commonDao;

    public void sendtoNotifierApi(Map<String, Object> payrolModifyDetails)throws Exception {
        String response= "";
        try {
            logger.info("callNotifierApi - Started");
            String apiUrl = environment.getProperty("PMN_API_URL");
            String apiKey = environment.getProperty("PMN_API_KEY");
            String externalRefIdStr = payrolModifyDetails.get("externalReferenceId") != null ? payrolModifyDetails.get("externalReferenceId").toString() : null;
            // Build requestBody
            JSONObject jsonBody = new JSONObject();
            jsonBody.put("PayrollId", payrolModifyDetails.get("payrollId"));
            if (externalRefIdStr != null) {
                try {
                    jsonBody.put("ExternalReferenceId", Integer.parseInt(externalRefIdStr));
                } catch (NumberFormatException e) {
                    logger.error("Exception in sendtoNotifierApi : " + e.getMessage());
                }
            }
            jsonBody.put("PayrollUserId", payrolModifyDetails.get("payrollUserId"));
            String requestBody = jsonBody.toString();

            // Build apiUrlWithParams
            String apiUrlWithParams = apiUrl + "?Entity=" + payrolModifyDetails.get("entity") +
                    "&Action="+ payrolModifyDetails.get("action") +
                    "&TenantId=" + payrolModifyDetails.get("tenantId");
            commonDao.saveAPILog("sendtoNotifierApi ","RequestBody & apiUrlWithParams ", "apiUrlWithParams ="+apiUrlWithParams+", requestBody ="+requestBody , "");

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("x-api-key", apiKey);

            HttpEntity<String> requestEntity = new HttpEntity<>(requestBody, headers);

            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrlWithParams, HttpMethod.POST, requestEntity, String.class).getBody();
            logger.info("callNotifierApi - response : " + response);
            commonDao.saveAPILog("sendtoNotifierApi ","Response", "response ="+response , "");
            //save API LOg
            ObjectMapper objectMapper = new ObjectMapper();
            String requestDetails = objectMapper.writeValueAsString(payrolModifyDetails);
            commonDao.saveAPILog("sendtoNotifierApi","RequestDetails", "RequestDetails : "+requestDetails, "");
        } catch (Exception e) {
            e.printStackTrace();
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "PayrollModificationsNotifierImpl", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
        }
    }
}
