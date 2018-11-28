package com.capspay.service.symmetry;

import java.util.List;

import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnGrossData;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEPayrollCalculator;

public interface SymmetryTaxCalculationService {
	List<GtnCalculatedTaxData> calculateTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException;
	List<GtnCalculatedTaxData> calculateFLITaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException;
}
