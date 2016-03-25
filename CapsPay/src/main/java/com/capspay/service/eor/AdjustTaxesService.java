package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.EorTaxDto;

public interface AdjustTaxesService {
	
	public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId) throws Exception;
	
	public List<EorTaxDto> updateEorTaxes(List<EorTaxDto> eorTaxDtoList) throws Exception;

}
