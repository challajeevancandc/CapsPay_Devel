package com.capspay.dao.symmetry.impl;

import com.capspay.dao.symmetry.PayCalcDAO;
import com.capspay.dto.symmetry.CurrencyExchangeRateDTO;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class PayCalcDAOImpl implements PayCalcDAO {

    private static final Logger logger = LoggerFactory.getLogger(PayCalcDAOImpl.class);

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    public List<PayCalcGrossWagesDTO> getCanadaTaxableGrossList(Long invoiceGroupId) {
        logger.info("PayCalcDAOImpl -> getCanadaTaxableGrossList");
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("invoiceGroupId", invoiceGroupId);
        List<PayCalcGrossWagesDTO> grossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaTaxableGrossList", params);

        if (grossWagesList != null && grossWagesList.size() > 0) {

            List<PayCalcGrossWagesDTO> monthlyGrossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaMonthlyGrossList", params);
            List<PayCalcGrossWagesDTO> quarterlyGrossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaQuarterlyGrossList", params);
            List<PayCalcGrossWagesDTO> yearlyGrossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaYearlyGrossList", params);

            for (int i = 0; i < grossWagesList.size(); i++) {
                PayCalcGrossWagesDTO grossWage = grossWagesList.get(i);

                // Set monthly, quarterly, and yearly gross wages from the other lists
                if (monthlyGrossWagesList != null && monthlyGrossWagesList.size() > i) {
                    grossWage.setMonthlyGrossWages(monthlyGrossWagesList.get(i).getGrossWages());
                } else {
                    grossWage.setMonthlyGrossWages(BigDecimal.ZERO);
                }
                if (quarterlyGrossWagesList != null && quarterlyGrossWagesList.size() > i) {
                    grossWage.setQuarterlyGrossWages(quarterlyGrossWagesList.get(i).getGrossWages());
                } else {
                    grossWage.setQuarterlyGrossWages(BigDecimal.ZERO);
                }
                if (yearlyGrossWagesList != null && yearlyGrossWagesList.size() > i) {
                    grossWage.setYearlyGrossWages(yearlyGrossWagesList.get(i).getGrossWages());
                } else {
                    grossWage.setYearlyGrossWages(BigDecimal.ZERO);
                }
            }
        }

        return grossWagesList;
    }

    public CurrencyExchangeRateDTO getCurrencyExchangeRate(String currencyCode, String versusCurrencyCode){
        logger.info("PayCalcDAOImpl -> getCurrencyExchangeRate");
        Map<String, String> params = new HashMap<String, String>();
        params.put("currencyCode", currencyCode);
        params.put("versusCurrencyCode", versusCurrencyCode);
        return sessionTemplate.selectOne("payCalcSqlMap.getCurrencyExchangeRate", params);
    }

    public Integer getFedaralTaxTypeId (){
        logger.info("PayCalcDAOImpl -> getFedaralTaxTypeId");
        return sessionTemplate.selectOne("payCalcSqlMap.getFedaralTaxTypeId");
    }

    public void reduceUSTaxBasedOnCanada (Long invoiceGroupId, Integer updateUser){
        logger.info("PayCalcDAOImpl -> reduceUsTaxforCanada");
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("invoiceGroupId", invoiceGroupId);
        params.put("updateUser", updateUser);
        sessionTemplate.update("payCalcSqlMap.reduceUSTaxBasedOnCanada", params);
    }

}
