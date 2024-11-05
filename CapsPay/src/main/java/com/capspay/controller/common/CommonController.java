package com.capspay.controller.common;

import java.io.File;
import java.io.IOException;
import java.net.URI;
import java.net.URL;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import java.util.stream.Collectors;


import org.apache.commons.io.FileUtils;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.http.Header;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.ByteArrayEntity;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.FileEntity;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicHeader;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.amazonaws.services.s3.Headers;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.model.common.ExternalAppProperties;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSMeta;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.FmsMetaVo;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.Metadata;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.CommonService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.SourceUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
/**
 * common controller is used to pupulate the combos
 * 
 * @author kshahu
 * 
 */

@RestController
public class CommonController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(CommonController.class);

	@Autowired
	private CommonService commonService;

	/**
	 * this return all country list
	 *
	 * @author kshahu
	 * @return
	 */
	@Autowired
	Environment environment;

	@Autowired
	CommonDao commonDao;

	@Autowired
	ClientDao clientDao;

	@Autowired
	ProjectDao projectDao;

	@Autowired
	TimecardService timecardService;

	@Autowired
	RedisDAO redisDAO;

	@RequestMapping(value = "/commonController/getCountryList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<CountryDto> getCountryList(String filterParam) {
		logger.info("CommonController -> getCountryList");
		List<CountryDto> countryDtoList = null;
		try {
			countryDtoList = this.commonService.getCountryList(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}

		return countryDtoList;
	}

	/**
	 * this return all State list
	 *
	 * @return
	 * @author kshahu
	 */

	@RequestMapping(value = "/commonController/getStateList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<StateDto> getStateList(String filterParam) {
		List<StateDto> stateDtoList = null;
		logger.info("CommonController -> getStateList");
		try {

			stateDtoList = this.commonService.getStateList(0);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}

		return stateDtoList;
	}

	/**
	 * this return all DeductionClass
	 *
	 * @return
	 * @author svangara
	 */

	@RequestMapping(value = "/commonController/getDeductionClassComboList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<DeductionClassComboDto> getDeductionClassComboList(String filterParam) {

		List<DeductionClassComboDto> deductionClassComboDtoList = null;
		logger.info("CommonController -> getDeductionClassComboList");
		try {

			deductionClassComboDtoList = this.commonService.getDeductionClassComboList(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
		return deductionClassComboDtoList;
	}

	/**
	 * this return all EmployeeType
	 *
	 * @return
	 * @author svangara
	 */

	@RequestMapping(value = "/commonController/getEmployeeTypeComboList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception {
		logger.info("CommonController -> getEmployeeTypeComboList");
		List<EmployeeTypeComboDto> employeeTypeComboList = new ArrayList<EmployeeTypeComboDto>();
		try {
			employeeTypeComboList = this.commonService.getEmployeeTypeComboList();
			return employeeTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/commonController/eorGarnishmentStateList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<StateDto> getEorGarnishmentStateList() {
		logger.info("CommonController -> getEorGarnishmentStateList");
		List<StateDto> stateDtoList = null;
		try {
			stateDtoList = this.commonService.getStateList(1);
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}

		return stateDtoList;
	}

	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}



	public   AuthResponse fmsAuthentication(String requestedBy) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,requestedBy ,"Enters into fmsAuthentication", null);
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		AuthResponse authResponse = new AuthResponse();
		Integer appId=SourceUtil.getValueBySource("FMS");
		String appName=SourceUtil.getSourceByValue(appId);
		String resultToken="";
		Long propertyId= 0L;
		Date expiryTime = null;
		String redisToken ="";
		try {
			redisToken=redisDAO.getValueByKey(appName);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName,requestedBy ,"Exception in getting redisToken", null);
		}
		commonDao.saveAPILog(methodName,requestedBy ,"after getValueByKey - "+redisToken, null);
		if("".equals(CommonUtil.nullCheck(redisToken))) {
			ExternalAppProperties externalAppProperties =commonDao.validateAuthToken(appName,appId);
			Date date = new Date();
			if(externalAppProperties != null) {
				resultToken=externalAppProperties.getPropertyValue();
				propertyId= externalAppProperties.getExternalAppPropertyId();
				expiryTime= externalAppProperties.getExpiryDateTime();
			}

			if(externalAppProperties==null || (resultToken==null || expiryTime==null || (expiryTime!=null && date.after(expiryTime)))) {
				String token="";
				try {
					if(("chkStub").equalsIgnoreCase(requestedBy) || ("PCHK").equalsIgnoreCase(requestedBy)) {
						Thread.sleep(120000);
						externalAppProperties =commonDao.validateAuthToken(appName,appId);
						commonDao.saveAPILog("fmsAuthentication",requestedBy ,"wait completed", null);
						authResponse.setAccessToken(externalAppProperties.getPropertyValue());
						return authResponse;
					}
					commonDao.saveAPILog("fmsAuthentication",requestedBy ,"Regenerating Token", null);

					StringEntity input = new StringEntity("{\'userNameOrEmailAddress\':\'" + environment.getProperty("FMS_USER_NAME") + "\', \'password\':\'" + environment.getProperty("FMS_USER_PWD") + "\'}");
					input.setContentType("application/json");
					headers.put("Content-Type", "application/json");
					headers.put("Abp.TenantId", environment.getProperty("TENANT_ID"));
					HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
					HttpEntity responseEntity  = httpResponse.getEntity();
					ObjectMapper objectMapper = new ObjectMapper();
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
					commonDao.saveAPILog(methodName,requestedBy , "Authentication API Response: " + httpResponse.getStatusLine().getStatusCode() +"with reason: "+httpResponse.getStatusLine().getReasonPhrase(), null);
					if(responseVO.getResult()!=null && responseVO.getSuccess()) {
						authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);

						//check status code
						token=authResponse.getAccessToken();
						if("".equals(CommonUtil.nullCheck(token))) {
							throw new Exception("EmptyToken");
						}
						else{
							Integer expiryTimeSecs = authResponse.getExpireInSeconds();
							if(expiryTimeSecs>3600) {
								expiryTimeSecs = expiryTimeSecs-3600;
							}
							Calendar cal = Calendar.getInstance();
							cal.add(cal.SECOND, expiryTimeSecs);
							ExternalAppProperties tokenDetails=new ExternalAppProperties();
							tokenDetails.setExternalAppPropertyId(propertyId);
							tokenDetails.setExternalAppName(appName);
							tokenDetails.setPropertyName("Token");
							tokenDetails.setPropertyValue(token);
							tokenDetails.setIsDeleted((byte)0);
							tokenDetails.setExternalAppID(appId);
							tokenDetails.setExpiryDateTime(cal.getTime());
							tokenDetails.setRequestedBy(requestedBy);
							ExternalAppProperties latestDetails =commonDao.validateAuthToken(appName,appId);
							if(externalAppProperties != null) {
								if(externalAppProperties.getUpdateCount().equals(CommonUtil.nullCheck(latestDetails.getUpdateCount()))) {
									tokenDetails.setUpdateCount(CommonUtil.nullCheck(latestDetails.getUpdateCount())+1);
									commonDao.updateAuthToken(tokenDetails);
								}
							}else {
								if(latestDetails!=null) {
									tokenDetails.setUpdateCount(CommonUtil.nullCheck(latestDetails.getUpdateCount())+1);
									commonDao.updateAuthToken(tokenDetails);
								}else {
									tokenDetails.setUpdateCount(1);
									commonDao.updateAuthToken(tokenDetails);
								}
							}
							try {
								redisDAO.setValueByKey(appName, token);
							}catch(Exception e) {
								commonDao.saveAPILog(methodName,requestedBy ,"Exception in getting redisToken", null);
							}
							return authResponse;
						}
					}
					else {

						commonDao.saveAPILog(methodName,requestedBy ,"Error in FMS Authentication  : Message: "+responseVO.getError().getMessage()+" & details: "+responseVO.getError().getDetails(), null);
						return	authResponse=null;
					}
				} catch (Exception e) {
					commonDao.saveAPILog(methodName,requestedBy ,"Error in FMS Authentication  :"+e.getMessage(), null);
					throw e;
				}
			} else {
				//	commonDao.saveAPILog(methodName,requestedBy ,"in return resultToken - "+resultToken, null);
				authResponse.setAccessToken(resultToken);
				return authResponse;
			}
		}else{
			commonDao.saveAPILog(methodName,requestedBy ,"in appproperties redisToken - "+redisToken, null);
			authResponse.setAccessToken(redisToken);
			return authResponse;
		}
	}

	public  MetadataResponseVO getTenantMetadata(String token, String templateId,String jobType,String params) throws Exception {
			Map<String, String> headers = new HashMap<String,String>();
			MetadataResponseVO responseVO = null;
			try {
				headers.put("Abp.TenantId", environment.getProperty("TENANT_ID") );
				headers.put("Authorization", "Bearer " + token);
				headers.put("Accept", "application/json");
				HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_METADATA_URL + "?TemplateId="+templateId, headers);
				HttpEntity responseEntity  = httpResponse.getEntity();
				if(httpResponse.getStatusLine().getStatusCode() == 200) {
				
				ObjectMapper objectMapper = new ObjectMapper(); 
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				responseVO = objectMapper.readValue(responseEntity.getContent(), MetadataResponseVO.class);
				}else {
					commonDao.saveScheduleJobLog(params, jobType, "Failed to getTenantMetadata in FMS- Reason: "+httpResponse.getStatusLine().getReasonPhrase());

					throw new Exception("Failed to getTenantMetadata in FMS- Reason: "+httpResponse.getStatusLine().getReasonPhrase());

				}
				} catch (Exception e) {
					commonDao.saveScheduleJobLog(params,jobType, "Error in generating presignedURL because "+e.getMessage());
				throw e;
			}
			return responseVO;
		}

	public  GeneratePreSignedURLResponseVO uploadStep1API(String token, String templateName,String jobType,String params) throws Exception {
		String appName=CommonUtil.appName();
		appName=appName.equals(" ") ? "capspay-local" : appName;
		ResponseVO responseVO = null;
		GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO = null;
		String url="";
		if("invoiceUpload".equalsIgnoreCase(templateName)) {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_INVOICE+"?sourceAppName="+appName;
		}
		else if("printedCheckUpload".equalsIgnoreCase(templateName)){
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_CHECK+"?sourceAppName="+appName;
		}
		else if("payRollBackUPUpload".equalsIgnoreCase(templateName)  || "SDE".equalsIgnoreCase(jobType)){
				url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_PAYROLLBACKUP+"?sourceAppName="+appName;
		}
		commonDao.saveScheduleJobLog(params,jobType, params+": uploadStep1API URL :"+url);
		try {
			headers.put("Authorization", "Bearer " + token);
			headers.put("Accept", "application/json");
			HttpResponse httpResponse = HttpClientUtil.getAPI(url, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			logger.info(objectMapper.writeValueAsString(responseVO));
			if (httpResponse.getStatusLine().getStatusCode() == 200) {
				generatePreSignedURLResponseVO = objectMapper.convertValue(responseVO.getResult(), GeneratePreSignedURLResponseVO.class);
				Map<String, String> headersFromFms = this.getFMSHeaders(httpResponse.getAllHeaders(), jobType, params);
				generatePreSignedURLResponseVO.setHeaders(headersFromFms);
				commonDao.saveScheduleJobLog(params,jobType, params+": PreSignedURL generated successfully"+""+generatePreSignedURLResponseVO.getPresignedUrl());
			}else {
				if(responseVO !=null && responseVO.getError()!=null){
					commonDao.saveScheduleJobLog(params,jobType, params+": Failed to get PreSignedURL in FMS- Reason: "+responseVO.getError().getMessage());
				}
				else{
					commonDao.saveScheduleJobLog(params,jobType, params+": Failed to get PreSignedURL in FMS- Reason: "+httpResponse.getStatusLine().getReasonPhrase());
				}
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(params,jobType, params+": Error in generating presignedURL  :"+e.getMessage());
			throw e;
		}
		return generatePreSignedURLResponseVO;
	}
		Map<String, String> headers = new HashMap<String,String>();
	public Map<String, String> getFMSHeaders(Header[] allHeaders,String jobType,String params) {
			Map<String, String> headers = new HashMap<String, String>();
			try {
			for(Header header : allHeaders) {
				if(header.getName().contains("x-amz-server-side-encryption")) {
					headers.put(header.getName(), header.getValue());
				}
				if(header.getName().contains("x-amz-meta-appname")) {
					headers.put(header.getName(),header.getValue());
				}
			}
			return headers;
			}catch(Exception e) {
				commonDao.saveScheduleJobLog(params,jobType, "Error in getting Headers :"+e.getMessage());
			}
			return headers;
		}

	public boolean uploadFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file, FileDataVO fileDataVO,String jobType,String params) throws Exception {
			try {
				commonDao.saveScheduleJobLog(params, "uploadFileToS3","uploading File To S3 "+StringEscapeUtils.escapeHtml4(fileDataVO.getFileName())+" , size of the file in bytes :"+FileUtils.readFileToByteArray(file).length);
				if(generatePreSignedURLResponseVO.getPresignedUrl() != null && !generatePreSignedURLResponseVO.getPresignedUrl().isEmpty()) {
					URL url = new URL(generatePreSignedURLResponseVO.getPresignedUrl());
					// Create the connection and use it to upload the new object using the pre-signed URL.
					HttpPut putreq = new HttpPut(URI.create(url.toExternalForm()));
					putreq = this.prepareHeaders(generatePreSignedURLResponseVO.getHeaders(), putreq,jobType,params);
					putreq.addHeader(new BasicHeader(Headers.CONTENT_TYPE,
								this.getFileContentType(file,jobType,params)));				
					putreq.setEntity(new FileEntity(file));
					CloseableHttpClient httpclient = HttpClients.createDefault();
					CloseableHttpResponse response = httpclient.execute(putreq);
					
					int status  = response.getStatusLine().getStatusCode();
					if(status == 200 ) {
						return true;
					} else {

						commonDao.saveScheduleJobLog(params,jobType, "unable to upload File to S3 due to:"+response.getStatusLine().getReasonPhrase());
						throw new Exception("unable to upload File to S3 due to:"+response.getStatusLine().getReasonPhrase());

					}
				} 

			} catch (Exception e) {
				commonDao.saveScheduleJobLog(params,jobType, "Error in upload File to S3 :"+e.getMessage());
				throw e;
			} 
			return false;
		}
	public boolean uploadByteFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file, FileDataVO fileDataVO,String jobType,String params) {
		try {
			
	        commonDao.saveScheduleJobLog(params,jobType, "size of the file : "+FileUtils.sizeOf(file));
			 byte[] bytes = FileUtils.readFileToByteArray(file);
			 ByteArrayEntity entity = new ByteArrayEntity(bytes);
		        
			if(generatePreSignedURLResponseVO.getPresignedUrl() != null && !generatePreSignedURLResponseVO.getPresignedUrl().isEmpty()) {
				URL url = new URL(generatePreSignedURLResponseVO.getPresignedUrl());
				// Create the connection and use it to upload the new object using the pre-signed URL.
				HttpPut putreq = new HttpPut(URI.create(url.toExternalForm()));
				putreq = this.prepareHeaders(generatePreSignedURLResponseVO.getHeaders(), putreq,jobType,params);
				putreq.addHeader(new BasicHeader(Headers.CONTENT_TYPE,
							"application/octet-stream"));		
				entity.setContentType("application/octet-stream");
				putreq.setEntity(entity);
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
			commonDao.saveScheduleJobLog(params,jobType, "Error in upload File to S3 :"+e.getMessage());
			return false;
		} 
		return false;
	}
	public boolean uploadMultiPartByteFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, MultipartFile file, FileDataVO fileDataVO,String jobType,String params) {
		try {
						byte [] byteArr=file.getBytes();
						//InputStream inputStream = new ByteArrayInputStream(byteArr);
						ByteArrayEntity entity = new ByteArrayEntity(byteArr);
						if(generatePreSignedURLResponseVO.getPresignedUrl() != null && !generatePreSignedURLResponseVO.getPresignedUrl().isEmpty()) {
						URL url = new URL(generatePreSignedURLResponseVO.getPresignedUrl());
						HttpPut putreq = new HttpPut(URI.create(url.toExternalForm()));
						putreq = this.prepareHeaders(generatePreSignedURLResponseVO.getHeaders(), putreq,jobType,params);
						putreq.addHeader(new BasicHeader(Headers.CONTENT_TYPE,
								"application/octet-stream"));
						entity.setContentType("application/octet-stream");
						putreq.setEntity(entity);
						CloseableHttpClient httpclient = HttpClients.createDefault();
						CloseableHttpResponse response = httpclient.execute(putreq);

						int status = response.getStatusLine().getStatusCode();
						if(status == 200 ) {
							return true;
						}else {
							return false;
						}
						}
		}catch (Exception e) {
		 commonDao.saveScheduleJobLog(params,jobType, "Error in upload File to S3 :"+e.getMessage());
		 return false;
			}
		return false;
	}

	

	public HttpPut prepareHeaders(Map<String, String> headers, HttpPut putreq,String jobType,String params) {
		try {
			for(Map.Entry<String, String> entry : headers.entrySet()) {
				putreq.addHeader(new BasicHeader(entry.getKey(),
						entry.getValue())); 
			}
			return putreq;
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(params,jobType, "Error in preparing Headers :"+e.getMessage());
		}
		return putreq;
		}

	public String getFileContentType(File file,String jobType,String params ) {
		    String fileType = "Undetermined";
		    try
		    {
		        fileType = Files.probeContentType(file.toPath());
		    }
		    catch (IOException e)
		    {
		    	commonDao.saveScheduleJobLog(params,jobType, "Error in preparing File Content :"+e.getMessage());
		    }
		    if(fileType == null) {
		    	fileType = "text/plain";
		    }
		    return fileType;
		}

	public String prepareMetadata(MetadataResponseVO metadataResponseVO, Map<String, Object> map,String jobType,String params) {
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
				
			} catch (JsonProcessingException e) {
				commonDao.saveScheduleJobLog(params,jobType, "Error in preparing Metadata :"+e.getMessage());
			}
			return result;
		}
	public  FMSUploadUtilVO saveFileDetailsToFMS(FileDataVO fileDataVO,String jobType,String params){
			Map<String, String> headers = new HashMap<String,String>();
			FMSUploadUtilVO fMSUploadUtilVO = new FMSUploadUtilVO();
			ContentType contentType = ContentType.create("application/pdf");
			URIBuilder uriBuilder=null;
			try {
				if("PRBKP".equalsIgnoreCase(jobType)){
				uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_PAYROLLBACKUP_FILES_URL);
				}
			else if("PCHK".equalsIgnoreCase(jobType))
				{
					uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_PRINTED_CHECKS_URL);
				}
				else if("SDE".equalsIgnoreCase(jobType))
				{
					uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_PAYROLLBACKUP_FILES_URL);
				}
				else {
					uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_CHECK_URL);
				}
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getDefaultOrganizationId())
			.setParameter("fileState","SDE".equalsIgnoreCase(jobType)?"6":environment.getProperty("FILE_STATE") )
			.addParameter("templateId", fileDataVO.getTemplateId())
			.addParameter("filekey", fileDataVO.getFileRefId())
			.addParameter("fileMetadata", fileDataVO.getMetadata())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null? null: String.valueOf(fileDataVO.getDestinationSourceId()));
			headers.put("Authorization", "Bearer " + fileDataVO.getToken());
			headers.put("metadefender", "bypass");
			

			fMSUploadUtilVO.setHeaders(headers);
			fMSUploadUtilVO.setURL(uriBuilder.build());
			return fMSUploadUtilVO;
			}catch(Exception e){
				commonDao.saveScheduleJobLog( params,jobType, "Error in preparing upload to FMS URL :"+e.getMessage());
				
			}
			return fMSUploadUtilVO;
		}
	public Map<String, Object> prepareMetaDataForOriginalCheckUpload(OriginalCheckFMSDto originalCheckFMSDto,String jobType,String params) throws ParseException {
		
		Map<String,Object> map=new HashMap<String, Object>();
		JSONParser parser = new JSONParser();
		try {
		org.json.simple.JSONArray json = (org.json.simple.JSONArray) parser.parse(environment.getProperty("PCHK_META_DATA"));
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			if(obj.get("InvoiceGroupId") != null) {
				map.put(obj.get("InvoiceGroupId").toString(), originalCheckFMSDto.getInvoiceGroupId());
			}
			if(obj.get("EORId") !=null) {
				map.put(obj.get("EORId").toString(),originalCheckFMSDto.getEorId());
			}
			if(obj.get("PayDate")!=null) {
				map.put(obj.get("PayDate").toString(),originalCheckFMSDto.getPayDate());
			}
			if(obj.get("ClientId")!=null) {
				map.put(obj.get("ClientId").toString(),originalCheckFMSDto.getClientId());
			}
			if(obj.get("ProjectId")!=null) {
				map.put(obj.get("ProjectId").toString(),originalCheckFMSDto.getProjectId());
			}
			if(obj.get("ProjectName")!=null) {
				map.put(obj.get("ProjectName").toString(),originalCheckFMSDto.getProjectName());
			}
			if(obj.get("ClientName")!=null) {
				map.put(obj.get("ClientName").toString(),originalCheckFMSDto.getClientName());
			}
			if(obj.get("CustomerNumber")!=null) {
				map.put(obj.get("CustomerNumber").toString(),originalCheckFMSDto.getCustomerNum());
			}
		}
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(params,jobType, "Error in preparing MetaData from properties");
		}
		return map;
		
	}
public Map<String, Object> prepareMetaDataForuploadBatchFileToFMS(UploadBatchFMSDto uploadBatchFMSDto,String jobType,String params) throws ParseException {
		
		Map<String,Object> map=new HashMap<String, Object>();
		JSONParser parser = new JSONParser();
		org.json.simple.JSONArray json = (org.json.simple.JSONArray) parser.parse(environment.getProperty("PRBKP_META_DATA"));
		try {
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			logger.info("started preparing meta data ");
			if(obj.get("Batch") != null) {
				map.put(obj.get("Batch").toString(), uploadBatchFMSDto.getBatch());
			}
			if(obj.get("ProjectNumber") != null) {
				map.put(obj.get("ProjectNumber").toString(), uploadBatchFMSDto.getProjectNum());
			}
			if(obj.get("ProjectName") != null) {
				map.put(obj.get("ProjectName").toString(), uploadBatchFMSDto.getProjectName());
			}
			if(obj.get("CustomerNumber") != null) {
				map.put(obj.get("CustomerNumber").toString(), uploadBatchFMSDto.getCustomerNum());
			}
			if(obj.get("ClientName") != null) {
				map.put(obj.get("ClientName").toString(), uploadBatchFMSDto.getClientName());
			}
			if(obj.get("ProjectId") != null) {
				map.put(obj.get("ProjectId").toString(), uploadBatchFMSDto.getProjectId());
			}
			if(obj.get("ClientId") != null) {
				map.put(obj.get("ClientId").toString(), uploadBatchFMSDto.getClientId());
			}
			if(obj.get("projectOrgId") != null) {
				map.put(obj.get("projectOrgId").toString(), uploadBatchFMSDto.getProjectOrgId());
			}
		}
		return map;
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(params,jobType, "Error in preparing MetaData from properties");
		}
		return map;
	}

	@RequestMapping(value = "/commonController/getFileFormatTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<String> getFileFormatTypeList(String category) throws Exception {
		logger.info("CommonController -> getFileFormatTypeList");
		
		category = escapeHtml(category);
		category = unescapeHtml(category);
		
		List<String> fileTypeComboList = new ArrayList<String>();
		try {
			fileTypeComboList = this.commonService.getFileFormatTypeList(category);
			return fileTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
/*	public  Integer createOrganization(Integer id,Integer parentId,  String displayName, String token, Integer externalId, Boolean isClient, String params, String jobType) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}

		if(parentId != null && parentId > 0) { //Client org should not happen fist ?
			commonDao.saveScheduleJobLog(params, jobType, "creating org for displayName: "+displayName+" and externalId: "+externalId+" and parent is: "+parentId+" and ID :"+id);
			input = new StringEntity("{\"id\":" + id + " , \"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}", "UTF-8");  
		} else {
			commonDao.saveScheduleJobLog(params, jobType, "creating org for displayName: "+displayName+" and externalId: "+externalId+" and ID :"+id+" when parent is null");
			input = new StringEntity("{\"id\":" + id + " ,\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}", "UTF-8");  
		}
		commonDao.saveScheduleJobLog(params, jobType, "creating org with input: "+String.valueOf(input)+"");
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		commonDao.saveScheduleJobLog(params, jobType, "createOrganization : Create org call to FMS");
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.CREATE_UPDATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		commonDao.saveScheduleJobLog("", "invp", "createOrganization Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode());
		commonDao.saveAPILog(methodName,"fmsOrgCreation", "createOrganization Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode() , null);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
			commonDao.saveScheduleJobLog(params, jobType, "OrgId created Successfully by FMS :"+createOrgResponse.getId());			
			return createOrgResponse.getId();
		} else {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			commonDao.saveScheduleJobLog(params, jobType, "error in OrgId creation  by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode());
			if (responseVO != null && responseVO.getError() != null
					&& responseVO.getError().getMessage() != null) {
				commonDao.saveScheduleJobLog(params, jobType, "Updating Missing orgid on CapsPay  by FMS :"+responseVO.getError().getMessage());
				//Updating Missing orgid on CapsPay
				return this.updateMissingOrganizationdebugInCapsPay(externalId, isClient, token, displayName, params, jobType); // -1 implementation ?
			}
			
		}
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(params, jobType, "Exception in createOrg call to FMS, Exception Message1 :"+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
		}
		return null;
	}
	public Integer fmsOrgCreation(FileDataVO fileDataVO, AuthResponse authResponse,String jobType,String params) throws Exception {
		Integer projectOrgId = null;
		Integer clientOrgId  = null;
		try {
		if(authResponse == null) {
			AuthResponse authresponse= fmsAuthentication(jobType);
			if(authresponse == null || authresponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
		}
		Integer userId =authResponse.getUserId();
		String token = authResponse.getAccessToken();
		fileDataVO.setToken(token);
		if(CommonUtil.nullCheck(fileDataVO.getClientParentId())!=0 && (fileDataVO.getClientParentOrgId() == null || fileDataVO.getClientParentOrgId() == 0)) {			
			Integer clientParentOrgId  = null;
			commonDao.saveScheduleJobLog(params, jobType, "Creating Org for client parent");
			//Create Client Organization
			clientParentOrgId = createOrganization(fileDataVO.getClientParentOrgId(),null, fileDataVO.getClientParentName(), token, fileDataVO.getClientParentId(), true, params, jobType);
		 
			
			  if(clientParentOrgId != null) { // public void updateClientOrgDetails(Integer			  clientId, Integer clientOrgId, Integer parentClientOrgId) {
			  commonDao.saveScheduleJobLog(params, jobType, "Client parent org created successfully"+clientParentOrgId);
			  clientDao.updateClientOrgDetails(fileDataVO.getClientParentId(), clientParentOrgId, clientParentOrgId);
			  addUserInOrganization(params, jobType, clientParentOrgId, userId, token);//Duplicate usercheck not required ?
			  fileDataVO.setClientParentOrgId(clientParentOrgId);			  
			  }
			 
			fileDataVO.setClientParentOrgId(clientParentOrgId);
		}
		if(fileDataVO.getClientOrganizationId() == null || fileDataVO.getClientOrganizationId() == 0) {
			//Logger.debug("Creating Org for client");
			
			commonDao.saveScheduleJobLog(params, jobType, "Creating Org for client");
			
			
			//Create Client Organization
			clientOrgId = createOrganization(fileDataVO.getClientOrganizationId(),fileDataVO.getClientParentOrgId(), fileDataVO.getClientName(), token, fileDataVO.getClientId(), true, params, jobType);
			
			if(clientOrgId != null) {
				commonDao.saveScheduleJobLog(params, jobType, "Client org created successfully"+clientOrgId);
				clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, fileDataVO.getClientParentOrgId());
				
				addUserInOrganization(params, jobType,clientOrgId, userId, token);//Duplicate user check not required ?
				fileDataVO.setClientOrganizationId(clientOrgId);
				
				return clientOrgId;
			}
		}

		if(fileDataVO.getProjectOrganizationId() == null || fileDataVO.getProjectOrganizationId() == 0) {
			commonDao.saveScheduleJobLog(params, jobType, "Creating Org for project");
			if( fileDataVO.getClientOrganizationId() != null) {
				//Create Project Organization
				projectOrgId = createOrganization(fileDataVO.getProjectOrganizationId(),fileDataVO.getClientOrganizationId(),  fileDataVO.getProjectName(), token, fileDataVO.getProjectId(), false, params, jobType);
				if(projectOrgId != null) {
					commonDao.saveScheduleJobLog(params, jobType, "Project org created successfully " + projectOrgId);
					projectDao.updateProjectOrgDetails(fileDataVO.getProjectId(), projectOrgId);
					return projectOrgId;
				}
			}	
		}
		}catch(Exception e) {
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveScheduleJobLog(params, jobType, "fmsOrgCreation Exception:" +e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return null;
		
	}

	private void addUserInOrganization(String params, String jobType, Integer organizationUnitId,  Integer userId, String token) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		commonDao.saveScheduleJobLog(params, jobType, "Adding user to project org");
		input = new StringEntity("{\"userIds\":[" + userId + "] , \"organizationUnitId\" : " + organizationUnitId + "}"); 

		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.ADD_USER_TO_ORG, input, headers);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			//logger.debug(organizationUnitId + " user  " +userId +" added Successfully ");
			commonDao.saveScheduleJobLog(params, jobType, organizationUnitId + " user  " +userId +" added Successfully ");
		} 
	}
	public Integer updateMissingOrganizationdebugInCapsPay(Integer externalId, Boolean isClient, String token, String displayName, String params, String jobType)throws IOException {
		commonDao.saveScheduleJobLog(params, jobType, "Updating Missing orgid on CapsPay  by FMS, externalId:"+externalId+" and displayName: "+displayName);
		List<GetOrganizationsVO> responseVO = this.getOrganizationsByExternalId(params, jobType, token, externalId);
		List<GetOrganizationsVO> matchingResponseVO = responseVO.stream()
				.filter(c -> c.getExternalId() != null && c.getExternalId().equals(String.valueOf(externalId)) && c.getDisplayName().equals(displayName))
				.collect(Collectors.toList());
		
		if(matchingResponseVO != null && !matchingResponseVO.isEmpty()) {
			GetOrganizationsVO vo = matchingResponseVO.get(0);
			commonDao.saveScheduleJobLog(params, jobType, "FMS details matching with CapsPay details orgid: "+vo.getId());
			List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(externalId);
			if(isClient != null) {
				if(isClient) {
					commonDao.saveScheduleJobLog(params, jobType, "Updating Client Details in CapsPay for externalId"+externalId+" with orgid:"+vo.getId()+" and parent client orgid:"+clientDetails.get(0).getParentClientOrgId());
					clientDao.updateClientOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId(), clientDetails.get(0).getParentClientOrgId());
				} else {
					commonDao.saveScheduleJobLog(params, jobType, "Updating Project Details in CapsPay for externalId"+externalId+" with orgid: "+vo.getId());
					projectDao.updateProjectOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId());
				}
			}
			return vo.getId();
		}
		return null;
	}
	private  List<GetOrganizationsVO> getOrganizationsByExternalId(String params, String jobType, String token, Integer externalId) throws IOException {
		commonDao.saveScheduleJobLog(params, jobType, "Calling FMS GetOrg API with externalId: "+externalId);
		Map<String, String> headers = new HashMap<String,String>();
		List<GetOrganizationsVO> getOrganizationsVOs = null;
		ResponseVO responseVO = null;
		try {
			headers.put("Authorization", "Bearer " + token);
			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST_BY_EXTERNAL_ID + "?ExternalId="+externalId, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			
			if(httpResponse.getStatusLine().getStatusCode() ==200 ) {
				LinkedHashMap<String, List<GetOrganizationsVO>> dataMap = (LinkedHashMap<String, List<GetOrganizationsVO>>)responseVO.getResult();
				getOrganizationsVOs = objectMapper.convertValue(
						dataMap.get("items"),
						new TypeReference<List<GetOrganizationsVO>>() { });
			} 
			
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(params, jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message1 :"+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return getOrganizationsVOs;
	}*/
public   AuthResponse getIPCPAuthToken(String requestedBy) throws Exception {
	String methodName = new Throwable().getStackTrace()[0].getMethodName();
	commonDao.saveAPILog(methodName,requestedBy ,"Enters into ipcpAuthentication", null);
	Map<String, String> headers = new HashMap<String,String>();
	ResponseVO responseVO = null;
	AuthResponse authResponse = new AuthResponse();
	Integer appId=SourceUtil.getValueBySource("IPCP");
	String appName=SourceUtil.getSourceByValue(appId);
	String resultToken="";
	Long propertyId= 0L;
	Date expiryTime = null;
	String redisToken ="";
	try {
		redisToken=redisDAO.getValueByKey(appName);
	}catch(Exception e) {
		commonDao.saveAPILog(methodName,requestedBy ,"Exception in getting redisToken", null);
	}
	commonDao.saveAPILog(methodName,requestedBy ,"after getValueByKey - "+redisToken, null);
	if("".equals(CommonUtil.nullCheck(redisToken))) {
		ExternalAppProperties externalAppProperties =commonDao.validateAuthToken(appName,appId);
		if(externalAppProperties != null) {
			resultToken=externalAppProperties.getPropertyValue();
			propertyId= externalAppProperties.getExternalAppPropertyId();
			expiryTime= externalAppProperties.getExpiryDateTime();
		}
		Date date = new Date();
		if(externalAppProperties==null || (resultToken==null || expiryTime==null || (expiryTime!=null && date.after(expiryTime)))) {
			String token="";
			try {
				commonDao.saveAPILog(methodName,requestedBy ,"Regenerating Token", null);
				StringEntity input = new StringEntity("{\'userNameOrEmailAddress\':\'" + environment.getProperty("IPCP_USER_NAME") + "\', \'password\':\'" + environment.getProperty("IPCP_USER_PWD") + "\'}");
				input.setContentType("application/json");
				headers.put("Content-Type", "application/json");
				headers.put("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID"));
				HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("IPCP_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
				HttpEntity responseEntity  = httpResponse.getEntity();
				ObjectMapper objectMapper = new ObjectMapper();
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
				commonDao.saveAPILog(methodName,requestedBy , "Authentication API Response: " + httpResponse.getStatusLine().getStatusCode()+"with reason: "+httpResponse.getStatusLine().getReasonPhrase() , null);
				//	authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
				if(responseVO.getResult()!=null && responseVO.getSuccess()) {
					authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);

					//check status code
					token=authResponse.getAccessToken();
					//	String validTo = authResponse.getExpireInSeconds();
					if("".equals(CommonUtil.nullCheck(token))) {
						throw new Exception("EmptyToken");
					}
					else{
						Integer expiryTimeSecs = authResponse.getExpireInSeconds();
						if(expiryTimeSecs>3600) {
							expiryTimeSecs = expiryTimeSecs-3600;
						}
						Calendar cal = Calendar.getInstance();
						cal.add(cal.SECOND, expiryTimeSecs);
						ExternalAppProperties tokenDetails=new ExternalAppProperties();
						tokenDetails.setExternalAppPropertyId(propertyId);
						tokenDetails.setExternalAppName(appName);
						tokenDetails.setPropertyName("Token");
						tokenDetails.setPropertyValue(token);
						tokenDetails.setIsDeleted((byte)0);
						tokenDetails.setExternalAppID(appId);
						tokenDetails.setExpiryDateTime(cal.getTime());
						tokenDetails.setRequestedBy(requestedBy);
						ExternalAppProperties latestDetails =commonDao.validateAuthToken(appName,appId);
						if(externalAppProperties != null) {
							if(externalAppProperties.getUpdateCount().equals(CommonUtil.nullCheck(latestDetails.getUpdateCount()))) {
								tokenDetails.setUpdateCount(CommonUtil.nullCheck(latestDetails.getUpdateCount())+1);
								commonDao.updateAuthToken(tokenDetails);
							}
						}else {
							if(latestDetails!=null) {
								tokenDetails.setUpdateCount(CommonUtil.nullCheck(latestDetails.getUpdateCount())+1);
								commonDao.updateAuthToken(tokenDetails);
							}else {
								tokenDetails.setUpdateCount(1);
								commonDao.updateAuthToken(tokenDetails);
							}
						}
						try {
							redisDAO.setValueByKey(appName, token);
						}catch(Exception e) {
							commonDao.saveAPILog(methodName,requestedBy ,"Exception in getting redisToken", null);
						}
						return authResponse;
					}
				}
				else {
					commonDao.saveAPILog(methodName,requestedBy ,"Error in IPCP Authentication  : Message: "+responseVO.getError().getMessage()+" & details: "+responseVO.getError().getDetails(), null);
					return	authResponse=null;
				}
			} catch (Exception e) {
				commonDao.saveAPILog(methodName,requestedBy ,"Error occurred in IPCP authenticate : "+e.getMessage(), null);

				throw e;
			}
		} else {
			commonDao.saveAPILog(methodName,requestedBy ,"in return resultToken - "+resultToken, null);
			authResponse.setAccessToken(resultToken);
			return authResponse;
		}
	}else{
		commonDao.saveAPILog(methodName,requestedBy ,"in appproperties redisToken - "+redisToken, null);
		authResponse.setAccessToken(redisToken);
		return authResponse;
	}
}


}
	
	

