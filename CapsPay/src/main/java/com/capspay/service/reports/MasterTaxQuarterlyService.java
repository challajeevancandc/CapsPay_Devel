package com.capspay.service.reports;

import com.capspay.dto.reports.QuarterlyTaxParamsDto;

public interface MasterTaxQuarterlyService {
    void orchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params);
}