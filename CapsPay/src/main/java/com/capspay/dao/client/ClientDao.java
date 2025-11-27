package com.capspay.dao.client;

import java.util.List;
import java.util.Map;

import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ClientProdCoHierarchyDto;
import com.capspay.dto.combo.ClientTKComboDto;
import com.capspay.dto.combo.ClientTypeDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientTrainingTrustLimitMet;
import com.capspay.model.client.Project;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.upload.studioplus.StudioPlusPermisionEnum;

public interface ClientDao {
	
	List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName);

	List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId,final Integer userId);
	
	Client saveOrUpdateClient(Client client);

	List<ClientDto> getClientList(Integer eorId, Integer clientId, Integer page, Integer startIndex,Integer pageSize, String sortParams, String filterParams);
	
	Integer getTotalClients(Integer eorId, Integer clientId, String filterParams);
	
	List<ClientComboDto> getClientItemSelectorList(Integer eorId);
	
	List<ClientComboDto> getClientParentList(final Integer eorId);
	
	List<ClientTKComboDto> getClientTkComboList(Integer eorId, Integer clientId, String clientName);
	
	String checkClientProdCoNumberExist(Integer clientId, Long ccProdCo);
	
	void deleteClientUser(Integer clientId, Integer updateUser);
	
	List<ClientProdCoHierarchyDto> getProdCoNumbers(final Integer clientId, final Long ccProdCo);
	
	ClientTrainingTrustLimitMet saveClientTrainingTrustLimitMet(ClientTrainingTrustLimitMet clientTrainingTrustLimitMet);
	
	void deleteClientTrainingTrustLimitMetList(Integer clientId,Integer updateUser);

	void updateClientOrgDetails(Integer clientId, Integer clientOrgId, Integer parentClientOrgId);

	void updateParentClientOrgDetails(Integer clientId, Integer clientParentId, Integer clientOrgId);

	List<ClientHeaderComboDto> getClientDetailByClientId(Integer clientId);

	boolean checkClientHasChilds(Integer clientId);
	
	List<ProjectDto> getProjectsForClient(Integer clientId);
	
	List<StudioPlusClientCoordinatorDto> getclientCoordinatorList(Integer clientId) throws Exception;
	
	List<ProjectDto> getOnboardedToStudioPlusProjectsForClient(Integer clientId) throws Exception;

	List<StudioPlusClientCoordinatorDto> getStudioPlusUserPermisionList(Integer clientId) throws Exception;

	void insertStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception;

	void updateStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception;


	Integer getEorIdByClientId(Integer clientId);
	
	List<ProjectDto> getOnboardedToStudioPlusProjectsRemaningForClient(Integer clientId, Integer userId) throws Exception;

	List<ClientHeaderComboDto> getCurrentClientDetailByClientIdAndIsExternalForAll(Integer clientId, Integer userId);
	public <T>  T getEntityById(Class<T> entityName, final Integer id)throws Exception;
	
	Integer checkIsAmCustomerNum(String amCustomerNum, Integer clientId);

	List<Map<String,Object>> getclientDetailsByclientId(Integer clientId);
	FileDataVO getClientFMSOrgDetailsByClientId(Integer clientId);

	List<Map<String,Object>> getClientDetailsList();

	List<Map<String, Object>> getAllClients(Integer eorId, Integer clientId, Integer parentClientId,String searchString) throws Exception;

	List<Map<String, Object>> getParentClients(Integer eorId,String searchString) throws Exception;

	List<ClientTypeDto> getActiveClientTypes();

    ClientDto getClientByClientId(Integer clientId);
}
