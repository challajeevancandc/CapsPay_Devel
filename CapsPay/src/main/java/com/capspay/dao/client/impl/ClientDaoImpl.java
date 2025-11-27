package com.capspay.dao.client.impl;

import java.util.*;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.amazonaws.services.appstream.model.Session;
import com.capspay.dao.client.ClientDao;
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

/**
 * DB layer for cl_client(Clients) table
 * 
 * @author svangara
 * 
 */
@Repository
@Transactional
public class ClientDaoImpl implements ClientDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private CommonDao commonDao;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;
	
	/**
	 * Get Clients list for combo
	 */
	@Override
	public List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName) {
		logger.info("ClientDaoImpl -> getClientHeaderComboList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("clientName", clientName);
		return sessionTemplate.selectList("clientHeaderComboSqlMap.getClientHeaderComboList", params);
	}
	
	@Override
	public List<ClientDto> getClientList(Integer eorId, Integer clientId, Integer page, Integer startIndex, Integer pageSize, String sortParams, String filterParams) {
		logger.info("ClientDaoImpl -> getClientList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("startIndex", startIndex);
		params.put("sortParams", sortParams);
		params.put("filterParams", filterParams);
		return sessionTemplate.selectList("clientSqlMap.getClientList", params);
	}

	@Override
	public Integer getTotalClients(final Integer eorId, Integer clientId, final String filterParams) {
		logger.info("ClientDaoImpl -> getTotalClients");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("filterParams", filterParams);
		return sessionTemplate.selectOne("clientSqlMap.getTotalClients", params);
	}
	
	@Override
	public List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId,final Integer userId) {
		logger.info("ClientDaoImpl -> getCurrentClientDetailByClientId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("userId", userId);
		return sessionTemplate.selectList("clientHeaderComboSqlMap.getCurrentClientDetailByClientId", params);
	}
	
	@Override
	public Client saveOrUpdateClient(Client client) {
		logger.info("ClientDaoImpl -> saveOrUpdateClient");
		client = entityManager.merge(client);
		return client;
	}
	
	@Override
	public List<ClientComboDto> getClientItemSelectorList(Integer eorId) {
		logger.info("ClientDaoImpl -> getClientItemSelectorList");
		return sessionTemplate.selectList("clientSqlMap.getClientItemSelectorList", eorId);
	}
	
	@Override
	public List<ClientComboDto> getClientParentList(final Integer eorId) {
		logger.info("ClientDaoImpl -> getClientParentList");
		return sessionTemplate.selectList("clientSqlMap.getClientParentComboList", eorId);
	}
	
	@Override
	public List<ClientTKComboDto> getClientTkComboList(Integer eorId, Integer clientId, String clientName) {
		logger.info("ClientDaoImpl -> getClientTkComboList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("clientName", clientName);
		return sessionTemplate.selectList("clientSqlMap.getClientTkComboList", params);
	}

	@Override
	public String checkClientProdCoNumberExist(Integer clientId, Long ccProdCo) {
		logger.info("ClientDaoImpl -> checkClientProdCoNumberExist");
		if (clientId == null) {
			clientId = 0;
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ccProdCo", ccProdCo);
		params.put("clientId", clientId);
		return sessionTemplate.selectOne("clientSqlMap.checkClientProdCoNumberExist", params);
	}
	
	@Override
	public void deleteClientUser(Integer clientId, Integer updateUser) {
		logger.info("ClientDaoImpl -> deleteClientUser");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("userSqlMap.deleteClientUser", params);
	}
	
	@Override
	public List<ClientProdCoHierarchyDto> getProdCoNumbers(Integer clientId, Long ccProdCo) {
		logger.info("ClientDaoImpl -> getProdCoNumbers");
		List<ClientProdCoHierarchyDto> prodCoNumbers = new ArrayList<ClientProdCoHierarchyDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ccProdCo", ccProdCo);
		params.put("clientId", clientId);
		prodCoNumbers = sessionTemplate.selectList("clientSqlMap.getProdCoNumbers", params);
		return prodCoNumbers;
	}
	
	@Override
	public ClientTrainingTrustLimitMet saveClientTrainingTrustLimitMet(ClientTrainingTrustLimitMet clientTrainingTrustLimitMet) {
		logger.info("ClientDaoImpl -> saveClientTrainingTrustLimitMet");
		clientTrainingTrustLimitMet = entityManager.merge(clientTrainingTrustLimitMet);
		return clientTrainingTrustLimitMet;
	}
	
	@Override
	public void deleteClientTrainingTrustLimitMetList(Integer clientId,Integer updateUser) {
		logger.info("ClientDaoImpl -> deleteClientTrainingTrustLimitMetList");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("clientId", clientId);
		param.put("updateUser", updateUser);
		sessionTemplate.update("clientSqlMap.deleteClientTrainingTrustLimitMetList",param);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateClientOrgDetails(Integer clientId, Integer clientOrgId, Integer parentClientOrgId) {
		Client client = commonDao.getEntityById(Client.class, clientId);
		client.setClientOrgId(clientOrgId);
		client.setParentClientOrgId(parentClientOrgId);
		client.setUpdateDatetime(new Date());
		//client.setUpdateCount(client.getUpdateCount() + 1);
		entityManager.merge(client);
	}

	@Override

    @Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateParentClientOrgDetails(Integer clientId,Integer clientParentId, Integer clientOrgId) {
		Client client = commonDao.getEntityById(Client.class, clientId);
		if(clientOrgId!=null && CommonUtil.nullCheck(client.getClientParentId()).equals(CommonUtil.nullCheck(clientParentId))){
			client.setParentClientOrgId(clientOrgId);
			client.setUpdateDatetime(new Date());
			client.setUpdateCount(client.getUpdateCount() + 1);
			entityManager.merge(client);
		}

	}
	
	@Override
	public List<ClientHeaderComboDto> getClientDetailByClientId(final Integer clientId) {
		logger.info("ClientDaoImpl -> getClientDetailByClientId");
		return sessionTemplate.selectList("clientHeaderComboSqlMap.getClientDetailByClientId", clientId);
	}
	
	@Override
	public boolean checkClientHasChilds(Integer clientId) {
		logger.info("ClientDaoImpl -> checkClientHasChilds");
		Integer result = sessionTemplate.selectOne("clientHeaderComboSqlMap.checkClientHasChilds", clientId);
		if(result == null) {
			return false;
		}
		return true;
	}
	
	
	@Override
	public List<ProjectDto> getProjectsForClient(Integer clientId) {
		logger.info("ClientDaoImpl -> getProjectsForClient");
		return sessionTemplate.selectList("clientSqlMap.getProjectsForClient", clientId);
		
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getclientCoordinatorList(Integer clientId) throws Exception {
		logger.info("ClientDaoImpl -> getclientCoordinatorList");
		return sessionTemplate.selectList("clientSqlMap.getclientCoordinatorList", clientId);
	}

	@Override
	public List<ProjectDto> getOnboardedToStudioPlusProjectsForClient(Integer clientId) throws Exception {
		logger.info("ClientDaoImpl -> getOnboardedToStudioPlusProjectsForClient");
		return sessionTemplate.selectList("clientSqlMap.getOnboardedToStudioPlusProjectsForClient", clientId);
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getStudioPlusUserPermisionList(Integer clientId) throws Exception {
		logger.info("ClientDaoImpl -> getStudioPlusUserPermisionList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		return sessionTemplate.selectList("clientSqlMap.getStudioPlusUserPermisionList", params);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void insertStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", fileDataVO.getClientId());
		params.put("projectId", fileDataVO.getProjectId());
		params.put("securityUserId", coordinator.getUserId());
		params.put("createdBy", updateUser);
		params.put("permisionValue", permisionValue);
		sessionTemplate.insert("clientSqlMap.insertStudioPlusUserPermision", params);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", fileDataVO.getClientId());
		params.put("projectId", fileDataVO.getProjectId());
		params.put("securityUserId", coordinator.getUserId());
		params.put("updatedBy", updateUser);
		params.put("permisionValue", permisionValue);
		sessionTemplate.update("clientSqlMap.updateStudioPlusUserPermision", params);
	}
	public Integer getEorIdByClientId(Integer clientId) {
		logger.info("ClientDaoImpl -> getEorIdByClientId");
		return sessionTemplate.selectOne("clientHeaderComboSqlMap.getEorIdByClientId", clientId);
	}
	
	@Override
	public List<ProjectDto> getOnboardedToStudioPlusProjectsRemaningForClient(Integer clientId, Integer userId) throws Exception {
		logger.info("ClientDaoImpl -> getOnboardedToStudioPlusProjectsForClient");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("userId", userId);
		return sessionTemplate.selectList("clientSqlMap.getOnboardedToStudioPlusProjectsRemaningForClient", params);
	}

	@Override
	public List<ClientHeaderComboDto> getCurrentClientDetailByClientIdAndIsExternalForAll(final Integer clientId,final Integer userId) {
		logger.info("ClientDaoImpl -> getCurrentClientDetailByClientId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("userId", userId);
		return sessionTemplate.selectList("clientHeaderComboSqlMap.getCurrentClientDetailByClientIdAndIsExternalForAll", params);
	}

	public <T>  T getEntityById(Class<T> entityName, final Integer id) throws Exception {        
        return entityManager.find(entityName, id);        
    }
	
	@Override
	public Integer checkIsAmCustomerNum(String amCustomerNum, Integer clientId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("amCustomerNum", amCustomerNum);
		params.put("clientId", clientId);
		return sessionTemplate.selectOne("clientHeaderComboSqlMap.checkIsAmCustomerNum", params);
	}

	@Override
	public List<Map<String,Object>> getclientDetailsByclientId(Integer clientId) {
		return externalRSessionTemplate.selectList("clientSqlMap.getclientDetailsByclientId",clientId);
	}
	@Override
	public FileDataVO getClientFMSOrgDetailsByClientId(Integer clientId){
		FileDataVO	fileDataVO=null;
		fileDataVO = sessionTemplate.selectOne("clientSqlMap.getClientFMSOrgDetailsByClientId",clientId);
		return fileDataVO;
	}

	@Override
	public List<Map<String,Object>> getClientDetailsList() {
		return sessionTemplate.selectList("clientSqlMap.getClientDetailsList");
	}

	public List<Map<String, Object>> getAllClients(Integer eorId, Integer clientId, Integer parentClientId,String searchString) throws Exception {
		logger.info("ClientDaoImpl -> getAllClients eorId: "+eorId);
		Map<String,Object> params = new HashMap<>();
        params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("parentClientId", parentClientId);
		params.put("searchString", searchString.length()>100? searchString.substring(0, 100):searchString);
		return sessionTemplate.selectList("clientSqlMap.getAllClients", params);
	}

	public List<Map<String, Object>> getParentClients(Integer eorId,String searchString) throws Exception {
		logger.info("ClientDaoImpl -> getParentClients eorId: "+eorId);
		Map<String,Object> params = new HashMap<>();
		params.put("eorId", eorId);
		params.put("searchString", searchString);
		return sessionTemplate.selectList("clientSqlMap.getParentClients", params);
	}

	@Override
	public List<ClientTypeDto> getActiveClientTypes() {
		logger.info("ClientDaoImpl -> getActiveClientTypes");
		return sessionTemplate.selectList("clientSqlMap.getActiveClientTypes");
	}

    @Override
    public ClientDto getClientByClientId(Integer clientId){
        return sessionTemplate.selectOne("clientSqlMap.getClientByClientId", clientId);
    }
}