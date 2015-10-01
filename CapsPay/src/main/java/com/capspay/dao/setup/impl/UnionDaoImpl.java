package com.capspay.dao.setup.impl;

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

import com.capspay.dao.setup.UnionDao;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.model.setup.Union;

/**
 * DB layer for ax_union_local(Unions) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class UnionDaoImpl implements UnionDao {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<Union> getUnionList() {
		logger.info("UnionDaoImpl -> getUnionList");
		List<Union> unionList = new ArrayList<Union>();
		try {
			unionList = entityManager.createNamedQuery(Union.GET_UNION_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionList;
	}

	/**
	 * saving or update Unions data to database .
	 */
	@Override
	public Union saveOrUpdateUnion(Union union) {
		logger.info("UnionDaoImpl -> saveOrUpdateUnion");
		try {
			if(union.getDeleted() == 1){
				Long cnt = checkUnionIsInUseOrNot(union.getUnionLocalId());
				if(cnt > 0){
					union.setUpdateCount(-2);
				}
				else{
					union = entityManager.merge(union);
				}
			}
			else{
				union = entityManager.merge(union);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return union;
	}
	
	/**
	 * Method to check union is in use or not before delete
	 * @param unionLocalId
	 * @return
	 */
	
	public Long checkUnionIsInUseOrNot(final Long unionLocalId )
	{
		logger.info( "UnionDaoImpl -> checkUnionIsInUseOrNot");
		Long cnt = 0L;
		try {
			Query query = entityManager.createNativeQuery("SELECT MAX(t1.idUnionLocal) FROM ax_union_local t1 "+
															"INNER JOIN hg_union_contract t2 ON t2.idUnionLocal=t1.idUnionLocal "+
															"INNER JOIN em_project_employee t3 ON t3.idContract=t2.idContract "+
															"WHERE t1.idUnionLocal = :unionLocalId");
			query.setParameter("unionLocalId", unionLocalId);
			Number count = (Number)query.getSingleResult();
			if(count != null)
			cnt = count.longValue();
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return cnt;
	}

	/**
	 * to get the all Union combo list 
	 * 
	 * @author pdevi
	 */

	@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) {
		logger.info("UnionDaoImpl -> getUnionComboList");
		List<UnionComboDto> unionComboList = new ArrayList<UnionComboDto>();
		try {
			unionComboList = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboList");
			//unionComboList = entityManager.createNamedQuery(Union.GET_UNION_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionComboList;
	}
	
	/**
	 * to get the all Union combo list by Contract Type 
	 * 
	 * @author pdevi
	 */

	@Override
	public List<UnionComboDto> getUnionComboListByContractType(String contractType) {
		logger.info("UnionDaoImpl -> getUnionComboListByContractType");
		List<UnionComboDto> unionComboListByContractType = new ArrayList<UnionComboDto>();
		try {
			unionComboListByContractType = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboListByContractType", contractType);
			//unionComboList = entityManager.createNamedQuery(Union.GET_UNION_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionComboListByContractType;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}	
}
