package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.SystemPrinterDto;

public interface SystemPrinterService {

	List<SystemPrinterDto> getAllSystemPrintersList() throws Exception;

	SystemPrinterDto saveOrUpateSystemPrinters(SystemPrinterDto systemPrinterDto) throws Exception;

	List<SystemPrinterDto> getCheckPrinterList(int officeId, String printerType) throws Exception;

}
