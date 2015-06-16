package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.ContractHireLocation;

/**
 * DB layer to access the all Contract Hire Locations list 
 * @author kshahu
 *
 */

public interface ContractHireLocationDao {

	List<ContractHireLocation> getContractHireLocationsList(String filterByParam,String orderByParam);
	void saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation);
}
