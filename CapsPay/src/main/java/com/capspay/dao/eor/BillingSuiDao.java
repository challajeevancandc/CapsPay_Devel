package com.capspay.dao.eor;

import java.util.List;

import com.capspay.model.eor.BillingSui;

public interface BillingSuiDao {

	List<BillingSui> getBillingSuiList(Long ideor, Integer year);

	BillingSui saveOrUpdateBillingSui(BillingSui billingSui);

	List<BillingSui> getYearBillingSuiComboList(Long ideor, String filterParam);
}
