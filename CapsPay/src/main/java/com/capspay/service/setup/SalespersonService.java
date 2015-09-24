package com.capspay.service.setup;

import java.util.List;
import com.capspay.dto.combo.SalespersonComboDto;
import com.capspay.dto.setup.SalespersonDto;

public interface SalespersonService {

	List<SalespersonDto> getSalespersonList();

	SalespersonDto saveOrUpdateSalesperson(SalespersonDto salespersonDto);
	
	List<SalespersonComboDto> getSalespersonComboList();
}
