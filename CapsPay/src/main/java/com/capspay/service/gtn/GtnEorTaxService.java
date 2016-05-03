package com.capspay.service.gtn;

import java.text.ParseException;

import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.TaxableGrossDto;

public interface GtnEorTaxService {

	void processEmployees(Integer eorId,Long invoiceGroupId, String payDate, Integer updateUser) throws ParseException, Exception;

	void addWages(GtnGrossData gtnData, TaxableGrossDto grossRow, int jeddId);

	void updateFederalandStateWages(GtnGrossData gtnData);
	
	void calculateNonSymmetryTaxes(GtnGrossData gtnData);
}
