package com.capspay.dao.gtn;

import java.util.List;

import com.capspay.dto.gtn.GtnAddressDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.TaxableGrossDto;

public interface GtnCalculationDao {

	GtnBatchInfoDto getBatchInfo(Long batchId);

	List<TaxableGrossDto> getTaxableGrossList(Long invoiceGroupId, String type);

	GtnAddressDto getEmployeeAddress(Integer eorEmployeeId, String effectiveDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeMtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId,
			String payDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeYtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId,
			String payDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeQtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId,
			String payDate);

}
