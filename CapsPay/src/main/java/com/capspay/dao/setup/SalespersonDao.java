package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.Salesperson;

/**
 * DB layer to access the all setup Salesperson list 
 * @author svangara
 *
 */
public interface SalespersonDao {

	List<Salesperson> getSalespersonList();
	Salesperson saveOrUpdateSalesperson(Salesperson salesperson);
}
