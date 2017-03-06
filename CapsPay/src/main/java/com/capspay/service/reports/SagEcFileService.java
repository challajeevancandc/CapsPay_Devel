package com.capspay.service.reports;

import java.sql.ResultSet;

public interface SagEcFileService {
	
//	List<SagPPHPFileDto> getSagPPHPFileData(Map<String, String> parametersCopy);
	
	public void generateSAGPPHPElectronicFile(ResultSet rs, String rptName);


}
