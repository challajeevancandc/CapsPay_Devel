package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.model.eor.EorTax;

public interface AdjustTaxesDao {

	public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId);
	
	public PaySheetDto getPaysheetDetailsById(Long paySheetId);
	
	public EorNetRecoupDto getEorNetRecoupDetails(Long invoiceGroupId, Long paySheetId);
	
	public EorTax updateEorTaxes(EorTax eorTax);
}
