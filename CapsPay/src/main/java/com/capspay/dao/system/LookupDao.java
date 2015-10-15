package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.LookupComboDto;
import com.capspay.model.system.Lookup;

public interface LookupDao {

	List<Lookup> getAllLookupDetails();

	Lookup addLookupForm(Lookup lookup);

	List<LookupComboDto> getLookupComboList(String lookupName);
}
