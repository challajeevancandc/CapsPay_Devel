package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.system.Lookup;

public interface LookupDao {

	List<LookupDto> getAllLookupDetails();

	Lookup addLookupForm(Lookup lookup);

	List<LookupComboDto> getLookupComboList(String lookupName);
}
