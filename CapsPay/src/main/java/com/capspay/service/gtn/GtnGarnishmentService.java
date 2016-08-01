package com.capspay.service.gtn;

public interface GtnGarnishmentService {

	boolean processEmployeeGarnishments(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception;

}
