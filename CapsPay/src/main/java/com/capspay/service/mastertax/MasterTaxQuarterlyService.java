package com.capspay.service.mastertax;

import com.capspay.dto.rules.QuarterlyTaxParamsDto;

public interface MasterTaxQuarterlyService {

    void orchestrateEtlQuarterlyMasterTax(QuarterlyTaxParamsDto params);
}
