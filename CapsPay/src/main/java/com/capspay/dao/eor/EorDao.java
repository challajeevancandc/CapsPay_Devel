package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;
import com.capspay.model.eor.EorStatus;
import com.capspay.model.eor.SystemStatus;

public interface EorDao {

	List<EorDto> getEorList();

	Eor saveOrUpdateEor(Eor eor);
	
	SystemStatus saveSystemStatus(SystemStatus systemStatus);
	
	SystemStatus getSystemStatus();

	List<Eor> getEorComboList(String filterParam);
	
	List<EorStatus> getEorStatusList(Integer eorId);
}
