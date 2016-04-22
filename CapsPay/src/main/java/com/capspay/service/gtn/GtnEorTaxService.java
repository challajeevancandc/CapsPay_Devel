package com.capspay.service.gtn;

import java.text.ParseException;

public interface GtnEorTaxService {

	void processEmployees(Long invoiceGroupId, String payDate) throws ParseException, Exception;
}
