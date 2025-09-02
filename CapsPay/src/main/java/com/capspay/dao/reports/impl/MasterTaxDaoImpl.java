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
        logger.info("Executing generateMTQuarterlyRTSDDL" + params);
        sessionTemplate.update(NAMESPACE + "generateMTQuarterlyRTSDDL", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUIStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSSUIStats" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSSUIStats", params);
    }

    @Override
    public void loadMTQuarterlyRTSFUIStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSFUIStats" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSFUIStats", params);
    }

    @Override
    public void loadMTQuarterlyRTSLocalStats(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSLocalStats" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSLocalStats", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUIWages(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSSUIWages" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSSUIWages", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUIWagesYTD(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSSUIWagesYTD" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSSUIWagesYTD", params);
    }

    @Override
    public void loadMTQuarterlyRTSNYSUIWagesYTD(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSNYSUIWagesYTD" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSNYSUIWagesYTD", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUI600(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSSUI600" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSSUI600", params);
    }

    @Override
    public void loadMTQuarterlyRTSSUI601(QuarterlyTaxParamsDto params) {
        logger.info("Executing loadMTQuarterlyRTSSUI601 :" + params);
        sessionTemplate.update(NAMESPACE + "loadMTQuarterlyRTSSUI601", params);
    }
}
