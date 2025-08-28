package com.capspay.dao.reports.impl;

import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;


@Repository
public class MasterTaxDaoImpl implements MasterTaxDao {

    public static final Logger logger = LoggerFactory.getLogger(MasterTaxDaoImpl.class);

    @Autowired
    private SqlSessionTemplate sessionTemplate;


    private static final String NAMESPACE = "masterTaxSqlMap.";


    @Override
    public void generateMTQuarterlyRTSDDL(QuarterlyTaxParamsDto params) {
        logger.info("Executing initializeQuarterlyTaxTables" + params);
        sessionTemplate.update(NAMESPACE + "initializeQuarterlyTaxTables", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUIStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateUnemploymentInsuranceWorkStatistics" + params);
        sessionTemplate.update(NAMESPACE + "calculateUnemploymentInsuranceWorkStatistics", params);
    }

    @Override
    public void loadMTQuarterlyRTSFUIStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateFUIQuarterlyWorkStats" + params);
        sessionTemplate.update(NAMESPACE + "calculateFUIQuarterlyWorkStats", params);
    }

    @Override
    public void loadMTQuarterlyRTSLocalStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateLocalTaxWorkStats" + params);
        sessionTemplate.update(NAMESPACE + "calculateLocalTaxWorkStats", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUIWages(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateQuarterlySuiWages" + params);
        sessionTemplate.update(NAMESPACE + "calculateQuarterlySuiWages", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUIWagesYTD(QuarterlyTaxParamsDto params) {
        logger.info("Executing ExecuteMastertaxQuarterlyReport" + params);
        sessionTemplate.update(NAMESPACE + "ExecuteMastertaxQuarterlyReport", params);
    }

    @Override
    public void loadMTQuarterlyRTSNYSUIWagesYTD(QuarterlyTaxParamsDto params) {
        logger.info("Executing ExecuteMastertaxNyQuarterlyReport" + params);
        sessionTemplate.update(NAMESPACE + "ExecuteMastertaxNyQuarterlyReport", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUI600(QuarterlyTaxParamsDto params) {
        logger.info("Executing mastertaxRTSQuarterlyOrchestrator" + params);
        sessionTemplate.update(NAMESPACE + "mastertaxRTSQuarterlyOrchestrator", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUI601(QuarterlyTaxParamsDto params) {
        logger.info("Executing calculateQuarterlySUI601 :" + params);
        sessionTemplate.update(NAMESPACE + "calculateQuarterlySUI601", params);
    }
}
