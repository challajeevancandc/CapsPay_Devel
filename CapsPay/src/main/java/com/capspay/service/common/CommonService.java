package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.setup.ContractDto;
import com.capspay.dto.system.LookupDto;

public interface CommonService {
	List<LookupDto> getLookupComboList(String filterParam);
	List<ContractDto> getContractsList(String filterParam);
}
