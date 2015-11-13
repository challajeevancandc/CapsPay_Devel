package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.model.eor.BillingSui;

public interface BillingSuiDao {

	List<BillingSuiDto> getBillingSuiList(Long eorId, Integer year);

	BillingSui saveOrUpdateBillingSui(BillingSui billingSui);

	List<Object[]> getYearBillingSuiComboList(Long eorId, String filterParam);
}
