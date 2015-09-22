package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.SystemPrinterDto;

public interface SystemPrinterService {

	List<SystemPrinterDto> getAllSystemPrintersList();

	SystemPrinterDto saveOrUpateSystemPrinters(SystemPrinterDto systemPrinterDto);

}
