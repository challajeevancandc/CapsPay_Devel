package com.capspay.dao.eor;

import java.util.List;

import com.capspay.model.eor.BillingSui;

public interface BillingSuiDao {

	List<BillingSui> getBillingSuiList(Long eorId, Integer year);

	BillingSui saveOrUpdateBillingSui(BillingSui billingSui);

	List<Object[]> getYearBillingSuiComboList(Long eorId, String filterParam);
}
