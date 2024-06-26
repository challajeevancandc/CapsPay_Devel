package com.capspay.dao.symmetry.impl;

import com.capspay.dao.symmetry.TaxIdLIstDAO;
import com.capspay.model.symmetry.CanadaTaxItem;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;
import java.util.List;

@Service(value = "taxIdListDAO")
public class TaxIdLIstDAOImpl implements TaxIdLIstDAO {

    private static final Logger logger = LoggerFactory.getLogger(TaxIdLIstDAOImpl.class);
    @PersistenceContext
    private EntityManager entityManager;

    @Transactional
    public CanadaTaxItem saveOrUpdateCanadaTaxItem(CanadaTaxItem canadaTaxItem) {
        logger.info("TaxIdLIstDAOImpl -> saveOrUpdateCanadaTaxItem");
        canadaTaxItem = entityManager.merge(canadaTaxItem);
        entityManager.flush();
        return canadaTaxItem;
    }

    @Transactional
    public Long findCanadaTaxItem(String uniqueTaxId) {
        List<Long> taxItemId = null;
        try {
            logger.info("TaxIdLIstDAOImpl -> findCanadaTaxItem");
            String jpql = "SELECT ct.canadaTaxItemId FROM CanadaTaxItem ct WHERE ct.uniqueTaxID = :uniqueTaxId";
            Query query = entityManager.createQuery(jpql, Long.class);
            query.setParameter("uniqueTaxId", uniqueTaxId);

            taxItemId = query.getResultList();
        } catch (Exception ex) {
            ex.printStackTrace();
        }
        return taxItemId.isEmpty() ? null : taxItemId.get(0); // Assuming uniqueTaxId is unique, return the first result
    }

    @Transactional
    public Long findJurisdictionData(String uniqueTaxId, String parameterName) {
        List<Long> jurisdictionId = null;
        try {
            logger.info("TaxIdLIstDAOImpl -> findJurisdictionData");
            String jpql = "SELECT jd.jurisdictionDataId FROM JurisdictionData jd WHERE jd.uniqueTaxID = :uniqueTaxId AND jd.parameterName = :parameterName";
            Query query = entityManager.createQuery(jpql, Long.class);
            query.setParameter("uniqueTaxId", uniqueTaxId);
            query.setParameter("parameterName", parameterName);

            jurisdictionId = query.getResultList();
        } catch (Exception ex) {
            ex.printStackTrace();
        }
        return jurisdictionId.isEmpty() ? null : jurisdictionId.get(0);
    }

}
