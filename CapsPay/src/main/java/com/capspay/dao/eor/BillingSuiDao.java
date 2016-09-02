package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.model.eor.BillingSui;

public interface BillingSuiDao {

	List<BillingSuiDto> getBillingSuiList(Integer eorId, Integer year);

	BillingSui saveOrUpdateBillingSui(BillingSui billingSui);

	List<BillingSuiDto> getYearBillingSuiComboList(Integer eorId, String filterParam);
	
	Integer getExistingBillingSuiId(Integer eorId, Integer year, String state, String effectiveDate);
}
