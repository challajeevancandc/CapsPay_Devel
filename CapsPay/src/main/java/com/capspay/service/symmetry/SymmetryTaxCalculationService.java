package com.capspay.service.symmetry;

import java.util.List;

import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnGrossData;
import com.symmetry.ste.STEException;

public interface SymmetryTaxCalculationService {

	List<GtnCalculatedTaxData> calculateTaxes(GtnGrossData gtnData, boolean isAlreadyTaken) throws STEException;
}
