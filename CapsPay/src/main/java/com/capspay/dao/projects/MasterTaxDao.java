package com.capspay.dao.projects;
import com.capspay.dto.rules.QuarterlyTaxParamsDto;


public interface MasterTaxDao {

    void initializeQuarterlyTaxTables(QuarterlyTaxParamsDto params);

    void calculateUnemploymentInsuranceWorkStatistics(QuarterlyTaxParamsDto params);

    void calculateFUIQuarterlyWorkStats(QuarterlyTaxParamsDto params);

    void calculateLocalTaxWorkStats(QuarterlyTaxParamsDto params);

    void calculateQuarterlySuiWages(QuarterlyTaxParamsDto params);

    void executeMastertaxQuarterlyReport(QuarterlyTaxParamsDto params);

    void executeMastertaxNyQuarterlyReport(QuarterlyTaxParamsDto params);

    void mastertaxRTSQuarterlyOrchestrator(QuarterlyTaxParamsDto params);

    void calculateQuarterlySUI601(QuarterlyTaxParamsDto params);
}
