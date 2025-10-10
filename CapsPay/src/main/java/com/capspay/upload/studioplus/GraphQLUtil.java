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

import com.fasterxml.jackson.databind.node.ObjectNode;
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
import org.apache.http.entity.StringEntity;
import org.apache.http.entity.mime.MultipartEntityBuilder;
import org.apache.http.entity.mime.content.FileBody;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClientBuilder;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicHeader;
import org.apache.http.message.BasicNameValuePair;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.amazonaws.services.s3.Headers;

/**
 * @author vyella
 *
 */
public class GraphQLUtil {
	
	public static final Logger logger = LoggerFactory.getLogger(GraphQLUtil.class);
	
	public static CloseableHttpResponse callPostAPI(String schema, String variables, String token, String url) throws Exception {
		CloseableHttpClient client = HttpClients.createDefault();
		HttpPost httpPost = new HttpPost(url);

		// Set headers
		httpPost.setHeader("Content-Type", "application/json");
		httpPost.setHeader("Authorization", "Bearer " + token);

		// Build JSON payload
		ObjectMapper mapper = new ObjectMapper();
		ObjectNode payload = mapper.createObjectNode();
		payload.put("query", schema);
		payload.set("variables", mapper.readTree(variables)); // Assumes `variables` is already a JSON string

		StringEntity entity = new StringEntity(payload.toString(), ContentType.APPLICATION_JSON);
		httpPost.setEntity(entity);

		logger.info(url);
		CloseableHttpResponse response = client.execute(httpPost);
		//String responseq =  EntityUtils.toString();
		logger.info("status - "+response.getStatusLine().getStatusCode()); 
//		if(response.getStatusLine().getStatusCode() == 200) {
//			return response.getEntity();
//		} else {
//			return null;
//		}
		return response;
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
