package com.capspay.dao.eor;

import java.util.List;
import java.util.Map;
import java.util.Objects;

import com.capspay.dto.eor.*;
import com.capspay.model.eor.Eor;
import com.capspay.model.eor.SystemStatus;

public interface EorDao {

	List<EorDto> getEorList();

	Eor saveOrUpdateEor(Eor eor);
	
	SystemStatus saveSystemStatus(SystemStatus systemStatus);
	
	SystemStatus getSystemStatus();

	List<EorDto> getEorComboList(String filterParam);
	
	List<EorStatusDto> getEorStatusList(Integer eorId);

	String getExportDirectoryForEor(int eorId);

	Eor getEorById(int eorId)throws Exception;

	List<CheckstubFmsDto> fetchCheckstubEmpDetails(String checkNumber);

	List<CheckstubFmsDto> fetchCheckstubEmpDetailsByCheck(String checkNumber);
	
	int fetchScheduleJobIntervalDetails(String interval, String scheduleJob);
	
	void updateW2PeriodLastWorkDate(EorDto eorDto);

	List<Map<String, Object>> exportExperianGeneratedFiles(ExperianExportRequestDto experianExportRequestDto);
}
