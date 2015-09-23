package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.setup.Office;
import com.capspay.model.system.SystemPrinter;

public interface SystemPrinterDao {
	
	List<SystemPrinter> getAllSystemPrintersList();
	
	SystemPrinter saveOrUpateSystemPrinters(SystemPrinter systemPrinter);
	
	Office getOfficeById(final Long officeId);
}
