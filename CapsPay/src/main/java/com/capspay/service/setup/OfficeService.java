package com.capspay.service.setup;

import java.util.List;

import org.springframework.web.bind.annotation.RequestBody;

import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeBankMappingDto;
import com.capspay.dto.setup.OfficeDto;

public interface OfficeService {

	List<OfficeDto> getOfficesList(Integer eorId) throws Exception;

	OfficeDto saveOrUpdateOffice(OfficeDto officeDto)  throws Exception;
	
	List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice) throws Exception;

	OfficeBankMappingDto saveOrUpdateOfficeBankMapping(OfficeBankMappingDto officeBankMappingDto) throws Exception;
}
