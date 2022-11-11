package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.MinimumCallSetupDto;

public interface MinimumCallSetupService {

	List<MinimumCallSetupDto> getMinimumCallSetupList(Integer contractId) throws Exception;

	MinimumCallSetupDto saveOrUpdateMinimumCallSetup(MinimumCallSetupDto minCallSetupDto) throws Exception;

	String deleteMinCallSetup(List<MinimumCallSetupDto> minimumCallSetupDto);
}
