package com.capspay.quartz.schedule;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.net.URISyntaxException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.http.Consts;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.StringEntity;
import org.apache.http.entity.mime.MultipartEntityBuilder;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FMSMeta;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.FileReferenceVO;
import com.capspay.quartz.schedule.vo.FmsMetaVo;
import com.capspay.quartz.schedule.vo.Metadata;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;


/**
 * 
 * @author vyella
 * @since 22-July-2019
 * This <p> UploadAPIService </p> class have FMS API calls to upload file and authentication
 */
@Service
public class UploadAPIService {
	private static final Logger LOGGER = LoggerFactory.getLogger(UploadAPIService.class);


	@Autowired
	Environment environment;


	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	/**
	 * @param fileDetails
	 * @throws Exception
	 */
	public  Map<String , FMSDataVO> uploadCall(FileDataVO fileDetails, Map<String, Object> map, Map<String , FMSDataVO> responseMap)throws Exception {
		MetadataResponseVO metadataResponseVO = null;
		FMSDataVO fmsDataVo = null;
		if(!responseMap.containsKey("FMS-DATA")) {
			ResponseVO responseVO = checkTenantExist();
			if(responseVO == null) {
				throw new AuthenticationException();
			}
			LOGGER.info("Tenant exist in FMS ");
			AuthResponse authResponse = authenticate();
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
			String templateId = environment.getProperty("TEMPLATE_ID");
			if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
				templateId = environment.getProperty("INVOICE_TEMPLATE_ID");
			}
			 metadataResponseVO = getTenantMetadata(authResponse.getAccessToken(), templateId);
			fmsDataVo = new FMSDataVO();
			fmsDataVo.setToken(authResponse.getAccessToken());
			fmsDataVo.setMetadataResponseVO(metadataResponseVO);
			responseMap.put("FMS-DATA", fmsDataVo);
		} else {
			fmsDataVo = responseMap.get("FMS-DATA");
		}
		metadataResponseVO = fmsDataVo.getMetadataResponseVO();
		String metadataStr = this.prepareMetadata(metadataResponseVO, map);
		if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
			this.uploadInvoicePacket(fmsDataVo.getToken(), fileDetails, metadataStr, map);
		} else {
			if(fileDetails.getIsOverride() != null && fileDetails.getIsOverride() == true) {
				this.replaceFileInFMS(fmsDataVo.getToken(), fileDetails, metadataStr, map);
			} else {
				this.upload(fmsDataVo.getToken(), fileDetails, metadataStr, map);
			}
		}
		
		return responseMap;
	}
	
	public  String uploadCall(FileDataVO fileDetails, Map<String, Object> map)throws Exception {
		
		ResponseVO responseVO = checkTenantExist();
		if(responseVO == null) {
			throw new AuthenticationException();
		}
		LOGGER.info("Tenant exist in FMS ");
		AuthResponse authResponse = authenticate();
		if(authResponse == null || authResponse.getAccessToken() == null) {
			throw new AuthenticationException();
		}
		MetadataResponseVO metadataResponseVO = null;
		String metadataStr = null;
		if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
			//metadataResponseVO = getTenantMetadata(authResponse.getAccessToken(), environment.getProperty("INVOICE_TAB_TEMPLATE_ID"));
		} else {
			metadataResponseVO = getTenantMetadata(authResponse.getAccessToken(), environment.getProperty("TEMPLATE_ID"));
			 metadataStr = this.prepareMetadata(metadataResponseVO, map);
		}
		if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
			return this.uploadInvoiceTabfile(authResponse.getAccessToken(), fileDetails, metadataStr);
		} else {
			return this.upload(authResponse.getAccessToken(), fileDetails, metadataStr, map);
		}
	}


	private String prepareMetadata(MetadataResponseVO metadataResponseVO, Map<String, Object> map) {
		String result = null;
		try {
			List<FMSMeta> FMSMetaList = new ArrayList<>(); 
			FMSMeta FMSMeta = null;
			String key = null;
			for(Metadata metadata : metadataResponseVO.getResult().getItems()) {
				key = metadata.getId().toUpperCase();
				if(map.containsKey(key)) {
					if(map.get(key) == null) {
						continue;
					}
					FMSMeta = new FMSMeta();
					FMSMeta.setKey(metadata.getId());
					FMSMeta.setVal(map.get(key));
					FMSMetaList.add(FMSMeta);
				}
			}
			FmsMetaVo FmsMetaVo =new FmsMetaVo();
			FmsMetaVo.setMetadata(FMSMetaList);
			ObjectMapper mapper = new ObjectMapper();
			result = mapper.writeValueAsString(FmsMetaVo);
			//LOGGER.info(result);
		} catch (JsonProcessingException e) {
			e.printStackTrace();
		}
		return result;
	}


	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	private  ResponseVO checkTenantExist() throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		try {
			StringEntity input = new StringEntity("{\'tenancyName\':\'"+environment.getProperty("TENANT_NAME")+"\'}"); 
			input.setContentType("application/json");
			headers.put("Content-Type", environment.getProperty("CONTENT_TYPE"));
			HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.IS_TENANT_URL, input, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return responseVO;
	}

	private  MetadataResponseVO getTenantMetadata(String token, String templateId) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		MetadataResponseVO responseVO = null;
		try {
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID") );
			headers.put("Authorization", "Bearer " + token);
			headers.put("Accept", "application/json");
			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_METADATA_URL + "?TemplateId="+templateId, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), MetadataResponseVO.class);
			//LOGGER.info(objectMapper.writeValueAsString(responseVO));
			//MetadataItems metadataItems = (MetadataItems) responseVO.getResult();
			LOGGER.info(responseVO.getSuccess());
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return responseVO;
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
			StringEntity input = new StringEntity("{\'userNameOrEmailAddress\':\'" + environment.getProperty("FMS_USER_NAME") + "\', \'password\':\'" + environment.getProperty("FMS_USER_PWD") + "\'}"); 
			input.setContentType("application/json");
			headers.put("Content-Type", "application/json");
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID"));
			HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			LOGGER.info( "Authentication API : " + httpResponse.getStatusLine().getStatusCode() + "");
			authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return authResponse;
	}

	/**
	 * 
	 * @param token
	 * @param fileDetails
	 * @throws Exception
	 */
	public  String upload(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uplod method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		//for (FileDataVO fileDataVO : fileDetails) {
		File file =  null;
		if(fileDataVO.getFileName() != null) {
			file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
			
			
			if(fileDataVO.getFileRefId() == null && fileDataVO.getFileName() != null) {
				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				//System.out.println("meta : " +  meta);
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getFileName())
				.setParameter("organizationId", environment.getProperty("ORGANIZATION_ID") != null ?environment.getProperty("ORGANIZATION_ID"): "0")
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("TEMPLATE_ID"))
				//.addParameter("isScanFile", "true")
				.addParameter("fileMetadata", meta);
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id: " + refId);
					// Call save file reference id in Rp_Report_Audit table
					gtnCalculationDao.updatePaySheetForFMS(fileDataVO.getPaySheetId(), refId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				}
			} else {
				if(fileDataVO.getFileRefId() != null) 
					LOGGER.info("File saved already");
				LOGGER.info("File saved already ");
			}
		}
		//}
		return null;
	}

	
	private String replaceFileInFMS(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws ClientProtocolException, IOException, URISyntaxException {
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		//for (FileDataVO fileDataVO : fileDetails) {
		File file =  null;
		file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
		HttpResponse httpResponse = null;
		Map<String, String> headers = new HashMap<String,String>();
		LOGGER.info(file.getName());
		ContentType contentType = ContentType.create("application/pdf");

		MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();
		System.out.println("meta : " +  meta);
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.REPLACE_FILE_URL);

		uriBuilder.setParameter("organizationId", environment.getProperty("ORGANIZATION_ID")  != null?environment.getProperty("ORGANIZATION_ID").toString():"0")
		.addParameter("templateId", environment.getProperty("TEMPLATE_ID"))
		.addParameter("fileKey", fileDataVO.getFileRefId());
		headers.put("Authorization", "Bearer " + token);
		httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

		LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
		if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
			// Call save IS_OVERRIDE flag to 0
			gtnCalculationDao.updatePaySheetForFMSIsOverride(fileDataVO.getPaySheetId());
			LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
			return null;
		}
		return null;
	}

	public String getPreSignedURLByReferenceID(String referenceId) throws Exception {
		ResponseVO responseVO = checkTenantExist();
		if(responseVO == null) {
			throw new AuthenticationException();
		}
		LOGGER.info("Tenant exist in FMS ");
		AuthResponse authResponse = authenticate();
		if(authResponse == null || authResponse.getAccessToken() == null) {
			throw new AuthenticationException();
		}
		Map<String, String> headers = new HashMap<String,String>();
		try {
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID") );
			headers.put("Authorization", "Bearer " + authResponse.getAccessToken());

			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL + "?fileId="+referenceId + "&expirationHours=24", headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			FileReferenceVO FileReferenceVO = objectMapper.readValue(responseEntity.getContent(), FileReferenceVO.class);
			LOGGER.info(FileReferenceVO.getSuccess() + "");
			return FileReferenceVO.getResult();
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
	}


	/**
	 * 
	 * @param token
	 * @param fileDetails
	 * @throws Exception
	 */
	public  String uploadInvoicePacket(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uplod method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		if(fileDataVO.getFileName() != null) {
			file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
			if(fileDataVO.getFileRefId() == null && fileDataVO.getFileName() != null) {
				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				//System.out.println("meta : " +  meta);
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getFileName())
				.setParameter("organizationId", fileDataVO.getProjectOrganizationId() != null?String.valueOf(fileDataVO.getProjectOrganizationId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
				//.addParameter("isScanFile", "true")
				//parentBinaryObjectId vvalue null
				.addParameter("fileMetadata", meta);
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);
				String batchEntryAuditFileId = null;
				String costCodeAuditFileId = null;
				try {
					fileDataVO.setBatchEntryAuditMetadata(meta);
					batchEntryAuditFileId = this.uploadBatchEntryAuditFile(token, fileDataVO, map);
				}catch (Exception e) {
					LOGGER.error("Error occurred while uploading Batch entry audit report");
				}
				try {
					fileDataVO.setCostCodeMetadata(meta);
					costCodeAuditFileId = this.uploadCostCodeAuditFile(token, fileDataVO, map);
				}catch (Exception e) {
					LOGGER.error("Error occurred while uploading Cost Code report");
				}
				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id: " + refId);
					// Call save file reference id in invoiceGroup table table
					invoiceDao.updateInvoiceGroupForFMS(fileDataVO.getInvoiceGroupId(), refId, batchEntryAuditFileId, costCodeAuditFileId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				}
			} else {
				if(fileDataVO.getFileRefId() != null) 
					LOGGER.info("File saved already");
				LOGGER.info("File saved already ");
			}
		}
		return null;
	}

	public  String uploadInvoiceTabfile(String token, FileDataVO fileDataVO, String meta) throws Exception {
		LOGGER.info("Inside uplod method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		if(fileDataVO.getFileName() != null) {
			String contentTypeStr = fileDataVO.getFile().getContentType();
			if(contentTypeStr != null && contentTypeStr.contains("x-zip-compressed")) {
				contentTypeStr = "application/zip";
			}
			file = this.convertMultiPartToFile(fileDataVO.getFile());//new File(, fileDataVO.getFileName() + ".pdf");
				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create(contentTypeStr);

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				//System.out.println("meta : " +  meta);
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getFileName())
				.addParameter("parentBinaryObjectId", fileDataVO.getFileRefId());	
				
				
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id: " + refId);
					// Call save file reference id in invoiceGroup table table
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				} else {
					throw new Exception("Upload failed from FMS");
				}
			
		}
		return null;
	}
	private File convertMultiPartToFile(MultipartFile file ) throws IOException
    {
        File convFile = new File( environment.getProperty("FILESERVER_OUTPATH") +file.getOriginalFilename() );
        FileOutputStream fos = new FileOutputStream( convFile );
        fos.write( file.getBytes() );
        fos.close();
        return convFile;
    }
	
	public  String uploadBatchEntryAuditFile(String token, FileDataVO fileDataVO, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uploadBatchEntryAuditFile method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		try {
			if(fileDataVO.getBatchEntryAuditFileName() != null) {
				file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getBatchEntryAuditFileName() + ".pdf");

				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getBatchEntryAuditFileName())
				.setParameter("organizationId", fileDataVO.getProjectOrganizationId() != null?String.valueOf(fileDataVO.getProjectOrganizationId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("BATCH_ENTRY_TEMPLATE_ID"))
				//parentBinaryObjectId value null
				.addParameter("fileMetadata", fileDataVO.getBatchEntryAuditMetadata());
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id of batch entry audit : " + refId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				}
			
			}
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
		
		return null;
	}
	
	public  Map<String , FMSDataVO> uploadClientBEACall(FileDataVO fileDetails, Map<String, Object> map, Map<String , FMSDataVO> responseMap)throws Exception {
		MetadataResponseVO metadataResponseVO = null;
		FMSDataVO fmsDataVo = null;
		if(!responseMap.containsKey("FMS-DATA")) {
			ResponseVO responseVO = checkTenantExist();
			if(responseVO == null) {
				throw new AuthenticationException();
			}
			LOGGER.info("Tenant exist in FMS ");
			AuthResponse authResponse = authenticate();
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
			String templateId = environment.getProperty("INVOICE_TEMPLATE_ID");
			metadataResponseVO = getTenantMetadata(authResponse.getAccessToken(), templateId);
			fmsDataVo = new FMSDataVO();
			fmsDataVo.setToken(authResponse.getAccessToken());
			fmsDataVo.setMetadataResponseVO(metadataResponseVO);
			responseMap.put("FMS-DATA", fmsDataVo);
		} else {
			fmsDataVo = responseMap.get("FMS-DATA");
		}
		metadataResponseVO = fmsDataVo.getMetadataResponseVO();
		String metadataStr = this.prepareMetadata(metadataResponseVO, map);
		fileDetails.setClientBatchEntryAuditMetadata(metadataStr);
		String fileRefId = invoiceDao.getCBEAFileRefIdByInvoiceGroupID(fileDetails.getInvoiceGroupId());
		if(fileRefId != null && !(fileRefId.isEmpty())) {
			fileDetails.setFileRefId(fileRefId);
			this.replaceFileInFMSForCBEAPreInvoice(fmsDataVo.getToken(), fileDetails, metadataStr, map);
		} else {
			this.uploadClientBatchEntryAuditFile(fmsDataVo.getToken(), fileDetails, map);
		}
		return responseMap;
	}
	
	public  String uploadClientBatchEntryAuditFile(String token, FileDataVO fileDataVO, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uploadClientBatchEntryAuditFile method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		try {
			if(fileDataVO.getFileName() != null) {
				file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");

				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getFileName())
				.setParameter("organizationId", fileDataVO.getProjectOrganizationEditsId() != null?String.valueOf(fileDataVO.getProjectOrganizationEditsId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
				//parentBinaryObjectId value null
				.addParameter("fileMetadata", fileDataVO.getClientBatchEntryAuditMetadata());
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id: " + refId);
					// Call save file reference id in invoiceGroup table table
					invoiceDao.updateClientBEAUploadRefId(fileDataVO.getInvoiceGroupId(), refId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				}
			
			}
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
		
		return null;
	}
	
	public  Map<String , FMSDataVO> uploadPreInvoiceCall(FileDataVO fileDetails, Map<String, Object> map, Map<String , FMSDataVO> responseMap)throws Exception {
		MetadataResponseVO metadataResponseVO = null;
		FMSDataVO fmsDataVo = null;
		if(!responseMap.containsKey("FMS-DATA")) {
			ResponseVO responseVO = checkTenantExist();
			if(responseVO == null) {
				throw new AuthenticationException();
			}
			LOGGER.info("Tenant exist in FMS ");
			AuthResponse authResponse = authenticate();
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
			String templateId = environment.getProperty("INVOICE_TEMPLATE_ID");
			metadataResponseVO = getTenantMetadata(authResponse.getAccessToken(), templateId);
			fmsDataVo = new FMSDataVO();
			fmsDataVo.setToken(authResponse.getAccessToken());
			fmsDataVo.setMetadataResponseVO(metadataResponseVO);
			responseMap.put("FMS-DATA", fmsDataVo);
		} else {
			fmsDataVo = responseMap.get("FMS-DATA");
		}
		metadataResponseVO = fmsDataVo.getMetadataResponseVO();
		String metadataStr = this.prepareMetadata(metadataResponseVO, map);
		fileDetails.setPreInvoiceAuditMetadata(metadataStr);
		String fileRefId = invoiceDao.getFileRefIdByInvoiceGroupID(fileDetails.getInvoiceGroupId().intValue());
		if(fileRefId != null && !(fileRefId.isEmpty())) {
			this.replaceFileInFMSForCBEAPreInvoice(fmsDataVo.getToken(), fileDetails, metadataStr, map);
		} else {
			this.uploadPreInvoiceAuditFile(fmsDataVo.getToken(), fileDetails, map);
		}
		return responseMap;
	}
	
	public  String uploadPreInvoiceAuditFile(String token, FileDataVO fileDataVO, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uploadPreInvoiceAuditFile method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		try {
			if(fileDataVO.getFileName() != null) {
				file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");

				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getFileName())
				.setParameter("organizationId", fileDataVO.getProjectOrganizationEditsId() != null?String.valueOf(fileDataVO.getProjectOrganizationEditsId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
				//parentBinaryObjectId value null
				.addParameter("fileMetadata", fileDataVO.getPreInvoiceAuditMetadata());
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String preInvoiceAuditFileId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id: " + preInvoiceAuditFileId);
					// Call save file reference id in invoiceGroup table table
					invoiceDao.updatePreInvoiceUploadRefId(fileDataVO.getInvoiceGroupId(), preInvoiceAuditFileId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return preInvoiceAuditFileId;
				}
			
			}
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
		
		return null;
	}
	
	public  String uploadCostCodeAuditFile(String token, FileDataVO fileDataVO, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uploadCostCodeAuditFile method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		try {
			if(fileDataVO.getCostCodeAuditFileName() != null) {
				file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getCostCodeAuditFileName() + ".pdf");

				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getCostCodeAuditFileName())
				.setParameter("organizationId", fileDataVO.getProjectOrganizationId() != null?String.valueOf(fileDataVO.getProjectOrganizationId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
				//parentBinaryObjectId value null
				.addParameter("fileMetadata", fileDataVO.getCostCodeMetadata());
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id of cost code audit : " + refId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				}
			
			}
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
		
		return null;
	}
	
	private String replaceFileInFMSForCBEAPreInvoice(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws ClientProtocolException, IOException, URISyntaxException {
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		//for (FileDataVO fileDataVO : fileDetails) {
		File file =  null;
		file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
		HttpResponse httpResponse = null;
		Map<String, String> headers = new HashMap<String,String>();
		LOGGER.info(file.getName());
		ContentType contentType = ContentType.create("application/pdf");

		MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();
		System.out.println("meta : " +  meta);
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.REPLACE_FILE_URL);

		uriBuilder.setParameter("organizationId", fileDataVO.getProjectOrganizationEditsId() != null?String.valueOf(fileDataVO.getProjectOrganizationEditsId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
		.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
		.addParameter("fileKey", fileDataVO.getFileRefId());
		headers.put("Authorization", "Bearer " + token);
		httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

		LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
		if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
			// Call save IS_OVERRIDE flag to 0
			//gtnCalculationDao.updatePaySheetForFMSIsOverride(fileDataVO.getPaySheetId());
			String versionId = String.valueOf(responseVO.getResult());
			LOGGER.info("verion Id of CBEA audit : " + versionId);
			LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
			return null;
		}
		return null;
	}

	public  Map<String , FMSDataVO> uploadInvoiceCall(FileDataVO fileDetails, Map<String, Object> map, Map<String , FMSDataVO> responseMap)throws Exception {
		MetadataResponseVO metadataResponseVO = null;
		FMSDataVO fmsDataVo = null;
		if(!responseMap.containsKey("FMS-DATA")) {
			ResponseVO responseVO = checkTenantExist();
			if(responseVO == null) {
				throw new AuthenticationException();
			}
			LOGGER.info("Tenant exist in FMS ");
			AuthResponse authResponse = authenticate();
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
			String templateId = environment.getProperty("TEMPLATE_ID");
			if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
				templateId = environment.getProperty("INVOICE_TEMPLATE_ID");
			}
			 metadataResponseVO = getTenantMetadata(authResponse.getAccessToken(), templateId);
			fmsDataVo = new FMSDataVO();
			fmsDataVo.setToken(authResponse.getAccessToken());
			fmsDataVo.setMetadataResponseVO(metadataResponseVO);
			responseMap.put("FMS-DATA", fmsDataVo);
		} else {
			fmsDataVo = responseMap.get("FMS-DATA");
		}
		metadataResponseVO = fmsDataVo.getMetadataResponseVO();
		String metadataStr = this.prepareMetadata(metadataResponseVO, map);
		if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
			this.uploadInvoice(fmsDataVo.getToken(), fileDetails, metadataStr, map);
		} else {
			if(fileDetails.getIsOverride() != null && fileDetails.getIsOverride() == true) {
				this.replaceFileInFMS(fmsDataVo.getToken(), fileDetails, metadataStr, map);
			} else {
				this.upload(fmsDataVo.getToken(), fileDetails, metadataStr, map);
			}
		}
		
		return responseMap;
	}
	
	public  String uploadInvoice(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws Exception {
		LOGGER.info("Inside uplod method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		if(fileDataVO.getFileName() != null) {
			file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
			if(fileDataVO.getFileRefId() == null && fileDataVO.getFileName() != null) {
				HttpResponse httpResponse = null;
				Map<String, String> headers = new HashMap<String,String>();
				LOGGER.info(file.getName());
				ContentType contentType = ContentType.create("application/pdf");

				MultipartEntityBuilder builder = MultipartEntityBuilder.create();
				builder.setCharset(Consts.UTF_8);
				builder.addBinaryBody("file", file, contentType, file.getName());
				HttpEntity multipart = builder.build();
				//System.out.println("meta : " +  meta);
				URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

				uriBuilder.setParameter("displayName", fileDataVO.getFileName())
				.setParameter("organizationId", fileDataVO.getProjectOrganizationInvoicesId() != null?String.valueOf(fileDataVO.getProjectOrganizationInvoicesId()):environment.getProperty("INVOICE_ORGANIZATION_ID"))
				.setParameter("fileState",environment.getProperty("FILE_STATE") )
				.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
				//.addParameter("isScanFile", "true")
				//parentBinaryObjectId vvalue null
				.addParameter("fileMetadata", meta);
				headers.put("Authorization", "Bearer " + token);
				httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);
				LOGGER.info( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					LOGGER.info("File Ref Id: " + refId);
					// Call save file reference id in invoiceGroup table table
					invoiceDao.updateInvoiceGroupForUploadInvoice(fileDataVO.getInvoiceGroupId(), refId);
					LOGGER.info(httpResponse.getStatusLine().getStatusCode() + " ");
					return refId;
				}
			} else {
				if(fileDataVO.getFileRefId() != null) 
					LOGGER.info("File saved already");
				LOGGER.info("File saved already ");
			}
		}
		return null;
	}

}
