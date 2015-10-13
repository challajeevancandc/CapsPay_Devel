package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.setup.WcCodeDto;

public interface WcCodeService {

	List<WcCodeDto> getWcCodeList() throws Exception;

	WcCodeDto saveOrUpdateWcCode(WcCodeDto wcCodeDto) throws Exception;

	List<WcCodeComboDto> getWcCodeComboList(String filterParam) throws Exception;
}
