package com.capspay.upload.studioplus;

import java.util.Arrays;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.Input;
import com.capspay.upload.studioplus.vo.Location;
import com.capspay.upload.studioplus.vo.Request;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service("StudioPlusOrganizationService")
public class StudioPlusOrganizationService {


	@Autowired
	Environment environment;

	@Autowired
	StudioPlusAuthenticateService studioPlusAuthenticateService;


	public CreateOrgResponse createOrgProcess(FileDataVO fileDataVO, Input input) {
		try {
			//Call authentication API
			String token   = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));

			//Prepare add user request
			Request addUserRequest = this.prepareCreateOrgRequest(fileDataVO, input);
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			System.out.println(varString);
			//Call create organization API
			String response = GraphQLUtil.callPostAPI(environment.getProperty("STUDIO_PLUS_CREATE_ORG_SCHEMA"), 
					varString, token, environment.getProperty("STUDIO_PLUS_URL"));

			if(response != null && !response.isEmpty()) {
				ObjectMapper objectMapper = CommonUtil.mapper;
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				CreateOrgResponse createOrgResponse   = objectMapper.readValue(response, CreateOrgResponse.class);
				System.out.println(response);
				return createOrgResponse;
			}
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return null;
	}


	private Request prepareCreateOrgRequest(FileDataVO  fileDataVO, Input Input) {
		Request request  = new Request();
		Input input = new Input();
		input.setAPICode("caps");
		input.setClientId("PAY20|55");
		input.setProductionCompanyName("This is from Capspay");
		input.setProjectMlId("450");
		input.setProjectName("WHO CALL ME KAT 2020 PILOT");
		Location location = new Location();
		location.setLocationId("1");
		location.setName("EDIT");
		input.setLocation(Arrays.asList(location));
		if(Input == null) {
			request.setInput(input);
		} else {
			request.setInput(Input);
		}
		return request;
	}




}
