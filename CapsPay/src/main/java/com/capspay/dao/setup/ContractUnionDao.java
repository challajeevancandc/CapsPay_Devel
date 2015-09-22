package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractUnions;

public interface ContractUnionDao {
	
	List<ContractUnions> getContractUnionList(Long contractId);
	
	ContractUnions saveOrUpdateContractUnion(ContractUnions contractUnions);

}
