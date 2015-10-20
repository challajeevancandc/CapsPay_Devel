package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ConsecDayPayBandDao;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.model.rules.ConsecDayPayBand;
import com.capspay.model.rules.ConsecDayPayBandDetail;

/**
 * DB layer for hg_consec_day_pay_band(ConsecDayPayBand) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ConsecDayPayBandDaoImpl implements ConsecDayPayBandDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessiontemplate;

	/**
	 * Get Consec Day Pay Band list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ConsecDayPayBand> getConsecDayPayBandComboList() {
		
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandComboList");
		List<ConsecDayPayBand> consecDayPayBandComboList = new ArrayList<ConsecDayPayBand>();
		
		try {
			return (List<ConsecDayPayBand>) entityManager.createNamedQuery(ConsecDayPayBand.GET_CONSEC_DAY_PAY_BAND_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayPayBandComboList;
		
		/*logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandComboList");
		ArrayList<Object[]> consecDayPayBandArray = new ArrayList<Object[]>();
		try {
			List<Object[]> consecDayPayBandList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(ConsecDayPayBand.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("payBandName"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("id"))
					.addOrder(Order.asc("payBandName"))
					.addOrder(Order.asc("description")).list();
			Iterator<Object[]> it = consecDayPayBandList.iterator();
			while (it.hasNext()) {
				Object[] consecDayPayBandObj = (Object[]) it.next();
				consecDayPayBandArray.add(consecDayPayBandObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return consecDayPayBandArray;*/
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<ConsecDayPayBand> getConsecDayPayBandList() {
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandList");
		return (List<ConsecDayPayBand>) entityManager.createNamedQuery(ConsecDayPayBand.GET_CONSEC_DAY_PAY_BAND_LIST).getResultList();
	}

	@Override
	public ConsecDayPayBand saveOrUpdateConsecDayPayBand(ConsecDayPayBand consecDayPayBand) {
		logger.info("ConsecDayPayBandDaoImpl -> saveOrUpdateConsecDayPayBand");
		consecDayPayBand = entityManager.merge(consecDayPayBand);
		return consecDayPayBand;
	}
	
	@Override
	public ConsecDayPayBandDetail saveOrUpdateConsecDayPayBandDetail(ConsecDayPayBandDetail consecDayPayBandDetail) {
		logger.info("ConsecDayPayBandDaoImpl -> saveOrUpdateConsecDayPayBandDetail");
		return entityManager.merge(consecDayPayBandDetail);
	}
	
	@Override
	public List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Long consecutiveDayPayBandId, Date effectiveDate) {
		
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandDetailList");
		List<ConsecDayPayBandDetailDto> consecDayPayBandDetailDtoList = new ArrayList<ConsecDayPayBandDetailDto>();
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("consecutiveDayPayBandId", consecutiveDayPayBandId);
		params.put("effectiveDate", effectiveDate);
		
		consecDayPayBandDetailDtoList = sessiontemplate.selectList("consecDayPayBandSqlMap.getConsecDayPayBandDetailList", params);
		
		return consecDayPayBandDetailDtoList;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessiontemplate(SqlSessionTemplate sessiontemplate) {
		this.sessiontemplate = sessiontemplate;
	}

	/*@Override
	public List<Object> getConsecDayPayBandRuleEfectiveDateList(Long consecutiveDayPayBandId) {
		logger.info("FringeRuleAssignmentServiceImpl -> getConsecDayPayBandRuleEfectiveDateList");
		try {
			List<FringeRuleAssignmentDto> fringeRuleAssignmentList = fringeRuleAssignmentDao.getFringeRuleAssignmentList(contractId);
			return fringeRuleAssignmentList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}*/


}
