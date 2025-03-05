package com.capspay.service.common.impl;

import com.businessobjects.report.web.json.JSONObject;
import com.capspay.Kafka.producer.KafkaProducer;
import com.capspay.dao.common.CommonDao;
import com.capspay.service.common.PayrollModificationsNotifierService;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.codehaus.jackson.map.ObjectMapper;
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
public class PayrollModificationsNotifierServiceImpl implements PayrollModificationsNotifierService {

    private static final Logger logger = LoggerFactory.getLogger(PayrollModificationsNotifierServiceImpl.class);

    @Autowired
    private Environment environment;

    @Autowired
    CommonDao commonDao;

    @Autowired
    KafkaProducer kafkaProducer;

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
                    jsonBody.put("ExternalReferenceId", Long.parseLong(externalRefIdStr));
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
            commonDao.saveAPILog("sendtoNotifierApi ","RequestBody & apiUrlWithParams for "+payrolModifyDetails.get("action")+" - "+payrolModifyDetails.get("entity"), "apiUrlWithParams ="+apiUrlWithParams+", requestBody ="+requestBody , payrolModifyDetails.get("payrollUserId")+"");

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("x-api-key", apiKey);

            HttpEntity<String> requestEntity = new HttpEntity<>(requestBody, headers);

            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrlWithParams, HttpMethod.POST, requestEntity, String.class).getBody();
            logger.info("callNotifierApi - response : " + response);
            //save API LOg
            commonDao.saveAPILog("sendtoNotifierApi","Notification sent for "+payrolModifyDetails.get("action")+" - "+payrolModifyDetails.get("entity"), "RequestParams : "+apiUrlWithParams+", requestBody ="+requestBody+", response ="+response, payrolModifyDetails.get("payrollUserId")+"");

        } catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[0].getClassName() + " and Method : " + e.getStackTrace()[0].getMethodName() + " : " + e.getMessage()); 
			commonDao.saveAPILog(e.getStackTrace()[0].getMethodName(), "Exception in PayrollModificationsNotifierImpl", "Exception Message : " + ExceptionUtils.getStackTrace(e), payrolModifyDetails.get("payrollUserId")+"");
        }
    }

    public void sendtoNotifierKafka(Map<String, Object> payrolModifyDetails) throws Exception {
        ObjectMapper mapper = new ObjectMapper();
        String jsonValue = mapper.writeValueAsString(payrolModifyDetails);
        String messageKey = payrolModifyDetails.get("entity").toString();
        kafkaProducer.sendMessage(messageKey, jsonValue, null);
    }
}
