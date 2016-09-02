package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;

public interface BillingSuiService {

	List<BillingSuiDto> getBillingSuiList(Integer eorId, Integer year) throws Exception;

	BillingSuiDto saveOrUpdateBillingSui(BillingSuiDto billingSuiDto)throws Exception;

	List<BillingSuiDto> getYearBillingSuiComboList(Integer eorId, String filterParam)throws Exception;

	void saveOrUpdateBillingSuiList(List<BillingSuiDto> billingSuiList);
}
