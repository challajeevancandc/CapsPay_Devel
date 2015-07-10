package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.dto.eor.EorSUIDto;

public interface BillingSuiService {

	List<BillingSuiDto> getBillingSuiList(Long ideor, Integer year);

	BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto);
	
	List<BillingSuiDto> getYearBillingSuiComboList(Long ideor, String filterParam);
}
