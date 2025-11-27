package com.capspay.service.client;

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
import com.capspay.quartz.schedule.vo.FileDataVO;

public interface ClientService {

	List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName) throws Exception;

	List<ClientHeaderComboDto> getCurrentClientDetailByClientId(Integer clientId,final Integer userId)  throws Exception;
	
	ClientDto saveOrUpdateClient(ClientDto clientDto) throws Exception;

	List<ClientDto> getClientLists(Integer eorId, Integer clientId, Integer page,Integer startIndex, Integer pageSize, String sortColumn,String sortOrder, String filterParam) throws Exception;
	
	Integer getTotalClients(Integer eorId, Integer clientId, String filterParam) throws Exception;
	
	List<ClientComboDto> getClientItemSelectorList(Integer eorId) throws Exception;
	
	List<ClientComboDto> getClientParentList(final Integer eorId) throws Exception;
	
	List<ClientTKComboDto> getClientTkComboList(Integer eorId, Integer clientId, String clientName) throws Exception;
	
	List<ClientProdCoHierarchyDto> getProdCoNumbers(final Integer clientId, final Long ccProdCo) throws Exception;

	boolean checkClientHasChilds(ClientDto client)throws Exception;
	
	ClientDto createFoldersForProjectsOnStudioPlus(ClientDto clientDto) throws Exception;

	List<StudioPlusClientCoordinatorDto> getclientCoordinatorList(Integer clientId) throws Exception;

	ClientDto addUserProvisionToFolders(ClientDto clientDto) throws Exception;

	List<ProjectDto> getProjectsForClient(Integer clientId) throws Exception;

	List<ProjectDto> getOnboardedToStudioPlusProjectsForClient(Integer clientId) throws Exception;
	
	List<StudioPlusClientCoordinatorDto> getStudioPlusUserPermisionList(Integer clientId) throws Exception;
	
	public void insertStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception;
	
	public void updateStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception;
	
	public Integer updateClientStudioPlusOnboarededFlag(Integer clientId, Integer Status) throws Exception;

	Integer getEorIdByClientId(Integer clientId)throws Exception;
	
	List<ProjectDto> getOnboardedToStudioPlusProjectsRemaningForClient(Integer clientId, Integer userId) throws Exception;
	
	List<ClientHeaderComboDto> getCurrentClientDetailByClientIdAndISExternalForALL(Integer clientId, Integer userId)
			throws Exception;
	List<Map<String, Object>> getClientDetailsList() throws Exception;

	List<Map<String, Object>> getAllClients(Integer eorId, Integer clientId, Integer parentClientId,String searchString) throws Exception;

	List<Map<String, Object>> getParentClients(Integer eorId,String searchString) throws Exception;

	List<ClientTypeDto> getActiveClientTypes() throws Exception;

    ClientDto getClientByClientId(Integer clientId) throws Exception;
}
