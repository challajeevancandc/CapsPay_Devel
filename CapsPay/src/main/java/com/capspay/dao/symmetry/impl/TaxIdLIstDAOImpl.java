package com.capspay.dao.symmetry.impl;

import com.capspay.dao.symmetry.TaxIdLIstDAO;
import com.capspay.model.symmetry.CanadaTaxItem;
import com.capspay.model.symmetry.JurisdictionData;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;
import javax.persistence.TypedQuery;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service(value = "taxIdListDAO")
@Repository
public class TaxIdLIstDAOImpl implements TaxIdLIstDAO {

    private static final Logger logger = LoggerFactory.getLogger(TaxIdLIstDAOImpl.class);
    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;
    @Transactional
    public CanadaTaxItem saveOrUpdateCanadaTaxItem(CanadaTaxItem canadaTaxItem) {
        logger.info("TaxIdLIstDAOImpl -> saveOrUpdateCanadaTaxItem");
        canadaTaxItem = entityManager.merge(canadaTaxItem);
        entityManager.flush();
        return canadaTaxItem;
    }

    @Transactional
    public Long findCanadaTaxItem(String uniqueTaxId) {
            logger.info("TaxIdLIstDAOImpl -> findCanadaTaxItem");
            return sessionTemplate.selectOne("taxIdListSqlMap.findCanadaTaxItem", uniqueTaxId);
    }

    @Transactional
    public Long findJurisdictionData(String uniqueTaxId, String parameterName) {
            logger.info("TaxIdLIstDAOImpl -> findJurisdictionData");
            Map<String, Object> params = new HashMap<String, Object>();
            params.put("uniqueTaxId", uniqueTaxId);
            params.put("parameterName", parameterName);
            return sessionTemplate.selectOne("taxIdListSqlMap.findJurisdictionData", params);
    }

    /*@Transactional
    public CanadaTaxItem getCanadaTaxItems(String uniqueTax) {
        logger.info("TaxIdLIstDAOImpl -> getCanadaTaxItems");
        return sessionTemplate.selectOne("taxIdListSqlMap.getCanadaTaxItem", uniqueTax);
    }*/

    @Transactional
    public List<JurisdictionData> getJurisdictionData(String uniqueTax) {
        logger.info("TaxIdLIstDAOImpl -> getJurisdictionData");
         return sessionTemplate.selectList("taxIdListSqlMap.getJurisdictionData", uniqueTax);
    }

}
