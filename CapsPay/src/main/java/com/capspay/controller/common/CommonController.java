package com.capspay.controller.common;

import java.io.File;
import java.nio.file.Files;
import java.io.FilenameFilter;
import java.io.IOException;
import java.net.URISyntaxException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.io.FileUtils;
import com.amazonaws.services.s3.Headers;
import java.net.URI;
import java.net.URL;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.ContentType;
import org.apache.http.Header;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPut;
import org.apache.http.entity.FileEntity;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.message.BasicHeader;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSMeta;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.FmsMetaVo;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.Metadata;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.common.CommonService;
import com.capspay.upload.fms.FMSAPIRequestUtil;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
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
	FMSAPIRequestUtil fmsapiRequestUtil;
	
	@RequestMapping(value = "/commonController/getCountryList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CountryDto> getCountryList(String filterParam) {
		logger.info("CommonController -> getCountryList");
		List<CountryDto> countryDtoList = null;
		try {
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
		logger.info("CommonController -> getStateList");
		try {
			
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
		logger.info("CommonController -> getDeductionClassComboList");
		try {
			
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

	 @RequestMapping(value = "/commonController/readFilesFromLocal", method = RequestMethod.GET,headers = "Accept=application/json")
		public @ResponseBody
		byte[] getFileFromLocal() {
		 
		// List<Integer> invoices = invoiceDaoImpl.getInvoiceGroupList();
			
		 	String orgnlPrntChkPath= environment.getProperty("FILESERVER_OCHK_OUTPATH");
			File dir=new File(orgnlPrntChkPath);
			
			//File[] files=uploadPrintedChecksToFMS.getPrintedChecks(f, "1032257_Checks");
			File[] matchingFiles = dir.listFiles(new FilenameFilter() {
			    public boolean accept(File dir, String name) {
			        return name.startsWith("1032257_Checks") && name.endsWith("pdf");
			    }
			});
			
			byte[] bts=null;
			try {
				bts = FileUtils.readFileToByteArray(matchingFiles[0]);
			} catch (IOException e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}
			AuthResponse ar=null;
			try {
				ar=fmsAuthentication();
			} catch	 (Exception e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}
			String token=ar.getAccessToken();

			FileDataVO fileDataVO = new FileDataVO();
			MetadataResponseVO getTenantMetadata=null;
			try {
				getTenantMetadata=getTenantMetadata(token,environment.getProperty("TEMPLATE_ID"));
				String metadataStr = this.prepareMetadata(getTenantMetadata, new HashMap<String, Object>());
				fileDataVO.setMetadata(metadataStr);
			} catch (Exception e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}
			FMSUploadUtilVO fMSUploadUtilVO;
			ResponseVO responseVO = null;
		//	MultipartFile multipartFile = new CommonsMultipartFile((FileItem) matchingFiles[0]);
			//MultipartFile result = 
			fileDataVO.setTemplateId(environment.getProperty("TEMPLATE_ID"));
			//fileDataVO.setFile(multipartFile);
			fileDataVO.setFileName("1032257_Checks");
			fileDataVO.setInvoiceGroupId(1032257L);
			fileDataVO.setDestinationSourceId(0);
			fileDataVO.setDefaultOrganizationId(environment.getProperty("ORGANIZATION_ID"));
			//fileDataVO.setProjectId(job.getProjectId());
			//fileDataVO.setClientId(job.getClientId());
			//fileDataVO.setCheckNumber(job.getFirstCheckNumber()+"");
			fileDataVO.setToken(token);
			GeneratePreSignedURLResponseVO getPreSignedURLResponseVO =null;
			try {
				getPreSignedURLResponseVO =this.uploadStep1API(token, false);
			} catch (Exception e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}
			fileDataVO.setFileRefId(getPreSignedURLResponseVO.getFileKey());

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			boolean status = this.uploadFileToS3(getPreSignedURLResponseVO, matchingFiles[0], fileDataVO);
			try {
				fMSUploadUtilVO = fmsapiRequestUtil.prepareCheckUploadRequest(matchingFiles[0], fileDataVO);
				HttpResponse httpResponse =  HttpClientUtil.postAPI(fMSUploadUtilVO.getURL(), fMSUploadUtilVO.getBody(), fMSUploadUtilVO.getHeaders());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					//LOGGER.info("Successfully file uploaded to FMS - "+fileDataVO.getInvoiceGroupId());
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					//TODO need to edit for version id
					String versionId = String.valueOf(responseVO.getResult());
					logger.debug("File Ref Id: " + refId);
					String refID= fileDataVO.isStudioPlusUserRequest() ? refId+"#"+versionId : refId;
				}
			} catch (Exception e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}
			
			return bts;
			
		}

	 public  AuthResponse fmsAuthentication() throws Exception {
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
				System.err.println("Error occurred in API : " + e.getMessage());
				throw e;
			}
			return authResponse;
		}
		public  MetadataResponseVO getTenantMetadata(String token, String templateId) throws Exception {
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
				System.err.println("Error occurred in API : " + e.getMessage());
				throw e;
			}
			return responseVO;
		}

		public  GeneratePreSignedURLResponseVO uploadStep1API(String token, Boolean isInvoice) throws Exception {
		String appName=CommonUtil.appName();
		appName="capspay-Local";
		//appName=appName.equals(" ") ? "capspay-dev" : appName;
		ResponseVO responseVO = null;
		GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO = null;
		String url="";
		if(isInvoice!=null && isInvoice) {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_INVOICE+"?sourceAppName="+appName;
		}else {
			url=environment.getProperty("FMS_BASE_URL") + URLConstants.GET_PRE_SIGNED_URL_FOR_CHECK+"?sourceAppName="+appName;
		}
		try {
			//headers.put("Abp.TenantId", environment.getProperty("TENANT_ID") );
			headers.put("Authorization", "Bearer " + token);
			headers.put("Accept", "application/json");
			HttpResponse httpResponse = HttpClientUtil.getAPI(url, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			logger.debug(objectMapper.writeValueAsString(responseVO));
			generatePreSignedURLResponseVO = objectMapper.convertValue(responseVO.getResult(), GeneratePreSignedURLResponseVO.class);
			Map<String, String> headersFromFms = this.getFMSHeaders(httpResponse.getAllHeaders());
			generatePreSignedURLResponseVO.setHeaders(headersFromFms);
			
		} catch (Exception e) {
			logger.info("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return generatePreSignedURLResponseVO;
	}
		Map<String, String> headers = new HashMap<String,String>();
		public Map<String, String> getFMSHeaders(Header[] allHeaders) {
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

		public boolean uploadFileToS3(GeneratePreSignedURLResponseVO generatePreSignedURLResponseVO, File file, FileDataVO fileDataVO) {
			try {
				if(generatePreSignedURLResponseVO.getPresignedUrl() != null && !generatePreSignedURLResponseVO.getPresignedUrl().isEmpty()) {
					URL url = new URL(generatePreSignedURLResponseVO.getPresignedUrl());
					// Create the connection and use it to upload the new object using the pre-signed URL.
					HttpPut putreq = new HttpPut(URI.create(url.toExternalForm()));
					putreq = this.prepareHeaders(generatePreSignedURLResponseVO.getHeaders(), putreq);
					putreq.addHeader(new BasicHeader(Headers.CONTENT_TYPE,
								this.getFileContentType(file)));				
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
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				return false;
			} 
			return false;
		}
		public HttpPut prepareHeaders(Map<String, String> headers, HttpPut putreq) {
			for(Map.Entry<String, String> entry : headers.entrySet()) {
				putreq.addHeader(new BasicHeader(entry.getKey(),
						entry.getValue())); 
			}
			return putreq;
		}

		public String getFileContentType(File file ) {
		    String fileType = "Undetermined";
		    try
		    {
		        fileType = Files.probeContentType(file.toPath());
		    }
		    catch (IOException ioException)
		    {
		    	ioException.printStackTrace();
		    }
		    if(fileType == null) {
		    	fileType = "text/plain";
		    }
		    return fileType;
		}

		public String prepareMetadata(MetadataResponseVO metadataResponseVO, Map<String, Object> map) {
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
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			return result;
		}
		public  FMSUploadUtilVO prepareCheckUploadRequest(File file, FileDataVO fileDataVO) throws URISyntaxException {
			Map<String, String> headers = new HashMap<String,String>();
			ContentType contentType = ContentType.create("application/pdf");

		/*	MultipartEntityBuilder builder = MultipartEntityBuilder.create();
			builder.setCharset(Consts.UTF_8);
			builder.addBinaryBody("file", file, contentType, file.getName());
			HttpEntity multipart = builder.build();		
		*/
			URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_CHECK_URL);
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getDefaultOrganizationId())
			.setParameter("fileState",environment.getProperty("FILE_STATE") )
			.addParameter("templateId", fileDataVO.getTemplateId())
			.addParameter("filekey", fileDataVO.getFileRefId())
			//.addParameter("fileMetadata", fileDataVO.getMetadata())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null? null: String.valueOf(fileDataVO.getDestinationSourceId()));
			headers.put("Authorization", "Bearer " + fileDataVO.getToken());
			headers.put("metadefender", "bypass");
			
			FMSUploadUtilVO fMSUploadUtilVO = new FMSUploadUtilVO();
			//fMSUploadUtilVO.setBody(multipart);
			fMSUploadUtilVO.setHeaders(headers);
			fMSUploadUtilVO.setURL(uriBuilder.build());
			return fMSUploadUtilVO;
		}
		

}
