package com.capspay.dao.symmetry.impl;

import com.capspay.dao.symmetry.PayCalcDAO;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class PayCalcDAOImpl implements PayCalcDAO {

    private static final Logger logger = LoggerFactory.getLogger(PayCalcDAOImpl.class);

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    public List<PayCalcGrossWagesDTO> getCanadaTaxableGrossList(Long invoiceGroupId) {
        logger.info("GtnCalculationDaoImpl -> getTaxableGrossList");
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("invoiceGroupId", invoiceGroupId);
        List<PayCalcGrossWagesDTO> grossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaTaxableGrossList", params);
        List<PayCalcGrossWagesDTO> monthlyGrossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaMonthlyGrossList", params);
        List<PayCalcGrossWagesDTO> quarterlyGrossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaQuarterlyGrossList", params);
        List<PayCalcGrossWagesDTO> yearlyGrossWagesList = sessionTemplate.selectList("payCalcSqlMap.getCanadaYearlyGrossList", params);

        for (int i = 0; i < grossWagesList.size(); i++) {
            PayCalcGrossWagesDTO grossWage = grossWagesList.get(i);

            // Set monthly, quarterly, and yearly gross wages from the other lists
            grossWage.setMonthlyGrossWages(monthlyGrossWagesList.get(i).getGrossWages());
            grossWage.setQuarterlyGrossWages(quarterlyGrossWagesList.get(i).getGrossWages());
            grossWage.setYearlyGrossWages(yearlyGrossWagesList.get(i).getGrossWages());
        }

        return grossWagesList;
    }

}
