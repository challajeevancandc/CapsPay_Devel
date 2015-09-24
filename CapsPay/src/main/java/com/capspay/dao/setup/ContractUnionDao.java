package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;

public interface ContractUnionDao {
	
	List<ContractUnion> getContractUnionList(final Long contractId);
	
	ContractUnion saveOrUpdateContractUnion(ContractUnion contractUnions);

	Union getUnionByUnionLocalId(final Long unionLocalId);

}
