package com.capspay.upload.studioplus;


import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX_RAW;

import java.net.URLEncoder;
import java.util.Map;

import org.apache.http.HttpEntity;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.quartz.schedule.vo.FileDataVO;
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
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				fileDataVO.setStudioPlusToken(token);
			}
			AddMemberToOrgResponse addMemberToOrgResponse = new AddMemberToOrgResponse();
				//Prepare add user request
				Request addUserRequest = this.prepareAddUserRequest(fileDataVO,coordinator);
				String varString = CommonUtil.convertObjectToStr(addUserRequest);
				commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+varString ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				//Call create organization API
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_ADD_MEMBER_TO_ORG_SCHEMA"),
					varString, URLEncoder.encode(token), environment.getProperty("STUDIO_PLUS_URL"));
			HttpEntity entity = null;
			if(response==null){
				commonDao.saveAPILog(methodName, "callPostAPI", "No response received from Studio+" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				for(Error err:addMemberToOrgResponse.getErrors()){
					err.setMessage(err.getMessage()+" "+"Response from Studio+ is null");
				}
			}
			else if(response.getStatusLine().getStatusCode() == 200) {
				entity = response.getEntity();
			} else {
				for(Error err:addMemberToOrgResponse.getErrors()){
					err.setMessage(err.getMessage()+" "+"Response from Studio+ other than 200");
				}
				commonDao.saveAPILog(methodName, "callPostAPI", "Status code received other than 200 from Studio+ "+response.getStatusLine().getStatusCode()+ " reason due to "+response.getStatusLine().getReasonPhrase() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
				if(entity != null) {
					ObjectMapper objectMapper = CommonUtil.mapper;
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					addMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), AddMemberToOrgResponse.class);
					if(addMemberToOrgResponse.getErrors()!= null) {
						String	errMsg = gSon.toJson(addMemberToOrgResponse.getErrors());
						commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+errMsg ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
					}
				}else {
					commonDao.saveAPILog(methodName, "Studio", "No response received from Studio+" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				}
				
			return addMemberToOrgResponse;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" +e.getStackTrace() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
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
				commonDao.saveAPILog(methodName, "Studio", "Token is null calling Auth to get token",CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				commonDao.saveAPILog(methodName, "Studio", "Token Generated" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				fileDataVO.setStudioPlusToken(token);
			}
			RemoveMemberToOrgResponse removeMemberToOrgResponse = null;
			//Prepare remove user request
			Request removeUserRequest = this.prepareRemoveUserRequest(fileDataVO,coordinator);

			String varString = CommonUtil.convertObjectToStr(removeUserRequest);
			commonDao.saveAPILog(methodName, "Studio", "Params sending to StudioPlus "+varString ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			logger.info("RemoveUserRequest:"+varString);
			//Call remove user API
			CloseableHttpResponse response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_REMOVE_MEMBER_TO_ORG_SCHEMA"),
					varString, URLEncoder.encode(token), environment.getProperty("STUDIO_PLUS_URL"));
			HttpEntity entity = null;
			if(response.getStatusLine().getStatusCode() == 200) {
				entity = response.getEntity();
			} else {
				commonDao.saveAPILog(methodName, "callPostAPI", "Status code received other than 200 from Studio+ "+response.getStatusLine().getStatusCode()+ " reason due to "+response.getStatusLine().getReasonPhrase() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
			if(entity != null) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				removeMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), RemoveMemberToOrgResponse.class);
				if(removeMemberToOrgResponse.getErrors()!= null) {
					String	errMsg = gSon.toJson(removeMemberToOrgResponse.getErrors());
					commonDao.saveAPILog(methodName, "Studio", "Response from Post Api "+errMsg ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
				}
			}else {
				commonDao.saveAPILog(methodName, "Studio", "No response received from Studio+" ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
			}
			return removeMemberToOrgResponse;
		} catch (Exception e) {
			// TODO Auto-generated catch block
			commonDao.saveAPILog(methodName, "Studio", "Exception message:" +e.getStackTrace() ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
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
}
