package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.rules.VendorDto;

public interface VendorDao {
	
	List<VendorDto> getVendorList(String vendorName, String vendorNumber, Long eorId);
}
