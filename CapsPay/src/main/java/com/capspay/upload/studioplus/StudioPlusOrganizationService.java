package com.capspay.upload.studioplus;

import static com.capspay.utils.ApplicationConstants.STUDIO_PLUS_CLIENT_PREFIX_RAW;

import org.apache.http.HttpEntity;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.Input;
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


	public CreateOrgResponse createOrgProcess(FileDataVO fileDataVO) {
		try {
			//Call authentication API
			String token   = fileDataVO.getStudioPlusToken();
			
			if(fileDataVO.getStudioPlusToken() == null) { //login.properties
				token = studioPlusAuthenticateService.authenticate(environment.getProperty("STUDIO_CLIENT"), environment.getProperty("STUDIO_SECRET"));
			}

			//Prepare add user request
			Request addUserRequest = this.prepareCreateOrgRequest(fileDataVO);
			String varString = CommonUtil.convertObjectToStr(addUserRequest);
			//System.out.println(varString);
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
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return null;
	}


	/**
	 * @param fileDataVO
	 * @return
	 */
	private Request prepareCreateOrgRequest(FileDataVO  fileDataVO) {
		//Currently PAY20 is the client prefix we are using we need to do dynamic 
		String clientId = environment.getProperty("STUDIO_PLUS_CLIENT_ID");
		Request request  = new Request();
		Input input = new Input();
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
		input.setAPICode(environment.getProperty("STUDIO_PLUS_APICODE"));
		input.setClientId(clientId+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getClientId()); 
		input.setProjectMlId(input.getClientId()+STUDIO_PLUS_CLIENT_PREFIX_RAW+fileDataVO.getProjectId());
		input.setProjectName(fileDataVO.getProjectName());
		
		request.setInput(input);
		return request;
	}

}
