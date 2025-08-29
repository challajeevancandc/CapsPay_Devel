package com.capspay.dao.reports.impl;

import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;


@Repository
public class MasterTaxDaoImpl implements MasterTaxDao {

    public static final Logger logger = LoggerFactory.getLogger(MasterTaxDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;


    private static final String NAMESPACE = "masterTaxSqlMap.";


    @Override
    public void initializeQuarterlyTaxTables(QuarterlyTaxParamsDto params) {
        logger.info("Executing initializeQuarterlyTaxTables");
        sessionTemplate.update(NAMESPACE + "initializeQuarterlyTaxTables", params);
    }

    @Override
    public void calculateUnemploymentInsuranceWorkStatistics(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateUnemploymentInsuranceWorkStatistics");
        sessionTemplate.update(NAMESPACE + "calculateUnemploymentInsuranceWorkStatistics", params);
    }

    @Override
    public void calculateFUIQuarterlyWorkStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateFUIQuarterlyWorkStats");
        sessionTemplate.update(NAMESPACE + "calculateFUIQuarterlyWorkStats", params);
    }

    @Override
    public void calculateLocalTaxWorkStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateLocalTaxWorkStats");
        sessionTemplate.update(NAMESPACE + "calculateLocalTaxWorkStats", params);
    }

    @Override
    public void calculateQuarterlySuiWages(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateQuarterlySuiWages");
        sessionTemplate.update(NAMESPACE + "calculateQuarterlySuiWages", params);
    }

    @Override
    public void executeMastertaxQuarterlyReport(QuarterlyTaxParamsDto params) {
        logger.info("Executing ExecuteMastertaxQuarterlyReport");
        sessionTemplate.update(NAMESPACE + "ExecuteMastertaxQuarterlyReport", params);
    }

    @Override
    public void executeMastertaxNyQuarterlyReport(QuarterlyTaxParamsDto params) {
        logger.info("Executing ExecuteMastertaxNyQuarterlyReport");
        sessionTemplate.update(NAMESPACE + "ExecuteMastertaxNyQuarterlyReport", params);
    }

    @Override
    public void mastertaxRTSQuarterlyOrchestrator(QuarterlyTaxParamsDto params) {
        logger.info("Executing mastertaxRTSQuarterlyOrchestrator");
        sessionTemplate.update(NAMESPACE + "mastertaxRTSQuarterlyOrchestrator", params);
    }

    @Override
    public void calculateQuarterlySUI601(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateQuarterlySUI601");
        sessionTemplate.update(NAMESPACE + "calculateQuarterlySUI601", params);
    }

    @Override
    public int getCheckCount(String payDate) {
        logger.info("Executing getCheckCount " + payDate);
        return sessionTemplate.selectOne(NAMESPACE + "getCheckCount", payDate);
    }
}
