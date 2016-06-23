package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.SystemPrinterDto;
import com.capspay.model.setup.Office;
import com.capspay.model.system.SystemPrinter;

public interface SystemPrinterDao {

	List<SystemPrinterDto> getAllSystemPrintersList();

	SystemPrinter saveOrUpateSystemPrinters(SystemPrinter systemPrinter);

	Office getOfficeById(final Integer officeId);

	List<SystemPrinterDto> getCheckPrinterListByOfficeId(int officeId, String printerType) throws Exception;
}
