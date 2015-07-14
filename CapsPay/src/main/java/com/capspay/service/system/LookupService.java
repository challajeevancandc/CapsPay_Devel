package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.LookupDto;

public interface LookupService {

	List<LookupDto> getAllLookupDetails();

	LookupDto addLookupForm(LookupDto lookupDto);
}
