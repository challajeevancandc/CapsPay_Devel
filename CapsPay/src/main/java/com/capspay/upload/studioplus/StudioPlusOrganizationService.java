package com.capspay.upload.studioplus;

import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX_RAW;

import java.io.File;

import org.apache.commons.lang.StringUtils;
import org.apache.http.HttpEntity;
import org.apache.http.util.EntityUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.FileUploadFinishInput;
import com.capspay.upload.studioplus.vo.FileUploadFinishResponseDto;
import com.capspay.upload.studioplus.vo.FileUploadInput;
import com.capspay.upload.studioplus.vo.FileUploadReadyDto;
import com.capspay.upload.studioplus.vo.Input;
import com.capspay.upload.studioplus.vo.Request;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service("StudioPlusOrganizationService")
public class StudioPlusOrganizationService {

	public static final Logger logger = LoggerFactory.getLogger(StudioPlusOrganizationService.class);
	
	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;


	public CreateOrgResponse createOrgProcess(FileDataVO fileDataVO) throws Exception {
		
		logger.info("StudioPlusOrganizationService -> createOrgProcess");
		try {
			//Call authentication API
			String token   = fileDataVO.getStudioPlusToken();
			
			if(fileDataVO.getStudioPlusToken() == null) { //login.properties
				logger.debug("New token created");
				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				fileDataVO.setStudioPlusToken(token);
			}

			//Prepare add user request
			Request addUserRequest = this.prepareCreateOrgRequest(fileDataVO);
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
		
			//Call create organization API
			HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_CREATE_ORG_SCHEMA"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));

			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				CreateOrgResponse createOrgResponse   = objectMapper.readValue(entity.getContent(), CreateOrgResponse.class);
				//System.out.println(response);
				return createOrgResponse;
			}
		} catch (Exception e) {
			throw new Exception(e.getMessage());
		}
		return null;
	}


	/**
	 * @param fileDataVO
	 * @return
	 */
	private Request prepareCreateOrgRequest(FileDataVO  fileDataVO) {
		
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setClientId(clientId+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getClientId()); 
		input.setProjectMlId(input.getClientId()+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getProjectId());
		input.setProjectName(fileDataVO.getProjectName());
		
		/* - Legacy fields -		
		input.setProductionCompanyName(fileDataVO.getClientName());
		input.setProductionCompanyMlId(clientId+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getClientId()); 
		Location location = new Location();
		location.setLocationId(input.getProjectMlId()+"|1");
		location.setName("Edits");
		Location locationA = new Location();
		locationA.setLocationId(input.getProjectMlId()+"|2");
		locationA.setName("Invoices");
		input.setLocation(Arrays.asList(location, locationA));
		*/
		
		request.setInput(input);
		return request;
	}
	
	public FileUploadFinishResponseDto uploadFileToStudioPlus(FileDataVO fileDataVO) throws Exception {
		
		String token   = fileDataVO.getStudioPlusToken();
		FileUploadReadyDto fileUploadResponse = null;
		FileUploadFinishResponseDto fileUploadFinishResponse = null;
		String entityContent = "";
		JSONObject jobj;
		
		try {
			
			if(fileDataVO.getStudioPlusToken() == null) {
				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				fileDataVO.setStudioPlusToken(token);
			}

			//Prepare file upload request
			FileUploadInput addUserRequest = this.prepareFileUploadReadyRequest(fileDataVO);
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			varString = "{\"input\":"+varString+"}";
			logger.debug("file upload start -> "+varString);
			//Call file Upload API
			HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_FILE_UPLOAD_START"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));

			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				entityContent=EntityUtils.toString(entity);
				
				if(entityContent.contains("errors")) {
					entityContent = entityContent.split("\"message\":")[1];
					entityContent = entityContent.replaceAll("}", "").replaceAll("]", "");
					throw new Exception(entityContent);
				}else {
					//entityContent=entityContent.split("},")[0];
					//entityContent=entityContent.replace("{\"data\":{\"API_initFileUploadCaps\":", "");
					jobj = new JSONObject(entityContent);
					jobj = new JSONObject(jobj.get("data").toString());
					if(StringUtils.isNotEmpty(jobj.getString("API_initFileUploadCaps"))) {
						fileUploadResponse = objectMapper.readValue(jobj.getString("API_initFileUploadCaps"), FileUploadReadyDto.class);
						fileUploadFinishResponse = uploadFileToPresignedUrl(fileUploadResponse.getUploadUrl(), 
														fileUploadResponse.getFileKey(), fileDataVO);
						fileUploadFinishResponse.setFileReferenceId(fileUploadResponse.getFileKey());
					}else {
						throw new Exception("Empty msg received from studio+ call");
					}
					
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception(e.getMessage());
		}
		return fileUploadFinishResponse;
	}
	
	private FileUploadInput prepareFileUploadReadyRequest(FileDataVO  fileDataVO) { 
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		FileUploadInput input = new FileUploadInput();
		
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(clientId+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getClientId()+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getProjectId());
		if(fileDataVO.getIsReviewFile()!=null && fileDataVO.getIsReviewFile()==true) {
			input.setFileName(fileDataVO.getUploadFileName()+".pdf");
		}else {
			input.setFileName(fileDataVO.getFileName()+".pdf");
		}
		input.setCategoryName(fileDataVO.getStudioPlusMetadataMap().get("CategoryName"));
		input.setWeekEnding(fileDataVO.getStudioPlusMetadataMap().get("WeekEnding"));
		input.setInvoiceType(fileDataVO.getStudioPlusMetadataMap().get("InvoiceType"));
		
		return input;
	}
	
	public FileUploadFinishResponseDto uploadFileToPresignedUrl(String uploadUrl, String fileKey, FileDataVO fileDataVO) throws Exception {
		logger.info("upload File to presignedUrl");
		FileUploadFinishResponseDto fileUploadFinishResponse = null;
		String token   = fileDataVO.getStudioPlusToken();
		String entityContent = "";
		
		try {
			//Prepare file upload request
			File file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName() + ".pdf");
			//System.out.println(file.getName()+" | "+file.getName()+".pdf");
			HttpEntity entity = GraphQLUtil.callPutAPI(uploadUrl, file, fileDataVO.getFileName()+".pdf");

			if(entity != null) {
				logger.debug("Uploaded file to presigned url");
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				entityContent=EntityUtils.toString(entity);
				
				fileUploadFinishResponse = fileUploadFinish(fileKey, fileDataVO);
				fileUploadFinishResponse.setFileReferenceId(fileKey);
				
			}else {
				throw new Exception("Unable to Put file on Presigned URL Location.");
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception(e.getMessage());
		}
		return fileUploadFinishResponse;
		
	}
	
	public FileUploadFinishResponseDto fileUploadFinish(String fileKey, FileDataVO fileDataVO) throws Exception {
		String token   = fileDataVO.getStudioPlusToken();
		FileUploadFinishResponseDto fileUploadFinishResponse = null;
		FileUploadFinishInput input = new FileUploadFinishInput();
		String entityContent = "";
		String varString = "";
		JSONObject jobj;
		try {
			
			if(fileDataVO.getStudioPlusToken() == null) {
				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				fileDataVO.setStudioPlusToken(token);
			}
			
			input.setFileKey(fileKey);
			varString = CommonUtil.convertObjectToStr(input);
			varString = "{\"input\":"+varString+"}";
			logger.debug("Finish Upload - "+varString);
			HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_FILE_UPLOAD_FINISH"), varString, 
					token, environment.getProperty("STUDIO_PLUS_URL"));
			
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				entityContent=EntityUtils.toString(entity);	
				
				if(entityContent.contains("errors")) {
					logger.error("Error upload file");
					entityContent = entityContent.split("\"message\":")[1];
					entityContent = entityContent.replaceAll("}", "").replaceAll("]", "");
					throw new Exception(entityContent);
				}else {
					//entityContent=entityContent.split("},")[0];
					//entityContent=entityContent.replace("{\"data\":{\"API_finishFileUpload\":", "");
					jobj = new JSONObject(entityContent);
					jobj = new JSONObject(jobj.get("data").toString());
					if(StringUtils.isNotEmpty(jobj.getString("API_finishFileUpload"))) {
						fileUploadFinishResponse = objectMapper.readValue(jobj.get("API_finishFileUpload").toString(), FileUploadFinishResponseDto.class);
					}else {
						throw new Exception("Empty msg received from studio+ call");
					}
				}	
			}	
		
		}catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception(e.getMessage());
		}
		
		return fileUploadFinishResponse;
	}

}
