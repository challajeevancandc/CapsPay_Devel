package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.Contract;

/**
 * DB layer to access the all setup contract list 
 * @author kshahu
 *
 */

public interface ContractDao {

	List<Contract> getContractList();
	Contract saveOrUpdateContract(Contract contract);
}
