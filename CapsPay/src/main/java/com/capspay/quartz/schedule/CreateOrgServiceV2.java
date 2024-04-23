package com.capspay.quartz.schedule;


import java.io.IOException;
import java.net.URLEncoder;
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
		String paramId = "";
		String jobType = "";

			if(fileDataVO.getCheckNumber()!= null)
			{
				paramId=fileDataVO.getCheckNumber()+"";
				jobType="chkStub";
			}
			else if(fileDataVO.getInvoiceGroupId()!=null) {
				paramId=fileDataVO.getInvoiceGroupId()+"";
				jobType="invp";
			}
			else if(fileDataVO.getBatchId()!=null) {
				paramId=fileDataVO.getBatchId()+"";
				jobType="prbkp";
			}
			else{
				jobType=fileDataVO.getJobType();
			}
		if(authResponse == null) {
			commonDao.saveScheduleJobLog(paramId, jobType, "createOrg: Auth Response is null");
			authResponse = commonController.fmsAuthentication(jobType);
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
		}
		Integer userId =authResponse.getUserId();
		String token = authResponse.getAccessToken();
		fileDataVO.setToken(token);
		if(!fileDataVO.getIsProjectRequest()) {
			if (CommonUtil.nullCheck(fileDataVO.getClientParentId()) != 0) {
				if (CommonUtil.nullCheck(fileDataVO.getClientParentOrgId()) == 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Creating Org for client parent " + fileDataVO.getClientParentId());
				} else {
					commonDao.saveScheduleJobLog(paramId, jobType, "Updating Org for client parent " + fileDataVO.getClientParentId());
				}

				Integer clientParentOrgId = null;

				//Create/update Client Organization
				clientParentOrgId = createOrUpdateOrganization(fileDataVO.getClientParentOrgId(), null, fileDataVO.getClientParentName(), token, fileDataVO.getClientParentId(), true, paramId, jobType);


				if (clientParentOrgId != null) { // public void updateClientOrgDetails(Integer			  clientId, Integer clientOrgId, Integer parentClientOrgId) {
					clientDao.updateClientOrgDetails(fileDataVO.getClientParentId(), clientParentOrgId, null);
					//clientDao.updateParentClientOrgDetails(fileDataVO.getClientId(), fileDataVO.getClientParentId(), clientParentOrgId);
					// addUserInOrganization(clientParentOrgId, userId, token, paramId, jobType);//Duplicate usercheck not required ?
					fileDataVO.setClientParentOrgId(clientParentOrgId);
					if (CommonUtil.nullCheck(fileDataVO.getClientParentOrgId()) == 0) {
						commonDao.saveScheduleJobLog(paramId, jobType, "Org for clientParent " + fileDataVO.getClientParentId() + " org created successfully " + clientParentOrgId);
					} else {
						commonDao.saveScheduleJobLog(paramId, jobType, "Org for clientParent " + fileDataVO.getClientParentId() + " org updated successfully " + clientParentOrgId);
					}
				}
				fileDataVO.setClientParentOrgId(clientParentOrgId);
			}
			if (CommonUtil.nullCheck(fileDataVO.getClientOrganizationId()) == 0) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Creating Org for client " + fileDataVO.getClientId());
			} else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Updating Org for client " + fileDataVO.getClientId());
			}
			Integer clientOrgId = null;

			//Create/update Client Organization
			clientOrgId = createOrUpdateOrganization(fileDataVO.getClientOrganizationId(), fileDataVO.getClientParentOrgId(), fileDataVO.getClientName(), token, fileDataVO.getClientId(), true, paramId, jobType);

			if (clientOrgId != null) {
				clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, fileDataVO.getClientParentOrgId());
				//	clientDao.updateParentClientOrgDetails(fileDataVO.getClientId(), clientOrgId, fileDataVO.getClientParentOrgId());
				//	addUserInOrganization(clientOrgId, userId, token, paramId, jobType);//Duplicate user check not required ?
				fileDataVO.setClientOrganizationId(clientOrgId);
				if (CommonUtil.nullCheck(fileDataVO.getClientOrganizationId()) == 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Org for client " + fileDataVO.getClientId() + " created successfully " + clientOrgId);
				} else {
					commonDao.saveScheduleJobLog(paramId, jobType, "Org for client " + fileDataVO.getClientId() + " updated successfully " + clientOrgId);
				}
			}
		}
			//fileDataVO.setClientOrganizationId(clientOrgId);
		if(!fileDataVO.getIsClientRequest()) {
			if (CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()) == 0) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Creating Org for project " + fileDataVO.getProjectId());
			} else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Updating Org for project " + fileDataVO.getProjectId());
			}
			Integer projectOrgId = fileDataVO.getProjectOrganizationId();

			if (fileDataVO.getClientOrganizationId() != null && CommonUtil.nullCheck(fileDataVO.getProjectId()) > 0) {
				//Create/update Project Organization
				projectOrgId = createOrUpdateOrganization(fileDataVO.getProjectOrganizationId(), fileDataVO.getClientOrganizationId(), fileDataVO.getProjectName(), token, fileDataVO.getProjectId(), false, paramId, jobType);

				if (projectOrgId != null) {
					projectDao.updateProjectOrgDetails(fileDataVO.getProjectId(), projectOrgId);
					//addUserInOrganization(projectOrgId, userId, token);
					fileDataVO.setProjectOrganizationId(projectOrgId);
					if (CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()) == 0) {
						commonDao.saveScheduleJobLog(paramId, jobType, "Org for project " + fileDataVO.getProjectId() + " created successfully " + projectOrgId);
					}
					{
						commonDao.saveScheduleJobLog(paramId, jobType, "Org for project " + fileDataVO.getProjectId() + " updated successfully " + projectOrgId);
					}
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
	public  Integer createOrUpdateOrganization(Integer id,Integer parentId,  String displayName, String token, Integer externalId, Boolean isClient, String paramId, String jobType) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		Integer fmsOrganizationId = null;
		try {
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}
		if(parentId != null && parentId > 0) { //Client org should not happen fist ?
			commonDao.saveScheduleJobLog(paramId, jobType, "create/update org for displayName: "+displayName+" and externalId: "+externalId+" and parent is: "+parentId+" and ID :"+id);
			input = new StringEntity("{\"id\":" + id + " , \"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}", "UTF-8");  
		} else {
			commonDao.saveScheduleJobLog(paramId, jobType, "create/update org for displayName: "+displayName+" and externalId: "+externalId+" and ID :"+id+" when parent is null");
			input = new StringEntity("{\"id\":" + id + " ,\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}", "UTF-8");  
		}
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + URLEncoder.encode(token));
		if(CommonUtil.nullCheck(id)==0) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Create org call to FMS for externalId: "+externalId);
		}else {
			commonDao.saveScheduleJobLog(paramId, jobType, "Update org call to FMS for externalId: "+externalId);
		}		
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.CREATE_UPDATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		if(CommonUtil.nullCheck(id)==0) {
		  commonDao.saveScheduleJobLog(paramId, jobType, "Create Organization for externalId "+externalId+" Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode());
		}else {
		  commonDao.saveScheduleJobLog(paramId, jobType, "Update Organization for externalId "+externalId+" Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode());	
		}
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			if(responseVO!=null && responseVO.getResult()!=null) {
				CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
				fmsOrganizationId = createOrgResponse.getId();
			}else{
				throw new Exception("Create or update organization API response is null from FMS");
			}
			if(CommonUtil.nullCheck(id)==0) {
				commonDao.saveScheduleJobLog(paramId, jobType, "OrgId created Successfully for externalId "+externalId+" by FMS :"+fmsOrganizationId);
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "OrgId updated Successfully for externalId "+externalId+" by FMS :"+fmsOrganizationId);
			}
			return fmsOrganizationId;
		} else {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			if(CommonUtil.nullCheck(id)==0) {
			  commonDao.saveScheduleJobLog(paramId, jobType, "error in OrgId creation for externalId "+externalId+" by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode()+"/n Reason: "+httpResponse.getStatusLine().getReasonPhrase());
			}else{
			  commonDao.saveScheduleJobLog(paramId, jobType, "error in OrgId updation for externalId "+externalId+" by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode()+"/n Reason: "+httpResponse.getStatusLine().getReasonPhrase());	
			}
			if(responseVO != null && responseVO.getError() != null && responseVO.getError().getMessage() != null 
			/*
			 * && responseVO.getError().getMessage().contains(ApplicationConstants.
			 * FMS_DUPLICATE_OR_ERROR)
			 */) {
				if(CommonUtil.nullCheck(id)==0) {					
				  commonDao.saveScheduleJobLog(paramId, jobType, "Error in creating orgid for externalId "+externalId+" on CapsPay  by FMS :"+responseVO.getError().getMessage());
				}else {
				  commonDao.saveScheduleJobLog(paramId, jobType, "Error in updating orgid for externalId "+externalId+" on CapsPay  by FMS :"+responseVO.getError().getMessage());
				}
				//Updating Missing orgid on CapsPay
				fmsOrganizationId =  this.updateMissingOrganizationInfoInCapsPay(externalId, isClient, token, displayName,paramId,jobType); // -1 implementation ?
				if (fmsOrganizationId != null) {
					return fmsOrganizationId;
				}else{
					throw new Exception("Exception occurred for "+paramId+" due to organization details mismatch");
				}
			}
			
		}
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Exception in create or update Org call to FMS: "+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
			throw new Exception(e.getMessage());
		}
		return fmsOrganizationId;
	}

	/**
	 * @author vyella
	 * @param organizationUnitId
	 * @param userId
	 * @param token
	 * @throws ClientProtocolException
	 * @throws IOException
	 */
/*	private void addUserInOrganization(Integer organizationUnitId,  Integer userId, String token, String paramId, String jobType) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		commonDao.saveScheduleJobLog(paramId, jobType, "Adding user "+userId+" to org"+organizationUnitId); 
		input = new StringEntity("{\"userIds\":[" + userId + "] , \"organizationUnitId\" : " + organizationUnitId + "}"); 
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + URLEncoder.encode(token));
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.ADD_USER_TO_ORG, input, headers);
		//LOGGER.info(httpResponse.getStatusLine().getStatusCode());
		if(httpResponse.getStatusLine().getStatusCode() != 200) {
			commonDao.saveScheduleJobLog(paramId, jobType, "User "+userId+" failed to add in FMS "+organizationUnitId+"- Reason :"+httpResponse.getStatusLine().getReasonPhrase());
		}
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Added User "+userId+" Successfully in FMS "+organizationUnitId);
		} 
	}	*/
	
	public Integer updateMissingOrganizationInfoInCapsPay(Integer externalId, Boolean isClient, String token, String displayName, String paramId, String jobType)throws IOException {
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
				//	clientDao.updateParentClientOrgDetails(Integer.parseInt(vo.getExternalId()), clientDetails.get(0).getClientParentId(), vo.getId());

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
			headers.put("Authorization", "Bearer " + URLEncoder.encode(token));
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
			else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Failed to getOrganizationsByExternalId  in FMS "+"- Reason :"+httpResponse.getStatusLine().getReasonPhrase());
			}
			
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message1 :"+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage());
			commonDao.saveScheduleJobLog(paramId, jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message2 :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return getOrganizationsVOs;
	}
	
}
