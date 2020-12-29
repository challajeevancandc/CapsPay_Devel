package com.capspay.upload.studioplus;


import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.Input;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.Request;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX;


@Service
public class StudioPlusUserService {
	
	

	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;


	public AddMemberToOrgResponse addUserToOrgProcess(FileDataVO fileDataVO) {
		try {
			String token = null;
			if(fileDataVO != null) {
				token = fileDataVO.getToken();
			}
			//Call authentication API
			if(token == null) {
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
			}

			//Prepare add user request
			Request addUserRequest = this.prepareAddUserRequest(fileDataVO);
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			System.out.println(varString);
			//Call create organization API
			String response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_ADD_MEMBER_TO_ORG_SCHEMA"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));

			if(response != null && !response.isEmpty()) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				AddMemberToOrgResponse addMemberToOrgResponse   = objectMapper.readValue(response, AddMemberToOrgResponse.class);
				System.out.println(response);
				return addMemberToOrgResponse;
			}
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return null;
	}
	
	
	
	public RemoveMemberToOrgResponse removeUserToOrgProcess(FileDataVO fileDataVO) {
		try {
			String token = null;
			if(fileDataVO != null) {
				token = fileDataVO.getToken();
			}
			//Call authentication API
			if(token == null) {
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
			}

			//Prepare add user request
			Request addUserRequest = this.prepareRemoveUserRequest(fileDataVO);
			
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			System.out.println(varString);
			//Call create organization API
			String response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_REMOVE_MEMBER_TO_ORG_SCHEMA"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));

			if(response != null && !response.isEmpty()) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				RemoveMemberToOrgResponse removeMemberToOrgResponse   = objectMapper.readValue(response, RemoveMemberToOrgResponse.class);
				System.out.println(response);
				return removeMemberToOrgResponse;
			}
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return null;
	}


	private Request prepareAddUserRequest(FileDataVO  fileDataVO) {
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		StringBuilder str  = new StringBuilder(clientId.split(STUDIO_PLUS_CLIENT_PREFIX)[0]).append(STUDIO_PLUS_CLIENT_PREFIX);
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(str.append(fileDataVO.getClientId()).append(STUDIO_PLUS_CLIENT_PREFIX).append(fileDataVO.getProjectId()).toString());
		input.setPermissionPreset(environment.getProperty("STUDIO_PLUS_USER_PERMISSION"));
		input.setFirstName(environment.getProperty("STUDIO_PLUS_USER_FNAME"));
		input.setLastName(environment.getProperty("STUDIO_PLUS_USER_LNAME"));
		input.setEmail(environment.getProperty("STUDIO_PLUS_USER_EMAIL"));
		request.setInput(input);
		return request;
	}
	
	private Request prepareRemoveUserRequest(FileDataVO  fileDataVO) {
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		StringBuilder str  = new StringBuilder(clientId.split(STUDIO_PLUS_CLIENT_PREFIX)[0]).append(STUDIO_PLUS_CLIENT_PREFIX);
		
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setProjectMlId(str.append(fileDataVO.getClientId()).append(STUDIO_PLUS_CLIENT_PREFIX).append(fileDataVO.getProjectId()).toString());
		input.setEmail(environment.getProperty("STUDIO_PLUS_USER_EMAIL"));
		request.setInput(input);
		return request;
	}
}
