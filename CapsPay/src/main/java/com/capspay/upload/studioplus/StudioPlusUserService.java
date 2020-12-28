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

@Service
public class StudioPlusUserService {
	
	
	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;


	public AddMemberToOrgResponse addUserToOrgProcess(FileDataVO fileDataVO, Input Input) {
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
			Request addUserRequest = this.prepareAddUserRequest(fileDataVO, Input);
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
	
	
	
	public RemoveMemberToOrgResponse removeUserToOrgProcess(FileDataVO fileDataVO, Input Input) {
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
			Request addUserRequest = this.prepareRemoveUserRequest(fileDataVO, Input);
			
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


	private Request prepareAddUserRequest(FileDataVO  fileDataVO, Input Input) {
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode("caps");
		input.setProjectMlId("PAY20|661|447");
		input.setPermissionPreset("PAYROLL_COORDINATOR");
		input.setFirstName("venkat");
		input.setLastName("y");
		input.setEmail("vyella@capspayroll.com");
		if(Input == null) {
			request.setInput(input);
		} else {
			request.setInput(Input);
		}
		return request;
	}
	private Request prepareRemoveUserRequest(FileDataVO  fileDataVO, Input Input) {
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode("caps");
		input.setProjectMlId("PAY20|661|447");
		input.setEmail("vyella@capspayroll.com");
		if(Input == null) {
			request.setInput(input);
		} else {
			request.setInput(Input);
		}
		return request;
	}
}
