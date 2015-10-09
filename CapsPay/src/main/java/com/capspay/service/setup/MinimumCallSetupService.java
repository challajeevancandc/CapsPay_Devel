package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.MinimumCallSetupDto;

public interface MinimumCallSetupService {

	List<MinimumCallSetupDto> getMinimumCallSetupList(Long contractId);

	MinimumCallSetupDto saveOrUpdateMinimumCallSetup(MinimumCallSetupDto minCallSetupDto);
}
