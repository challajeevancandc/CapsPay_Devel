package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.WcCode;

public interface WcCodeDao {

	List<WcCode> getWcCodeList();

	WcCode saveOrUpdateWcCode(WcCode wcCode);

	List<Object[]> getWcCodeComboList(String filterParam);
}
