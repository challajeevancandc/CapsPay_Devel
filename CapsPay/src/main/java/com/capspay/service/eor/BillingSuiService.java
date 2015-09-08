package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;

public interface BillingSuiService {

	List<BillingSuiDto> getBillingSuiList(Long eorId, Integer year);

	BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto);

	List<BillingSuiDto> getYearBillingSuiComboList(Long eorId,
			String filterParam);
}
