package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.NonSymmetryTaxLocation;

/**
 * @author apuppala
 *
 */
public interface NonSymmetryTaxLocationDao {
	
	List<Object[]> getNonSymmetryTaxLocationList();
	
	NonSymmetryTaxLocation saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocation nonSymmetryTaxLocation);

}
