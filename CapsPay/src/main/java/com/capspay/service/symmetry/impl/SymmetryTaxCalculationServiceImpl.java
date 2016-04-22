package com.capspay.service.symmetry.impl;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;

@Service (value = "symmetryTaxCalculationService")
public class SymmetryTaxCalculationServiceImpl implements SymmetryTaxCalculationService {

	@Autowired
	STEObjectPool steObjectPool;

	@Override
	public String calculateTaxes(GtnGrossData gtnData, boolean isAlreadyTaken) throws STEException {
		
		STEPayrollCalculator ste = steObjectPool.checkOut();
		
		return null;
	}
}
