package com.capspay.controller.common;

import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;

import java.io.FilenameFilter;
import java.io.IOException;
import java.io.InputStream;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.URL;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.apache.http.entity.ByteArrayEntity;

import org.apache.commons.io.FileUtils;
import java.util.LinkedHashMap;
import org.apache.http.Header;
import org.apache.http.HttpEntity;
import java.util.stream.Collectors;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.ByteArrayEntity;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.FileEntity;
import org.apache.http.entity.StringEntity;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.ClientProtocolException;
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
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.FileFormatTypeDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.quartz.schedule.GetOrganizationsVO;
import com.capspay.quartz.schedule.vo.AuthResponse;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.quartz.schedule.vo.CreateOrgResponse;
import com.capspay.quartz.schedule.vo.FMSMeta;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.FmsMetaVo;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.Metadata;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.GetOrganizationsVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.quartz.schedule.vo.CreateOrgResponse;
import com.capspay.service.common.CommonService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.capspay.utils.ApplicationConstants;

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
	@RequestMapping(value = "/commonController/getCountryList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CountryDto> getCountryList(String filterParam) {
		List<CountryDto> countryDtoList = null;
		try {
			logger.info("CommonController -> getCountryList");
			countryDtoList = this.commonService.getCountryList(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return countryDtoList;
	}

	/**
	 * this return all State list
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/commonController/getStateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<StateDto> getStateList(String filterParam) {
		List<StateDto> stateDtoList = null;
		try {
			logger.info("CommonController -> getStateList");
			stateDtoList = this.commonService.getStateList(0);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return stateDtoList;
	}

	/**
	 * this return all DeductionClass
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getDeductionClassComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<DeductionClassComboDto> getDeductionClassComboList(String filterParam) {
		
		List<DeductionClassComboDto> deductionClassComboDtoList = null;
		try {
			logger.info("CommonController -> getDeductionClassComboList");
			deductionClassComboDtoList = this.commonService.getDeductionClassComboList(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return deductionClassComboDtoList;
	}
	
	/**
	 * this return all EmployeeType
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/commonController/getEmployeeTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception {
		logger.info("CommonController -> getEmployeeTypeComboList");
		List<EmployeeTypeComboDto> employeeTypeComboList = new ArrayList<EmployeeTypeComboDto>();
		try {
			employeeTypeComboList = this.commonService.getEmployeeTypeComboList();
			return employeeTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/commonController/eorGarnishmentStateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<StateDto> getEorGarnishmentStateList() {
		logger.info("CommonController -> getEorGarnishmentStateList");
		List<StateDto> stateDtoList = null;
		try {
			stateDtoList = this.commonService.getStateList(1);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return stateDtoList;
	}

	public void setCommonService(CommonService commonService) {
		this.commonService = commonService;
	}


	 public  AuthResponse fmsAuthentication(String jobType,String params) throws Exception {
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
				authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
			} catch (Exception e) {
				commonDao.saveScheduleJobLog(params, jobType, "Error in FMS Authentication  :"+e.getMessage());
				throw e;
			}
			return authResponse;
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

				ObjectMapper objectMapper = new ObjectMapper(); 
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				responseVO = objectMapper.readValue(responseEntity.getContent(), MetadataResponseVO.class);
				} catch (Exception e) {
					commonDao.saveScheduleJobLog(params,jobType, "Error in generating presignedURL  :"+e.getMessage());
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

		 else if("payRollBackUPUpload".equalsIgnoreCase(templateName)){
	url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_PAYROLLBACKUP+"?sourceAppName="+appName;
		}
		try {
			headers.put("Authorization", "Bearer " + token);
			headers.put("Accept", "application/json");
			HttpResponse httpResponse = HttpClientUtil.getAPI(url, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			logger.debug(objectMapper.writeValueAsString(responseVO));
			generatePreSignedURLResponseVO = objectMapper.convertValue(responseVO.getResult(), GeneratePreSignedURLResponseVO.class);
			Map<String, String> headersFromFms = this.getFMSHeaders(httpResponse.getAllHeaders(),jobType,params);
			generatePreSignedURLResponseVO.setHeaders(headersFromFms);
			
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(params,jobType, "Error in generating presignedURL  :"+e.getMessage());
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

	public boolean uploadFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file, FileDataVO fileDataVO,String jobType,String params) {
			try {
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
						return false;
					}
				} 

			} catch (Exception e) {
				commonDao.saveScheduleJobLog(params,jobType, "Error in upload File to S3 :"+e.getMessage());
				return false;
			} 
			return false;
		}

	public boolean uploadByteFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file, FileDataVO fileDataVO,String jobType,String params) {
		try {
			
	        commonDao.saveScheduleJobLog(params,jobType, "size of the file : "+FileUtils.sizeOf(file));
			 byte[] bytes = FileUtils.readFileToByteArray(file);
			commonDao.saveScheduleJobLog(params,jobType, "length of the file in bytes : "+bytes.length);
			 ByteArrayEntity entity = new ByteArrayEntity(bytes);
			commonDao.saveScheduleJobLog(params,jobType, "length of the file in ByteArrayEntity  : "+entity.getContentLength());
		        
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
				else {
					uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_CHECK_URL);
				}
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getDefaultOrganizationId())
			.setParameter("fileState",environment.getProperty("FILE_STATE") )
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

	public  Integer createOrganization(Integer parentId,  String displayName, String token, Integer externalId, Boolean isClient) throws ClientProtocolException, IOException {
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
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "creating project org : " , null);
			input = new StringEntity("{\"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}"); 
		} else {
			logger.debug("creating client org");
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "creating client org : " , null);
			input = new StringEntity("{\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}"); 
		}
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		commonDao.saveScheduleJobLog("", "invp", "createOrganization : Create org call to FMS");
		commonDao.saveAPILog(methodName,"fmsOrgCreation", "createOrganization : Create org call to FMS" , null);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.CREATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		commonDao.saveScheduleJobLog("", "invp", "createOrganization Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode());
		commonDao.saveAPILog(methodName,"fmsOrgCreation", "createOrganization Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode() , null);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
			commonDao.saveScheduleJobLog("", "invp", "OrgId created Successfully by FMS :"+createOrgResponse.getId());
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "OrgId created Successfully by FMS :"+createOrgResponse.getId() , null);
			return createOrgResponse.getId();
		} else {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "error in OrgId creation  by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode() , null);
			commonDao.saveScheduleJobLog("", "invp", "error in OrgId creation  by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode() );
			logger.error(responseVO.getError().getMessage());
			if(responseVO != null && responseVO.getError() != null && responseVO.getError().getMessage() != null 
					&& responseVO.getError().getMessage().contains(ApplicationConstants.FMS_DUPLICATE_OR_ERROR)) {
				commonDao.saveScheduleJobLog("", "invp", "Updating Missing orgid on CapsPay  by FMS :"+responseVO.getError().getMessage());
				//Updating Missing orgid on CapsPay
				return this.updateMissingOrganizationdebugInCapsPay(externalId, isClient, token, displayName); // -1 implementation ?
			}
			
		}
		}catch(Exception e) {
			commonDao.saveScheduleJobLog("", "invp", "Exception in createOrg call to FMS"+e.getStackTrace());
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "Exception in createOrg call to FMS:" +e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
			
		}
		return null;
	}
	public Integer fmsOrgCreation(FileDataVO fileDataVO, AuthResponse authResponse) throws Exception {
		Integer projectOrgId = null;
		Integer clientOrgId  = null;
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
		if(authResponse == null) {
			authResponse = authenticate();			
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
		}
		Integer userId =authResponse.getUserId();
		String token = authResponse.getAccessToken();
		fileDataVO.setToken(token);
		if(fileDataVO.getClientOrganizationId() == null || fileDataVO.getClientOrganizationId() == 0) {
			//Logger.debug("Creating Org for client");
			
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "Creating Org for client", null);
			
			
			//Create Client Organization
			clientOrgId = createOrganization(null, fileDataVO.getClientName(), token, fileDataVO.getClientId(), true);
			
			if(clientOrgId != null) {
				clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, null);
				addUserInOrganization(clientOrgId, userId, token);//Duplicate user check not required ?
				fileDataVO.setClientOrganizationId(clientOrgId);
				//LOGGER.debug("Client org created successfully : " + clientOrgId);
				commonDao.saveAPILog(methodName,"fmsOrgCreation", "Client org created successfully : " + clientOrgId, null);
				
				return clientOrgId;
			}
		}

		if(fileDataVO.getProjectOrganizationId() == null || fileDataVO.getProjectOrganizationId() == 0) {
			if( fileDataVO.getClientOrganizationId() != null) {
				//Create Project Organization
				projectOrgId = createOrganization(fileDataVO.getClientOrganizationId(),  fileDataVO.getProjectName(), token, fileDataVO.getProjectId(), false);
				commonDao.saveAPILog(methodName,"fmsOrgCreation", "Creating Org for projectt", null);
				if(projectOrgId != null) {
					projectDao.updateProjectOrgDetails(fileDataVO.getProjectId(), projectOrgId);
					commonDao.saveAPILog(methodName,"fmsOrgCreation", "Project org created successfully : " + clientOrgId, null);
					return projectOrgId;
				}
			}	
		}
		}catch(Exception e) {
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"fmsOrgCreation", "Exception :" +e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
			throw e;
		}
		return null;
		
	}
	private  AuthResponse authenticate() throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		AuthResponse authResponse = null;
		try {
			StringEntity input = new StringEntity("{\"userNameOrEmailAddress\":\"" + environment.getProperty("FMS_USER_NAME") + "\", \"password\":\"" + environment.getProperty("FMS_USER_PWD") + "\"}"); 
			input.setContentType("application/json");
			headers.put("Content-Type", "application/json");
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID"));
			HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
		} catch (Exception e) {
			//System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return authResponse;
	}
	private void addUserInOrganization(Integer organizationUnitId,  Integer userId, String token) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"fmsOrgCreation", "adding user to project org :", null);
		logger.debug("adding user to project org");
		input = new StringEntity("{\"userIds\":[" + userId + "] , \"organizationUnitId\" : " + organizationUnitId + "}"); 

		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.ADD_USER_TO_ORG, input, headers);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			//logger.debug(organizationUnitId + " user  " +userId +" added Successfully ");
			commonDao.saveAPILog(methodName,"fmsOrgCreation", organizationUnitId + " user  " +userId +" added Successfully ", null);
		} 
	}
	public Integer updateMissingOrganizationdebugInCapsPay(Integer externalId, Boolean isClient, String token, String displayName)throws IOException {
		List<GetOrganizationsVO> responseVO = this.getOrganizationsByExternalId(token, externalId);
		List<GetOrganizationsVO> matchingResponseVO = responseVO.stream()
				.filter(c -> c.getExternalId() != null && c.getExternalId().equals(String.valueOf(externalId)) && c.getDisplayName().equals(displayName))
				.collect(Collectors.toList());
		
		if(matchingResponseVO != null && !matchingResponseVO.isEmpty()) {
			GetOrganizationsVO vo = matchingResponseVO.get(0);
			
			if(isClient != null) {
				if(isClient) {
					clientDao.updateClientOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId(), null);
				} else {
					projectDao.updateProjectOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId());
				}
			}
			return vo.getId();
		}
		return null;
	}
	private  List<GetOrganizationsVO> getOrganizationsByExternalId(String token, Integer externalId) throws IOException {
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
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return getOrganizationsVOs;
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
	}
