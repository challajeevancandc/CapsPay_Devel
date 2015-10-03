package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.NonSymmetryTaxLocationDao;
import com.capspay.model.system.NonSymmetryTaxLocation;

/**
 * @author apuppala
 *
 */
@Repository
public class NonSymmetryTaxLocationDaoImpl implements NonSymmetryTaxLocationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * get all Non-Symmetry Tax Location list of system section(admin)
	 * 
	 * @return NonSymmetryTaxLocation
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getNonSymmetryTaxLocationList() {
		
		logger.info("NonSymmetryTaxLocationDaoImpl -> getNonSymmetryTaxLocationList");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = null;
		try {
			resultQuery= entityManager.createNativeQuery(" SELECT"
					+" t1.idtax_non_symmetry_location AS nonSymmetryTaxLocationId"
					+" ,t1.idtax_non_symmetry AS nonSymmetryTaxId"
					+" ,t1.idLocation AS locationId"
					+" ,t1.location_level AS locationLevel"
					+" ,prtt.description AS description"
					+" ,sul.loc_code AS locationCode"
					+" ,sul.loc_name AS locationName"
					+" ,sul.loc_state AS locationState"
					+" ,t1.Deleted AS deleted"
					+" ,t1.update_count AS updateCount"
					+" ,t1.update_datetime AS updateDatetime"
					+" ,t1.update_user AS updateUser"
					+" ,t2.USER_ID AS updateUserId"
					+" FROM pr_tax_non_symmetry_location t1 "
					+" LEFT JOIN sys_security_user t2 ON t2.idSecurity_user = t1.update_user"
					+" INNER JOIN pr_tax_non_symmetry prtns ON prtns.idtax_non_symmetry = t1.idtax_non_symmetry"
					+" INNER JOIN pr_tax_type prtt ON prtns.idTax_type = prtt.idTax_type"
					+" INNER JOIN su_location sul ON sul.idLocation = t1.idLocation"
					+" WHERE "
					+" t1.deleted = 0"
					+" ORDER BY sul.loc_state, sul.loc_name ");
			resultList = resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}
	

	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax Location
	 * 
	 */
	@Override
	public NonSymmetryTaxLocation saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocation nonSymmetryTaxLocation) {
		logger.info("NonSymmetryTaxLocationDaoImpl -> saveOrUpdateNonSymmetryTaxLocation");
		nonSymmetryTaxLocation = entityManager.merge(nonSymmetryTaxLocation);
		return nonSymmetryTaxLocation;
	}


	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
