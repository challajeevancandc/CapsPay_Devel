package com.capspay.service.gtn;

import java.text.ParseException;

public interface GtnEorTaxService {

	void processEmployees(Integer eorId,Long invoiceGroupId, String payDate, Integer updateUser) throws ParseException, Exception;
}
