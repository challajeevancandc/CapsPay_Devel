package com.capspay.dao.reports.impl;

import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.mastertax.EmployeeMaster;
import com.capspay.dto.mastertax.EmployeeWage;
import com.capspay.dto.mastertax.FileHeader;
import com.capspay.dto.mastertax.PayrollHeader;
import com.capspay.dto.mastertax.ReconciliationAmounts;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;


@Repository
public class MasterTaxDaoImpl implements MasterTaxDao {

    public static final Logger logger = LoggerFactory.getLogger(MasterTaxDaoImpl.class);

    @Autowired
    private SqlSessionTemplate sessionTemplate;


    private static final String NAMESPACE = "masterTaxQuarterlySqlMap.";

    public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
        this.sessionTemplate = sessionTemplate;
    }

   /* @Override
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
    }*/

    @Override
    public List<String> getSymmetryStateList() {
        return sessionTemplate.selectList("masterTaxQuarterlySqlMap.loadStateList");
    }

    @Override
    public boolean runProceduresAndNotify(QuarterlyTaxParamsDto quarterlyTaxParamsDto) {
        List<String> procedures = Arrays.asList(
                "generateMTQuarterlyRTSDDL",
                "loadMTQuarterlyRTSSUIStats",
                "loadMTQuarterlyRTSFUIStats",
                "loadMTQuarterlyRTSLocalStats",
                "loadMTQuarterlyRTSSUIWages",
                "loadMTQuarterlyRTSSUIWagesYTD",
                "loadMTQuarterlyRTSNYSUIWagesYTD",
                "loadMTQuarterlyRTSSUI600",
                "loadMTQuarterlyRTSSUI601"
        );

        Map<String, Object> params = new HashMap<>();
        params.put("P_Quarter_Start_Date", quarterlyTaxParamsDto.getStartDate());
        params.put("P_Quarter_End_Date", null);
        params.put("P_E_Mail_List", null);
        params.put("P_User_Id", null);

        try {
            for (String proc : procedures) {
                sessionTemplate.update(NAMESPACE + proc, params);
            }
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    @Override
    public FileHeader getFileHeaderDetails(LocalDate startDate, LocalDate endDate) {
        return null;
    }

    @Override
    public PayrollHeader getPayrollHeaderDetails(LocalDate startDate, LocalDate endDate) {
        return null;
    }

    @Override
    public List<ReconciliationAmounts> getReconciliationAmountsDetails(LocalDate startDate, LocalDate endDate) {
        return null;
    }

    @Override
    public List<ReconciliationAmounts> getStateTaxQueryByState(LocalDate startDate) {
        return null;
    }

    @Override
    public List<EmployeeMaster> EmployeeMasterListByState(LocalDate startDate) {
        return null;
    }

    @Override
    public List<EmployeeWage> EmployeeQuarterlyWageLocalByState(LocalDate startDate) {
        return null;
    }

}
