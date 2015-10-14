package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.model.system.NonSymmetryTaxLocation;

/**
 * @author apuppala
 *
 */
public interface NonSymmetryTaxLocationDao {
	
	List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList();
	
	NonSymmetryTaxLocation saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocation nonSymmetryTaxLocation);

}
