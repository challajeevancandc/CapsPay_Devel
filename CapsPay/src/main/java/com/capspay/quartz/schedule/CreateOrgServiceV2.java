package com.capspay.quartz.schedule;


import java.io.IOException;
import java.net.URLEncoder;
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import com.capspay.utils.ApplicationConstants;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpHeaders;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.client.ClientProtocolException;
import org.apache.http.client.methods.HttpUriRequest;
import org.apache.http.client.methods.RequestBuilder;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.joda.time.DateTime;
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
import java.util.Date;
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
	 * @return
	 * @throws Exception
	 */
	public  FileDataVO createOrg(FileDataVO fileDataVO, AuthResponse authResponse) throws Exception {
		String paramId="",jobType="",updatedBy= "";
		String methodName = methodName= new Throwable().getStackTrace()[0].getMethodName();
		jobType=fileDataVO.getJobType();
		updatedBy=fileDataVO.getCreatedBy()+"";
		paramId="scheduleClient".equalsIgnoreCase(jobType)?fileDataVO.getClientId()+"":"scheduleProject".equalsIgnoreCase(jobType)?fileDataVO.getProjectId()+"":
				"prbkp".equalsIgnoreCase(jobType)?fileDataVO.getBatchId()+"":"client".equalsIgnoreCase(jobType)?fileDataVO.getClientId()+"":
				"project".equalsIgnoreCase(jobType)?fileDataVO.getProjectId()+"":"";
		jobType=methodName+"-"+("".equals(CommonUtil.nullCheck(jobType))==true?"Batch":jobType);
		commonDao.saveAPILog(jobType,paramId, "createOrg started for"+ jobType +" : "+ paramId ,updatedBy);
		if(authResponse == null) {
			commonDao.saveAPILog(jobType,paramId, "createOrg: Auth Response is null",updatedBy);
			authResponse = commonController.fmsAuthentication(jobType);
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
		}
		Integer userId =authResponse.getUserId();
		String token = authResponse.getAccessToken();
		fileDataVO.setToken(token);

		//avoid recursive parent
		if (fileDataVO.getClientId() != null
				&& fileDataVO.getClientParentId() != null
				&& fileDataVO.getClientId().equals(fileDataVO.getClientParentId())) {
			fileDataVO.setClientParentId(null);
			fileDataVO.setClientParentName("");
		}
		
		if(fileDataVO.getIsClientRequest()) {
			commonDao.saveAPILog(jobType,paramId, "create or update Org for client parent started for request " + fileDataVO.getClientParentId(),updatedBy);
				if (CommonUtil.nullCheck(fileDataVO.getClientParentId()) != 0) {
				if (CommonUtil.nullCheck(fileDataVO.getClientParentOrgId()) == 0) {
					commonDao.saveAPILog(jobType,paramId, "Creating Org for client parent " + fileDataVO.getClientParentId(),updatedBy);
				} else {
					commonDao.saveAPILog(jobType,paramId, "Updating Org for client parent " + fileDataVO.getClientParentId(),updatedBy);
				}
				
				Integer clientParentOrgId = null;
				//Create/update Client Organization				
				clientParentOrgId = createOrUpdateOrganization(fileDataVO.getClientParentOrgId(), null, fileDataVO.getClientParentName(), token, fileDataVO.getClientParentId(), true,paramId,jobType,updatedBy);

				if (clientParentOrgId != null) { // public void updateClientOrgDetails(Integer			  clientId, Integer clientOrgId, Integer parentClientOrgId) {
					clientDao.updateClientOrgDetails(fileDataVO.getClientParentId(), clientParentOrgId, null);
					//clientDao.updateParentClientOrgDetails(fileDataVO.getClientId(), fileDataVO.getClientParentId(), clientParentOrgId);
					// addUserInOrganization(clientParentOrgId, userId, token, paramId, jobType);//Duplicate usercheck not required ?
					fileDataVO.setClientParentOrgId(clientParentOrgId);
					if (CommonUtil.nullCheck(fileDataVO.getClientParentOrgId()) == 0) {
						commonDao.saveAPILog(jobType,paramId, "Org for clientParent " + fileDataVO.getClientParentId() + " org created successfully " + clientParentOrgId,updatedBy);
					} else {
						commonDao.saveAPILog(jobType,paramId, "Org for clientParent " + fileDataVO.getClientParentId() + " org updated successfully " + clientParentOrgId,updatedBy);
					}
				}
				fileDataVO.setClientParentOrgId(clientParentOrgId);
			}
			if (CommonUtil.nullCheck(fileDataVO.getClientOrganizationId()) == 0) {
				commonDao.saveAPILog(jobType,paramId, "Creating Org for client " + fileDataVO.getClientId(),updatedBy);
			} else {
				commonDao.saveAPILog(jobType,paramId, "Updating Org for client " + fileDataVO.getClientId(),updatedBy);
			}
			Integer clientOrgId = null;
			//Create/update Client Organization
			clientOrgId = createOrUpdateOrganization(fileDataVO.getClientOrganizationId(), fileDataVO.getClientParentOrgId(), fileDataVO.getClientName(), token, fileDataVO.getClientId(), true, paramId,jobType,updatedBy);
			if (clientOrgId != null) {
				clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, fileDataVO.getClientParentOrgId());
				//	clientDao.updateParentClientOrgDetails(fileDataVO.getClientId(), clientOrgId, fileDataVO.getClientParentOrgId());
				//	addUserInOrganization(clientOrgId, userId, token, paramId, jobType);//Duplicate user check not required ?
				fileDataVO.setClientOrganizationId(clientOrgId);
				if (CommonUtil.nullCheck(fileDataVO.getClientOrganizationId()) == 0) {
					commonDao.saveAPILog(jobType,paramId, "Org for client " + fileDataVO.getClientId() + " created successfully " + clientOrgId,updatedBy);
				} else {
					commonDao.saveAPILog(jobType,paramId, "Org for client " + fileDataVO.getClientId() + " updated successfully " + clientOrgId,updatedBy);
				}
			}
			commonDao.saveAPILog(jobType,paramId, "create or update Org for client parent ended for " + fileDataVO.getClientParentId(),updatedBy);
		}
			//fileDataVO.setClientOrganizationId(clientOrgId);
		if(fileDataVO.getIsProjectRequest()) {
			commonDao.saveAPILog(jobType,paramId, "create or update project Org started for"+ jobType +" : "+ paramId ,updatedBy);
			if (CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()) == 0) {
				commonDao.saveAPILog(jobType,paramId, "Creating Org for project " + fileDataVO.getProjectId(),updatedBy);
			} else {
				commonDao.saveAPILog(jobType,paramId, "Updating Org for project " + fileDataVO.getProjectId(),updatedBy);
			}
			Integer projectOrgId = fileDataVO.getProjectOrganizationId();

			if (fileDataVO.getClientOrganizationId() != null && CommonUtil.nullCheck(fileDataVO.getProjectId()) > 0) {
				//Create/update Project Organization
				projectOrgId = createOrUpdateOrganization(fileDataVO.getProjectOrganizationId(), fileDataVO.getClientOrganizationId(), fileDataVO.getProjectName(), token, fileDataVO.getProjectId(), false, paramId,jobType,updatedBy);

				if (projectOrgId != null) {
					projectDao.updateProjectOrgDetails(fileDataVO.getProjectId(), projectOrgId);
					//addUserInOrganization(projectOrgId, userId, token);
					fileDataVO.setProjectOrganizationId(projectOrgId);
					if (CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()) == 0) {
						commonDao.saveAPILog(jobType,paramId, "Org for project " + fileDataVO.getProjectId() + " created successfully " + projectOrgId,updatedBy);
					}
					{
						commonDao.saveAPILog(jobType,paramId, "Org for project " + fileDataVO.getProjectId() + " updated successfully " + projectOrgId,updatedBy);
					}
				}
				commonDao.saveAPILog(jobType,paramId, "Org for project"+ jobType +" : "+ paramId ,fileDataVO.getCreatedBy()+"");
			}
		}
		commonDao.saveAPILog(jobType,paramId, "create or update project Org ended for"+ jobType +" : "+ paramId ,updatedBy);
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
	public  Integer createOrUpdateOrganization(Integer id,Integer parentId,  String displayName, String token, Integer externalId, Boolean isClient, String paramId, String jobType,String updatedBy) throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		Integer fmsOrganizationId = null;
		String payload = "";
		commonDao.saveAPILog(jobType,paramId, "createOrUpdateOrganization started for " + parentId,updatedBy);
		try {
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}
		if(parentId != null && parentId > 0) { //Client org should not happen fist ?
			commonDao.saveAPILog(jobType,paramId, "create/update org for displayName: "+displayName+" and externalId: "+externalId+" and parent is: "+parentId+" and ID :"+id,updatedBy);
			payload = "{\"id\":" + id + " , \"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}";
			input = new StringEntity("{\"id\":" + id + " , \"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}", "UTF-8");  
		} else {
			commonDao.saveAPILog(jobType,paramId, "create/update org for displayName: "+displayName+" and externalId: "+externalId+" and ID :"+id+" when parent is null",updatedBy);
			payload = "{\"id\":" + id + " ,\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}";
			input = new StringEntity("{\"id\":" + id + " ,\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}", "UTF-8");  
		}
		commonDao.saveAPILog(jobType,paramId, "payload: "+payload,updatedBy);
		
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		if(CommonUtil.nullCheck(id)==0) {
			commonDao.saveAPILog(jobType,paramId, "Create org call to FMS for externalId: "+externalId,updatedBy);
		}else {

			commonDao.saveAPILog(jobType,paramId, "Update org call to FMS for externalId: "+externalId,updatedBy);
		}
		commonDao.saveAPILog(jobType,paramId, "Update org call to FMS starts at :"+new Timestamp(new Date().getTime())+"",updatedBy);

		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.CREATE_UPDATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		if(CommonUtil.nullCheck(id)==0) {

		  commonDao.saveAPILog(jobType,paramId, "Create Organization for externalId "+externalId+" Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode(),updatedBy);
		}else {
		  commonDao.saveAPILog(jobType,paramId, "Update Organization for externalId "+externalId+" Status from FMS & Status code :"+httpResponse.getStatusLine().getStatusCode(),updatedBy);
		}
		  commonDao.saveAPILog(jobType,paramId, "Update org call to FMS ends at :"+new Timestamp(new Date().getTime())+"",updatedBy);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			if(responseVO!=null && responseVO.getResult()!=null) {
				CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
				fmsOrganizationId = createOrgResponse.getId();

				commonDao.saveAPILog("createOrUpdateOrganization","http client call success","id: "+createOrgResponse.getId()+" DisplayName:"+createOrgResponse.getDisplayName()+" parent id: "+createOrgResponse.getParentId(),updatedBy);
			}else{

				throw new Exception("Create or update organization API response is null from FMS");
			}
			if(CommonUtil.nullCheck(id)==0) {
				commonDao.saveAPILog(jobType,paramId, "OrgId created Successfully for externalId "+externalId+" by FMS :"+fmsOrganizationId,updatedBy);
			}else {
				commonDao.saveAPILog(jobType,paramId, "OrgId updated Successfully for externalId "+externalId+" by FMS :"+fmsOrganizationId,updatedBy);
			}
			return fmsOrganizationId;
		} else {
			String reasonPhrase=httpResponse.getStatusLine().getReasonPhrase();
			commonController.expireUnauthorziedToken(reasonPhrase,ApplicationConstants.FMS_EXTERNAL_APP_PROPERTY_ID);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			if(CommonUtil.nullCheck(id)==0) {

			  commonDao.saveAPILog(jobType,paramId, "error in OrgId creation for externalId "+externalId+" by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode()+"/n Reason: "+reasonPhrase,updatedBy);
			}else{
			  commonDao.saveAPILog(jobType,paramId, "error in OrgId updation for externalId "+externalId+" by FMS :"+responseVO.getError().getMessage()+ "& status code :"+httpResponse.getStatusLine().getStatusCode()+"/n Reason: "+reasonPhrase,updatedBy);
			}
			if(responseVO != null && responseVO.getError() != null && responseVO.getError().getMessage() != null 
			/*
			 * && responseVO.getError().getMessage().contains(ApplicationConstants.
			 * FMS_DUPLICATE_OR_ERROR)
			 */) {
				if(responseVO.getError().getCode()==422){
					throw new Exception(ApplicationConstants.CIRCULAR_REFERENCE_ERROR_MESSAGE);
				}
				
				if(CommonUtil.nullCheck(id)==0) {					
				  commonDao.saveAPILog(jobType,paramId, "Error in creating orgid for externalId "+externalId+" on CapsPay  by FMS :"+responseVO.getError().getMessage(),updatedBy);
				}else {
				  commonDao.saveAPILog(jobType,paramId, "Error in updating orgid for externalId "+externalId+" on CapsPay  by FMS :"+responseVO.getError().getMessage(),updatedBy);
				}
				//Updating Missing orgid on CapsPay
				fmsOrganizationId =  this.updateMissingOrganizationInfoInCapsPay(externalId, isClient, token, displayName,paramId,jobType,updatedBy); // -1 implementation ?
				if (fmsOrganizationId != null) {
					return fmsOrganizationId;
				}else{
					throw new Exception("Exception occurred for "+paramId+" due to organization details mismatch");
				}
			}
			
		}
		}catch(Exception e) {
			commonDao.saveAPILog(jobType,paramId, "Exception in create or update Org call to FMS: "+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage(),"");
			throw new Exception(e.getMessage());
		}

		commonDao.saveAPILog(jobType,paramId, "createOrUpdateOrganization ended for " + parentId,"");
		return fmsOrganizationId;
	}

	public Integer updateMissingOrganizationInfoInCapsPay(Integer externalId, Boolean isClient, String token, String displayName, String paramId, String jobType,String updatedBy)throws IOException {
		commonDao.saveAPILog(jobType,paramId, "updateMissingOrganizationInfoInCapsPay  by FMS started for externalId:"+externalId+" and displayName: "+displayName+" isclient: "+isClient+" paramId: "+paramId+" jobType:"+jobType,updatedBy);
		List<GetOrganizationsVO> responseVO = this.getOrganizationsByExternalId(token, externalId, jobType,paramId,updatedBy);
		List<GetOrganizationsVO> matchingResponseVO =null;
		if(responseVO !=null && !responseVO.isEmpty()) {
			matchingResponseVO = responseVO.stream()
					.filter(c -> c.getExternalId() != null && c.getExternalId().equals(String.valueOf(externalId)) && c.getDisplayName().equals(displayName))
					.collect(Collectors.toList());
		}
		if(matchingResponseVO != null && !matchingResponseVO.isEmpty()) {
			GetOrganizationsVO vo = matchingResponseVO.get(0);
			commonDao.saveAPILog(jobType,paramId, "FMS details matching with CapsPay details orgid: "+vo.getId()+" display name: "+vo.getDisplayName()+" parent id: "+vo.getParentId(),updatedBy);
			if(isClient != null) {
				if(isClient) {
					List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(externalId);
					if(clientDetails !=null && !clientDetails.isEmpty()) {
						commonDao.saveAPILog(jobType, paramId, "Updating Client Details in CapsPay for externalId" + externalId + " with orgid:" + vo.getId() + " and parent client orgid:" + clientDetails.get(0).getParentClientOrgId(), updatedBy);
						clientDao.updateClientOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId(), clientDetails.get(0).getParentClientOrgId());
						//clientDao.updateParentClientOrgDetails(Integer.parseInt(vo.getExternalId()), clientDetails.get(0).getClientParentId(), vo.getId());
					}
				} else {
					commonDao.saveAPILog(jobType,paramId, "Updating Project Details in CapsPay for externalId"+externalId+" with orgid: "+vo.getId(),updatedBy);
					projectDao.updateProjectOrgDetails(Integer.parseInt(vo.getExternalId()), vo.getId());
				}
			}
			return vo.getId();
		}
		commonDao.saveAPILog(jobType,paramId, "updateMissingOrganizationInfoInCapsPay  by FMS ended for externalId:"+externalId+" and displayName: "+displayName,"");
		return null;
	}
	
	
	private  List<GetOrganizationsVO> getOrganizationsByExternalId(String token, Integer externalId, String paramId, String jobType,String updatedBy) throws IOException {
		commonDao.saveAPILog(paramId,jobType, "getOrganizationsByExternalId from FMS started for externalId: "+externalId,updatedBy);
		Map<String, String> headers = new HashMap<String,String>();
		List<GetOrganizationsVO> getOrganizationsVOs = null;
		ResponseVO responseVO = null;
		try {
			commonDao.saveAPILog(paramId,jobType, "getOrganizationsByExternalId FMS FMS starts at :"+new Timestamp(new Date().getTime())+"",updatedBy);
			headers.put("Authorization", "Bearer " + URLEncoder.encode(token));
			HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST_BY_EXTERNAL_ID + "?ExternalId="+externalId, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();

			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			commonDao.saveAPILog(paramId,jobType, "getOrganizationsByExternalId FMS FMS ends at :"+new Timestamp(new Date().getTime())+"",updatedBy);
			if(httpResponse.getStatusLine().getStatusCode() ==200 ) {
				LinkedHashMap<String, List<GetOrganizationsVO>> dataMap = (LinkedHashMap<String, List<GetOrganizationsVO>>)responseVO.getResult();
				getOrganizationsVOs = objectMapper.convertValue(
						dataMap.get("items"),
						new TypeReference<List<GetOrganizationsVO>>() { });
			} 
			else {
				String reasonPhrase=httpResponse.getStatusLine().getReasonPhrase();
				commonController.expireUnauthorziedToken(reasonPhrase,ApplicationConstants.FMS_EXTERNAL_APP_PROPERTY_ID);
				commonDao.saveAPILog(paramId,jobType, "Failed to getOrganizationsByExternalId  in FMS for externalId: "+externalId+"- Reason :"+reasonPhrase,updatedBy);

			}
			
		} catch (Exception e) {
			commonDao.saveAPILog(paramId,jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message1 :"+e.getStackTrace()[0].getClassName()+" and Method : "+e.getStackTrace()[0].getMethodName()+" : "+e.getMessage(),updatedBy);
			commonDao.saveAPILog(paramId,jobType, "Error in getting organization details from FMS for externalId: "+externalId+"Exception Message2 :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(),updatedBy);
			throw e;
		}
		commonDao.saveAPILog(paramId,jobType, "getOrganizationsByExternalId from FMS ended for externalId: "+externalId,updatedBy);
		return getOrganizationsVOs;
	}

	public void deleteOrganizationsByNameOrgId(String displayName,Integer organizationUnitId, String token, String externalId, String jobType, String updatedBy){
		ResponseVO responseVO = null;
		jobType="delete-Org-"+externalId;
		String methodName = methodName= new Throwable().getStackTrace()[0].getMethodName();

		commonDao.saveAPILog(methodName,jobType, "Delete OrganizationsByOrgId FMS starts for client/project-"+externalId+"  at :"+new Timestamp(new Date().getTime())+"",updatedBy);
			try (CloseableHttpClient httpclient = HttpClients.createDefault()) {
			String uri = environment.getProperty("FMS_BASE_URL")
					+ URLConstants.DELETE_ORGANIZATION_BY_NAME_ORG_ID;

				String jsonBody = String.format(
						"{\"organizationUnitId\":\"%s\",\"displayName\":\"%s\",\"externalId\":\"%s\"}",
						organizationUnitId,
						displayName,
						externalId
				);

			HttpUriRequest request = RequestBuilder.delete()
					.setUri(uri)
					.setHeader(HttpHeaders.CONTENT_TYPE, "application/json")
					.setHeader(HttpHeaders.AUTHORIZATION, "Bearer " + token)
					.setEntity(new StringEntity(jsonBody, ContentType.APPLICATION_JSON))
					.build();

			HttpResponse httpResponse = httpclient.execute(request);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			if (httpResponse.getStatusLine().getStatusCode() == 200) {
				commonDao.saveAPILog(methodName,jobType, "Organization has been deleted for "+jobType+" - " + externalId+" ",updatedBy);
			} else {
				String reasonPhrase=httpResponse.getStatusLine().getReasonPhrase();
				commonController.expireUnauthorziedToken(reasonPhrase,ApplicationConstants.FMS_EXTERNAL_APP_PROPERTY_ID);
				if(responseVO !=null && responseVO.getError()!=null){
					commonDao.saveAPILog(methodName,jobType, "failed to delete Organization for  "+jobType+" -  " +externalId+" and reason :"+responseVO.getError().getMessage(),updatedBy);
				}
				else{
					commonDao.saveAPILog(methodName,jobType, "failed to delete Organization for  "+jobType+" -  " +externalId+" and reason :"+reasonPhrase,updatedBy);
				}
			}
		}catch(Exception e){
			commonDao.saveAPILog(methodName,jobType, "Exception in deleting Organizationfor "+jobType+" -  " +externalId+"  and Exception  :"+ ExceptionUtils.getStackTrace(e),updatedBy);
		}
	}

}
