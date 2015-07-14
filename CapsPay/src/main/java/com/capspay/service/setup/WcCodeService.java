package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.WcCodeDto;

public interface WcCodeService {

	List<WcCodeDto> getWcCodeList();

	WcCodeDto saveOrUpdateWcCode(WcCodeDto wcCodeDto);
}
