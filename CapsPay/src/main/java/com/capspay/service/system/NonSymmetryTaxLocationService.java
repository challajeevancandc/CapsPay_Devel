package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.NonSymmetryTaxLocationDto;

public interface NonSymmetryTaxLocationService {

	List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList();

	NonSymmetryTaxLocationDto saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocationDto nonSymmetryTaxLocationDto);

}
