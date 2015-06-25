package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.SalespersonDto;

/**
 * Service layer to access the all setup Salesperson list 
 * @author svangara
 *
 */

public interface SalespersonService {

	List<SalespersonDto> getSalespersonList();
	SalespersonDto saveOrUpdateSalesperson(SalespersonDto salespersonDto);
}
