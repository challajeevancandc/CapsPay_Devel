package com.capspay.upload.fms;

import java.io.BufferedReader;
import java.io.DataOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;

import org.apache.commons.lang.StringEscapeUtils;
import org.apache.http.Header;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.entity.FileEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicHeader;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.amazonaws.services.s3.Headers;
import com.amazonaws.services.s3.model.SSEAlgorithm;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.crystaldecisions.jakarta.poi.poifs.filesystem.Entry;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service
public class UploadFileToS3Service {
	private static final Logger LOGGER = LoggerFactory.getLogger(UploadFileToS3Service.class);


	@Autowired
	Environment environment;

	@Autowired
	GtnCalculationDao gtnCalculationDao;

	@Autowired
	FMSAPIRequestUtil fmsapiRequestUtil;


	private  GeneratePreSignedURLResponseVO uploadStep1API(String token) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO = null;
		try {
			//headers.put("Abp.TenantId", environment.getProperty("TENANT_ID") );
			headers.put("Authorization", "Bearer " + token);
			headers.put("Accept", "application/json");
			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_NEWFILE_PRE_SIGNED_URL, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			LOGGER.info(objectMapper.writeValueAsString(responseVO));
			generatePreSignedURLResponseVO = objectMapper.convertValue(responseVO.getResult(), GeneratePreSignedURLResponseVO.class);
			Map<String, String> headersFromFms = this.getFMSHeaders(httpResponse.getAllHeaders()); 
			generatePreSignedURLResponseVO.setHeaders(headersFromFms);
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return generatePreSignedURLResponseVO;
	}




	private Map<String, String> getFMSHeaders(Header[] allHeaders) {
		Map<String, String> headers = new HashMap<String, String>();
		for(Header header : allHeaders) {
			if(header.getName().contains("x-amz-server-side-encryption")) {
				headers.put(header.getName(), header.getValue());
			}
		}
		return headers;
	}

	public  boolean uploadFileUsingPreSignedURL(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file) throws IOException {
		try {
			if(generatePreSignedURLResponseVO.getPresignedUrl() != null && !generatePreSignedURLResponseVO.getPresignedUrl().isEmpty()) {
				URL url = new URL(generatePreSignedURLResponseVO.getPresignedUrl());
				// Create the connection and use it to upload the new object using the pre-signed URL.
				HttpURLConnection connection = (HttpURLConnection) url.openConnection();
				connection.setDoOutput(true);
				connection.setRequestProperty("Content-Type", "application/pdf; charset=utf-8");
				connection.setRequestProperty("x-amz-server-side-encryption", "AES256");
				connection.setRequestMethod("PUT");
				long space = file.getTotalSpace();
				byte[] buf = new byte[(int)space];
				InputStream is = new FileInputStream(file);
				DataOutputStream out = new DataOutputStream(connection.getOutputStream());
                String bufstr = buf.toString().replaceAll("[^\\w\\s]", "");
                buf = bufstr.getBytes();
				int c = 0;
				while ((c = is.read(buf, 0, buf.length)) > 0) {
					out.write(buf, 0, c);
					out.flush();
				}
				out.close();
				is.close();
				// Check the HTTP response code. To complete the upload and make the object available, 
				// you must interact with the connection object in some way.
				int status  = connection.getResponseCode();
				
				BufferedReader br = null;
				String strCurrentLine;
				if (connection.getResponseCode() == 200) {
				    br = new BufferedReader(new InputStreamReader(connection.getInputStream()));
				    strCurrentLine = StringEscapeUtils.escapeHtml(br.readLine());
				        while (strCurrentLine  != null) {
				               System.out.println(strCurrentLine);
				        }
				} else {
				    br = new BufferedReader(new InputStreamReader(connection.getErrorStream()));
				    strCurrentLine = StringEscapeUtils.escapeHtml(br.readLine());
				        while (strCurrentLine  != null) {
				               System.out.println(strCurrentLine);
				        }
				}
				if(status == 200 ) {
					return true;
				} else {
					return false;
				}
			} 

		} catch (Exception e) {
			// The call was transmitted successfully, but Amazon S3 couldn't process 
			// it, so it returned an error response.
			e.printStackTrace();
			return false;
		} 
		return false;
	}
	
	
	private boolean uploadFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file) {
		try {
			if(generatePreSignedURLResponseVO.getPresignedUrl() != null && !generatePreSignedURLResponseVO.getPresignedUrl().isEmpty()) {
				URL url = new URL(generatePreSignedURLResponseVO.getPresignedUrl());
				// Create the connection and use it to upload the new object using the pre-signed URL.
				HttpPut putreq = new HttpPut(URI.create(url.toExternalForm()));
				putreq = this.prepareHeaders(generatePreSignedURLResponseVO.getHeaders(), putreq);
				putreq.addHeader(new BasicHeader(Headers.CONTENT_TYPE,
						"application/pdf"));
				
				putreq.setEntity(new FileEntity(file));
				CloseableHttpClient httpclient = HttpClients.createDefault();
				CloseableHttpResponse response = httpclient.execute(putreq);
				
				int status  = response.getStatusLine().getStatusCode();
				if(status == 200 ) {
					return true;
				} else {
					return false;
				}
			} 

		} catch (Exception e) {
			// The call was transmitted successfully, but Amazon S3 couldn't process 
			// it, so it returned an error response.
			e.printStackTrace();
			return false;
		} 
		return false;
	}

	private HttpPut prepareHeaders(Map<String, String> headers, HttpPut putreq) {
		for(Map.Entry<String, String> entry : headers.entrySet()) {
			putreq.addHeader(new BasicHeader(entry.getKey(),
					entry.getValue())); 
		}
		return putreq;
	}
	


	/**
	 * Upload method for all file to FMS(Invoice, Checks, Batch entry audit and etc files )
	 * @param token
	 * @param fileDataVO
	 * @param meta
	 * @param map
	 * @return
	 * @throws Exception
	 */
	public  String upload(String token, FileDataVO fileDataVO,  Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uplod method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;

		//Step 1 : Getting PreSigned URL from FMS 
		GeneratePreSignedURLResponseVO getPreSignedURLResponseVO = this.uploadStep1API(token);

		//Step 2 : Upload file into S3
		if(fileDataVO.getFileName() != null) {
			file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
			boolean status = this.uploadFileToS3(getPreSignedURLResponseVO, file);
			if(!status) {
				LOGGER.error("File upload failed from S3");
				return null;
			}
			fileDataVO.setFileName(file.getName());
			fileDataVO.setFileRefId(getPreSignedURLResponseVO.getFileKey());
			fileDataVO.setToken(token);
			FMSUploadUtilVO fMSUploadUtilVO = fmsapiRequestUtil.prepareCheckUploadRequest(file, fileDataVO);
			HttpResponse httpResponse =  HttpClientUtil.postAPI(fMSUploadUtilVO.getURL(), fMSUploadUtilVO.getBody(), fMSUploadUtilVO.getHeaders());

			LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
			if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
				responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
				String refId = String.valueOf(responseVO.getResult());
				LOGGER.info("File Ref Id: " + refId);
				return refId;
			}
		}
		return null;
	}

}
