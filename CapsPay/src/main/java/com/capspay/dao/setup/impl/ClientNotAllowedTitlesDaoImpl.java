package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.mybatis.spring.SqlSessionTemplate;
import com.capspay.dao.setup.ClientNotAllowedTitlesDao;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ClientNotAllowedTitlesDto;
import com.capspay.model.setup.ClientNotAllowedTitles;


@Repository
public class ClientNotAllowedTitlesDaoImpl implements ClientNotAllowedTitlesDao {

	@PersistenceContext
	EntityManager entityManager;
	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<ClientNotAllowedTitlesDto> getClientNotAllowedTitlesList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) {
		List<ClientNotAllowedTitlesDto> clientNotAllowedTitlesList = new ArrayList<ClientNotAllowedTitlesDto>();
		Map<String,Object> paramsMap = new HashMap<String,Object>();
		paramsMap.put("clientId", clientNotAllowedTitlesDto.getClientId() );
		paramsMap.put("clientScheduleId", clientNotAllowedTitlesDto.getClientScheduleId() );
		paramsMap.put("projectId", clientNotAllowedTitlesDto.getProjectId());
		
		clientNotAllowedTitlesList = sessionTemplate.selectList("ClientNotAllowedTitlesSqlMap.getClientNotAllowedTitlesList",paramsMap);
		for(ClientNotAllowedTitlesDto result: clientNotAllowedTitlesList) {
			if(result.getClientNotAllowedTitleId()==0) {
				result.setClientNotAllowedTitleId(null);
			}
		}
		return clientNotAllowedTitlesList;
	}

	@Override
	public ClientNotAllowedTitles saveOrUpdateClientNotAllowedTitles(ClientNotAllowedTitles clientNotAllowedTitles) {
		
		clientNotAllowedTitles = entityManager.merge(clientNotAllowedTitles);
		return clientNotAllowedTitles;	
	}
	
	@Override
	public List<ContractComboDto> getContractComboList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception {
		Map<String,Object> paramsMap = new HashMap<String,Object>();
		paramsMap.put("clientId", clientNotAllowedTitlesDto.getClientId());
		paramsMap.put("projectId", clientNotAllowedTitlesDto.getProjectId());
		List<ContractComboDto> contractcombodtolist = sessionTemplate.selectList("ClientNotAllowedTitlesSqlMap.getContractComboList",paramsMap);	
		return contractcombodtolist;	
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	public <T>  T getEntityById(Class<T> entityName, final Integer id) throws Exception {        
        return entityManager.find(entityName, id);        
    }
}
