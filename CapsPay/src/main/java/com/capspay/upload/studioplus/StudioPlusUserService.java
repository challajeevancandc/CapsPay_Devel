package com.capspay.upload.studioplus;


import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX_RAW;

import java.util.List;

import org.apache.http.HttpEntity;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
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

	private static final Logger logger = LoggerFactory.getLogger(StudioPlusUserService.class);
	
	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;


	public AddMemberToOrgResponse addUserToOrgProcess(FileDataVO fileDataVO, List<StudioPlusClientCoordinatorDto> coordinatorList) {
		try {
			String token = null;
			if(fileDataVO != null) {
				token = fileDataVO.getStudioPlusToken();
			}
			//Call authentication API
			if(token == null) {
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
				fileDataVO.setStudioPlusToken(token);
			}
			AddMemberToOrgResponse addMemberToOrgResponse = null;
			for(StudioPlusClientCoordinatorDto clientCoordinatorDto : coordinatorList){
				//Prepare add user request
				Request addUserRequest = this.prepareAddUserRequest(fileDataVO,clientCoordinatorDto);
				String varString = CommonUtil.convertObjectToStr(addUserRequest);
				//Call create organization API
				HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_ADD_MEMBER_TO_ORG_SCHEMA"), 
						varString, token, environment.getProperty("STUDIO_PLUS_URL"));

				if(entity != null) {
					ObjectMapper objectMapper = CommonUtil.mapper;
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					addMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), AddMemberToOrgResponse.class);
				}
			} 
			return addMemberToOrgResponse;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}



	public RemoveMemberToOrgResponse removeUserToOrgProcess(FileDataVO fileDataVO,List<StudioPlusClientCoordinatorDto> coordinatorList) {
		try {
			String token = null;
			if(fileDataVO != null) {
				token = fileDataVO.getToken();
			}
			//Call authentication API
			if(token == null) {
				token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
			}
			RemoveMemberToOrgResponse removeMemberToOrgResponse = null;
			for(StudioPlusClientCoordinatorDto clientCoordinatorDto : coordinatorList){
				//Prepare remove user request
				Request removeUserRequest = this.prepareRemoveUserRequest(fileDataVO,clientCoordinatorDto);

				String varString = CommonUtil.convertObjectToStr(removeUserRequest);
				System.out.println(varString);
				logger.info("RemoveUserRequest:"+varString);
				//Call remove user API
				HttpEntity entity = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_REMOVE_MEMBER_TO_ORG_SCHEMA"), 
						varString, token, environment.getProperty("STUDIO_PLUS_URL"));
				if(entity != null) {
					ObjectMapper objectMapper = CommonUtil.mapper;
					objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
					removeMemberToOrgResponse   = objectMapper.readValue(entity.getContent(), RemoveMemberToOrgResponse.class);
				}
			}
			return removeMemberToOrgResponse;
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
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
		String clientId = fileDataVO.getClientId().toString();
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
