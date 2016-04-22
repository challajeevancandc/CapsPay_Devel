package com.capspay.service.symmetry;

import com.capspay.dto.gtn.GtnGrossData;
import com.symmetry.ste.STEException;

public interface SymmetryTaxCalculationService {

	String calculateTaxes(GtnGrossData gtnData, boolean isAlreadyTaken) throws STEException;
}
