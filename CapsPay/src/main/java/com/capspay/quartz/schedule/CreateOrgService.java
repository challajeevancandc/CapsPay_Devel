package com.capspay.quartz.schedule;


import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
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

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.CreateOrgResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Component
public class CreateOrgService {
	
	private static final Logger LOGGER = LoggerFactory.getLogger(CreateOrgService.class);
	@Autowired
	Environment environment;
	
	@Autowired
	ClientDao clientDao;
	
	@Autowired
	ProjectDao projectDao;
	
	
	/**
	 * @author vyella
	 * @param fileDataVO
	 * @param token
	 * @param userId
	 * @return
	 * @throws Exception
	 */
	public  FileDataVO createOrg(FileDataVO fileDataVO, AuthResponse authResponse) throws Exception {
		if(authResponse == null) {
			authResponse = authenticate();
			if(authResponse == null || authResponse.getAccessToken() == null) {
				throw new AuthenticationException();
			}
		}
		Integer userId =authResponse.getUserId();
		String token = authResponse.getAccessToken();
		
		List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(fileDataVO.getClientId());
		if(clientDetails != null && !clientDetails.isEmpty()) {
			fileDataVO.setClientOrganizationId(clientDetails.get(0).getClientOrgId());
			fileDataVO.setClientName(clientDetails.get(0).getClientName());
			if(clientDetails.get(0).getClientParentId() != null && clientDetails.get(0).getClientParentId().intValue() != fileDataVO.getClientId().intValue()) {
				fileDataVO.setClientParentId(clientDetails.get(0).getClientParentId());
			}
			if(clientDetails.get(0).getParentClientOrgId() != null && clientDetails.get(0).getClientParentId() != null && clientDetails.get(0).getClientParentId().intValue() != fileDataVO.getClientId().intValue()) {
				fileDataVO.setClientParentOrgId(clientDetails.get(0).getParentClientOrgId());
			}
			
		}

		if(fileDataVO.getClientOrganizationId() == null 
				|| fileDataVO.getClientOrganizationId() == 0) {
			LOGGER.debug("Creating Org for client");
			Integer clientOrgId  = null;
			if(fileDataVO.getClientParentId() != null 
					&& fileDataVO.getClientParentId() > 0) {
				List<ClientHeaderComboDto> parentclientDetails = clientDao.getClientDetailByClientId(fileDataVO.getClientParentId());
				Integer superParent = null;
				Integer parentClientOrgId  = null;
				if(parentclientDetails.get(0).getClientParentId() != null 
						&& parentclientDetails.get(0).getClientParentId().intValue() != 0
						&& parentclientDetails.get(0).getClientParentId().intValue() != parentclientDetails.get(0).getClientId().intValue()) {
					superParent = this.createSuperParentClients(parentclientDetails.get(0), token, userId);
					parentClientOrgId = superParent;
				} else {
					fileDataVO.setClientParentName(parentclientDetails.get(0).getClientName());
					fileDataVO.setClientParentOrgId(parentclientDetails.get(0).getClientOrgId());
					if(fileDataVO.getClientParentOrgId() == null) {
						//Create Client Organization
						  parentClientOrgId = createOrganization(superParent,  parentclientDetails.get(0).getClientName(), token, fileDataVO.getClientParentId());
						if(parentClientOrgId != null) {
							addUserInOrganization(parentClientOrgId, userId, token);
							LOGGER.debug("Client org created successfully : " + clientOrgId);
							clientDao.updateClientOrgDetails(fileDataVO.getClientParentId(), parentClientOrgId, null);
						}
					} else {
						parentClientOrgId = fileDataVO.getClientParentOrgId();
					}
				}
				clientOrgId = createOrganization(parentClientOrgId,  fileDataVO.getClientName(), token, fileDataVO.getClientId());
				if(clientOrgId != null) {
					clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, parentClientOrgId);
					addUserInOrganization(clientOrgId, userId, token);
					LOGGER.debug("Client org created successfully : " + clientOrgId);
				}
			} else {
				//Create Client Organization
				 clientOrgId = createOrganization(null,  fileDataVO.getClientName(), token, fileDataVO.getClientId());
				if(clientOrgId != null) {
					clientDao.updateClientOrgDetails(fileDataVO.getClientId(), clientOrgId, null);
					addUserInOrganization(clientOrgId, userId, token);
					LOGGER.debug("Client org created successfully : " + clientOrgId);
				}
			}
			
			fileDataVO.setClientOrganizationId(clientOrgId);
		}

		if(fileDataVO.getProjectOrganizationId() == null || fileDataVO.getProjectOrganizationId() == 0) {
			LOGGER.debug("Creating Org for project");
			Integer projectOrgId = projectDao.getProjectOrgIdById(fileDataVO.getProjectId());
			fileDataVO.setProjectOrganizationId(projectOrgId);
			if( fileDataVO.getClientOrganizationId() != null && (projectOrgId == null || projectOrgId == 0)) {
				//Create Project Organization
				projectOrgId = createOrganization(fileDataVO.getClientOrganizationId(),  fileDataVO.getProjectName(), token, fileDataVO.getProjectId());
				if(projectOrgId != null) {
					projectDao.updateProjectOrgDetails(fileDataVO.getProjectId(), projectOrgId);
					//addUserInOrganization(projectOrgId, userId, token);
				} else {
					LOGGER.debug("Organization Id is null");
				}
				fileDataVO.setProjectOrganizationId(projectOrgId);
			}
		}
		
		if (StringUtils.isNotBlank(fileDataVO.getFileName()) && fileDataVO.isStudioPlusRequest()) {
			if(fileDataVO.getFileName().contains("CLIENTAUDIT") || fileDataVO.getFileName().contains("PREINVOICE")) {

				if(fileDataVO.getProjectOrganizationEditsId() == null || fileDataVO.getProjectOrganizationEditsId() == 0) {
					LOGGER.debug("Creating Org for projectedits");

					Integer projectOrgEditsId =
							projectDao.getProjectOrgEditsIdById(fileDataVO.getProjectId());
					fileDataVO.setProjectOrganizationEditsId(projectOrgEditsId);

					if( fileDataVO.getClientOrganizationId() != null && fileDataVO.getProjectOrganizationId() != null && (projectOrgEditsId == null || projectOrgEditsId == 0)) {
						//Create Project Organization
						projectOrgEditsId = createOrganization(fileDataVO.getProjectOrganizationId(),  "Edits", token, fileDataVO.getProjectId());
						if(projectOrgEditsId != null) {
							projectDao.updateProjectOrgEditsDetails(fileDataVO.getProjectId(), projectOrgEditsId);
							addUserInOrganization(projectOrgEditsId, userId, token);
						} else {
							LOGGER.debug("Organization Id is null");
						}
						fileDataVO.setProjectOrganizationEditsId(projectOrgEditsId);
					}
				}
			}
		}
		
		if (StringUtils.isNotBlank(fileDataVO.getFileName()) && fileDataVO.isStudioPlusRequest()) {
			if(fileDataVO.getFileName().contains("INVOICE")) {

				if(fileDataVO.getProjectOrganizationInvoicesId() == null || fileDataVO.getProjectOrganizationInvoicesId() == 0) {
					LOGGER.debug("Creating Org for projectinvoices");

					Integer projectOrgInvoicesId =
							projectDao.getProjectOrgInvoicesIdById(fileDataVO.getProjectId());

					if( fileDataVO.getClientOrganizationId() != null && fileDataVO.getProjectOrganizationId() != null && (projectOrgInvoicesId == null || projectOrgInvoicesId == 0)) {
						//Create Project Organization
						projectOrgInvoicesId = createOrganization(fileDataVO.getProjectOrganizationId(),  "Invoices", token, fileDataVO.getProjectId());
						if(projectOrgInvoicesId != null) {
							projectDao.updateProjectOrgInvoicesDetails(fileDataVO.getProjectId(), projectOrgInvoicesId);
							addUserInOrganization(projectOrgInvoicesId, userId, token);
						} else {
							LOGGER.debug("Organization Id is null");
						}
					}
					fileDataVO.setProjectOrganizationInvoicesId(projectOrgInvoicesId);
				}
				
			}
		}
		return fileDataVO;
	}

	

	
	private Integer createSuperParentClients(ClientHeaderComboDto clientHeaderComboDto, String token, Integer userId) throws ClientProtocolException, IOException {
		List<ClientHeaderComboDto> clientHeaderComboDtos = new ArrayList<ClientHeaderComboDto>();
		clientHeaderComboDtos.add(clientHeaderComboDto);
		while(clientHeaderComboDto.getClientParentId() != null 
				&& clientHeaderComboDto.getClientId().intValue() != clientHeaderComboDto.getClientParentId().intValue()) {
			List<ClientHeaderComboDto> parentclientDetails = clientDao.getClientDetailByClientId(clientHeaderComboDto.getClientParentId());
			if(parentclientDetails != null && parentclientDetails.size() > 0) {
				clientHeaderComboDto = parentclientDetails.get(0);
			} else {
				break;
			}
			clientHeaderComboDtos.add(clientHeaderComboDto);
		}
		
		
		Integer previousParentId = null;
		for (int i = clientHeaderComboDtos.size() -1; i >= 0; i--) {
			ClientHeaderComboDto clientHeaderComboDtoInternal = clientHeaderComboDtos.get(i);
			if(clientHeaderComboDtoInternal.getClientOrgId() == null) {
				if(previousParentId == null) {
					previousParentId = createOrganization(null,  clientHeaderComboDtoInternal.getClientName(), token, clientHeaderComboDtoInternal.getClientId());
					if(previousParentId != null) {
						addUserInOrganization(previousParentId, userId, token);
						LOGGER.debug("Client org created successfully : " + previousParentId);
						clientDao.updateClientOrgDetails(clientHeaderComboDtoInternal.getClientId(), previousParentId, null);
					}
				} else {
					previousParentId = createOrganization(previousParentId,  clientHeaderComboDtoInternal.getClientName(), token, clientHeaderComboDtoInternal.getClientId());
					if(previousParentId != null) {
						addUserInOrganization(previousParentId, userId, token);
						LOGGER.debug("Client org created successfully : " + previousParentId);
						clientDao.updateClientOrgDetails(clientHeaderComboDtoInternal.getClientId(), previousParentId, null);
					}
					
				}
			} else {
				previousParentId = clientHeaderComboDtoInternal.getClientOrgId() ;
			}
			
		}
		return previousParentId;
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
	private  Integer createOrganization(Integer parentId,  String displayName, String token, Integer externalId) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		ResponseVO responseVO = null;
		if(displayName != null && displayName.contains("\"")){
			displayName = displayName.replaceAll("\"", " ");
		}
		
		if(displayName != null &&  displayName.contains("\\")) {
			displayName = displayName.replaceAll("\\\\", "\\\\\\\\");
			displayName = displayName.replaceAll("\\\\\\\\", " ");
		}
		if(parentId != null && parentId > 0) {
			LOGGER.debug("creating project org");
			input = new StringEntity("{\"parentId\":" + parentId + " , \"displayName\" : \"" + displayName + "\", \"externalId\":" + externalId  + "}"); 
		} else {
			LOGGER.debug("creating client org");
			input = new StringEntity("{\"displayName\" : \""+displayName+"\", \"externalId\": \""+ externalId + "\"}"); 
		}
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.CREATE_ORG_URL, input, headers);
		HttpEntity responseEntity  = httpResponse.getEntity();
		ObjectMapper objectMapper = new ObjectMapper(); 
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			CreateOrgResponse createOrgResponse = objectMapper.convertValue(responseVO.getResult(), CreateOrgResponse.class);
			return createOrgResponse.getId();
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
	private void addUserInOrganization(Integer organizationUnitId,  Integer userId, String token) throws ClientProtocolException, IOException {
		Map<String, String> headers = new HashMap<String,String>();
		StringEntity input = null;
		LOGGER.debug("adding user to project org");
		input = new StringEntity("{\"userIds\":[" + userId + "] , \"organizationUnitId\" : " + organizationUnitId + "}"); 
		
		input.setContentType("application/json");
		headers.put("Content-Type", "application/json");
		headers.put("Authorization", "Bearer " + token);
		HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.ADD_USER_TO_ORG, input, headers);
		//LOGGER.debug(httpResponse.getStatusLine().getStatusCode());
		
		if(httpResponse.getStatusLine().getStatusCode() == 200) {
			LOGGER.debug(organizationUnitId + " user  " +userId +" added Successfully ");
		} 
	}	
	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	private  AuthResponse authenticate() throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		AuthResponse authResponse = null;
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
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return authResponse;
	}
	
}
