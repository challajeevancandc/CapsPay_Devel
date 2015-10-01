package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;

@Repository
public class EorDaoImpl implements EorDao {

	private static final Logger logger = LoggerFactory.getLogger(EorDaoImpl.class);
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<EorDto> getEorList() {
		List<EorDto> eorList = new ArrayList<EorDto>();
		try {
		eorList = sessionTemplate.selectList("eorSqlMap.getEorList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return eorList;
	}

	/**
	 * saving or update Eor data to database .
	 */
	
	@Override
	public Eor saveOrUpdateEor(Eor eor) {
		 logger.info("EorDaoImpl -> saveOrUpdateEor");
		eor = entityManager.merge(eor);
		return eor;
	}

	/**
	 * This is common code to get the list of values of EOR table for combo
	 * field based upon some filter criteria
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Eor> getEorComboList(String filterParam) {
		return (List<Eor>) entityManager.createNamedQuery(
				Eor.GET_ALL_EORS_FOR_COMBO).getResultList();
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
