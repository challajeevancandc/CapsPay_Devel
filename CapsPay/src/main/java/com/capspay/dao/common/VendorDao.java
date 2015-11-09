package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.common.VendorSearchDto;

public interface VendorDao {
	
	List<VendorSearchDto> getVendorList(String vendorName, String vendorNumber, Long eorId);
}
