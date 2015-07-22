package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.setup.WcGroupDto;

public interface WcGroupService {

	List<WcGroupDto> getWcGroupList();

	WcGroupDto saveOrUpdateWcGroup(WcGroupDto wcGroupDto);

	List<WcGroupComboDto> getWcGroupComboList(String filterParam);
}
