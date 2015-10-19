package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientFringeMappingDao;
import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.model.client.ClientFringeMapping;

/**
 * @author apuppala
 *
 */
@Repository
public class ClientFringeMappingDaoImpl implements ClientFringeMappingDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return List of ClientFringeMapping
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientFringeMapping> getAllClientFringeMappingList(Long clientId,Long fringeRuleId) {
		logger.info("ClientFringeMappingDaoImpl -> getAllClientFringeMappingList");
		List<ClientFringeMapping> clientFringeMappingList = new ArrayList<ClientFringeMapping>();
		Query query = entityManager.createNamedQuery(ClientFringeMapping.GET_ALL_CLIENT_FINGE_MAPPING_LIST);
		query.setParameter("clientId", clientId);
		query.setParameter("fringeRuleId", fringeRuleId);
		clientFringeMappingList = query.getResultList();
		return clientFringeMappingList;
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 * 
	 */

	@Override
	public ClientFringeMapping saveOrUpdateClientFringeMapping(ClientFringeMapping clientFringeMapping) {
		logger.info("ClientFringeMappingDaoImpl -> saveOrUpdateClientFringeMapping");
		clientFringeMapping = entityManager.merge(clientFringeMapping);
		return clientFringeMapping;
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getFringeLineComboListByFringeRule(Long fringeRuleId) {
		ArrayList<Object[]> fringeLineComboList = new ArrayList<Object[]>();
		Query query = entityManager.createNativeQuery("SELECT"
						+ " t1.IDFR_FRINGE_TYPE AS fringeLineId"
						+ " ,t1.FRINGE_TYPE AS fringeType"
						+ " ,t1.FRINGE_SUB_TYPE AS fringeSubType"
						+ " FROM"
						+ " fr_fringe_type t1   WITH (NOLOCK)"
						+ " INNER JOIN fr_fringe_line frl   WITH (NOLOCK) ON frl.idfr_fringe_type = t1.idfr_fringe_type AND frl.Deleted = 0"
						+ " WHERE" + " t1.Deleted = 0"
						+ " AND frl.idfr_fringe_rule =:fringeRuleId"
						+ " ORDER BY" + " t1.FRINGE_TYPE,"
						+ " t1.FRINGE_SUB_TYPE");
		query.setParameter("fringeRuleId", fringeRuleId);
		fringeLineComboList = (ArrayList<Object[]>) query.getResultList();

		return fringeLineComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public Integer checkForDuplicateSet(ClientFringeMappingDto clientFringeMappingDto) {
		logger.info("ClientFringeMappingDaoImpl -> checkForDuplicateSet");
		return sessionTemplate.selectOne("clientFringeMappingSqlMap.checkForDuplicateSet",clientFringeMappingDto);
	}

}
