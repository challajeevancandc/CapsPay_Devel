package com.capspay.service.gtn;

import java.util.List;

import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.TaxableGrossDto;

public interface GtnCalculationService {

	GtnBatchInfoDto getBatchInfo(Long batchId);

	void loadEmployeeAddress(GtnGrossData gtnData, Integer eorEmployeeId, String effectiveDate) throws Exception;

	List<TaxableGrossDto> getTaxableGrossList(Long invoiceGroupId, String type);

	void loadEorEmployeeYtdGross(GtnGrossData gtnData);

	void loadEorEmployeeQtdGross(GtnGrossData gtnData);

	void loadEorEmployeeMtdGross(GtnGrossData gtnData);

	void loadEorEmployeeCurrentPeriodList(GtnGrossData gtnData);

	void loadEmployeeInfo(GtnGrossData gtnData, boolean isBilling);

	void loadStateW4Info(GtnGrossData gtnData, String stateCode, String state);
	
	void loadEorEmployeeBillingYtdGross(GtnGrossData gtnData);

	void loadEorEmployeeBillingQtdGross(GtnGrossData gtnData);

	void loadEorEmployeeBillingMtdGross(GtnGrossData gtnData);

	void loadBillingEmployeeCurrentPeriodList(GtnGrossData gtnData);
}
