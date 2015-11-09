package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.VendorSearchDto;

public interface VendorService {

	List<VendorSearchDto> getVendorList(String vendorName, String vendorNumber, Long eorId) throws Exception;

}
