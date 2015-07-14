package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;

public interface BillingSuiService {

	List<BillingSuiDto> getBillingSuiList(Long ideor, Integer year);

	BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto);

	List<BillingSuiDto> getYearBillingSuiComboList(Long ideor,
			String filterParam);
}
