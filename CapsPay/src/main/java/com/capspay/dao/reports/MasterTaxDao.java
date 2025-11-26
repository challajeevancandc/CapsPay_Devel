package com.capspay.dao.reports;

import com.capspay.dto.reports.QuarterlyTaxParamsDto;

public interface MasterTaxDao {

    void generateMTQuarterlyRTSDDL(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUIStats(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSFUIStats(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSLocalStats(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUIWages(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUIWagesYTD(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSNYSUIWagesYTD(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUI600(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUI601(QuarterlyTaxParamsDto params);
}
