package com.capspay.utils;

import java.io.IOException;
import java.net.URI;
import java.util.Map;
import java.util.Map.Entry;

import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.client.CredentialsProvider;
import org.apache.http.client.HttpClient;
import org.apache.http.client.methods.HttpGet;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.impl.client.HttpClientBuilder;

public class HttpClientUtil {
	/**
	 * 
	 * @param URL
	 * @param body
	 * @param headers
	 * @return
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	public static HttpResponse postAPI(String URL, HttpEntity body, Map<String, String> headers) throws ClientProtocolException, IOException {
		HttpPost request = new HttpPost(URL);
		request.setEntity(body);
		if(headers != null && !headers.isEmpty()) {
			request = prepareHeaders(headers, request);
		}
		HttpClient client = HttpClientBuilder.create().build();
		HttpResponse httpResponse = client.execute(request);
		return httpResponse;
	}
	
	/**
	 * 
	 * @param URL
	 * @param body
	 * @param headers
	 * @return
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	public static HttpResponse putAPI(String URL, HttpEntity body, Map<String, String> headers) throws ClientProtocolException, IOException {
		HttpPut request = new HttpPut(URL);
		request.setEntity(body);
		if(headers != null && !headers.isEmpty()) {
			request = prepareHeaders(headers, request);
		}
		HttpClient client = HttpClientBuilder.create().build();
		HttpResponse httpResponse = client.execute(request);
		return httpResponse;
	}


	/**
	 * 
	 * @param headers
	 * @param request
	 * @return
	 */
	private static HttpPost prepareHeaders(Map<String, String> headers, HttpPost request) {
		for(Entry<String,String> entry : headers.entrySet()) {
			request.addHeader(entry.getKey(), entry.getValue());
		}
		return request;
	}
	
	/**
	 * 
	 * @param headers
	 * @param request
	 * @return
	 */
	private static HttpPut prepareHeaders(Map<String, String> headers, HttpPut request) {
		for(Entry<String,String> entry : headers.entrySet()) {
			request.addHeader(entry.getKey(), entry.getValue());
		}
		return request;
	}
	
	private static HttpGet prepareHeaders(Map<String, String> headers, HttpGet request) {
		for(Entry<String,String> entry : headers.entrySet()) {
			String key = StringEscapeUtils.escapeHtml4(entry.getKey());
			String value = StringEscapeUtils.escapeHtml4(entry.getValue());
			request.addHeader(key, value);
		}
		return request;
	}

	/**
	 * 
	 * @param URL
	 * @param body
	 * @param headers
	 * @return
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	public static HttpResponse postAPI(URI URL, HttpEntity body, Map<String, String> headers) throws ClientProtocolException, IOException {
		HttpPost request = new HttpPost(URL);
		request.setEntity(body);
		if(headers != null && !headers.isEmpty()) {
			request = prepareHeaders(headers, request);
		}
		HttpClient client = HttpClientBuilder.create().build();
		HttpResponse httpResponse = client.execute(request);

		return httpResponse;
	}

	public static HttpResponse getAPI(String URL, Map<String, String> headers) throws ClientProtocolException, IOException {
		HttpGet request = new HttpGet(URL);
		if(headers != null && !headers.isEmpty()) {
			request = prepareHeaders(headers, request);
		}
		HttpClient client = HttpClientBuilder.create().build();
		HttpResponse httpResponse = client.execute(request);

		return httpResponse;
	}
	
	public static HttpResponse postAPIBasiAuth(String URL, HttpEntity body, Map<String, String> headers, CredentialsProvider provider) throws ClientProtocolException, IOException {
		HttpPost request = new HttpPost(URL);
		request.setEntity(body);
		if(headers != null && !headers.isEmpty()) {
			request = prepareHeaders(headers, request);
		}
		HttpClient client = HttpClientBuilder.create().setDefaultCredentialsProvider(provider).build();
		HttpResponse httpResponse = client.execute(request);
		return httpResponse;
	}

}
