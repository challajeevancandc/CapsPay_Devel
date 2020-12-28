/**
 * 
 */
package com.capspay.upload.studioplus;

import java.nio.charset.Charset;
import java.util.ArrayList;
import java.util.List;

import org.apache.http.NameValuePair;
import org.apache.http.client.entity.UrlEncodedFormEntity;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicNameValuePair;
import org.apache.http.util.EntityUtils;

/**
 * @author vyella
 *
 */
public class GraphQLUtil {
	
	public static String callPostAPI(String schema, String variables, String token, String url) throws Exception {
		CloseableHttpClient client = HttpClients.createDefault();
		HttpPost httpPost = new HttpPost(url);
		List<NameValuePair> postParameters =new  ArrayList<NameValuePair>();
		postParameters.add(new BasicNameValuePair("query", schema));
		postParameters.add(new BasicNameValuePair("variables", variables));
		httpPost.addHeader("Authorization", "Basic " + token);
		UrlEncodedFormEntity entity  = new UrlEncodedFormEntity(postParameters, Charset.defaultCharset());
		httpPost.setEntity(entity);
		CloseableHttpResponse response = client.execute(httpPost);
		String responseq =  EntityUtils.toString(response.getEntity());
		return responseq;
	}
	
}
