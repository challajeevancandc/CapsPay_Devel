package com.capspay.upload.fms;

import static com.capspay.utils.ApplicationConstants.STR_PERIOD;

import java.io.File;
import java.io.IOException;
import java.net.URI;
import java.net.URL;
import java.nio.file.Files;
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.Map;

import org.apache.commons.io.FileUtils;

import org.apache.commons.lang.StringEscapeUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.Header;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.entity.FileEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicHeader;
import org.apache.http.util.EntityUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.amazonaws.services.s3.Headers;
import com.capspay.controller.common.CommonController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.UploadAPIDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.capspay.quartz.schedule.vo.AuthResponse;

@Service
@Transactional
public class UploadFileToS3Service {
	private static final Logger LOGGER = LoggerFactory.getLogger(UploadFileToS3Service.class);

	@Autowired
	CommonController commonController;

	@Autowired
	Environment environment;

	@Autowired
	GtnCalculationDao gtnCalculationDao;

	@Autowired
	FMSAPIRequestUtil fmsapiRequestUtil;
	
	@Autowired
	UploadAPIDao uploadAPIDao;
	
	@Autowired
	CommonDao commonDao;

	private  GeneratePreSignedURLResponseVO uploadStep1API(String token, FileDataVO fileDataVO) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		String appName=CommonUtil.appName();
		//appName=appName.equals(" ") ? "capspay-dev" : appName;
		ResponseVO responseVO = null;
		GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO = null;
		String url="";
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		Boolean isInvoice=fileDataVO.isStudioPlusRequest();
		/*
		 * as part of the ticket #18213, we found token difference 
		 * therfore overriding the current token with available token in DB to avoid
		 * ambiguity with the current token
		 */
		//commonDao.saveScheduleJobLog(paramId, jobType,"uploadStep1API token from method parameter: "+token);
		AuthResponse authresponse=commonController.fmsAuthentication(jobType);
		if (authresponse == null) {
			commonDao.saveScheduleJobLog("GeneratePreSignedURLResponseVO", jobType, "FMS Authentication failed");
			throw new AuthenticationException();
		}
		//commonDao.saveScheduleJobLog(paramId, jobType,"uploadStep1API token from authresponse: "+authresponse.getAccessToken());
		if(!token.equalsIgnoreCase(authresponse.getAccessToken())) {
			commonDao.saveScheduleJobLog(paramId, jobType,"uploadStep1API token does not match with available token in DB ");		
			token=authresponse.getAccessToken();
		}
		if(isInvoice !=null && isInvoice) {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_INVOICE+"?sourceAppName="+appName;
		}else {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_CHECK+"?sourceAppName="+appName;
		}
		try {
			commonDao.saveScheduleJobLog(paramId, jobType,"uploadStep1API url: "+url+" and isInvoice? :"+isInvoice);
			//headers.put("Abp.TenantId", environment.getProperty("TENANT_ID") );
			headers.put("Authorization", "Bearer " + token);
			headers.put("Accept", "application/json");
			commonDao.saveScheduleJobLog(paramId, jobType,"uploadStep1API token: "+headers.get("Authorization")+" and sourceAppName: "+appName);
			HttpResponse httpResponse = HttpClientUtil.getAPI(url, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			commonDao.saveScheduleJobLog(paramId, jobType,"uploadStep1API token: "+headers.get("Authorization")+" and sourceAppName: "+appName);
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			commonDao.saveScheduleJobLog(paramId, jobType, "uploadStep1API : "+objectMapper.writeValueAsString(responseVO));	
			generatePreSignedURLResponseVO = objectMapper.convertValue(responseVO.getResult(), GeneratePreSignedURLResponseVO.class);
			Map<String, String> headersFromFms = this.getFMSHeaders(httpResponse.getAllHeaders());
			generatePreSignedURLResponseVO.setHeaders(headersFromFms);
			
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Error occurred in uploadStep1API : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		commonDao.saveScheduleJobLog(paramId, jobType, "UploadFileToS3Service - > uploadStep1API ENDS");	
		return generatePreSignedURLResponseVO;
	}

	private Map<String, String> getFMSHeaders(Header[] allHeaders) {
		Map<String, String> headers = new HashMap<String, String>();
		for(Header header : allHeaders) {
			if(header.getName().contains("x-amz-server-side-encryption")) {
				headers.put(header.getName(), header.getValue());
			}
			if(header.getName().contains("x-amz-meta-appname")) {
				headers.put(header.getName(),header.getValue());
			}
		}
		return headers;
	}

	public String getFileContentType(File file ) {
	    String fileType = "Undetermined";
	    try
	    {
	        fileType = Files.probeContentType(file.toPath());
	    }
	    catch (IOException ioException)
	    {
			ExceptionUtils.getStackTrace(ioException);
	    }
	    if(fileType == null) {
	    	fileType = "text/plain";
	    }
	    return fileType;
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
	public  String upload(String token, FileDataVO fileDataVO, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uplod method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		FMSUploadUtilVO fMSUploadUtilVO;
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		String fileExt = fileDataVO.getFileExtn();
		fileDataVO.setProjectOrganizationId(fileDataVO.getProjectOrganizationId()==0?null:fileDataVO.getProjectOrganizationId());
		//Step 1 : Getting PreSigned URL from FMS 
		//LOGGER.info("generating presigned URL - "+fileDataVO.getInvoiceGroupId());
		commonDao.saveScheduleJobLog(paramId, jobType, "Generating Presigned URL");
		//LOGGER.info(fileDataVO.getInvoiceGroupId()+" - Token used for generating presigned URL  - "+token+" - "+new Timestamp(System.currentTimeMillis()));
		GeneratePreSignedURLResponseVO getPreSignedURLResponseVO = this.uploadStep1API(token, fileDataVO);
		
		if(getPreSignedURLResponseVO != null) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Upload API Request Success");
		}
		//Step 2 : Upload file into S3
		if(fileDataVO.getFileName() != null) {
			if(fileDataVO.isCostCodeUpload()) {
				file = new File(fileDataVO.getCostCodeExportPath()+"CLIENTDISK", fileDataVO.getFileName());
			} else {
				file = new File(environment.getProperty("MOUNT_PATH")+"/AdhocChecks/", fileDataVO.getFileName());
				if(!file.exists()) {
					commonDao.saveScheduleJobLog(paramId, jobType, "File does not exists in Server "+file.getName());
					fileExt = fileExt == null ? "pdf" : fileExt;
					if(file.getName().endsWith(".pdf") || file.getName().endsWith(".xls")) {
						file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName());
					}else {
						file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + STR_PERIOD + fileExt);
					}
				}
			}
			}
			//Uploading file to S3 bucket
			commonDao.saveScheduleJobLog(paramId, jobType, "Uploading file to S3 bucket for "+paramId+" : "+fileDataVO.getFileName());
			boolean status = commonController.uploadFileToS3(getPreSignedURLResponseVO, file, fileDataVO,jobType,paramId);
			
			if(!status) {
				commonDao.saveScheduleJobLog(paramId, jobType, "File upload to S3 failed for "+paramId+" : "+fileDataVO.getFileName());								
				return null;
			}	
			commonDao.saveScheduleJobLog(paramId, jobType, "File upload to S3 success for "+paramId+" : "+fileDataVO.getFileName());
			fileDataVO.setFileName(file.getName());
			if((environment.getProperty("BEA_TEMPLATE_ID")+"").equals(fileDataVO.getTemplateId()+"")) {
				fileDataVO.setBatchEntryFileRefId(getPreSignedURLResponseVO.getFileKey());
			}
			else {
			fileDataVO.setFileRefId(getPreSignedURLResponseVO.getFileKey());
			}
			fileDataVO.setToken(token);
			if(fileDataVO.isStudioPlusRequest()) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Prepare Report Upload Request Started for org: "+fileDataVO.getProjectOrganizationId());
				commonDao.saveScheduleJobLog(paramId, jobType, "invoice templateId ::: "+fileDataVO.getTemplateId()+
						"invoice metadata string ::: "+fileDataVO.getMetadata()
						+"invoice file ref ::: "+fileDataVO.getFileRefId());
				commonDao.saveScheduleJobLog(paramId, jobType, 
						"BAE metadata string ::: "+fileDataVO.getBatchEntryAuditMetadata()
						+"BAE file ref ::: "+fileDataVO.getBatchEntryFileRefId());
				fMSUploadUtilVO = fmsapiRequestUtil.prepareReportUploadRequest(file, fileDataVO);
				commonDao.saveScheduleJobLog(paramId, jobType, "Upload to FMS Request Completed for org: "+fileDataVO.getProjectOrganizationId());
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Prepare Check Upload Request Started for org: "+fileDataVO.getProjectOrganizationId());

				commonDao.saveScheduleJobLog(paramId, jobType, "Two invoice meta data :::"+fileDataVO.getInvoiceAuditMetadataMap()+" &&&  invoice meta data :::"+fileDataVO.getBatchEntryAuditMetadata());
				fMSUploadUtilVO = fmsapiRequestUtil.prepareCheckUploadRequest(file, fileDataVO);
				commonDao.saveScheduleJobLog(paramId, jobType, "Prepare Check Upload Request Completed for org: "+fileDataVO.getProjectOrganizationId());
			}
				
			//Step 3 : Initiating Simple file upload
			commonDao.saveScheduleJobLog(paramId, jobType, "Uploading file ref Id to FMS for "+paramId+" into orgid "+fileDataVO.getProjectOrganizationId()+" and URL: "+fMSUploadUtilVO.getURL());
			HttpResponse httpResponse =  HttpClientUtil.postAPI(fMSUploadUtilVO.getURL(), fMSUploadUtilVO.getBody(), fMSUploadUtilVO.getHeaders());
			String fMSUploadUtilObject=objectMapper.writeValueAsString(fMSUploadUtilVO);
			commonDao.saveScheduleJobLog(paramId, jobType, "Simple file upload status  : "+ httpResponse.getStatusLine().getStatusCode()+"json object : "+fMSUploadUtilObject);
			if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Successfully file uploaded to FMS for "+paramId);
				//LOGGER.info("Successfully file uploaded to FMS - "+fileDataVO.getInvoiceGroupId());
				responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
				String refId = String.valueOf(responseVO.getResult());
				//TODO need to edit for version id
				String versionId = String.valueOf(responseVO.getResult());
				commonDao.saveScheduleJobLog(paramId, jobType, "File Ref ID : "+refId);
				return fileDataVO.isStudioPlusUserRequest() ? refId+"#"+versionId : refId;
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Simple File Upload to FMS failed for : "+paramId+" - "+httpResponse.getStatusLine().getStatusCode()+" Due to "+httpResponse.getStatusLine().getReasonPhrase());
			    throw new Exception("Simple File Upload to FMS failed for: "+paramId+" - "+httpResponse.getStatusLine().getStatusCode()+" Due to "+httpResponse.getStatusLine().getReasonPhrase());
			
			}	
		//return null;
	}

}
