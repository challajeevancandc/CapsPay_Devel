package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.Contract;

public interface ContractDao {

	List<Contract> getContractList(Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	Contract saveOrUpdateContract(Contract contract);

	Long getTotalContracts(String filter);

	List<Object[]> getContractComboList(String filterByParam,
			String orderByParam1, String orderByParam2);
}
