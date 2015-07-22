package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.Lookup;

public interface LookupDao {

	List<Lookup> getAllLookupDetails();

	Lookup addLookupForm(Lookup lookup);

	List<Object[]> getLookupComboList(String filterParam);
}
