package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractWorkLocation;

/**
 * DB layer to access the all Contract Work Locations list 
 * @author kshahu
 *
 */

public interface ContractWorkLocationDao {
	List<ContractWorkLocation> getContractWorkLocationsList(int id, String filterByParam,String orderByParam);
	ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation);
}
