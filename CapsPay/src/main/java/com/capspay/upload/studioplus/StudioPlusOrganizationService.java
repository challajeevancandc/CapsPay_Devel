package com.capspay.upload.studioplus;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadDto;
import com.capspay.service.client.ClientService;
import com.capspay.upload.studioplus.vo.*;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.FileUploadDestinationEnum;
import com.capspay.utils.UploadTypeEnum;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.JsonNode;
import com.google.gson.Gson;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;


import org.apache.http.HttpEntity;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.util.EntityUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;


import java.io.File;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX_RAW;

@Service("StudioPlusOrganizationService")
public class StudioPlusOrganizationService {

	public static final Logger logger = LoggerFactory.getLogger(StudioPlusOrganizationService.class);
	
	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	StudioPlusUserService studioPlusUserService;
	
	@Autowired
	ClientService clientService;
	
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	BatchDao batchDao;

	public CreateOrgResponse createOrgProcess(FileDataVO fileDataVO) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			Gson gSon = new Gson();
			//Call authentication API
			String token   = fileDataVO.getStudioPlusToken();
			
			if(fileDataVO.getStudioPlusToken() == null) { //login.properties
			commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +":Token is null calling Auth to get token",CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));

				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +":Token Generated" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				fileDataVO.setStudioPlusToken(token);
			}

			//Prepare add user request
			commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Org Creation Request Started", CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			Request addUserRequest = this.prepareCreateOrgRequest(fileDataVO);
			commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Org Creation Request Completed", CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Request Params "+varString, CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
		
			//Call create organization API
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_CREATE_ORG_SCHEMA"),
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));
			HttpEntity entity = null;
			if(response.getStatusLine().getStatusCode() == 200) {
				commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Status code 200 from Studio+ "+response.getStatusLine().getStatusCode()+ " & reasonPhrase : "+response.getStatusLine().getReasonPhrase() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				entity = response.getEntity();
			} else {
				commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Status code received other than 200 from Studio+ "+response.getStatusLine().getStatusCode()+ " reason due to "+response.getStatusLine().getReasonPhrase() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				CreateOrgResponse createOrgResponse   = objectMapper.readValue(entity.getContent(), CreateOrgResponse.class);
				////System.out.println(response);
				String	errMsg = gSon.toJson(createOrgResponse.getErrors());
				if(createOrgResponse.getErrors()!= null) {
						commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Response from Post Api "+errMsg ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				}
				//System.out.println(response);

				return createOrgResponse;
			}else {
				commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": No response received from Studio+" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
			
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", fileDataVO.getProjectId() +": Exception message:" +e.getStackTrace() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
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
		
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Gson gSon = new Gson();
		
		String token   = fileDataVO.getStudioPlusToken();
		FileUploadReadyDto fileUploadResponse = null;
		FileUploadFinishResponseDto fileUploadFinishResponse = null;
		String entityContent = "";
		JSONObject jobj;
		
		try {
			
			if(fileDataVO.getStudioPlusToken() == null) {
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				fileDataVO.setStudioPlusToken(token);
			}

			//Prepare file upload request
			FileUploadInput addUserRequest = this.prepareFileUploadReadyRequest(fileDataVO);
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			varString = "{\"input\":"+varString+"}";

			commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+
					(fileDataVO.getInvoiceGroupId()!=null?"For Invoice Group Id "+fileDataVO.getInvoiceGroupId():fileDataVO.getBatchId()!=null?"For batch Id "+fileDataVO.getBatchId():"")+varString ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			//Call file Upload API
			commonDao.saveAPILog("uploadFileToStudioPlus", "Params Before GraphQLUtil.callPostAPI", " schema "+environment.getProperty("STUDIO_PLUS_FILE_UPLOAD_START")+" variables "+varString, CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_FILE_UPLOAD_START"),

					varString, URLEncoder.encode(token), environment.getProperty("STUDIO_PLUS_URL"));

			commonDao.saveAPILog("uploadFileToStudioPlus", "Params After GraphQLUtil.callPostAPI", " schema "+environment.getProperty("STUDIO_PLUS_FILE_UPLOAD_START")+" variables "+varString, CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));

			HttpEntity entity = null;
			if(response.getStatusLine().getStatusCode() == 200) {
				entity = response.getEntity();
			} else {
				commonDao.saveAPILog(methodName, "callPostAPI", "Status code received other than 200 from Studio+ "+" for the request: "+varString+" and response Status: "+response.getStatusLine().getStatusCode()+ " reason due to "+response.getStatusLine().getReasonPhrase() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				}
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				entityContent=EntityUtils.toString(entity);
				
				if(entityContent.contains("errors")) {
					entityContent = entityContent.split("\"message\":")[1];
					entityContent = entityContent.replaceAll("}", "").replaceAll("]", "");
					commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+entityContent ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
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
						commonDao.saveAPILog(methodName, "Studio", "Upload Url "+fileUploadResponse.getUploadUrl()  ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
						commonDao.saveAPILog(methodName, "Studio", "File Key "+fileUploadResponse.getFileKey()  ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
						fileUploadFinishResponse.setFileReferenceId(fileUploadResponse.getFileKey());
						return fileUploadFinishResponse;
					}else {
						commonDao.saveAPILog(methodName, "Studio", "Empty msg received from studio+ while uploading file "+ fileDataVO.getFileName() +" for this batchId | "+fileDataVO.getBatchId() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
						throw new Exception("Empty msg received from studio+ call");
					}
				}
			}else {
				commonDao.saveAPILog(methodName, "Studio", "No response received from Studio+ while uploading file "+ fileDataVO.getFileName() +" for this batchId | "+fileDataVO.getBatchId() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" + ExceptionUtils.getStackTrace(e) +" for batchId | "+fileDataVO.getBatchId(),CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			throw new Exception(e.getMessage());
		}
		return fileUploadFinishResponse;
	}
	
	private FileUploadInput prepareFileUploadReadyRequest(FileDataVO  fileDataVO) { 
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		FileUploadInput input = new FileUploadInput();
		String extn = fileDataVO.getFileExtn()==null ? ".pdf" : fileDataVO.getFileExtn();
		
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(clientId+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getClientId()+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getProjectId());
		if(fileDataVO.getIsReviewFile()!=null && fileDataVO.getIsReviewFile()==true) {
			input.setFileName(fileDataVO.getUploadFileName()+extn);
		}else {
			input.setFileName(fileDataVO.getFileName()+extn);
		}
		input.setCategoryName(fileDataVO.getStudioPlusMetadataMap().get("CategoryName"));
		input.setWeekEnding(fileDataVO.getStudioPlusMetadataMap().get("WeekEnding"));
		input.setInvoiceType(fileDataVO.getStudioPlusMetadataMap().get("InvoiceType"));
		input.setMetaAttributes(fileDataVO.getStudioPlusMetadataMap().get("MetaAttributes"));
		return input;
	}
	
	public FileUploadFinishResponseDto uploadFileToPresignedUrl(String uploadUrl, String fileKey, FileDataVO fileDataVO) throws Exception {
		logger.info("upload File to presignedUrl");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		FileUploadFinishResponseDto fileUploadFinishResponse = null;
		String token   = fileDataVO.getStudioPlusToken();
		String entityContent = "";
		String extn = fileDataVO.getFileExtn()==null ? ".pdf" : fileDataVO.getFileExtn();
		
		try {
			//Prepare file upload request
			File file = new File(environment.getProperty("FILESERVER_OUTPATH"), fileDataVO.getFileName()+extn);
			commonDao.saveAPILog(methodName, "Studio", "File to upload "+(fileDataVO.getFileName()+extn) ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));

			HttpEntity entity = GraphQLUtil.callPutAPI(uploadUrl, file, fileDataVO.getFileName()+extn);

			if(entity != null) {
				logger.info("Uploaded file to presigned url");
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				entityContent=EntityUtils.toString(entity);
				
				fileUploadFinishResponse = fileUploadFinish(fileKey, fileDataVO);
				fileUploadFinishResponse.setFileReferenceId(fileKey);
				
			}else {
				commonDao.saveAPILog(methodName, "Studio", "No response received from Studio+" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				throw new Exception("Unable to Put file on Presigned URL Location.");
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" +ExceptionUtils.getStackTrace(e) ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			throw new Exception(e.getMessage());
		}
		return fileUploadFinishResponse;
		
	}
	
	public FileUploadFinishResponseDto fileUploadFinish(String fileKey, FileDataVO fileDataVO) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String token   = URLEncoder.encode(fileDataVO.getStudioPlusToken());
		FileUploadFinishResponseDto fileUploadFinishResponse = null;
		FileUploadFinishInput input = new FileUploadFinishInput();
		String entityContent = "";
		String varString = "";
		JSONObject jobj;
		try {
			
			if(fileDataVO.getStudioPlusToken() == null) {
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated",CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				fileDataVO.setStudioPlusToken(token);
			}
			
			input.setFileKey(fileKey);
			varString = CommonUtil.convertObjectToStr(input);
			varString = "{\"input\":"+varString+"}";
			commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+
					(fileDataVO.getInvoiceGroupId()!=null?"For Invoice Group Id "+fileDataVO.getInvoiceGroupId():fileDataVO.getBatchId()!=null?"For batch Id "+fileDataVO.getBatchId():"")+varString ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			// Calling post API
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_FILE_UPLOAD_FINISH"), varString,
					token, environment.getProperty("STUDIO_PLUS_URL"));
			HttpEntity entity = null;
			if(response.getStatusLine().getStatusCode() == 200) {
				entity = response.getEntity();
			} else {
				commonDao.saveAPILog(methodName, "callPostAPI", "Status code received other than 200 from Studio+ "+response.getStatusLine().getStatusCode()+ " reason due to "+response.getStatusLine().getReasonPhrase() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				entityContent=EntityUtils.toString(entity);	
				
				if(entityContent.contains("errors")) {
					logger.error("Error upload file");
					entityContent = entityContent.split("\"message\":")[1];
					entityContent = entityContent.replaceAll("}", "").replaceAll("]", "");
					commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+entityContent ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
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
			}else {
				commonDao.saveAPILog(methodName, "Studio", "No response received from Studio+" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
		}catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" +e.getStackTrace() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			throw new Exception(e.getMessage());
		}
		
		return fileUploadFinishResponse;
	}
	
	public void uploadFileProcess(StudioPlusFileUploadDto fileUploadDto) throws Exception {
		logger.info("StudioPlusOrganizationService -> uploadFileToStuidioPlus");
		String errorMsg="";
		String fileName="";
		ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(fileUploadDto.getProjectId());
		FileDataVO fileDetailsVo = new FileDataVO();
		
		fileDetailsVo.setFileName(fileUploadDto.getFileName());
		fileDetailsVo.setProjectId(fileUploadDto.getProjectId());
		fileDetailsVo.setProjectName(projectInfoVO.getProjectName());
		fileDetailsVo.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
		fileDetailsVo.setClientId(fileUploadDto.getClientId());
		fileDetailsVo.setClientName(projectInfoVO.getClientName());
		fileDetailsVo.setClientOrganizationId(projectInfoVO.getClientOrgId());
		fileDetailsVo.setStudioPlusRequest(true);
		fileDetailsVo.setStudioPlusUserRequest(true);

		fileDetailsVo.setFileExtn(fileUploadDto.getFileExtension()==null || fileUploadDto.getFileExtension().isEmpty() ? null : fileUploadDto.getFileExtension());

		String getWeekStartDateByBatchId = batchDao.getWorkStartDateByBatchId(CommonUtil.nullCheck(fileUploadDto.getSourceId()));
		fileUploadDto.setWeekStartDate(getWeekStartDateByBatchId);


		try {
			if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
				if(projectInfoVO.getIsStudioPlusClientFolderCreated() != null && projectInfoVO.getIsStudioPlusClientFolderCreated() > 0) {
					logger.info(fileUploadDto.getClientId()+" - > Client onboarded");
					if(projectInfoVO.getIsStudioPlusFolderCreated() == null || projectInfoVO.getIsStudioPlusFolderCreated() == 0) {
						//Create Org structure on Studio+
						logger.info(fileUploadDto.getSource()+" - "+fileUploadDto.getSourceId()+" -> org creation"+fileUploadDto.getClientId()+"|"+fileUploadDto.getProjectId());
						CreateOrgResponse createOrgResponse = this.createOrgProcess(fileDetailsVo);
						if(createOrgResponse.getErrors() == null) {
							projectDao.updateStudioPlusOrgStatus(fileDetailsVo.getProjectId(), 1);
							logger.info("Folder creation done for ProjectId"+fileDetailsVo.getProjectId());
							List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(fileDetailsVo.getClientId());
							for(StudioPlusClientCoordinatorDto coordinator : coordinatorList ) {
								studioPlusUserService.addUserToOrgProcess(fileDetailsVo, coordinator);
							}
						}else {
							errorMsg = errorMsg+"Error contacting Studio+ for "+fileUploadDto.getSource()+" - "+fileUploadDto.getSourceId();
							logger.error(errorMsg);
							for(int i=0;i<createOrgResponse.getErrors().length;i++) {
								logger.error(createOrgResponse.getErrors()[i].getMessage());
							}
							throw new Exception(errorMsg);
						}
					}
				}
				fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal()); 
				fileName=fileUploadDto.getFileName();
				
				File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), fileName+fileDetailsVo.getFileExtn());
				logger.info(resultFile.getAbsolutePath()+" || "+resultFile.getPath());
				System.out.println(resultFile.getAbsolutePath()+"|"+resultFile.getPath());
				if (resultFile.exists()) {
					fileDetailsVo = prepareUploadMetaData(fileDetailsVo, fileUploadDto);
					FileUploadFinishResponseDto response = this.uploadFileToStudioPlus(fileDetailsVo);
					System.out.println(response.toString());
					logger.info("file upload status - "+response.getStatus());
					
				}else {
					errorMsg=fileUploadDto.getSource()+" - "+fileUploadDto.getSourceId()+"| File : "+fileName+fileDetailsVo.getFileExtn()+", Not avialable at location.";
					throw new Exception(errorMsg);
				}	
			}else {
				logger.debug("Studio Plus Properties are not configured");
			}
		}catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			errorMsg = errorMsg.isEmpty() ? "Error Processing file upload for "+fileUploadDto.getSource()+" - "+fileUploadDto.getSourceId()+"\n" : errorMsg;
			throw new Exception(errorMsg);
		}		
	}
	
	FileDataVO prepareUploadMetaData(FileDataVO fileDataVO, StudioPlusFileUploadDto fileUploadDto){
		logger.info("StudioPlusOrganizationService -> prepareUploadMetaData" +fileUploadDto.getSource()+" - "+fileUploadDto.getSourceId());
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat ft = new SimpleDateFormat("yyyy-MM-dd");
		String day = null;
		String month = null;
		String year = null;
		String metaAttributes = "{\"batchId\" : \"" + fileUploadDto.getSourceId().toString() + "\"}";  
		
		Map<String, String> studioPlusMap = new HashMap<>();
		String[]filename=fileDataVO.getFileName().split("_");
		StringBuilder name = new StringBuilder();
		for(int i=0; i<filename.length-2; i++) {
			name.append(i==0 ? filename[i] : "_".concat(filename[i]));
		}
		fileDataVO.setUploadFileName(name.toString());
		if(StringUtils.isNotEmpty(fileUploadDto.getWeekStartDate())) {
			try {
				cal.setTime(ft.parse(fileUploadDto.getWeekStartDate()));
				cal.add(Calendar.DATE, cal.get(Calendar.DAY_OF_WEEK) != Calendar.SATURDAY  ?  Calendar.FRIDAY - cal.get(Calendar.DAY_OF_WEEK) : 6 );
				//extracting day & Month of date, Month starts from 0
				day = cal.get(Calendar.DAY_OF_MONTH) < 10 ? "0"+cal.get(Calendar.DAY_OF_MONTH) : cal.get(Calendar.DAY_OF_MONTH)+"";
				month = (cal.get(Calendar.MONTH)+1 < 10 ? "0"+(cal.get(Calendar.MONTH)+1) : (cal.get(Calendar.MONTH)+1)+"");
				year = cal.get(Calendar.YEAR)+"";

			} catch (java.text.ParseException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		}		
		studioPlusMap.put("CategoryName", ApplicationConstants.STUDIO_PLUS_CATEGORY);
		studioPlusMap.put("InvoiceType", UploadTypeEnum.INVOICE.toString().equals(fileUploadDto.getUploadType()) ? ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_NORMAL 
				: ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_AUDIT);
		studioPlusMap.put("WeekEnding", month+"/"+day+"/"+year);
		studioPlusMap.put("MetaAttributes", metaAttributes);
		fileDataVO.setStudioPlusMetadataMap(studioPlusMap);
		return fileDataVO;
	}

	public String getPresinedURL(String fileKey) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			String token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
			commonDao.saveAPILog(methodName, "Starting Excel Import fileKey", fileKey, null);
            //commonDao.saveAPILog(methodName, "Display Token : ", token, null);
			// GraphQL Query
			String query = "query($input: FileKeyUrlInput) { API_getFileUrl(input: $input) { fileUrl } }";
			logger.info("GraphQL Query: " + query);
			// JSON Variables for GraphQL
			String variables = String.format("{\"input\": {\"fileKey\": \"%s\", \"APICode\": \"caps\"}}", fileKey);
			logger.info("GraphQL Variables: " + variables);
			commonDao.saveAPILog(methodName, "GraphQL Query & Variables", "Query: "+query+", Variables: "+ variables, null);
			// Call the API
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(query, variables, token, environment.getProperty("STUDIO_PLUS_URL"));
			logger.info("GraphQL Response: " + response);

			int statusCode = response.getStatusLine().getStatusCode();
            String reason = response.getStatusLine().getReasonPhrase();
			logger.info("GraphQL Response status: " + statusCode);

			if (statusCode == 200) {
			// Parse the response to extract the file URL
				String jsonResponse = EntityUtils.toString(response.getEntity());
				logger.info("Response from API: " + jsonResponse);
				// Parse the response JSON to get the fileUrl
				ObjectMapper objectMapper = new ObjectMapper();
				JsonNode rootNode = objectMapper.readTree(jsonResponse);
				JsonNode dataNode = rootNode.path("data");
				logger.info("GraphQL Response dataNode : "+dataNode);
				JsonNode fileUrlNode = dataNode.path("API_getFileUrl").path("fileUrl");
				logger.info("GraphQL Response fileUrlNode : "+fileUrlNode);
				commonDao.saveAPILog(methodName, "GraphQL Response ", jsonResponse, null);
				if (fileUrlNode != null && !fileUrlNode.isMissingNode()) {
					logger.info("GraphQL Response Return : "+fileUrlNode.asText());
					return fileUrlNode.asText(); // Return the file URL
				}
			}
			else {
				logger.error("Error: Received non-OK status code " + statusCode);
				commonDao.saveAPILog(methodName, "Error: Received non-OK status code", String.valueOf(statusCode)+" And the status reason"+ reason, null);
				throw new Exception("Failed to retrieve excel input file URL: HTTP Status Code: " +statusCode );
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" + ExceptionUtils.getStackTrace(e), null);
			throw new Exception("Error while getting the presigned URL: " +e.getMessage(), e);
		}
		commonDao.saveAPILog(methodName, "Import File Not exist for the FileKey : ", fileKey, null);
		return null;
	}

	public int updateImportFleStatus(String fileKey) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		int statusCode;
		try {
			String token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
			commonDao.saveAPILog(methodName, "Starting Excel Import fileKey", fileKey, null);
			// GraphQL Query
			String query = "mutation($input: API_updateSubstateInput!) { " +
					"  API_updateSubstate(input: $input) { " +
					"    status " +
					"  } " +
					"}";
			logger.info("GraphQL Query update Import Fle Status: " + query);
			// JSON Variables for GraphQL
			String variables = String.format(
					"{\"input\": {\"fileKey\": \"%s\", \"APICode\": \"caps\", \"substate\": \"Completed\"}}",
					fileKey
			);
			logger.info("GraphQL Variables: " + variables);
			commonDao.saveAPILog(methodName, "Update Import Fle Status GraphQL Query & Variables", "Query: "+query+", Variables: "+ variables, null);
			// Call the API
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(query, variables, token, environment.getProperty("STUDIO_PLUS_URL"));
			logger.info("Update Import Fle Status GraphQL Response: " + response);

			statusCode = response.getStatusLine().getStatusCode();
			logger.info("Update Import Fle Status GraphQL Response status: " + statusCode);

			if (statusCode == 200) {
				// Parse the response to extract the file URL
				String jsonResponse = EntityUtils.toString(response.getEntity());
				commonDao.saveAPILog(methodName, "Update Import Fle Status GraphQL Response ", jsonResponse, null);
			}
			else {
				logger.error("Error: Received non-OK status code " + statusCode);
				commonDao.saveAPILog(methodName, "Error: Received non-OK status code", String.valueOf(statusCode), null);
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" + ExceptionUtils.getStackTrace(e), null);
			throw new Exception("Error while updating excel import file status: " +e.getMessage(), e);
		}
		return statusCode;
	}

}
