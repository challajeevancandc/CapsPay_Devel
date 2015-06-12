package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.system.LookupDto;

public interface CommonService {
	List<LookupDto> getComboList(String filterParam);
}
