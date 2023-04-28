package com.capspay.upload.studioplus;


import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX_RAW;

import java.util.Map;

import org.apache.http.HttpEntity;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.security.UserDto;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.client.ProjectService;
import com.capspay.service.security.UserService;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.Error;
import com.capspay.upload.studioplus.vo.Input;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.Request;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.google.gson.Gson;


@Service
public class StudioPlusUserService {

	private static final Logger logger = LoggerFactory.getLogger(StudioPlusUserService.class);
	
	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;
	
	@Autowired
	UserService userService;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	CommonDao commonDao;

	public AddMemberToOrgResponse addUserToOrgProcess(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			
			String token = null;
			Gson gSon = new Gson();
			if(fileDataVO != null) {
				token = fileDataVO.getStudioPlusToken();
			}
			//Call authentication API
			if(token == null) {
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",null);
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,null);
				fileDataVO.setStudioPlusToken(token);
			}
			AddMemberToOrgResponse addMemberToOrgResponse = null;
				//Prepare add user request
				Request addUserRequest = this.prepareAddUserRequest(fileDataVO,coordinator);
				String varString = CommonUtil.convertObjectToStr(addUserRequest);
				commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+varString ,null);
				//Call create organization API
				HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_ADD_MEMBER_TO_ORG_SCHEMA"), 
						varString, token, environment.getProperty("STUDIO_PLUS_URL"));
				
				if(entity != null) {
					ObjectMapper objectMapper = CommonUtil.mapper;
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					addMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), AddMemberToOrgResponse.class);
					if(addMemberToOrgResponse.getErrors()!= null) {
						String	errMsg = gSon.toJson(addMemberToOrgResponse.getErrors());
						commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+errMsg ,null);
					}
				}else {
					commonDao.saveAPILog(methodName, "Studio", "Response from Post Api null" ,null);
				}
				
			return addMemberToOrgResponse;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() ,null);
		}
		return null;
	}

	public AddMemberToOrgResponse addProjectCoordinatorToOrgProcess(FileDataVO fileDataVO, ProjectDto projectDto) { try {
			String methodName = new Throwable().getStackTrace()[0].getMethodName();
		
			Gson gSon = new Gson();
			String token = null;
			Error error =null;
			if(fileDataVO != null) {
				token = fileDataVO.getStudioPlusToken();
			}
			//Call authentication API
			if(token == null) {
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",null);
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,null);
				fileDataVO.setStudioPlusToken(token);
			}
			AddMemberToOrgResponse addMemberToOrgResponse = null;
				//Prepare add user request
				Request addUserRequest = this.prepareAddExtProjectUserRequest(fileDataVO, projectDto);
				String varString = CommonUtil.convertObjectToStr(addUserRequest);
				commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+varString ,null);
				//Call create organization API
				HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_ADD_MEMBER_TO_ORG_SCHEMA"), 
						varString, token, environment.getProperty("STUDIO_PLUS_URL"));

				if(entity != null) {
					ObjectMapper objectMapper = CommonUtil.mapper;
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					addMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), AddMemberToOrgResponse.class);
					if(addMemberToOrgResponse.getErrors()!= null) {
						String	errMsg = gSon.toJson(addMemberToOrgResponse.getErrors());
						commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+errMsg ,null);
					}
				}
			return addMemberToOrgResponse;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() ,null);
		}
		return null;
	}

	public RemoveMemberToOrgResponse removeUserToOrgProcess(FileDataVO fileDataVO,StudioPlusClientCoordinatorDto coordinator) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			Gson gSon = new Gson();
			String token = null;
			if(fileDataVO != null) {
				token = fileDataVO.getToken();
			}
			//Call authentication API
			if(token == null) {
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",null);
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,null);
				fileDataVO.setStudioPlusToken(token);
			}
			RemoveMemberToOrgResponse removeMemberToOrgResponse = null;
			//Prepare remove user request
			Request removeUserRequest = this.prepareRemoveUserRequest(fileDataVO,coordinator);

			String varString = CommonUtil.convertObjectToStr(removeUserRequest);
			commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+varString ,null);
			logger.info("RemoveUserRequest:"+varString);
			//Call remove user API
			HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_REMOVE_MEMBER_TO_ORG_SCHEMA"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				removeMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), RemoveMemberToOrgResponse.class);
				if(removeMemberToOrgResponse.getErrors()!= null) {
					String	errMsg = gSon.toJson(removeMemberToOrgResponse.getErrors());
					commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+errMsg ,null);
				}
			}
			return removeMemberToOrgResponse;
		} catch (Exception e) {
			// TODO Auto-generated catch block
			commonDao.saveAPILog(methodName, "Studio", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() ,null);
		}
		return null;
	}
	
	public RemoveMemberToOrgResponse removeProjectCoordinatorToOrgProcess(FileDataVO fileDataVO,ProjectDto projectDto) {
		try {
			String methodName = new Throwable().getStackTrace()[0].getMethodName();
			Gson gSon = new Gson();
			String token = null;
			if(fileDataVO != null) {
				token = fileDataVO.getToken();
			}
			//Call authentication API
			if(token == null) {
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",null);
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,null);
				fileDataVO.setStudioPlusToken(token);
			}
			RemoveMemberToOrgResponse removeMemberToOrgResponse = null;
			//Prepare remove user request
			Request removeUserRequest = this.prepareRemoveExtProjectUserRequest(fileDataVO,projectDto);

			String varString = CommonUtil.convertObjectToStr(removeUserRequest);
			commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+varString ,null);
			logger.info("RemoveProjectCoordinatorRequest:"+varString);
			//Call remove user API
			HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_REMOVE_MEMBER_TO_ORG_SCHEMA"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				removeMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), RemoveMemberToOrgResponse.class);
				if(removeMemberToOrgResponse.getErrors()!= null) {
					String	errMsg = gSon.toJson(removeMemberToOrgResponse.getErrors());
					commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+errMsg ,null);
				}
			}else {
				commonDao.saveAPILog(methodName, "Studio", "Response from Post Api null" ,null);
			}
			return removeMemberToOrgResponse;
		} catch (Exception e) {
			// TODO Auto-generated catch block
			commonDao.saveAPILog(methodName, "Studio", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() ,null);
		}
		return null;
	}


	private Request prepareAddUserRequest(FileDataVO  fileDataVO, StudioPlusClientCoordinatorDto clientCoordinatorDto) {
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		StringBuilder str  = new StringBuilder(clientId).append(STUDIO_PLUS_CLIENT_PREFIX_RAW);
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(str.append(fileDataVO.getClientId()).append(STUDIO_PLUS_CLIENT_PREFIX_RAW).append(fileDataVO.getProjectId()).toString());
		input.setPermissionPreset(environment.getProperty("STUDIO_PLUS_USER_PERMISSION"));
		input.setFirstName(clientCoordinatorDto.getFirstName());
		input.setLastName(clientCoordinatorDto.getLastName());
		input.setEmail(clientCoordinatorDto.getEmail());
		request.setInput(input);
		return request;
	}
	
	private Request prepareAddExtProjectUserRequest(FileDataVO  fileDataVO, ProjectDto projectDto) {
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		StringBuilder str  = new StringBuilder(clientId).append(STUDIO_PLUS_CLIENT_PREFIX_RAW);
		Request request  = new Request();
		Input input = new Input();
		UserDto user = projectDao.getActiveUserByProjectId(projectDto.getProjectId());
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(str.append(fileDataVO.getClientId()).append(STUDIO_PLUS_CLIENT_PREFIX_RAW).append(fileDataVO.getProjectId()).toString());
		input.setPermissionPreset(environment.getProperty("STUDIO_PLUS_USER_PERMISSION"));
		input.setFirstName(user.getFirstName());
		input.setLastName(user.getLastName());
		input.setEmail(user.getEmail());
		request.setInput(input);
		return request;
	}

	private Request prepareRemoveUserRequest(FileDataVO  fileDataVO, StudioPlusClientCoordinatorDto clientCoordinatorDto) {
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		StringBuilder str  = new StringBuilder(clientId).append(STUDIO_PLUS_CLIENT_PREFIX_RAW);
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(str.append(fileDataVO.getClientId()).append(STUDIO_PLUS_CLIENT_PREFIX_RAW).append(fileDataVO.getProjectId()).toString());
		input.setEmail(clientCoordinatorDto.getEmail());
		request.setInput(input);
		return request;
	}
	
	private Request prepareRemoveExtProjectUserRequest(FileDataVO  fileDataVO, ProjectDto projectDto) {
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		StringBuilder str  = new StringBuilder(clientId).append(STUDIO_PLUS_CLIENT_PREFIX_RAW);
		Request request  = new Request();
		Input input = new Input();
		UserDto user = projectDao.getInActiveUserByProjectId(projectDto.getProjectId());
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(str.append(fileDataVO.getClientId()).append(STUDIO_PLUS_CLIENT_PREFIX_RAW).append(fileDataVO.getProjectId()).toString());
		input.setEmail(user.getEmail());
		request.setInput(input);
		return request;
	}
}
