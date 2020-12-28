package com.capspay.quartz.schedule;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.entity.StringEntity;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.CreateOrgResponse;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service
public class UpdateOrgService {
	
	private static final Logger LOGGER = LoggerFactory.getLogger(UpdateOrgService.class);
	
	
	@Autowired
	Environment environment;
	
	/**
	 * @author vyella
	 * @param parentId
	 * @param displayName
	 * @param token
	 * @param externalId
	 * @return
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	public  Integer updateOrganization(Integer orgId,  String displayName, String token, Integer externalId) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		if(token == null) {
			AuthResponse authResponse = this.authenticate();
			token = authResponse.getAccessToken();
		}
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}
		if(orgId != null && orgId > 0) {
			LOGGER.info("creating project org");
			input = new StringEntity("{\"id\":" + orgId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}"); 
		} 
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.UPDATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
			return createOrgResponse.getId();
		}
		return null;
	}
	
	/**
	 * @author vyella
	 * @param organizationUnitId
	 * @param userId
	 * @param token
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	private boolean moveOrganization(Integer organizationUnitId,  Integer parentOrgId, String token) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		if(token == null) {
			AuthResponse authResponse = this.authenticate();
			token = authResponse.getAccessToken();
		}
		LOGGER.info("adding user to project org");
		input = new StringEntity("{\"id\":" + organizationUnitId + " , \"newParentId\" : " + parentOrgId + "}"); 
		
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.MOVE_ORG_URL, input, headers);
		//LOGGER.info(httpResponse.getStatusLine().getStatusCode());
		
		if(httpResponse.getStatusLine().getStatusCode() == 200 ) {
			return true;
		} else {
			return false;
		}
	}	
	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	private  AuthResponse authenticate() throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		AuthResponse authResponse = null;
		try {
			StringEntity input = new StringEntity("{\"userNameOrEmailAddress\":\"" + environment.getProperty("FMS_USER_NAME") + "\", \"password\":\"" + environment.getProperty("FMS_USER_PWD") + "\"}"); 
			input.setContentType("application/json");
			headers.put("Content-Type", "application/json");
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID"));
			HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return authResponse;
	}

}
