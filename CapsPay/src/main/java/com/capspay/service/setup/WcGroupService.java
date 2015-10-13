package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.setup.WcGroupDto;

public interface WcGroupService {

	List<WcGroupDto> getWcGroupList() throws Exception;

	WcGroupDto saveOrUpdateWcGroup(WcGroupDto wcGroupDto) throws Exception;

	List<WcGroupComboDto> getWcGroupComboList(String filterParam) throws Exception;
}
