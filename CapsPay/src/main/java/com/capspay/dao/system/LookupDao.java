package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.Lookup;

public interface LookupDao {
	List<Lookup> getAllLookupDetails();
	void addLookupForm(Lookup lookup);
	List<Lookup> getComboValues(String filterParam);
}
