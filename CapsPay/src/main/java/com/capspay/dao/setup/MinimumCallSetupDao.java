package com.capspay.dao.setup;

import java.util.List;
import com.capspay.dto.setup.MinimumCallSetupDto;
import com.capspay.model.setup.MinimumCallSetup;


public interface MinimumCallSetupDao {
	
	List<MinimumCallSetupDto> getMinimumCallSetupList(Long contractId);

	MinimumCallSetup saveOrUpdateMinimumCallSetup(MinimumCallSetup MinimumCallSetup);
	
	MinimumCallSetupDto getMinimumCallSetupListById(Long hgMinCallAssignmentId);

}
