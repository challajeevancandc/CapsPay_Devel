package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.Salesperson;

public interface SalespersonDao {

	List<Salesperson> getSalespersonList();

	Salesperson saveOrUpdateSalesperson(Salesperson salesperson);
	
	List<Salesperson> getSalespersonComboList();
	
}
