/**
 * 
 */
package com.capspay.upload.studioplus;

import java.io.File;
import java.io.IOException;
import java.net.URI;
import java.net.URL;
import java.nio.charset.Charset;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.List;

import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.NameValuePair;
import org.apache.http.client.HttpClient;
import org.apache.http.client.entity.UrlEncodedFormEntity;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.FileEntity;
import org.apache.http.entity.mime.MultipartEntityBuilder;
import org.apache.http.entity.mime.content.FileBody;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClientBuilder;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicHeader;
import org.apache.http.message.BasicNameValuePair;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.amazonaws.services.s3.Headers;
import com.capspay.dao.common.CommonDao;

/**
 * @author vyella
 *
 */

public class GraphQLUtil {
	
	@Autowired
	CommonDao commonDao;
	
	public static final Logger logger = LoggerFactory.getLogger(GraphQLUtil.class);
	
	public HttpEntity callPostAPI(String schema, String variables, String token, String url) throws Exception {
		//saveApILog with schema,variables
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Studio", "Entered into Studio+ PostAPI with schema: "+schema+" and variables: "+variables ,"");
		CloseableHttpClient client = HttpClients.createDefault();
		HttpPost httpPost = new HttpPost(url);
		List<NameValuePair> postParameters =new  ArrayList<NameValuePair>();
		postParameters.add(new BasicNameValuePair("query", schema));
		postParameters.add(new BasicNameValuePair("variables", variables));
		httpPost.addHeader("Authorization", "Basic " + token);
		UrlEncodedFormEntity entity  = new UrlEncodedFormEntity(postParameters, Charset.defaultCharset());
		httpPost.setEntity(entity);
		CloseableHttpResponse response = client.execute(httpPost);
		//String responseq =  EntityUtils.toString();
		commonDao.saveAPILog(methodName, "Studio", "POST Api response: "+response.getStatusLine().getStatusCode()+" with url: "+url,"");
		
		if(response.getStatusLine().getStatusCode() == 200) {
			return response.getEntity();			
		} else {
			commonDao.saveAPILog(methodName, "Studio", "Error with Studio+ postAPI for Invoice group ID with Status: "+response.getStatusLine().getStatusCode()+" and reason: "+response.getStatusLine().getReasonPhrase() ,"");
			return null;
		}
	}
	
	
	public static HttpEntity callPutAPI(String urlString, File file, String fileName) throws Exception {
		
		URL url = new URL(urlString);
		HttpEntity entity = MultipartEntityBuilder.create()
						.addBinaryBody(fileName, file, 
								ContentType.create(Files.probeContentType(file.toPath())), file.getName()) //"application/pdf"
						.build();
		
		HttpPut request = new HttpPut(URI.create(url.toExternalForm()));
		request.addHeader(new BasicHeader(Headers.CONTENT_TYPE, Files.probeContentType(file.toPath()) ));
		request.addHeader(new BasicHeader("Accept", "*/*"));
	    request.setEntity(entity);
	    logger.info(urlString);
	    CloseableHttpClient client = HttpClients.createDefault();
	    HttpResponse response = client.execute(request);
		logger.info("Status - "+response.getStatusLine().getStatusCode());
	    if(response.getStatusLine().getStatusCode() == 200) {
			return response.getEntity();
		} else {
			return null;
		}
							
	}
}
