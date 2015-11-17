package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.VendorDto;

public interface VendorService {

	List<VendorDto> getVendorList(String vendorName, String vendorNumber, Long eorId) throws Exception;

}
