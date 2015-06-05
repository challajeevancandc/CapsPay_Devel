package com.capspay.service;

import java.util.List;

import com.capspay.dto.LookupDto;

public interface LookupService {
	List<LookupDto> getAllLookupDetails();
	public void addLookupForm(LookupDto lookupDto);
}
