package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;

public interface BillingSuiService {

	List<BillingSuiDto> getBillingSuiList(Long eorId, Integer year) throws Exception;

	BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto)throws Exception;

	List<Object[]> getYearBillingSuiComboList(Long eorId, String filterParam)throws Exception;
}
