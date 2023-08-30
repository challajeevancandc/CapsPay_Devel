package com.capspay.quartz.schedule;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.net.URISyntaxException;
import java.net.URLEncoder;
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
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.amazonaws.util.StringUtils;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.UploadAPIDao;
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
import com.capspay.upload.fms.UploadFileToS3Service;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.capspay.utils.UploadTypeEnum;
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
	//private static final Logger LOGGER = LoggerFactory.getLogger(UploadAPIService.class);


	@Autowired
	Environment environment;


	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	UploadAPIDao uploadAPIDao;
	
	@Autowired
	UploadFileToS3Service uploadFileToS3Service;
	
	@Autowired
	CommonDao commonDao;
	
	/**
	 * @param fileDetails
	 * @throws Exception
	 */
	public  Map<String , FMSDataVO> uploadCall(FileDataVO fileDetails, Map<String, Object> map, 
			Map<String, FMSDataVO> responseMap, AuthResponse authResponse)throws Exception {
		MetadataResponseVO metadataResponseVO = null;
		String paramId = fileDetails.getCheckNumber()== null ? fileDetails.getInvoiceGroupId().toString() : fileDetails.getCheckNumber();
		String jobType = fileDetails.getCheckNumber()== null ? "invp" : "chkStub";
		FMSDataVO fmsDataVo = null;
		if(!responseMap.containsKey("FMS-DATA")) {
			ResponseVO responseVO = checkTenantExist();
			if(responseVO == null) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Tenant does not exist");
				throw new AuthenticationException();
			}
			
			if(authResponse == null || authResponse.getAccessToken() == null) {
				commonDao.saveScheduleJobLog(paramId, jobType, "No Token");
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
		
		// convert metadata map to string
		String metadataStr = this.prepareMetadata(metadataResponseVO, map);

		// Check this upload is from invoice/check  process
		if(fileDetails.getIsInvoiceReport() != null && fileDetails.getIsInvoiceReport() == true) {
			commonDao.saveScheduleJobLog(paramId, jobType, "upload Invoice Packet Started");
			this.uploadInvoicePacket(fmsDataVo.getToken(), fileDetails, metadataStr, map);
			commonDao.saveScheduleJobLog(paramId, jobType, "upload Invoice Packet Completed");
		} else {
			if(fileDetails.getIsOverride() != null && fileDetails.getIsOverride() == true) {
				commonDao.saveScheduleJobLog(paramId, jobType, "replace File In FMS Started");
				String result = this.replaceFileInFMS(fmsDataVo.getToken(), fileDetails, metadataStr, map);
				
				if(("success").equalsIgnoreCase(result)){
					fmsDataVo.setUploadedtoFMS(true);
				}else {
					fmsDataVo.setUploadedtoFMS(false);
				}
				responseMap.put("FMS-DATA", fmsDataVo);
				commonDao.saveScheduleJobLog(paramId, jobType, "replace File In FMS Completed");
			} else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Check Upload Started");
				String result = this.upload(fmsDataVo.getToken(), fileDetails, metadataStr, map);
				
				if(("success").equalsIgnoreCase(result)){
					fmsDataVo.setUploadedtoFMS(true);
				}else {
					fmsDataVo.setUploadedtoFMS(false);
				}
				responseMap.put("FMS-DATA", fmsDataVo);
				commonDao.saveScheduleJobLog(paramId, jobType, "Check Upload Completed");
			}
		}
		return responseMap;
	}
	
	public  String uploadCall(FileDataVO fileDetails, Map<String, Object> map)throws Exception {
		String paramId = fileDetails.getCheckNumber()== null ? fileDetails.getInvoiceGroupId().toString() : fileDetails.getCheckNumber();
		String jobType = fileDetails.getCheckNumber()== null ? "invp" : "chkStub";
		ResponseVO responseVO = checkTenantExist();
		if(responseVO == null) {
			throw new AuthenticationException();
		}
		commonDao.saveScheduleJobLog(paramId, jobType, "UploadAPIService --> UploadCall function STARTS");
		
		//LOGGER.debug("Tenant exist in FMS ");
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
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  prepareMetadata method STARTS");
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
			//LOGGER.debug(result);
		} catch (JsonProcessingException e) {
			commonDao.saveScheduleJobLog(null, "invp/chkstub", e.getMessage());
			//LOGGER.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(null, "invp/chkstub", e.getMessage());
		}
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  prepareMetadata method ENDS");
		return result;
	}


	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	private  ResponseVO checkTenantExist() throws Exception {
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  checkTenantExist method STARTS");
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
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  checkTenantExist method ENDS");
		return responseVO;
	}

	private  MetadataResponseVO getTenantMetadata(String token, String templateId) throws Exception {
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  getTenantMetadata method STARTS");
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
			//LOGGER.debug(responseVO.getSuccess());
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  getTenantMetadata method ENDS");
		return responseVO;
	}

	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	public  AuthResponse authenticate() throws Exception {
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
			//LOGGER.debug( "Authentication API : " + httpResponse.getStatusLine().getStatusCode() + "");
			authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
		} catch (Exception e) {
			//System.err.println("Error occurred in API : " + e.getMessage());
			commonDao.saveScheduleJobLog("", "invp/chkstub", "Error occurred in FMS Authentication API : " + e.getMessage());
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
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		commonDao.saveScheduleJobLog(paramId, jobType, "UploadAPIService -->  uplod method STARTS");
		//LOGGER.debug("Inside uplod method ");
		String result = "fail";
		if(fileDataVO.getFileName() != null) {
			
			String orgId = fileDataVO.getProjectOrganizationId()+"";
			if("".equals(CommonUtil.nullCheck(orgId))) {
				commonDao.saveScheduleJobLog(paramId, jobType, ApplicationConstants.ProjectORGID_Null);
				return result;
			}
			fileDataVO.setDefaultOrganizationId(orgId);
			fileDataVO.setTemplateId(environment.getProperty("TEMPLATE_ID"));
			fileDataVO.setMetadata(meta);
			commonDao.saveScheduleJobLog(paramId, jobType, "Upload File To S3");
			//LOGGER.info("Check upload start for "+fileDataVO.getInvoiceGroupId()+"and token - "+token+" - "+new Timestamp(System.currentTimeMillis()));
			String fileRefId = uploadFileToS3Service.upload(token, fileDataVO,  map);

			if(fileRefId != null) {
				// Call save file reference id in Rp_Report_Audit table
				commonDao.saveScheduleJobLog(paramId, jobType, "fileRefId - "+fileRefId);
				gtnCalculationDao.updatePaySheetForFMS(fileDataVO.getPaySheetId(), fileRefId);
				result = "success";
			}
		} else {
			if(fileDataVO.getFileRefId() != null) 
				commonDao.saveScheduleJobLog(paramId, jobType, "UploadAPIService --> File saved already ");
				//LOGGER.debug("File saved already");
		}
		commonDao.saveScheduleJobLog(paramId, jobType, "UploadAPIService -->  uplod method ENDS");
		return result;
	}

	
	private String replaceFileInFMS(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws ClientProtocolException, IOException, URISyntaxException {
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		commonDao.saveScheduleJobLog(paramId, jobType, "UploadAPIService -->  replaceFileInFMS method STARTS");
		ResponseVO responseVO = null;
		String result = "fail";
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		//for (FileDataVO fileDataVO : fileDetails) {
		File file =  null;
		file = new File(environment.getProperty("MOUNT_PATH")+"/AdhocChecks/", fileDataVO.getFileName() + ".pdf");
		if(!file.exists()) {
			file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
		}else {
			commonDao.saveScheduleJobLog(fileDataVO.getFileName(),jobType,"file picked from AdhocCheckFile path");
		}
		HttpResponse httpResponse = null;
		Map<String, String> headers = new HashMap<String,String>();
		//LOGGER.debug(file.getName());
		ContentType contentType = ContentType.create("application/pdf");

		MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();
		
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.REPLACE_FILE_URL);
		uriBuilder.setParameter("organizationId", fileDataVO.getProjectOrganizationId()+"")
		.addParameter("templateId", environment.getProperty("TEMPLATE_ID"))
		.addParameter("fileKey", fileDataVO.getFileRefId());
		headers.put("Authorization", "Bearer " + token);
		httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);
		responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
		//LOGGER.debug( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
		if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Replace File in FMS success.");			
			// Call save IS_OVERRIDE flag to 0
			gtnCalculationDao.updatePaySheetForFMSIsOverride(fileDataVO.getPaySheetId());
			result = "success";
			//LOGGER.debug(httpResponse.getStatusLine().getStatusCode() + " ");
		}else {
			commonDao.saveScheduleJobLog(paramId, jobType, "Replace File in FMS FAILED with status code " +httpResponse.getStatusLine().getStatusCode()+" Reason: "+CommonUtil.nullCheck(httpResponse.getStatusLine().getReasonPhrase()));
			if(responseVO!=null && responseVO.getError()!=null && responseVO.getError().getMessage()!=null) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Replace File in FMS FAILED with Error Message "+responseVO.getError().getMessage());
			}			
		}
		commonDao.saveScheduleJobLog(paramId, jobType, "UploadAPIService -->  replaceFileInFMS method ENDS");
		return result;
	}

	public String getPreSignedURLByReferenceID(String referenceId) throws Exception {
		commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  getPreSignedURLByReferenceID method STARTS");
		ResponseVO responseVO = checkTenantExist();
		if(responseVO == null) {
			throw new AuthenticationException();
		}
		try {
			referenceId = URLEncoder.encode(referenceId, "UTF-8");
		} catch (UnsupportedEncodingException e1) {
			e1.printStackTrace();
		}
		//LOGGER.debug("Tenant exist in FMS ");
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
			//LOGGER.debug(FileReferenceVO.getSuccess() + "");
			commonDao.saveScheduleJobLog(null, "invp/chkstub", "UploadAPIService -->  getPreSignedURLByReferenceID method ENDS");
			return FileReferenceVO.getResult();
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(null, "invp/chkstub", e.getMessage());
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
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";	
		if(fileDataVO.getFileName() != null) {
			// Uploading Invoice packet file
			fileDataVO.setTemplateId(environment.getProperty("INVOICE_TEMPLATE_ID"));
			String invOrgID = fileDataVO.getProjectOrganizationId()+"";
			if("".equals(CommonUtil.nullCheck(invOrgID))) {
				commonDao.saveScheduleJobLog(paramId, jobType, ApplicationConstants.ProjectORGID_Null);
				return null;
			}
			fileDataVO.setDefaultOrganizationId(invOrgID);
			fileDataVO.setMetadata(meta);
			
			//Uploading  Invoice Packet  file
			String fileRefId = null;
			try {
				if(fileDataVO.getFileRefId() == null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Upload Invoice Packet Started");
					fileRefId = uploadFileToS3Service.upload(token, fileDataVO,  map);
					if(fileRefId!=null) {
						commonDao.saveScheduleJobLog(paramId, jobType, "Upload Invoice Packet Completed");
					}else {
						commonDao.saveScheduleJobLog(paramId, jobType, "Upload Invoice Packet File refrenceId is null");
					}
				}
			}catch (Exception e) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Error occurred while uploading Invoice Packet report reason "+e.getMessage());
				//LOGGER.error("Error occurred while uploading Cost Code report");
			}
			
			// Uploading Cost Code Audit file
			String costCodeAuditFileId = null;
			try {
				fileDataVO.setCostCodeMetadata(meta);
				if(fileDataVO.getCostCodeFileRefId() == null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Upload Cost Code Audit File Started");
					costCodeAuditFileId = this.uploadCostCodeAuditFile(token, fileDataVO, map);
					if(costCodeAuditFileId!=null) {
						commonDao.saveScheduleJobLog(paramId, jobType, "Upload Cost Code Audit File Completed");
					}else {
						commonDao.saveScheduleJobLog(paramId, jobType, "Upload Cost Code Audit File refrenceId is null");
					}
				}
			}catch (Exception e) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Error occurred while uploading Cost Code report reason "+e.getMessage());
				//LOGGER.error("Error occurred while uploading Cost Code report");
			}
			
			// Uploading Batch entry audit file
			 String batchEntryAuditFileId = null; 
			 try {
				 fileDataVO.setBatchEntryAuditMetadata(meta);

				 if(fileDataVO.getBatchEntryFileRefId() == null) {
					 commonDao.saveScheduleJobLog(paramId, jobType, "Upload Batch Entry Audit File Started");
					 batchEntryAuditFileId = this.uploadBatchEntryAuditFile(token, fileDataVO, map);
					 if(batchEntryAuditFileId!=null) {
						 commonDao.saveScheduleJobLog(paramId, jobType, "Upload Batch Entry Audit File Completed");
					 }else {
						 commonDao.saveScheduleJobLog(paramId, jobType, "Upload Batch Entry Audit File refrenceId is null"); 
					 }
				 }
			 }catch (Exception e){
				 commonDao.saveScheduleJobLog(paramId, jobType, "Error occurred while uploading Batch Entry Audit reason "+e.getMessage());
				 //LOGGER.error("Error occurred while uploading Batch entry audit report");
			 }			
			 
			if(fileRefId != null) {
				// Call save file reference id in invoiceGroup table table
				invoiceDao.updateInvoiceGroupForFMS(fileDataVO.getInvoiceGroupId(), fileRefId, batchEntryAuditFileId, costCodeAuditFileId);
				commonDao.saveScheduleJobLog(paramId, jobType, "fileRefId-"+fileRefId);
				return fileRefId;
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "fileRefId-"+costCodeAuditFileId);
				return costCodeAuditFileId;
			}
		} else {
			if(fileDataVO.getFileRefId() != null) 
				commonDao.saveScheduleJobLog(paramId, jobType, "File saved already");
				//LOGGER.debug("File saved already ");
		}
		return null;
	}

	public  String uploadInvoiceTabfile(String token, FileDataVO fileDataVO, String meta) throws Exception {
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";	
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadInvoiceTabfile STARTS");
		//LOGGER.debug("Inside uplod method ");
		
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		String url="";
		String refId = null;
		if((fileDataVO.getIsInvoiceReport()!=null && fileDataVO.getIsInvoiceReport()) ||  fileDataVO.isStudioPlusRequest()) {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_INVOICE_URL;
		}else {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_CHECK_URL;
		}
		if(fileDataVO.getFileName() != null) {
			String contentTypeStr = fileDataVO.getFile().getContentType();
			if(contentTypeStr != null && contentTypeStr.contains("x-zip-compressed")) {
				contentTypeStr = "application/zip";
			}
			file = this.convertMultiPartToFile(fileDataVO.getFile());//new File(, fileDataVO.getFileName() + ".pdf");
			HttpResponse httpResponse = null;
			Map<String, String> headers = new HashMap<String,String>();
			//LOGGER.debug(file.getName());
			ContentType contentType = ContentType.create(contentTypeStr);

			MultipartEntityBuilder builder = MultipartEntityBuilder.create();
			builder.setCharset(Consts.UTF_8);
			builder.addBinaryBody("file", file, contentType, file.getName());
			HttpEntity multipart = builder.build();
			URIBuilder uriBuilder = new URIBuilder(url);
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.addParameter("parentBinaryObjectId", fileDataVO.getFileRefId())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null? null: String.valueOf(fileDataVO.getDestinationSourceId()));
			headers.put("Authorization", "Bearer " + token);
			httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);
			//LOGGER.debug( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
			if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Upload Invoice Tabfile Success" );
				responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
				refId = String.valueOf(responseVO.getResult());
				//LOGGER.debug("File Ref Id: " + refId);
				//LOGGER.debug(httpResponse.getStatusLine().getStatusCode() + " ");
				
			} else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Upload Invoice Tabfile FAILED Status code - " + httpResponse.getStatusLine().getStatusCode());
				throw new Exception("Upload failed from FMS");
			}

		}
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadInvoiceTabfile ENDS");
		return refId;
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
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadBatchEntryAuditFile STARTS");
		//LOGGER.debug("Inside uploadBatchEntryAuditFile method ");
		String fileRefId = null;
		try {
			if(fileDataVO.getBatchEntryAuditFileName() != null) {
				fileDataVO.setTemplateId(environment.getProperty("BATCH_ENTRY_TEMPLATE_ID"));
				String invOrgID = fileDataVO.getProjectOrganizationId() +"";
				if("".equals(CommonUtil.nullCheck(invOrgID))) {
					commonDao.saveScheduleJobLog(fileDataVO.getInvoiceGroupId()+"", "UploadRpt", ApplicationConstants.ProjectORGID_Null);
					return null;
				}
				fileDataVO.setDefaultOrganizationId(invOrgID);
				fileDataVO.setFileName(fileDataVO.getBatchEntryAuditFileName());
				//LOGGER.info("Uploading BatchEntry Audit file - "+fileDataVO.getInvoiceGroupId());
				if(fileDataVO.getDestinationSourceId()!= null) {
					int temp = fileDataVO.getDestinationSourceId();
					fileDataVO.setDestinationSourceId(null);
					fileRefId = uploadFileToS3Service.upload(token, fileDataVO, map);
					fileDataVO.setDestinationSourceId(temp);
				}else {
					fileRefId = uploadFileToS3Service.upload(token, fileDataVO, map);
				}
				
				if(fileRefId != null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "BatchEntry Audit file uploaded - "+fileDataVO.getInvoiceGroupId());
					return fileRefId;
				}else {
					commonDao.saveScheduleJobLog(paramId, jobType, "fileRefId null for BatchEntry Audit file - "+fileDataVO.getInvoiceGroupId());
				}
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "BatchEntry Audit file upload failed -"+e.getMessage());
			//LOGGER.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return null;
		}
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadBatchEntryAuditFile ENDS");
		return null;
	}
	
	
	
	/*****************************************************#9929 - Automatic File Uploads from CAPSPay changes ********************/
	
	
	
	public  Map<String , FMSDataVO> uploadPreInvoiceCall(FileDataVO fileDetails, Map<String, Object> map, Map<String , FMSDataVO> responseMap)throws Exception {
		String paramId = fileDetails.getCheckNumber()== null ? fileDetails.getInvoiceGroupId().toString() : fileDetails.getCheckNumber();
		String jobType = fileDetails.getCheckNumber()== null ? "invp" : "chkStub";
		
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadPreInvoiceCall STARTS");
		
		MetadataResponseVO metadataResponseVO = null;
		FMSDataVO fmsDataVo = null;
		boolean status = false;
		
		//Check if tenant exists
		if(!responseMap.containsKey("FMS-DATA")) {
			ResponseVO responseVO = checkTenantExist();
			if(responseVO == null) {
				throw new AuthenticationException();
			}
			
			commonDao.saveScheduleJobLog(paramId, jobType, "uploadPreInvoiceCall --> Tenant exist in FMS");
			//LOGGER.debug("Tenant exist in FMS ");
			AuthResponse authResponse = authenticate();
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
			// We are using invoice template id for uploadPreInvoiceCall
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
		
		// convert metadata map to string
		String metadataStr = this.prepareMetadata(metadataResponseVO, map);
		fileDetails.setMetadata(metadataStr);

		String fileRefId = invoiceDao.getPreInvoiceFileRefIdByInvoiceGroupID(fileDetails.getInvoiceGroupId(),fileDetails.getType().name());
		if(fileRefId != null && !(fileRefId.isEmpty())) {
			fileDetails.setFileRefId(fileRefId);
			status = this.replaceFileInFMSForCBEAPreInvoice(fmsDataVo.getToken(), fileDetails, metadataStr, map);
		} else {
			status = this.uploadPreInvoiceAuditFile(fmsDataVo.getToken(), fileDetails, metadataStr, map);
		}
		responseMap.get("FMS-DATA").setUploadedtoFMS(status);
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadPreInvoiceCall ENDS");
		return responseMap;
	}
	
	public  boolean uploadPreInvoiceAuditFile(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws Exception {
		
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadPreInvoiceAuditFile STARTS");
		
		//LOGGER.debug("Inside uploadPreInvoiceAuditFile method ");
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		File file =  null;
		String res = null, fileRefId = null, versionId = null;
		String[] result;
		
		try {
			res = uploadFileToS3Service.upload(token, fileDataVO,  map);
			if(res != null) {
				result = res.split("#");
				fileRefId = result[0];
				versionId = result[1];
				//LOGGER.debug("File Ref Id: " + fileRefId + "/t Version ID" + versionId);
				
				if (fileDataVO.getType() == UploadTypeEnum.PREINVOICE) {
					invoiceDao.updatePreInvoiceUploadRefId(fileDataVO.getInvoiceGroupId(), fileRefId, versionId);
				} else 	if(fileDataVO.getType() == UploadTypeEnum.INVOICE) {
					invoiceDao.updateInvoiceGroupForUploadInvoice(fileDataVO.getInvoiceGroupId(), fileRefId, versionId);
				}else {
					invoiceDao.updateClientBEAUploadRefId(fileDataVO.getInvoiceGroupId(), fileRefId, versionId);
				}
				
				return true;
				
			}else {
				return false;
			}
					
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, e.getMessage());
			//LOGGER.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return false;
		}
	}
	
	public  String uploadCostCodeAuditFile(String token, FileDataVO fileDataVO, Map<String, Object> map) throws Exception {
		String paramId = fileDataVO.getInvoiceGroupId().toString();
		String jobType = "invp";
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> uploadCostCodeAuditFile STARTS");
		try {
			if(fileDataVO.getCostCodeAuditFileName() != null) {

				fileDataVO.setTemplateId(environment.getProperty("INVOICE_TEMPLATE_ID"));
				String invOrgID = fileDataVO.getProjectOrganizationId()+"";
				if("".equals(CommonUtil.nullCheck(invOrgID))) {
					commonDao.saveScheduleJobLog(paramId, jobType, ApplicationConstants.ProjectORGID_Null);
					return null;
				}
				fileDataVO.setDefaultOrganizationId(invOrgID);
				fileDataVO.setFileName(fileDataVO.getCostCodeAuditFileName());
				fileDataVO.setCostCodeUpload(true);
				//LOGGER.info("Uploading cost code file - "+fileDataVO.getInvoiceGroupId());
				commonDao.saveScheduleJobLog(paramId, jobType, "CCFilename:"+fileDataVO.getFileName());
				commonDao.saveScheduleJobLog(paramId, jobType, "CCFilepath:"+fileDataVO.getCostCodeExportPath().substring(0,fileDataVO.getCostCodeExportPath().length()>99?99:fileDataVO.getCostCodeExportPath().length()));
				String fileRefId = uploadFileToS3Service.upload(token, fileDataVO, map);
				if(!StringUtils.isNullOrEmpty(fileRefId)) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Cost code export file uploaded -"+fileDataVO.getInvoiceGroupId());
				}else {
					commonDao.saveScheduleJobLog(paramId, jobType, "fileRefId null for Cost code export  -"+fileDataVO.getInvoiceGroupId());
				}				
				fileDataVO.setCostCodeUpload(false);
				if(fileRefId != null) {
					return fileRefId;
				}

			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "CostCodeAuditFileName is null");
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Cost code export file upload failed -"+e.getMessage());
			return null;
		}

		return null;
	}

	private boolean replaceFileInFMSForCBEAPreInvoice(String token, FileDataVO fileDataVO, String meta, Map<String, Object> map) throws ClientProtocolException, IOException, URISyntaxException {
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		
		commonDao.saveScheduleJobLog(paramId, jobType, "uploadAPIService -> replaceFileInFMSForCBEAPreInvoice STARTS");
		
		ResponseVO responseVO = null;
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		//for (FileDataVO fileDataVO : fileDetails) {
		File file =  null;
		file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
		HttpResponse httpResponse = null;
		Map<String, String> headers = new HashMap<String,String>();
		//LOGGER.debug(file.getName());
		ContentType contentType = ContentType.create("application/pdf");
		if("".equals(CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()+""))) {
			commonDao.saveScheduleJobLog(paramId,jobType, ApplicationConstants.ProjectORGID_Null);
			return false;
		}
		MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();
		System.out.println("meta : " +  meta);
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.REPLACE_FILE_URL);
		String invOrgID = fileDataVO.getProjectOrganizationId()+"";
		uriBuilder.setParameter("organizationId",invOrgID )
		.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
		.addParameter("fileKey", fileDataVO.getFileRefId());
		headers.put("Authorization", "Bearer " + token);
		
		httpResponse = HttpClientUtil.postAPI(uriBuilder.build(), multipart, headers);

		//LOGGER.debug( "upload status  : " + httpResponse.getStatusLine().getStatusCode());
		if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
			commonDao.saveScheduleJobLog(paramId, jobType, "replace File In FMSF or CBEA PreInvoice Sucess");
			responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
			String versionId = String.valueOf(responseVO.getResult());
			invoiceDao.updatePreInvoiceUploadVersionId(fileDataVO.getInvoiceGroupId(), versionId, fileDataVO.getType().name());
			return true;
		}else {
			commonDao.saveScheduleJobLog(paramId, jobType, "replace File In FMSF or CBEA PreInvoice FAILED, status code - "+httpResponse.getStatusLine().getStatusCode());
			return false;	
		}
		
	}

	public void updateUploadFileScanStaus(UploadFileDetailsDto uploadFileDetailsDto) {
		uploadAPIDao.updateUploadFileScanStaus(uploadFileDetailsDto);
	}

}
