package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeDto;

public interface OfficeService {

	List<OfficeDto> getOfficesList() throws Exception;

	OfficeDto saveOrUpdateOffice(OfficeDto officeDto)  throws Exception;
	
	List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice) throws Exception;
}
