/**
 *
 */
package com.capspay.upload.studioplus;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.http.HttpEntity;
import org.apache.http.HttpHeaders;
import org.apache.http.HttpResponse;
import org.apache.http.NameValuePair;
import org.apache.http.auth.AuthScope;
import org.apache.http.auth.UsernamePasswordCredentials;
import org.apache.http.client.CredentialsProvider;
import org.apache.http.client.entity.UrlEncodedFormEntity;
import org.apache.http.impl.client.BasicCredentialsProvider;
import org.apache.http.message.BasicNameValuePair;
import org.apache.http.util.EntityUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.upload.studioplus.vo.StudioPlusAuthenticationResponseVO;
import com.capspay.utils.Base64Util;
import com.capspay.utils.HttpClientUtil;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * @author vyella
 *
 */
@Service("StudioPlusAuthenticateService")
public class StudioPlusAuthenticateService {

	@Autowired
	Environment environment;
	
	@Autowired
	CommonDao commonDao;

	/**
	 *
	 * @return
	 * @throws Exception
	 */
	public String authenticate(String clientId, String secret) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		final Map<String, String> headers = new HashMap<String, String>();
		try {
			commonDao.saveAPILog(methodName, "Studio", "New Token Creation", null);
			final CredentialsProvider provider = new BasicCredentialsProvider();
			final UsernamePasswordCredentials credentials = new UsernamePasswordCredentials(clientId, secret);
			provider.setCredentials(AuthScope.ANY, credentials);
			final List<NameValuePair> urlParameters = new ArrayList<NameValuePair>();
			urlParameters.add(new BasicNameValuePair("grant_type", "client_credentials"));
			urlParameters.add(new BasicNameValuePair("scope", "studio_api_access"));

			headers.put("Cache-Control", "no-cache");
			headers.put("Content-Type", "application/x-www-form-urlencoded");
			headers.put("accept", "application/json");
			headers.put("Accept", "*/*");
			final String encoding = Base64Util.encode(clientId + ":" + secret);
			headers.put(HttpHeaders.AUTHORIZATION, "Basic " + encoding);
			final HttpResponse httpResponse = HttpClientUtil.postAPIBasiAuth(
					environment.getProperty("STUDIO_PLUS_AUTH_API"), new UrlEncodedFormEntity(urlParameters), headers,
					provider);
			final HttpEntity responseEntity = httpResponse.getEntity();
			int statusCode = httpResponse.getStatusLine().getStatusCode();
			if (responseEntity != null && statusCode == 200) {
				// String result = EntityUtils.toString(responseEntity);
				final ObjectMapper objectMapper = new ObjectMapper();
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				final StudioPlusAuthenticationResponseVO vo = objectMapper.readValue(responseEntity.getContent(),
						StudioPlusAuthenticationResponseVO.class);
				// System.out.println(vo.getAccessToken());
				return vo.getAccessToken();
			}else{
				String errorBody = responseEntity != null ? EntityUtils.toString(responseEntity) : "No Response Body";
				throw new Exception("Studio Plus Authentication Failed with Status Code : "+statusCode+ ", Response: " + errorBody);
			}
		} catch (final Exception e) {
			throw e;
		}
	}

}
