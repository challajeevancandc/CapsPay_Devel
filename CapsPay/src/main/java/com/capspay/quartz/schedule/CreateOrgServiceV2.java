package com.capspay.quartz.schedule;


import java.io.IOException;
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.entity.StringEntity;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.CreateOrgResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Component
public class CreateOrgServiceV2 {

	private static final Logger LOGGER = LoggerFactory.getLogger(CreateOrgServiceV2.class);
	
	@Autowired
	Environment environment;

	@Autowired
	ClientDao clientDao;

	@Autowired
	ProjectDao projectDao;

	@Autowired
	CommonDao commonDao;

	@Autowired
	CommonController commonController;
	
	/**
	 * @author vyella
	 * @param fileDataVO
	 * @param token
	 * @param userId
	 * @return
	 * @throws Exception
	 */
	public  FileDataVO createOrg(FileDataVO fileDataVO, AuthResponse authResponse) throws Exception {
		String paramId = fileDataVO.getCheckNumber()== null ? fileDataVO.getInvoiceGroupId().toString() : fileDataVO.getCheckNumber();
		String jobType = fileDataVO.getCheckNumber()== null ? "invp" : "chkStub";
		if(authResponse == null) {
			commonDao.saveScheduleJobLog(paramId, jobType, "createOrg: Auth Response is null");
			authResponse = authenticate(paramId,jobType);						
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
		}
		Integer userId =authResponse.getUserId();
		String token = authResponse.getAccessToken();
		fileDataVO.setToken(token);

		
		if(CommonUtil.nullCheck(fileDataVO.getClientParentId())!=0 && (fileDataVO.getClientParentOrgId() == null || fileDataVO.getClientParentOrgId() == 0)) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Creating Org for client parent");
			Integer clientParentOrgId  = null;
			
			//Create Client Organization
			clientParentOrgId = createOrganization(null, fileDataVO.getClientParentName(), token, fileDataVO.getClientParentId(), true, paramId, jobType);
		 
			
			  if(clientParentOrgId != null) { // public void updateClientOrgDetails(Integer			  clientId, Integer clientOrgId, Integer parentClientOrgId) {
			  clientDao.updateClientOrgDetails(fileDataVO.getClientParentId(), clientParentOrgId, clientParentOrgId);
			  addUserInOrganization(clientParentOrgId, userId, token, paramId, jobType);//Duplicate usercheck not required ?
			  fileDataVO.setClientParentOrgId(clientParentOrgId);
			  commonDao.saveScheduleJobLog(paramId, jobType, "Client parent org created successfully"+clientParentOrgId);
			  }
			 

			fileDataVO.setClientParentOrgId(clientParentOrgId);
		}

		if(fileDataVO.getClientOrganizationId() == null || fileDataVO.getClientOrganizationId() == 0) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Creating Org for client");
			Integer clientOrgId  = null;
			
			//Create Client Organization
			clientOrgId = createOrganization(fileDataVO.getClientParentOrgId(), fileDataVO.getClientName(), token, fileDataVO.getClientId(), true, paramId, jobType);

			if(clientOrgId != null) {
				clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, fileDataVO.getClientParentOrgId());
				addUserInOrganization(clientOrgId, userId, token, paramId, jobType);//Duplicate user check not required ?
				fileDataVO.setClientOrganizationId(clientOrgId);
				commonDao.saveScheduleJobLog(paramId, jobType, "Client org created successfully " + clientOrgId);
			}

			//fileDataVO.setClientOrganizationId(clientOrgId);
		}

		if(fileDataVO.getProjectOrganizationId() == null || fileDataVO.getProjectOrganizationId() == 0) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Creating Org for project");
			Integer projectOrgId = fileDataVO.getProjectOrganizationId();
			
			if( fileDataVO.getClientOrganizationId() != null && (projectOrgId == null || projectOrgId == 0)) {
				//Create Project Organization
				projectOrgId = createOrganization(fileDataVO.getClientOrganizationId(),  fileDataVO.getProjectName(), token, fileDataVO.getProjectId(), false, paramId, jobType);
				
				if(projectOrgId != null) {
					projectDao.updateProjectOrgDetails(fileDataVO.getProjectId(), projectOrgId);
					//addUserInOrganization(projectOrgId, userId, token);
					fileDataVO.setProjectOrganizationId(projectOrgId);
					commonDao.saveScheduleJobLog(paramId, jobType, "Project org created successfully " + projectOrgId);
				}
			}	
		}
		
		return fileDataVO;
	}



	/**
	 * @author vyella
	 * @param parentId
	 * @param displayName
	 * @param token
	 * @param externalId
	 * @return
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	private  Integer createOrganization(Integer parentId,  String displayName, String token, Integer externalId, Boolean isClient, String paramId, String jobType) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		try {
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}
		if(parentId != null && parentId > 0) { //Client org should not happen fist ?
			commonDao.saveScheduleJobLog(paramId, jobType, "creating org for displayName: "+displayName+" and externalId: "+externalId+" and parent is: "+parentId);
			input = new StringEntity("{\"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}", "UTF-8");  
		} else {
			commonDao.saveScheduleJobLog(paramId, jobType, "creating org for displayName: "+displayName+" and externalId: "+externalId+" when parent is null");
			input = new StringEntity("{\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}", "UTF-8");  
		}
		commonDao.saveScheduleJobLog(paramId, jobType, "creating org with input: "+input.getContent()+"");
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		commonDao.saveScheduleJobLog(paramId, jobType, "createOrganization : Create org call to FMS");
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.CREATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		commonDao.saveScheduleJobLog(paramId, jobType, "createOrganization Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode());
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
			commonDao.saveScheduleJobLog(paramId, jobType, "OrgId created Successfully by FMS :"+createOrgResponse.getId());
			return createOrgResponse.getId();
		} else {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			commonDao.saveScheduleJobLog(paramId, jobType, "error in OrgId creation  by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode()+"/n Reason: "+httpResponse.getStatusLine().getReasonPhrase());
			if(responseVO != null && responseVO.getError() != null && responseVO.getError().getMessage() != null 
			/*
			 * && responseVO.getError().getMessage().contains(ApplicationConstants.
			 * FMS_DUPLICATE_OR_ERROR)
			 */) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Error in creating orgid on CapsPay  by FMS :"+responseVO.getError().getMessage());
				//Updating Missing orgid on CapsPay
				return this.updateMissingOrganizationInfoInCapsPay(externalId, isClient, token, displayName,paramId,jobType); // -1 implementation ?
			}
			
		}
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Exception in createOrg call to FMS, Exception Message1 :"+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
			commonDao.saveScheduleJobLog(paramId, jobType, "Exception in createOrg call to FMS, Exception Message2 :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return null;
	}

	/**
	 * @author vyella
	 * @param organizationUnitId
	 * @param userId
	 * @param token
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
	private void addUserInOrganization(Integer organizationUnitId,  Integer userId, String token, String paramId, String jobType) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		commonDao.saveScheduleJobLog(paramId, jobType, "Adding user "+userId+" to org"+organizationUnitId); 
		input = new StringEntity("{\"userIds\":[" + userId + "] , \"organizationUnitId\" : " + organizationUnitId + "}"); 
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.ADD_USER_TO_ORG, input, headers);
		//LOGGER.info(httpResponse.getStatusLine().getStatusCode());
		if(httpResponse.getStatusLine().getStatusCode() != 200) {
			commonDao.saveScheduleJobLog(paramId, jobType, "User "+userId+" failed to add in FMS "+organizationUnitId);
		}
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Added User "+userId+" Successfully in FMS "+organizationUnitId);
		} 
	}	
	
	private Integer updateMissingOrganizationInfoInCapsPay(Integer externalId, Boolean isClient, String token, String displayName, String paramId, String jobType)throws IOException {
		commonDao.saveScheduleJobLog(paramId, jobType, "Updating Missing orgid on CapsPay  by FMS, externalId:"+externalId+" and displayName: "+displayName);
		List<GetOrganizationsVO> responseVO = this.getOrganizationsByExternalId(token, externalId, paramId, jobType);
		List<GetOrganizationsVO> matchingResponseVO = responseVO.stream()
				.filter(c -> c.getExternalId() != null && c.getExternalId().equals(String.valueOf(externalId)) && c.getDisplayName().equals(displayName))
				.collect(Collectors.toList());
		
		if(matchingResponseVO != null && !matchingResponseVO.isEmpty()) {
			GetOrganizationsVO vo = matchingResponseVO.get(0);
			commonDao.saveScheduleJobLog(paramId, jobType, "FMS details matching with CapsPay details orgid: "+vo.getId());
			List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(externalId);
			
			if(isClient != null) {
				if(isClient) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Updating Client Details in CapsPay for externalId"+externalId+" with orgid:"+vo.getId()+" and parent client orgid:"+clientDetails.get(0).getParentClientOrgId());
					clientDao.updateClientOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId(), clientDetails.get(0).getParentClientOrgId());

				} else {
					commonDao.saveScheduleJobLog(paramId, jobType, "Updating Project Details in CapsPay for externalId"+externalId+" with orgid: "+vo.getId());
					projectDao.updateProjectOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId());
				}
			}
			return vo.getId();
		}
		return null;
	}
	
	
	private  List<GetOrganizationsVO> getOrganizationsByExternalId(String token, Integer externalId, String paramId, String jobType) throws IOException {
		commonDao.saveScheduleJobLog(paramId, jobType, "Calling FMS GetOrg API with externalId: "+externalId);
		Map<String, String> headers = new HashMap<String,String>();
		List<GetOrganizationsVO> getOrganizationsVOs = null;
		ResponseVO responseVO = null;
		try {
			headers.put("Authorization", "Bearer " + token);
			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST_BY_EXTERNAL_ID + "?ExternalId="+externalId, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			
			if(httpResponse.getStatusLine().getStatusCode() ==200 ) {
				LinkedHashMap<String, List<GetOrganizationsVO>> dataMap = (LinkedHashMap<String, List<GetOrganizationsVO>>)responseVO.getResult();
				getOrganizationsVOs = objectMapper.convertValue(
						dataMap.get("items"),
						new TypeReference<List<GetOrganizationsVO>>() { });
			} 
			
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message1 :"+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
			commonDao.saveScheduleJobLog(paramId, jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message2 :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return getOrganizationsVOs;
	}
	
	
	/**
	 * @author vyella
	 * @param parentId
	 * @param displayName
	 * @param token
	 * @param externalId
	 * @return
	 * @throws Exception 
	 */
	public  Integer updateOrganization(String displayName, String token, Integer externalId, Integer organizationId,Long invceGrpId) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		
		String paramId=invceGrpId+"";
		if(token == null) {
			commonDao.saveScheduleJobLog(paramId, "invp", "Regenerating for create org - "+organizationId);
			AuthResponse authResponse = commonController.fmsAuthentication("updateOrganization","invp");
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
			else {
			token = authResponse.getAccessToken();
			}
	
		}
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}
		if(!"".equals(CommonUtil.nullCheck(token))) {
		commonDao.saveScheduleJobLog(paramId, "invp", "Before creating or updating org in FMS for - "+token.substring(0,10));
		}
		commonDao.saveScheduleJobLog(paramId,"invp", "Create org call for FMS - "+organizationId);
		//LOGGER.info("Token for update org call to FMS - "+token +" - "+organizationId+" - "+new Timestamp(System.currentTimeMillis()));
		input = new StringEntity("{\"id\" : \""+organizationId+"\",\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}"); 
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		
		HttpResponse httpResponse = HttpClientUtil.putAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.UPDATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
			commonDao.saveScheduleJobLog(paramId, "invp", "Created org successfully in FMS for - "+organizationId);
			return createOrgResponse.getId();
		}else{
			commonDao.saveScheduleJobLog(paramId, "invp", "Failed to create Org in FMS for - "+organizationId);
		} //else condition is not required ? updateMissingOrganizationInfoInCapsPay()
		return null;
	}
	
	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	private  AuthResponse authenticate(String paramId,String jobType) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		AuthResponse authResponse = null;
		Byte fmsId=3;
		String propertyId="";
		Map<String,Object> tokenAndHrs=commonDao.validateToken("FMS",fmsId);
		if(tokenAndHrs != null) {
		propertyId=CommonUtil.nullCheck(tokenAndHrs.get("propertyId")+"");
		}
		try {
			StringEntity input = new StringEntity("{\"userNameOrEmailAddress\":\"" + environment.getProperty("FMS_USER_NAME") + "\", \"password\":\"" + environment.getProperty("FMS_USER_PWD") + "\"}"); 
			input.setContentType("application/json");
			headers.put("Content-Type", "application/json");
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID"));
			HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
			Long propertyUniqueId=0L;
			if(!"".equals(propertyId)){
			propertyUniqueId=Long.valueOf(propertyId);
			}
			if(!"".equals(CommonUtil.nullCheck(authResponse.getAccessToken()))){
				commonDao.updateToken("FMS",fmsId,authResponse.getAccessToken(),propertyUniqueId);
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId+"", jobType, "Error occurred in authenticate API : " + e.getMessage());
			throw e;
		}
		return authResponse;
	}
	
}
