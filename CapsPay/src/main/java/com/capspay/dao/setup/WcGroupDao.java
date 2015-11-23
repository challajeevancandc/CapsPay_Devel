package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.model.setup.WcGroup;

public interface WcGroupDao {
	
	List<WcGroup> getWcGroupList();

	WcGroup saveOrUpdateWcGroup(WcGroup wcGroup);

	List<WcGroupComboDto> getWcGroupComboList();
}
